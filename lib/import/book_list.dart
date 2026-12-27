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

import '../l10n/l10n.dart';
import '../lookup/isbn.dart';
import '../models/item.dart';
import '../models/plain_text.dart';
import '../models/purchase.dart';
import 'old_app_importer.dart';
import 'table_file.dart';

/// Da dove viene un elenco di libri: si capisce dai nomi delle colonne.
enum BookListSource {
  /// L'elenco CSV salvato da Katáloga stessa.
  kataloga,
  goodreads,
  libraryThing,

  /// Un elenco qualsiasi, per esempio un foglio Excel fatto a mano o da un
  /// assistente AI: le colonne si riconoscono dal nome.
  other,
}

/// Le colonne che Katáloga riconosce, con i nomi che possono avere: il primo
/// è quello scritto nell'elenco CSV in italiano, il secondo in inglese.
enum BookColumn {
  kind(['Tipo', 'Type', 'kind']),
  title(['Titolo', 'Title', 'titolo del libro', 'titolo libro', 'book title', 'opera']),
  subtitle(['Sottotitolo', 'Subtitle']),
  authors(['Autori', 'Authors', 'autore', 'author', 'autore i', 'autori e', 'author s', 'primary author', 'scrittore', 'writer']),
  moreAuthors(['Altri autori', 'Additional authors', 'secondary author']),
  publisher(['Editore', 'Publisher', 'casa editrice', 'publishing house']),
  published(['Pubblicazione', 'Published', 'data di pubblicazione', 'anno di pubblicazione', 'anno', 'anno pubblicazione', 'year', 'year published', 'publication year', 'publication date', 'date published', 'pubblicato', 'anno edizione']),
  firstPublished(['Prima pubblicazione', 'Original publication year']),
  isbn(['ISBN', 'ISBN', 'isbn13', 'isbn 13', 'ean', 'ean 13', 'ean13', 'codice isbn', 'isbn ean']),
  isbn10(['ISBN-10', 'ISBN-10', 'isbn10']),
  isbnTrust(['Affidabilità ISBN', 'ISBN reliability', 'affidabilita', 'reliability', 'isbn confidence', 'affidabilita dell isbn']),
  issue(['Numero della rivista', 'Issue number', 'numero rivista', 'fascicolo', 'issue']),
  issn(['ISSN', 'ISSN']),
  pages(['Pagine', 'Pages', 'numero di pagine', 'numero pagine', 'n pagine', 'number of pages', 'page count', 'pp']),
  language(['Lingua', 'Language', 'languages', 'lingue']),
  format(['Formato', 'Format', 'binding', 'rilegatura', 'legatura', 'media']),
  series(['Collana o serie', 'Series', 'collana', 'serie', 'collana n', 'series name']),
  seriesNumber(['Numero nella collana', 'Series number', 'numero collana', 'n collana', 'numero di collana', 'volume', 'vol', 'number in series']),
  genre(['Genere', 'Genre', 'genres', 'generi', 'categoria', 'category', 'categorie', 'categories']),
  tags(['Tag', 'Tags', 'etichette', 'etichetta', 'parole chiave', 'keywords']),
  status(['Stato', 'Status']),
  borrowedFrom(['Preso da', 'Borrowed from']),
  goneHow(['Ceduto: come', 'Gone: how']),
  goneOn(['Ceduto il', 'Gone on']),
  goneTo(['Ceduto: a chi', 'Gone: to whom']),
  read(['Letto', 'Read', 'gia letto', 'letto si no']),
  readDate(['Letto il', 'Read on', 'data di lettura', 'date read', 'data lettura', 'finito il']),
  rating(['Voto', 'Rating', 'valutazione', 'my rating', 'stelle', 'stars', 'punteggio']),
  owners(['Di chi è', 'Belongs to', 'proprietario', 'owner', 'owners']),
  readBy(['Letto da', 'Read by', 'lettori', 'readers']),
  place(['Luogo', 'Place', 'collocazione', 'location', 'scaffale', 'libreria', 'bookcase', 'shelf location', 'bookshelf']),
  shelf(['Ripiano', 'Shelf', 'ripiano n', 'numero ripiano', 'shelf number', 'mensola']),
  position(['Posto sul ripiano', 'Position on the shelf', 'posizione', 'position', 'posto', 'posizione sul ripiano', 'shelf position']),
  lentTo(['Prestato a', 'Lent to', 'prestito', 'loaned to']),
  loanDue(['Da restituire entro', 'Due back by', 'scadenza prestito', 'due date', 'data di restituzione']),
  height(['Altezza (cm)', 'Height (cm)']),
  thickness(['Spessore (cm)', 'Thickness (cm)']),
  price(['Prezzo di acquisto', 'Purchase price', 'prezzo', 'price', 'costo', 'cost']),
  currency(['Valuta', 'Currency']),
  purchaseDate(['Data di acquisto', 'Purchase date', 'acquistato il', 'comprato il', 'date purchased']),
  store(['Negozio', 'Shop', 'acquistato da', 'comprato da', 'store', 'purchased from', 'purchase location']),
  notes(['Note', 'Notes', 'nota', 'note personali', 'commento', 'commenti', 'comment', 'comments', 'osservazioni']),
  description(['Descrizione', 'Description', 'trama', 'summary', 'sinossi', 'synopsis', 'riassunto']),
  addedOn(['Aggiunto il', 'Added on', 'date added', 'data inserimento', 'data di inserimento', 'inserito il']);

