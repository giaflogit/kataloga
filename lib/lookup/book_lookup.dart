// Copyright (C) 2026 Gianmarco Florio
// SPDX-License-Identifier: GPL-3.0-or-later
//
// This file is part of Katáloga.
//
// Katáloga is free software: you can redistribute it and/or modify it under
// the terms of the GNU General Public License as published by the Free Software
// Foundation, either version 3 of the License, or (at your option) any later
// version.
//
// Katáloga is distributed in the hope that it will be useful, but WITHOUT ANY
// WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS FOR
// A PARTICULAR PURPOSE. See the GNU General Public License for more details.
//
// You should have received a copy of the GNU General Public License along with
// Katáloga. If not, see <https://www.gnu.org/licenses/>.

import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../l10n/l10n.dart';
import '../version.dart';
import 'cover_image.dart';
import 'isbn.dart';
import 'languages.dart';
import 'online_lookup.dart';

/// Il "ponte" di Katáloga verso i cataloghi: un piccolo servizio su
/// Cloudflare che inoltra le ricerche per ISBN e basta (il suo codice è in
/// tools/catalog-bridge/). Serve a due cose:
/// - dal sito, a leggere il catalogo SBN: i browser non lasciano leggere
///   opac.sbn.it da una pagina che sta a un altro indirizzo (il catalogo non
///   dà il permesso, detto CORS). L'app Android va sempre diretta al catalogo;
/// - dall'app e dal sito, a cercare in Google Books con la chiave di
///   Katáloga, che sta solo nel ponte e non in questo codice pubblico. Senza
///   chiave Google Books divide un limite giornaliero con tutte le app del
///   mondo che non ne hanno una, e spesso risponde "troppe richieste".
/// Se il ponte non risponde, quella parte della ricerca non dà risultati:
/// non si chiede mai direttamente, così i cataloghi raggiunti dal ponte non
/// vedono l'indirizzo IP di chi cerca (lo promette l'informativa privacy).
/// Vuoto solo nei test: allora dal sito SBN si salta e Google Books si
/// interroga direttamente, senza chiave.
const catalogBridge = 'https://kataloga-ponte.giaflogit.workers.dev';

/// I cataloghi online in cui si cerca un ISBN. Sono tutti gratuiti e
/// consultabili senza registrazione: ricevono solo il codice ISBN.
enum CatalogSource {
  sbn,
  google,
  openLibrary;

  /// Il nome da mostrare, nella lingua dell'app.
  String get label => switch (this) {
        sbn => tr.catalogSbn,
        google => 'Google Books',
        openLibrary => 'Open Library',
      };
}

/// I dati di un libro trovati in un catalogo (o messi insieme da più cataloghi).
class BookRecord {
  BookRecord({
    required this.sources,
    this.title,
    this.subtitle,
    this.authors = const [],
    this.publisher,
    this.year,
    this.pages,
    this.language,
    this.series,
    this.description,
    this.coverUrls = const [],
    this.heightCm,
    this.thicknessCm,
  });

  final List<CatalogSource> sources;
  final String? title;
  final String? subtitle;
  final List<String> authors;
  final String? publisher;
  final String? year;
  final int? pages;
  final String? language;
  final String? series;
  final String? description;

  /// Indirizzi delle copertine, dal migliore.
  final List<String> coverUrls;

  /// Altezza e spessore del volume in centimetri, se il catalogo li indica.
  final double? heightCm;
  final double? thicknessCm;

  bool get isEmpty => title == null;
}

/// Il risultato di una ricerca per ISBN.
class LookupResult {
  LookupResult({
    required this.isbn,
    this.book,
    this.cover,
    this.unreachable = const [],
    this.searched = CatalogSource.values,
    this.disabled = false,
  });

  final String isbn;

  /// I dati trovati, o null se nessun catalogo conosce questo ISBN.
  final BookRecord? book;
  final Uint8List? cover;

  /// I cataloghi che non hanno risposto (rete assente, troppe richieste...).
  final List<CatalogSource> unreachable;

