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

import 'dart:convert';
import 'dart:typed_data';

import '../l10n/l10n.dart';
import '../models/item.dart';
import 'old_app_importer.dart';

/// Il testo di un file CSV, qualunque sia la sua codifica: UTF-8 (con o
/// senza BOM) oppure, se non lo è, Latin-1 come i vecchi programmi Windows.
String decodeCsvBytes(Uint8List bytes) {
  try {
    return utf8.decode(bytes).replaceFirst('﻿', '');
  } on FormatException {
    return latin1.decode(bytes);
  }
}

/// Divide un testo CSV in righe e campi. Riconosce da sola il separatore
/// (virgola, punto e virgola o tabulazione) guardando la prima riga, e
/// accetta i campi tra virgolette che contengono a capo o virgolette doppie.
/// Le righe del tutto vuote vengono saltate.
List<List<String>> parseCsv(String text) {
  final firstLine = text.split('\n').first;
  final delimiter = [
    ',',
    ';',
    '\t',
  ].map((c) => (c, c.allMatches(firstLine).length)).reduce((a, b) => b.$2 > a.$2 ? b : a).$1;
  final rows = <List<String>>[];
  var row = <String>[];
  final field = StringBuffer();
  var inQuotes = false;
  var i = 0;
  void endField() {
    row.add(field.toString());
    field.clear();
  }

  void endRow() {
    endField();
    if (row.any((f) => f.trim().isNotEmpty)) rows.add(row);
    row = <String>[];
  }

  while (i < text.length) {
    final c = text[i];
    if (inQuotes) {
      if (c == '"') {
        if (i + 1 < text.length && text[i + 1] == '"') {
          field.write('"');
          i++;
        } else {
          inQuotes = false;
        }
      } else {
        field.write(c);
      }
    } else if (c == '"') {
      inQuotes = true;
    } else if (c == delimiter) {
      endField();
    } else if (c == '\r') {
      if (i + 1 < text.length && text[i + 1] == '\n') i++;
      endRow();
    } else if (c == '\n') {
      endRow();
    } else {
      field.write(c);
    }
    i++;
  }
  if (field.isNotEmpty || row.isNotEmpty) endRow();
  return rows;
}

/// Colonne che ci sono solo nelle esportazioni di HandyLib.
const _handyLibMarkers = {'bookshelf', 'icon path', 'photo path', 'copy index', 'page read'};

/// Se l'intestazione è quella di un'esportazione CSV di HandyLib.
bool isHandyLibHeader(List<String> header) {
  final names = {for (final h in header) h.trim().toLowerCase()};
  return names.contains('title') && names.intersection(_handyLibMarkers).length >= 2;
}

/// L'ordine di giorno, mese e anno nelle date del file.
enum _DateOrder { dayMonthYear, monthDayYear }

/// Importa l'esportazione CSV di HandyLib. Come vengono trattati i dati è
/// spiegato all'utente in [AppLocalizations.handylibRules]: se cambia
/// qualcosa qui, va cambiato anche quel testo.
List<ImportedItem> importHandyLibCsv(String text) {
  final rows = parseCsv(text);
  if (rows.isEmpty || !isHandyLibHeader(rows.first)) throw ImportException(tr.importCsvUnknown);
  final header = [for (final h in rows.first) h.trim().toLowerCase()];
  final records = [
    for (final r in rows.skip(1))
      {
        for (var i = 0; i < header.length && i < r.length; i++)
          if (r[i].trim().isNotEmpty) header[i]: r[i].trim(),
      },
  ];
  if (records.isEmpty) throw ImportException(tr.importCsvEmpty);
  final (dates, published) = _dateOrders(records);
  return [
    for (final r in records)
      (_toItem(r, (s) => _parseDate(s, dates), (s) => _parseDate(s, published)), null),
  ];
}

_DateOrder? _orderOf(String pattern) {
  final p = pattern.toUpperCase();
  final d = p.indexOf('DD'), m = p.indexOf('MM');
  if (d < 0 || m < 0) return null;
  return d < m ? _DateOrder.dayMonthYear : _DateOrder.monthDayYear;
}

/// Le date di HandyLib seguono i formati scelti nelle sue impostazioni,
/// che l'esportazione scrive nella colonna «Settings» (per esempio
/// «3.3.9;318;MM/DD/YYYY;YYYY-MM-DD;12/06/2026»: il terzo valore è per le
/// date in genere, il quarto per la data di pubblicazione). Se mancano, si
/// ricavano dalle date stesse: un primo numero oltre 12 è per forza un giorno.
(_DateOrder, _DateOrder) _dateOrders(List<Map<String, String>> records) {
  for (final r in records) {
    final parts = r['settings']?.split(';');
    if (parts == null || parts.length < 3) continue;
    if (_orderOf(parts[2]) case final dates?) {
      return (dates, (parts.length > 3 ? _orderOf(parts[3]) : null) ?? dates);
    }
  }
  for (final r in records) {
    for (final key in ['added date', 'started reading date', 'finished reading date', 'start date', 'due date']) {
      final parts = r[key]?.split(RegExp(r'[/.\-]'));
      if (parts == null || parts.length != 3 || parts.first.length == 4) continue;
      final a = int.tryParse(parts[0]) ?? 0, b = int.tryParse(parts[1]) ?? 0;
      if (a > 12) return (_DateOrder.dayMonthYear, _DateOrder.dayMonthYear);
      if (b > 12) return (_DateOrder.monthDayYear, _DateOrder.monthDayYear);
    }
  }
  return (_DateOrder.monthDayYear, _DateOrder.monthDayYear);
}