  const BookColumn(this.names);
  final List<String> names;

  /// Il nome scritto nell'elenco CSV salvato da Katáloga.
  String get header => names[tr.isEnglish ? 1 : 0];

  static final Map<String, BookColumn> _byName = {
    for (final c in values)
      for (final n in c.names) plainWords(n): c,
  };

  /// La colonna con questo nome, o null se non la si conosce.
  static BookColumn? of(String header) => _byName[plainWords(header)];
}

/// Un libro letto da un elenco, non ancora in biblioteca.
class ListedBook {
  ListedBook(this.item, {this.shelf, this.position, this.wanted = false, this.isbnToCheck});

  final Item item;

  /// Dove si trova nella foto di uno scaffale: il ripiano com'è scritto
  /// nell'elenco («1», «in alto») e il posto da sinistra.
  final String? shelf;
  final int? position;

  /// Goodreads, «to-read»: un libro da leggere, che di solito non si ha.
  final bool wanted;

  /// Un ISBN scritto giusto, ma che l'elenco stesso dice di controllare.
  final String? isbnToCheck;
}

/// Un elenco di libri letto da un file o da un testo.
class BookList {
  BookList({
    required this.source,
    required this.books,
    this.unknownColumns = const [],
    this.untitled = 0,
    this.wrongIsbns = 0,
  });

  final BookListSource source;
  final List<ListedBook> books;

  /// I nomi delle colonne che Katáloga non conosce, e che non importa.
  final List<String> unknownColumns;

  /// Quante righe sono state saltate perché senza titolo, e quanti ISBN
  /// perché sbagliati (numero di cifre o cifra di controllo).
  final int untitled, wrongIsbns;

  /// Se dice il posto dei libri sui ripiani, come l'elenco fatto da una foto.
  bool get hasShelves => source == BookListSource.other && books.any((b) => b.shelf != null || b.position != null);
}

/// Legge l'elenco di libri che c'è in [tables] (i fogli di un file). Se non
/// c'è una colonna con i titoli lancia [ImportException].
BookList readBookList(List<TableRows> tables) {
  _Header? best;
  for (final rows in tables) {
    for (final (i, row) in rows.take(15).indexed) {
      final found = _Header(rows, i, [for (final c in row) BookColumn.of(c)]);
      if (found.score > (best?.score ?? 0)) best = found;
    }
  }
  if (best == null) throw ImportException(tables.every((t) => t.isEmpty) ? tr.importCsvEmpty : tr.importCsvUnknown);
  return _Reader(best).read();
}

class _Header {
  _Header(this.rows, this.index, this.columns);
  final TableRows rows;
  final int index;
  final List<BookColumn?> columns;

  List<String> get names => rows[index];

  /// Quante colonne diverse si riconoscono; 0 se manca il titolo, senza il
  /// quale non è un elenco di libri. Una riga di dati non passa: il titolo di
  /// un libro può essere «Titolo», ma allora le altre celle non tornano.
  int get score {
    final known = columns.whereType<BookColumn>().toSet();
    return known.contains(BookColumn.title) && (known.length > 1 || names.length == 1) ? known.length : 0;
  }
}