  /// I cataloghi interrogati (dal sito, senza ponte, SBN no).
  final List<CatalogSource> searched;

  /// La ricerca online è spenta (⋮ › Privacy): non si è chiesto niente a nessuno.
  final bool disabled;

  bool get found => book != null;

  /// Vero se non ha risposto nessun catalogo: probabilmente manca la rete.
  bool get offline => !disabled && !found && searched.every(unreachable.contains);
}

/// Cerca un libro per ISBN nei cataloghi online e mette insieme i dati.
class BookLookup {
  /// [web] dice se l'app gira nel browser e [bridge] è l'indirizzo del
  /// ponte (vuoto: nessun ponte); nelle prove si possono simulare.
  BookLookup({
    http.Client? client,
    this.timeout = const Duration(seconds: 12),
    bool web = kIsWeb,
    String bridge = catalogBridge,
  })  : _client = client ?? http.Client(),
        _web = web,
        bridge = bridge.isEmpty ? null : Uri.parse(bridge),
        sbn = !web
            ? Uri.https('opac.sbn.it')
            : bridge.isEmpty
                ? null
                : Uri.parse(bridge);

  final http.Client _client;
  final Duration timeout;
  final bool _web;

  /// Il ponte, o null se non c'è.
  final Uri? bridge;

  /// Dove si interroga il catalogo SBN: il catalogo stesso, oppure dal sito
  /// il ponte. Null se dal sito il ponte non c'è: allora SBN si salta.
  final Uri? sbn;

  final _cache = <String, LookupResult>{};

  /// Sul telefono l'app si presenta ai cataloghi, come chiede Open Library.
  /// Nel browser non si può (e intestazioni in più farebbero fallire la
  /// richiesta), quindi non si manda nulla.
  Map<String, String> get _headers => kIsWeb ? const {} : {'User-Agent': catalogUserAgent};

  Future<LookupResult> lookup(String isbn) async {
    final isbn13 = toIsbn13(isbn);
    if (isbn13 == null) throw ArgumentError.value(isbn, 'isbn', 'ISBN non valido');
    // Ricerca online spenta: nessuna richiesta, né al proxy né ai cataloghi.
    if (!onlineLookup.value) return LookupResult(isbn: isbn13, searched: const [], disabled: true);
    final cached = _cache[isbn13];
    if (cached != null) return cached;

    final unreachable = <CatalogSource>[];
    Future<BookRecord?> attempt(CatalogSource source, Future<BookRecord?> Function() search) async {
      try {
        return await search();
      } catch (e) {
        debugPrint('Ricerca ISBN su ${source.name} non riuscita: $e');
        unreachable.add(source);
        return null;
      }
    }

    final sbn = this.sbn;
    final searched = [if (sbn != null) CatalogSource.sbn, CatalogSource.google, CatalogSource.openLibrary];
    final found = await Future.wait([
      if (sbn != null) attempt(CatalogSource.sbn, () => _sbn(sbn, isbn13)),
      attempt(CatalogSource.google, () => _google(isbn13)),
      attempt(CatalogSource.openLibrary, () => _openLibrary(isbn13)),
    ]);
    final records = {
      for (final r in found)
        if (r != null && !r.isEmpty) r.sources.single: r,
    };
    final book = mergeRecords(records, italian: isItalianIsbn(isbn13));
    Uint8List? cover;
    for (final url in book?.coverUrls ?? const <String>[]) {
      cover = await _downloadCover(url);
      if (cover != null) break;
    }
    final result = LookupResult(isbn: isbn13, book: book, cover: cover, unreachable: unreachable, searched: searched);
    if (unreachable.isEmpty) _cache[isbn13] = result;
    return result;
  }

  Future<Object?> _getJson(Uri uri) async {
    final response = await _client.get(uri, headers: _headers).timeout(timeout);
    if (response.statusCode == 404) return null;
    if (response.statusCode != 200) throw http.ClientException('HTTP ${response.statusCode}', uri);
    return jsonDecode(_decode(response.bodyBytes));
  }