DateTime? _parseDate(String? s, _DateOrder order) {
  if (s == null) return null;
  final m = RegExp(r'^(\d{1,4})[/.\-](\d{1,2})[/.\-](\d{1,4})').firstMatch(s);
  if (m == null) return null;
  final a = int.parse(m[1]!), b = int.parse(m[2]!), c = int.parse(m[3]!);
  final (y, mo, d) = m[1]!.length == 4
      ? (a, b, c)
      : order == _DateOrder.dayMonthYear
      ? (c, b, a)
      : (c, a, b);
  if (y < 1000 || mo < 1 || mo > 12 || d < 1 || d > 31) return null;
  return DateTime(y, mo, d);
}

String _iso(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// «Cognome, Nome» diventa «Nome Cognome»; più autori sono separati da «;».
List<String> _authors(String? s) => [
  for (final a in (s ?? '').split(';'))
    if (a.trim().isNotEmpty) _firstLast(a.trim()),
];

String _firstLast(String name) {
  final parts = name.split(',');
  if (parts.length != 2) return name;
  final last = parts[0].trim(), first = parts[1].trim();
  return first.isEmpty ? last : '$first $last';
}

/// Le etichette di HandyLib («#letteraturaitaliana #saggi», oppure separate
/// da virgole), senza il «#» iniziale.
List<String> _tags(String? s) {
  if (s == null) return const [];
  final tags = <String>[];
  for (final part in s.split(RegExp(r'[,;]'))) {
    final words = part.contains('#') ? part.split('#') : [part];
    for (final w in words) {
      final t = w.trim();
      if (t.isNotEmpty && !tags.contains(t)) tags.add(t);
    }
  }
  return tags;
}

bool _yes(String? s) =>
    s != null && RegExp(r'^(1|y|yes|s|si|sì|true|x|read|letto|✓)$', caseSensitive: false).hasMatch(s.trim());

int? _int(String? s) => s == null ? null : int.tryParse(RegExp(r'\d+').firstMatch(s)?.group(0) ?? '');

/// Valutazione da 0 a 5, anche con i decimali («4.1» o «4,1»), arrotondata
/// alle stelle intere; 0 vuol dire non valutato.
int? _rating(String? s) {
  final v = double.tryParse((s ?? '').replaceAll(',', '.'));
  if (v == null || v <= 0) return null;
  return v.round().clamp(1, 5);
}

Item _toItem(
  Map<String, String> r,
  DateTime? Function(String?) date,
  DateTime? Function(String?) publishedDate,
) {
  final finished = date(r['finished reading date']);
  final series = r['series'], volume = r['volume'];
  // Una data completa diventa «2019-05-02», come quelle dei cataloghi online;
  // un anno da solo («1967») resta com'è.
  final published = r['published date'];
  final publishedOn = publishedDate(published);

  // Prestito: «Lent»/«Prestato» è un libro dato a qualcuno; «Borrowed» uno
  // ricevuto, che diventa «Letto in prestito» con la persona in «Preso da». Un
  // libro non proprio non ha un posto negli scaffali: quello che aveva in
  // HandyLib va nelle note, con la data di restituzione.
  final person = r['person'];
  final borrowed = RegExp(r'borrow|preso|ricev', caseSensitive: false).hasMatch(r['transaction type'] ?? '');
  final lentTo = person != null && !borrowed ? person : null;
  final notMine = person != null && borrowed;
  final placement = [r['location'], r['bookshelf']].whereType<String>().toList();

  final extra = <String>[
    ?r['comments'],
    if (volume != null && series == null) tr.handylibVolume(volume),
    if (_int(r['page read']) case final p? when p > 0) tr.handylibPageRead(p),
    if (date(r['started reading date']) case final d?) tr.handylibStarted(d),
    if (_yes(r['favorite'])) tr.handylibFavorite,
    if (r['price'] case final p? when p != '0' && p != '0.00' && p != '0,00')
      tr.handylibPrice([p, r['currency']].whereType<String>().join(' ')),
    if (r['edition'] case final e?) tr.handylibEdition(e),
    if (r['contributors'] case final c?) tr.handylibContributors(c),
    if (r['ddc'] case final c?) tr.handylibDdc(c),
    if (r['internal barcode'] case final c?) tr.handylibBarcode(c),
    if (date(r['due date']) case final d? when notMine) tr.handylibReturnBy(d),
    if (notMine && placement.isNotEmpty) tr.handylibPlace(placement.join(placementSeparator)),
  ];

  return Item(
    title: r['title'] ?? tr.untitled,
    subtitle: r['subtitle'],
    authors: _authors(r['author']),
    publisher: r['publisher'],
    isbn: r['isbn'] ?? r['isbn10'],
    published: publishedOn == null ? published : _iso(publishedOn),
    pages: _int(r['pages']),
    language: normalizeLanguage(r['language']),
    format: r['format'],
    read: _yes(r['read']) || finished != null,
    rating: _rating(r['rating']),
    series: series == null ? null : (volume == null ? series : '$series, $volume'),
    genre: r['genres'],
    tags: _tags(r['tags']),
    notes: extra.isEmpty ? null : extra.join('\n'),
    loanedTo: lentTo,
    loanDue: lentTo == null ? null : date(r['due date']),
    readDate: finished,
    addedOn: date(r['added date']),
    description: r['summary'],
    legacyPlacement: placement.isEmpty || notMine ? null : placement.join(placementSeparator),
    ownership: notMine ? ItemStatus.notMine : null,
    borrowedFrom: notMine ? person : null,
  );
}