class _Reader {
  _Reader(this.header) {
    final names = {for (final n in header.names) plainWords(n)};
    source = names.containsAll(['exclusive shelf', 'bookshelves'])
        ? BookListSource.goodreads
        : names.containsAll(['book id', 'primary author'])
        ? BookListSource.libraryThing
        : _own(names)
        ? BookListSource.kataloga
        : BookListSource.other;
    rows = [
      for (final r in header.rows.skip(header.index + 1))
        {
          for (var i = 0; i < r.length && i < header.names.length; i++)
            if (_cell(r[i]) case final v when v.isNotEmpty) plainWords(header.names[i]): v,
        },
    ].where((r) => r.isNotEmpty).toList();
    // Ogni colonna conosciuta, con i nomi che ha in questo file.
    for (final (i, c) in header.columns.indexed) {
      if (c != null) (columns[c] ??= []).add(plainWords(header.names[i]));
    }
    // «Posizione» può essere il posto da sinistra o il nome di un luogo.
    if (columns[BookColumn.position] case final names?) {
      final values = [for (final r in rows) ?r[names.first]];
      if (values.isNotEmpty && values.where((v) => _int(v) == null).length > values.length / 2) {
        columns.remove(BookColumn.position);
        columns.putIfAbsent(BookColumn.place, () => names);
      }
    }
    final dates = [
      for (final c in const [BookColumn.readDate, BookColumn.addedOn, BookColumn.purchaseDate, BookColumn.loanDue, BookColumn.goneOn, BookColumn.published])
        for (final r in rows) ?_get(r, c),
    ];
    dayFirst = _dayFirst(dates);
    lastNameFirst = _lastNameFirst([for (final r in rows) ?_get(r, BookColumn.authors)]);
  }

  /// L'elenco salvato da Katáloga ha colonne che gli altri non hanno.
  static bool _own(Set<String> names) =>
      const [BookColumn.goneHow, BookColumn.goneTo, BookColumn.borrowedFrom, BookColumn.position, BookColumn.issue]
          .where((c) => names.contains(plainWords(c.names[0])) || names.contains(plainWords(c.names[1])))
          .length >=
      3;

  final _Header header;
  late final BookListSource source;
  late final List<Map<String, String>> rows;
  final Map<BookColumn, List<String>> columns = {};

  /// «03/05/2024» è il 3 maggio (true) o il 5 marzo.
  late final bool dayFirst;

  /// Se gli autori sono scritti «Cognome, Nome».
  late final bool lastNameFirst;

  int _wrongIsbns = 0;

  String? _get(Map<String, String> row, BookColumn column) {
    for (final name in columns[column] ?? const <String>[]) {
      if (row[name] case final v?) return v;
    }
    return null;
  }

  BookList read() {
    var untitled = 0;
    final books = <ListedBook>[];
    for (final r in rows) {
      if (_get(r, BookColumn.title) == null) {
        untitled++;
        continue;
      }
      books.add(switch (source) {
        BookListSource.goodreads => _goodreads(r),
        BookListSource.libraryThing => _libraryThing(r),
        _ => _other(r),
      });
    }
    if (books.isEmpty) throw ImportException(tr.importCsvEmpty);
    return BookList(
      source: source,
      books: books,
      untitled: untitled,
      wrongIsbns: _wrongIsbns,
      unknownColumns: source != BookListSource.other
          ? const []
          : [
              for (final (i, name) in header.names.indexed)
                if (name.trim().isNotEmpty && header.columns[i] == null && !_isCounter(name)) name.trim(),
            ],
    );
  }

  /// «N.», «#»: il numero della riga, che non serve.
  static bool _isCounter(String name) => const {'', 'n', 'nr', 'no', 'num', 'riga', 'row', 'id'}.contains(plainWords(name));

  // ------------------------------------------------------------ Goodreads