  /// UTF-8 come si deve; se non lo è, Latin-1 (alcuni server vecchi).
  static String _decode(Uint8List bytes) {
    try {
      return utf8.decode(bytes);
    } on FormatException {
      return latin1.decode(bytes);
    }
  }

  Future<Uint8List?> _downloadCover(String url) async {
    // Dal sito il browser non lascia scaricare le immagini da altri indirizzi
    // (Google Books non dà il permesso): le copertine passano dal ponte, e
    // solo da lì. Se il ponte non le dà, niente copertina: chiederla
    // direttamente farebbe vedere l'indirizzo IP a Google o a Open Library.
    final bridge = this.bridge;
    if (_web && bridge != null) {
      return _fetchCover(bridge.replace(path: '/cover', queryParameters: {'url': url}));
    }
    return _fetchCover(Uri.parse(url));
  }

  Future<Uint8List?> _fetchCover(Uri url) async {
    try {
      final response = await _client.get(url, headers: _headers).timeout(timeout);
      if (response.statusCode != 200) return null;
      return await prepareCover(response.bodyBytes);
    } catch (e) {
      debugPrint('Copertina non scaricata ($url): $e');
      return null;
    }
  }

  // ------------------------------------------------------------ catalogo SBN

  /// OPAC SBN, il catalogo unico delle biblioteche italiane: dati curati dai
  /// bibliotecari, ottimo per i libri italiani. Prima la scheda breve, poi
  /// quella completa (pagine, lingua, collana). [base] è il catalogo o il
  /// ponte, che risponde agli stessi indirizzi.
  Future<BookRecord?> _sbn(Uri base, String isbn13) async {
    Uri at(String path, Map<String, String> query) => base.replace(path: path, queryParameters: query);
    var json = await _getJson(at('/opacmobilegw/search.json', {'isbn': isbn13}));
    var brief = matchingSbnRecord(json, isbn13);
    // I libri più vecchi a volte sono catalogati solo con l'ISBN a 10 cifre.
    final isbn10 = toIsbn10(isbn13);
    if (brief == null && isbn10 != null) {
      json = await _getJson(at('/opacmobilegw/search.json', {'isbn': isbn10}));
      brief = matchingSbnRecord(json, isbn13);
    }
    if (brief == null) return null;
    Object? full;
    final bid = brief['codiceIdentificativo'];
    if (bid is String && bid.isNotEmpty) {
      try {
        full = await _getJson(at('/opacmobilegw/full.json', {'bid': bid}));
      } catch (e) {
        debugPrint('Scheda completa SBN non disponibile: $e');
      }
    }
    return parseSbn(brief, full);
  }

  // ------------------------------------------------------------ Google Books

  Future<BookRecord?> _google(String isbn13) async {
    final query = 'isbn:$isbn13';
    final bridge = this.bridge;
    if (bridge != null) {
      // Dal ponte, con la chiave di Katáloga. I campi da restituire li
      // sceglie il ponte, che accetta solo la ricerca per ISBN. Se il ponte
      // non risponde, Google Books risulta «non raggiungibile» (si può
      // riprovare): non si chiede direttamente, perché Google vedrebbe
      // l'indirizzo IP di chi cerca.
      final json = await _getJson(bridge.replace(path: '/books/v1/volumes', queryParameters: {'q': query}));
      return parseGoogle(json, isbn13);
    }
    final json = await _getJson(Uri.https('www.googleapis.com', '/books/v1/volumes', {
      'q': query,
      'maxResults': '5',
      'fields': 'items(volumeInfo(title,subtitle,authors,publisher,publishedDate,description,'
          'pageCount,language,imageLinks,industryIdentifiers,dimensions))',
    }));
    return parseGoogle(json, isbn13);
  }

  // ------------------------------------------------------------ Open Library

  Future<BookRecord?> _openLibrary(String isbn13) async {
    final isbn10 = toIsbn10(isbn13);
    final json = await _getJson(Uri.https('openlibrary.org', '/api/books', {
      // Anche l'ISBN a 10 cifre: alcune edizioni sono registrate solo così.
      'bibkeys': ['ISBN:$isbn13', if (isbn10 != null) 'ISBN:$isbn10'].join(','),
      'jscmd': 'data',
      'format': 'json',
    }));
    return parseOpenLibrary(json, isbn13);
  }
}