  ListedBook _goodreads(Map<String, String> r) {
    final (title, series) = _seriesInTitle(_get(r, BookColumn.title)!);
    final shelf = r['exclusive shelf']?.toLowerCase();
    final readDate = _date(_get(r, BookColumn.readDate));
    final owned = (_int(r['owned copies']) ?? 0) > 0;
    final notes = [r['my review'], r['private notes']].whereType<String>().map(_withoutHtml);
    return ListedBook(
      wanted: shelf == 'to-read' && !owned,
      Item(
        title: title,
        series: series,
        authors: _unique([?r['author'], ...?r['additional authors']?.split(',')].map(_spaces)),
        publisher: _get(r, BookColumn.publisher),
        published: _get(r, BookColumn.published) ?? _get(r, BookColumn.firstPublished),
        isbn: _isbn(r['isbn13']) ?? _isbn(r['isbn']),
        pages: _pages(_get(r, BookColumn.pages)),
        format: _get(r, BookColumn.format),
        read: shelf == 'read' || readDate != null,
        readDate: readDate,
        rating: _rating(_get(r, BookColumn.rating)),
        tags: _unique([
          if (shelf == 'currently-reading') tr.importReadingTag,
          for (final s in (r['bookshelves'] ?? '').split(','))
            if (!const {'read', 'to-read', 'currently-reading'}.contains(s.trim())) s.trim(),
        ]),
        notes: _join(notes),
        addedOn: _date(_get(r, BookColumn.addedOn)),
      ),
    );
  }

  /// Goodreads mette la serie nel titolo: «Il ritorno del re (Il Signore degli
  /// Anelli, #3)».
  static (String, String?) _seriesInTitle(String title) {
    final m = RegExp(r'^(.+?)\s*\(([^()]+?),?\s*#(\d[\d.\-–]*)\)$').firstMatch(title);
    return m == null ? (title, null) : (m[1]!, '${m[2]!.trim()}, ${m[3]!}');
  }

  // --------------------------------------------------------- LibraryThing

  ListedBook _libraryThing(Map<String, String> r) {
    List<String> list(String? s, Pattern by) => _unique([for (final p in (s ?? '').split(by)) p.trim()]);
    String author(String s) => _swap(s) ?? s;
    final collections = {for (final c in list(r['collections'], RegExp(r'[,|]'))) c.toLowerCase()};
    final readDate = _date(r['date read']);
    final readNotOwned = collections.contains('read but unowned');
    final lentTo = r['lending patron'];
    final price = r['purchase price'];
    // «Einaudi (2005), Brossura, 320 pagine»: l'editore è prima dell'anno.
    final publisher = _get(r, BookColumn.publisher) ?? RegExp(r'^([^(]+?)\s*\(').firstMatch(r['publication'] ?? '')?.group(1);
    return ListedBook(
      Item(
        title: _get(r, BookColumn.title)!,
        subtitle: _get(r, BookColumn.subtitle),
        authors: _unique([?r['primary author'], ...list(r['secondary author'], '|')].map(author)),
        publisher: publisher,
        published: r['date'],
        isbn: _isbn(r['isbn']) ?? _isbn(list(r['isbns'], RegExp(r'[,|]')).firstOrNull),
        pages: _pages(r['page count']),
        language: normalizeLanguage(list(r['languages'], RegExp(r'[,|]')).firstOrNull),
        format: r['media'],
        series: _get(r, BookColumn.series),
        read: readNotOwned || readDate != null,
        readDate: readDate,
        rating: _rating(r['rating']),
        tags: _unique([
          if (collections.contains('currently reading')) tr.importReadingTag,
          ...list(r['tags'], ','),
        ]),
        wishlist: !readNotOwned && collections.contains('wishlist'),
        ownership: readNotOwned ? ItemStatus.notMine : null,
        loanedTo: readNotOwned ? null : lentTo,
        loanDue: readNotOwned || lentTo == null ? null : _date(r['lending end']),
        heightCm: _inches(r['height']),
        thicknessCm: _inches(r['thickness']),
        purchaseDate: _date(r['acquired']),
        purchaseStore: r['from where'],
        purchasePrice: parsePrice(price),
        purchaseCurrency: price == null ? null : _currencyIn(price),
        notes: _join([r['review'], r['comment'], r['private comment']].whereType<String>().map(_withoutHtml)),
        addedOn: _date(r['entry date']),
      ),
    );
  }

  /// Le misure di LibraryThing sono in pollici («8.5 inches») o in centimetri.
  static double? _inches(String? s) {
    final v = _double(s);
    if (v == null) return null;
    final cm = s!.toLowerCase().contains('cm') ? v : v * 2.54;
    return cm <= 0 || cm > 200 ? null : (cm * 10).round() / 10;
  }

  // ------------------------------------------- elenchi di Katáloga e altri

  ListedBook _other(Map<String, String> r) {
    String? get(BookColumn c) => _get(r, c);
    final own = source == BookListSource.kataloga;
    final status = _status(get(BookColumn.status));
    final atHome = status.atHome;
    final readBy = <String, DateTime?>{
      for (final p in _split(get(BookColumn.readBy)))
        if (RegExp(r'^(.*?)\s*(?:\(([^()]*)\))?$').firstMatch(p) case final m?) m[1]!: _date(m[2]),
    };
    final readDate = _date(get(BookColumn.readDate));
    final series = get(BookColumn.series), number = get(BookColumn.seriesNumber);
    final price = get(BookColumn.price);
    final shelf = own ? null : get(BookColumn.shelf);
    final position = _int(get(BookColumn.position));
    final borrowedFrom = get(BookColumn.borrowedFrom), lentTo = get(BookColumn.lentTo);

    var isbn = own ? _ownIsbn(get(BookColumn.isbn)) : _isbn(get(BookColumn.isbn)) ?? _isbn(get(BookColumn.isbn10));
    // «Alta» o «High»: preso da un catalogo. Con un altro giudizio («Media»,
    // «Da verificare»…) decide chi importa.
    String? toCheck;
    if (get(BookColumn.isbnTrust) case final trust? when isbn != null) {
      if (!const {'alta', 'high', 'alto', 'certa', 'certo', 'sicura', 'si', 'yes', 'ok'}.contains(plainWords(trust))) {
        toCheck = isbn;
        isbn = null;
      }
    }

    final item = Item(
      kind: _kind(get(BookColumn.kind), get(BookColumn.issue)),
      title: get(BookColumn.title)!,
      subtitle: get(BookColumn.subtitle),
      authors: _unique([
        ..._authors(get(BookColumn.authors), own: own),
        ..._authors(get(BookColumn.moreAuthors), own: own),
      ]),
      publisher: get(BookColumn.publisher),
      published: _published(get(BookColumn.published) ?? get(BookColumn.firstPublished)),
      isbn: isbn,
      issueNumber: get(BookColumn.issue),
      issn: get(BookColumn.issn),
      pages: _pages(get(BookColumn.pages)),
      language: normalizeLanguage(get(BookColumn.language)),
      format: get(BookColumn.format),
      series: series != null && number != null && !series.endsWith(number) ? '$series, $number' : series ?? number,
      genre: get(BookColumn.genre),
      tags: _unique(_split(get(BookColumn.tags), commas: !own)),
      read: _yes(get(BookColumn.read)) || readDate != null || readBy.isNotEmpty,
      readDate: readDate,
      rating: _rating(get(BookColumn.rating)),
      wishlist: status == ItemStatus.wishlist,
      ownership: atHome ? null : status,
      borrowedFrom: borrowedFrom,
      goneHow: _goneHow(get(BookColumn.goneHow)),
      goneOn: _date(get(BookColumn.goneOn)),
      goneTo: get(BookColumn.goneTo),
      owners: _unique(_split(get(BookColumn.owners))),
      readBy: [...readBy.keys],
      readOn: {
        for (final e in readBy.entries) e.key: ?e.value,
      },
      legacyPlacement: atHome ? _place(get(BookColumn.place)) : null,
      shelfPosition: own && atHome && get(BookColumn.place) != null ? position : null,
      loanedTo: atHome ? lentTo : null,
      loanDue: atHome && lentTo != null ? _date(get(BookColumn.loanDue)) : null,
      heightCm: _centimetres(get(BookColumn.height)),
      thicknessCm: _centimetres(get(BookColumn.thickness)),
      purchasePrice: parsePrice(price),
      purchaseCurrency: normalizeCurrency(get(BookColumn.currency)) ?? (price == null ? null : _currencyIn(price)),
      purchaseDate: _date(get(BookColumn.purchaseDate)),
      purchaseStore: get(BookColumn.store),
      notes: get(BookColumn.notes),
      description: get(BookColumn.description),
      addedOn: _date(get(BookColumn.addedOn)),
    )..fixStatus();
    return ListedBook(item, shelf: shelf, position: own ? null : position, isbnToCheck: toCheck);
  }

  static ItemKind _kind(String? s, String? issue) {
    final k = plainWords(s);
    if (k.startsWith('rivist') || k.startsWith('magazin') || k.startsWith('periodic')) return ItemKind.magazine;
    return s == null && issue != null ? ItemKind.magazine : ItemKind.book;
  }