/// La ricerca usata dall'app (con la memoria dei risultati della sessione).
final bookLookup = BookLookup();

/// Come l'app si presenta ai cataloghi. Solo caratteri ASCII: con la "á" di
/// Katáloga il telefono rifiutava l'intestazione e nessuna ricerca partiva.
final String catalogUserAgent =
    'Kataloga/${appVersion.replaceAll(RegExp(r'[^\x21-\x7E]'), '')} (+https://github.com/giaflogit/kataloga)';

// ---------------------------------------------------------------- unione

/// Mette insieme i dati dei cataloghi: per ogni voce si prende il primo
/// catalogo che la conosce. Per i libri italiani si comincia da SBN, per gli
/// altri da Google Books; gli autori vengono dalla fonte che ne elenca di più
/// (SBN riporta solo l'autore principale).
@visibleForTesting
BookRecord? mergeRecords(Map<CatalogSource, BookRecord> records, {required bool italian}) {
  if (records.isEmpty) return null;
  final order = italian
      ? const [CatalogSource.sbn, CatalogSource.google, CatalogSource.openLibrary]
      : const [CatalogSource.google, CatalogSource.openLibrary, CatalogSource.sbn];
  final ranked = [for (final s in order) ?records[s]];
  T? first<T>(T? Function(BookRecord r) f) {
    for (final r in ranked) {
      final v = f(r);
      if (v != null) return v;
    }
    return null;
  }

  final titled = ranked.firstWhere((r) => r.title != null);
  var authors = const <String>[];
  for (final r in ranked) {
    if (r.authors.length > authors.length) authors = r.authors;
  }
  return BookRecord(
    sources: [for (final r in ranked) r.sources.single],
    title: titled.title,
    // Il sottotitolo solo dallo stesso catalogo del titolo: un altro catalogo
    // potrebbe averlo già messo nel titolo.
    subtitle: titled.subtitle,
    authors: authors,
    publisher: first((r) => r.publisher),
    year: first((r) => r.year),
    pages: first((r) => r.pages),
    language: first((r) => r.language),
    series: first((r) => r.series),
    heightCm: first((r) => r.heightCm),
    thicknessCm: first((r) => r.thicknessCm),
    description: [records[CatalogSource.google]?.description, records[CatalogSource.openLibrary]?.description]
        .nonNulls
        .firstOrNull,
    // Open Library ha copertine grandi; Google Books piccole ma più spesso.
    coverUrls: [
      ...?records[CatalogSource.openLibrary]?.coverUrls,
      ...?records[CatalogSource.google]?.coverUrls,
    ],
  );
}

// ---------------------------------------------------------------- lettura

String? _str(Object? v) {
  if (v is! String) return null;
  final s = v.replaceAll(RegExp(r'\s+'), ' ').trim();
  return s.isEmpty ? null : s;
}

/// Il primo anno plausibile in una data scritta in qualsiasi modo.
String? _year(Object? v) {
  final s = _str(v);
  if (s == null) return null;
  for (final m in RegExp(r'(?<!\d)(\d{4})(?!\d)').allMatches(s)) {
    final y = int.parse(m.group(1)!);
    if (y >= 1450 && y <= DateTime.now().year + 2) return m.group(1);
  }
  return null;
}