  static ItemStatus _status(String? s) => switch (plainWords(s)) {
    'letto in prestito' || 'borrowed read' || 'borrowed and read' || 'preso in prestito' || 'borrowed' => ItemStatus.notMine,
    'ceduto' || 'gone' => ItemStatus.gone,
    'lista desideri' || 'lista dei desideri' || 'wishlist' || 'wish list' || 'da comprare' || 'desiderato' => ItemStatus.wishlist,
    _ => ItemStatus.have,
  };

  static GoneHow? _goneHow(String? s) => switch (plainWords(s)) {
    'regalato' || 'given away' => GoneHow.gift,
    'venduto' || 'sold' => GoneHow.sold,
    'scambiato' || 'swapped' => GoneHow.swapped,
    'donato' || 'donated' => GoneHow.donated,
    'perso' || 'lost' => GoneHow.lost,
    'prestato e mai restituito' || 'lent and never returned' => GoneHow.notReturned,
    '' => null,
    _ => GoneHow.other,
  };

  /// «Studio > Libreria > Ripiano 2» diventa un posto dentro l'altro.
  static String? _place(String? s) =>
      s?.split(RegExp(r'\s*[›>]\s*')).where((p) => p.isNotEmpty).join(placementSeparator);

  // --------------------------------------------------------------- autori

  List<String> _authors(String? s, {required bool own}) {
    final names = <String>[];
    for (final part in _split(s)) {
      final commas = own ? 0 : ','.allMatches(part).length;
      if (commas == 0) {
        names.add(part);
      } else if (commas == 1 && lastNameFirst) {
        names.add(_swap(part) ?? part);
      } else {
        names.addAll([for (final n in part.split(',')) n.trim()]);
      }
    }
    return names;
  }

  /// Se in questo elenco una virgola separa cognome e nome («Eco, Umberto») e
  /// non due autori («Carlo Fruttero, Franco Lucentini»): vince il caso più
  /// frequente. Nel secondo ogni parte ha almeno un nome e un cognome.
  static bool _lastNameFirst(List<String> cells) {
    var swapped = 0, several = 0;
    for (final cell in cells) {
      for (final part in _split(cell)) {
        final names = part.split(',').map((n) => n.trim()).toList();
        if (names.length != 2) continue;
        names.every((n) => n.contains(' ')) ? several++ : swapped++;
      }
    }
    return swapped >= several;
  }

  static String? _swap(String name) {
    final parts = name.split(',');
    if (parts.length != 2) return null;
    final last = parts[0].trim(), first = parts[1].trim();
    return first.isEmpty ? last : '$first $last';
  }

  // ----------------------------------------------------------------- ISBN

  /// L'ISBN a 13 cifre, o null se manca o è sbagliato (e allora si conta).
  String? _isbn(String? s) {
    if (s == null) return null;
    final code = cleanCode(s);
    if (code.isEmpty) return null;
    // Excel toglie gli zeri iniziali di un ISBN a 10 cifre.
    final isbn = toIsbn13(code) ?? (code.length == 9 || code.length == 8 ? toIsbn13(code.padLeft(10, '0')) : null);
    if (isbn == null) _wrongIsbns++;
    return isbn;
  }

  /// L'ISBN scritto da Katáloga stessa: resta com'era, anche quello di un
  /// vecchio libro scritto a mano e non valido. Se però il file è stato
  /// salvato di nuovo da Excel come «9,78E+12», le cifre sono perse.
  String? _ownIsbn(String? s) {
    if (s == null) return null;
    if (RegExp(r'^\d([.,]\d+)?E\+?\d+$', caseSensitive: false).hasMatch(s)) {
      _wrongIsbns++;
      return null;
    }
    return toIsbn13(s) != null ? cleanCode(s) : s;
  }

  // ----------------------------------------------------------------- date

  static bool _dayFirst(List<String> dates) {
    for (final d in dates) {
      final m = RegExp(r'^(\d{1,2})[/.\-](\d{1,2})[/.\-]\d{2,4}').firstMatch(d);
      if (m == null) continue;
      if (int.parse(m[1]!) > 12) return true;
      if (int.parse(m[2]!) > 12) return false;
    }
    return !tr.isEnglish;
  }

  DateTime? _date(String? s) {
    if (s == null) return null;
    final m = RegExp(r'^(\d{1,4})[/.\-](\d{1,2})[/.\-](\d{1,4})').firstMatch(s);
    if (m == null) return null;
    final a = int.parse(m[1]!), b = int.parse(m[2]!), c = int.parse(m[3]!);
    var (y, mo, d) = m[1]!.length == 4 ? (a, b, c) : (dayFirst ? (c, b, a) : (c, a, b));
    if (y < 100) y += 2000;
    if (y < 1000 || y > 9999 || mo < 1 || mo > 12 || d < 1 || d > DateTime(y, mo + 1, 0).day) return null;
    return DateTime(y, mo, d);
  }

  /// Una data intera diventa «2019-05-02», come quelle dei cataloghi online;
  /// un anno, o un testo («autunno 1987»), resta com'è.
  String? _published(String? s) => _date(s)?.toIso8601String().substring(0, 10) ?? s;
}

// ------------------------------------------------------------------- celle

/// Il contenuto di una cella, senza quello che i programmi aggiungono perché
/// Excel non lo cambi: `="9788804567890"`, `[2008-09-13]`, `'+39`.
String _cell(String s) {
  var v = s.trim();
  if (RegExp(r'^="([^"]*)"$').firstMatch(v) case final m?) v = m[1]!.trim();
  if (RegExp(r'^\[([^\[\]]*)\]$').firstMatch(v) case final m?) v = m[1]!.trim();
  if (RegExp("^'[=+\\-@]").hasMatch(v)) v = v.substring(1);
  return v;
}

String _spaces(String s) => s.replaceAll(RegExp(r'\s+'), ' ').trim();

List<String> _unique(Iterable<String> values) => {
  for (final v in values)
    if (v.trim().isNotEmpty) v.trim(),
}.toList();

/// I valori di una cella che ne contiene più d'uno, separati da «;» (o «|»).
List<String> _split(String? s, {bool commas = false}) => _unique(
  (s ?? '').split(RegExp(commas && !(s ?? '').contains(';') ? r'[|\n,]' : r'[;|\n]')).map(_spaces),
);

String? _join(Iterable<String> parts) {
  final text = parts.where((p) => p.isNotEmpty).join('\n\n');
  return text.isEmpty ? null : text;
}

String _withoutHtml(String s) => s
    .replaceAll(RegExp(r'<br\s*/?>|</p>', caseSensitive: false), '\n')
    .replaceAll(RegExp(r'</?[a-zA-Z][^<>]*>'), '')
    .replaceAll('&nbsp;', ' ')
    .replaceAll('&quot;', '"')
    .replaceAll('&#39;', "'")
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>')
    .replaceAll('&amp;', '&')
    .trim();

int? _int(String? s) => int.tryParse(RegExp(r'^\d+(?=$|[.,]0+$)').firstMatch(s?.trim() ?? '')?.group(0) ?? '');

/// «320», «320 p.», «320 pagine».
int? _pages(String? s) {
  final n = int.tryParse(RegExp(r'\d+').firstMatch(s ?? '')?.group(0) ?? '');
  return n == null || n == 0 || n > 100000 ? null : n;
}

double? _double(String? s) =>
    double.tryParse(RegExp(r'\d+(?:[.,]\d+)?').firstMatch(s ?? '')?.group(0)?.replaceAll(',', '.') ?? '');

double? _centimetres(String? s) {
  final v = _double(s);
  return v == null || v <= 0 || v > 200 ? null : v;
}

/// Da 1 a 5 stelle, scritte «4», «4,5», «4/5» o «★★★★»; 0 vuol dire senza voto.
int? _rating(String? s) {
  if (s == null) return null;
  final stars = RegExp('[★⭐*]').allMatches(s).length;
  final v = stars > 0 ? stars.toDouble() : _double(s);
  return v == null || v <= 0 ? null : v.round().clamp(1, 5);
}

bool _yes(String? s) => const {
  '1', 'y', 'yes', 's', 'si', 'true', 'vero', 'x', 'read', 'letto', 'ok', '✓', '✔', //
}.contains(plainWords(s).isEmpty ? s?.trim() : plainWords(s));

String? _currencyIn(String s) {
  if (s.contains('€')) return 'EUR';
  if (s.contains('£')) return 'GBP';
  if (s.contains(r'$')) return 'USD';
  return normalizeCurrency(RegExp(r'\b[A-Z]{3}\b').firstMatch(s)?.group(0));
}