String _capitalize(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

/// Toglie i tag HTML che a volte compaiono nelle descrizioni.
String? _plainText(Object? v) {
  if (v is! String) return null;
  var s = v
      .replaceAll(RegExp(r'<br\s*/?>|</p>\s*<p[^>]*>', caseSensitive: false), '\n')
      .replaceAll(RegExp(r'<[^>]+>'), '')
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'")
      .replaceAll('&apos;', "'")
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&amp;', '&');
  s = s.split('\n').map((l) => l.replaceAll(RegExp(r'[ \t]+'), ' ').trim()).join('\n');
  s = s.replaceAll(RegExp(r'\n{3,}'), '\n\n').trim();
  return s.isEmpty ? null : s;
}

/// Google Books: la voce con questo ISBN tra quelle restituite.
@visibleForTesting
BookRecord? parseGoogle(Object? json, String isbn13) {
  if (json is! Map || json['items'] is! List) return null;
  final volumes = [
    for (final item in json['items'] as List)
      if (item is Map && item['volumeInfo'] is Map) (item['volumeInfo'] as Map).cast<String, Object?>(),
  ];
  bool hasIsbn(Map<String, Object?> v) => (v['industryIdentifiers'] as List? ?? const [])
      .whereType<Map>()
      .any((i) => '${i['type']}'.startsWith('ISBN'));
  final info = volumes.where((v) => (v['industryIdentifiers'] as List? ?? const [])
          .whereType<Map>()
          .any((i) => sameIsbn('${i['identifier']}', isbn13))).firstOrNull ??
      // Senza ISBN nella risposta ci si fida della ricerca; con un ISBN diverso no.
      volumes.where((v) => !hasIsbn(v)).firstOrNull;
  if (info == null) return null;
  final images = info['imageLinks'] is Map ? (info['imageLinks'] as Map).cast<String, Object?>() : const <String, Object?>{};
  final cover = _str(images['thumbnail']) ?? _str(images['smallThumbnail']);
  final pages = (info['pageCount'] as num?)?.toInt();
  final size = info['dimensions'] is Map ? (info['dimensions'] as Map).cast<String, Object?>() : const <String, Object?>{};
  return BookRecord(
    sources: const [CatalogSource.google],
    heightCm: _googleCm(size['height']),
    thicknessCm: _googleCm(size['thickness']),
    title: _str(info['title']),
    subtitle: _str(info['subtitle']),
    authors: [for (final a in info['authors'] as List? ?? const []) ?_str(a)],
    publisher: _str(info['publisher']),
    year: _year(info['publishedDate']),
    pages: pages != null && pages > 0 ? pages : null,
    language: languageName(_str(info['language'])),
    description: _plainText(info['description']),
    coverUrls: [
      if (cover != null) cover.replaceFirst(RegExp('^http:'), 'https:').replaceAll('&edge=curl', ''),
    ],
  );
}

/// Open Library, risposta di /api/books con jscmd=data.
@visibleForTesting
BookRecord? parseOpenLibrary(Object? json, String isbn13) {
  if (json is! Map) return null;
  final isbn10 = toIsbn10(isbn13);
  final data = json['ISBN:$isbn13'] ?? (isbn10 == null ? null : json['ISBN:$isbn10']);
  if (data is! Map) return null;
  List<String> names(Object? list) => [
        for (final e in list is List ? list : const [])
          if (e is Map) ?_str(e['name']) else ?_str(e),
      ];
  final cover = data['cover'] is Map ? data['cover'] as Map : const {};
  final pages = (data['number_of_pages'] as num?)?.toInt();
  return BookRecord(
    sources: const [CatalogSource.openLibrary],
    title: _str(data['title']),
    subtitle: _str(data['subtitle']),
    authors: names(data['authors']),
    publisher: names(data['publishers']).firstOrNull,
    year: _year(data['publish_date']),
    pages: pages != null && pages > 0 ? pages : null,
    description: _plainText(data['description'] is Map ? (data['description'] as Map)['value'] : data['description']),
    coverUrls: [?_str(cover['large']), ?_str(cover['medium'])],
  );
}

/// Tra le schede brevi restituite da SBN, quella con questo ISBN. La ricerca
/// di SBN è approssimata: per un ISBN che non ha può restituire il libro con
/// l'ISBN più simile (un altro titolo dello stesso editore), quindi una
/// scheda senza lo stesso ISBN non si prende.
@visibleForTesting
Map<String, Object?>? matchingSbnRecord(Object? json, String isbn13) {
  if (json is! Map || json['briefRecords'] is! List) return null;
  for (final record in json['briefRecords'] as List) {
    if (record is! Map) continue;
    final isbns = _isbnsIn(record['isbn']);
    if (isbns.any((i) => sameIsbn(i, isbn13))) return record.cast<String, Object?>();
  }
  return null;
}

/// Gli ISBN scritti in un campo, che può contenerne più d'uno, con trattini
/// e note (es. "978-88-0000-001-1 (broch.) ; 88-0000-001-0").
Iterable<String> _isbnsIn(Object? value) sync* {
  if (value is List) {
    for (final v in value) {
      yield* _isbnsIn(v);
    }
  } else if (value is String) {
    yield* value.split(RegExp(r'[^0-9Xx\-]+')).where((s) => s.isNotEmpty);
  }
}

/// Catalogo SBN: la scheda breve ([brief]) e, se c'è, quella completa ([full]).
///
/// I dati sono scritti secondo le regole di catalogazione:
/// titolo "Titolo : complemento / Autore", pubblicazione
/// "Luogo : Editore, anno", autore `Cognome, Nome <date>`,
/// descrizione fisica "XII, 340 p. : ill. ; 21 cm", collana "Nome ; 12".
@visibleForTesting
BookRecord? parseSbn(Map<String, Object?> brief, [Object? full]) {
  String? field(List<String> names) {
    for (final source in [brief, full]) {
      final v = _findField(source, names);
      if (v != null) return v;
    }
    return null;
  }

  final rawTitle = field(['titolo', 'Titolo']);
  if (rawTitle == null) return null;
  final (title, subtitle) = _sbnTitle(rawTitle);
  final author = _sbnAuthor(field(['autorePrincipale', 'Autore principale', 'autore']));
  final publication = field(['pubblicazione', 'Pubblicazione']);
  final physical = field(['descrizioneFisica', 'Descrizione fisica']);
  return BookRecord(
    sources: const [CatalogSource.sbn],
    heightCm: _sbnHeight(physical),
    title: title,
    subtitle: subtitle,
    authors: [?author],
    publisher: _sbnPublisher(publication),
    year: _sbnYear(publication),
    pages: _sbnPages(physical),
    language: languageName(field(['linguaPubblicazione', 'Lingua di pubblicazione', 'lingua'])),
    series: _sbnSeries(field(['collezione', 'Collezione'])),
  );
}

/// Cerca un campo per nome in un JSON di forma non garantita: chiave di
/// una mappa, oppure coppia {"label": nome, "value": valore}.
String? _findField(Object? json, List<String> names, [int depth = 0]) {
  if (depth > 6 || json == null) return null;
  final wanted = names.map((n) => n.toLowerCase()).toSet();
  if (json is Map) {
    for (final MapEntry(:key, :value) in json.entries) {
      if (wanted.contains('$key'.toLowerCase())) {
        final s = _asText(value);
        if (s != null) return s;
      }
    }
    final label = json['label'] ?? json['nome'] ?? json['name'];
    if (label is String && wanted.contains(label.toLowerCase())) {
      final s = _asText(json['value'] ?? json['valore'] ?? json['values']);
      if (s != null) return s;
    }
    for (final v in json.values) {
      if (v is Map || v is List) {
        final s = _findField(v, names, depth + 1);
        if (s != null) return s;
      }
    }
  } else if (json is List) {
    for (final v in json) {
      final s = _findField(v, names, depth + 1);
      if (s != null) return s;
    }
  }
  return null;
}

String? _asText(Object? v) {
  if (v is String) return _sbnClean(v);
  if (v is List) return v.map(_asText).nonNulls.firstOrNull;
  return null;
}

/// Toglie i caratteri invisibili con cui SBN segna gli articoli da saltare
/// nell'ordinamento ("Il nome della rosa").
String? _sbnClean(String s) {
  final t = s
      .replaceAll(RegExp(r'[\u0000-\u001F\u007F-\u009F]'), '')
      .replaceAll(RegExp(r'(^|\s)\*'), r'$1')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  return t.isEmpty ? null : t;
}

(String?, String?) _sbnTitle(String raw) {
  var s = raw;
  final slash = s.indexOf(' / ');
  if (slash >= 0) s = s.substring(0, slash);
  // Complementi tra quadre aggiunti dal catalogatore, es. " : [romanzo]".
  s = s.replaceAll(RegExp(r'\s*:\s*\[[^\]]*\]'), '').replaceAll(RegExp(r'\s*\[[^\]]*\]'), '').trim();
  s = s.replaceAll(RegExp(r'\s*[.;,:]$'), '');
  final colon = s.indexOf(' : ');
  if (colon < 0) return (_str(s), null);
  final title = _str(s.substring(0, colon));
  final subtitle = _str(s.substring(colon + 3).replaceAll(' : ', '. '));
  return (title, subtitle == null ? null : _capitalize(subtitle));
}

String? _sbnAuthor(String? raw) {
  if (raw == null) return null;
  final s = raw.replaceAll(RegExp(r'<[^>]*>'), '').replaceAll(RegExp(r'\s+'), ' ').trim().replaceAll(RegExp(r'[,.]$'), '');
  if (s.isEmpty) return null;
  final comma = s.indexOf(', ');
  if (comma < 0) return s;
  return '${s.substring(comma + 2).trim()} ${s.substring(0, comma).trim()}';
}

String? _sbnPublisher(String? publication) {
  if (publication == null) return null;
  var s = publication.replaceAll(RegExp(r'\([^)]*\)'), '').trim();
  final colon = s.indexOf(' : ');
  if (colon >= 0) s = s.substring(colon + 3);
  // Più editori: si tiene il primo.
  s = s.split(' ; ').first;
  final comma = s.lastIndexOf(',');
  if (comma >= 0 && _year(s.substring(comma)) != null) s = s.substring(0, comma);
  s = s.replaceAll(RegExp(r'[\[\]]'), '').trim();
  if (s.isEmpty || RegExp(r'^s\.\s?n\.?$', caseSensitive: false).hasMatch(s)) return null;
  return s;
}

/// L'anno di edizione, senza quello di stampa scritto tra parentesi.
String? _sbnYear(String? publication) {
  if (publication == null) return null;
  final s = publication.replaceAll(RegExp(r'\([^)]*\)'), '');
  final comma = s.lastIndexOf(',');
  return _year(comma >= 0 ? s.substring(comma) : s) ?? _year(s);
}

int? _sbnPages(String? physical) {
  if (physical == null) return null;
  final counts = RegExp(r'(\d+)\s*p\.').allMatches(physical).map((m) => int.parse(m.group(1)!));
  return counts.isEmpty ? null : counts.reduce(math.max);
}

/// L'altezza dalla descrizione fisica SBN: "XII, 340 p. : ill. ; 21 cm"
/// (oppure "; 24x17 cm", altezza per larghezza).
double? _sbnHeight(String? physical) {
  if (physical == null) return null;
  final m = RegExp(r'(\d+(?:[.,]\d+)?)\s*(?:x\s*\d+(?:[.,]\d+)?\s*)?cm\b').firstMatch(physical);
  final cm = m == null ? null : double.tryParse(m.group(1)!.replaceAll(',', '.'));
  return cm != null && cm >= 5 && cm <= 80 ? cm : null;
}

/// Una misura di Google Books, come "24.00 cm" (o, di rado, in pollici).
double? _googleCm(Object? v) {
  final m = RegExp(r'(\d+(?:\.\d+)?)\s*(cm|in)').firstMatch(_str(v) ?? '');
  if (m == null) return null;
  var cm = double.parse(m.group(1)!);
  if (m.group(2) == 'in') cm *= 2.54;
  return cm > 0 && cm <= 80 ? (cm * 10).roundToDouble() / 10 : null;
}

String? _sbnSeries(String? raw) {
  if (raw == null) return null;
  final s = raw.replaceAll(RegExp(r'^\s*\(+|\)+\s*$'), '').replaceAll(' ; ', ', ').trim();
  return s.isEmpty ? null : s;
}
