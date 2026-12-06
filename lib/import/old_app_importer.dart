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

import 'package:archive/archive.dart';
import 'package:sqlite3/common.dart';
import 'package:typed_data/typed_buffers.dart';

import '../l10n/l10n.dart';
import '../lookup/languages.dart';
import '../models/item.dart';

typedef ImportedItem = (Item, Uint8List?);

class ImportException implements Exception {
  ImportException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// La lingua del vecchio archivio ("it", "Italian"...) con il suo nome
/// nella lingua dell'app; un valore sconosciuto resta com'è.
String? normalizeLanguage(String? v) {
  if (v == null || v.trim().isEmpty) return null;
  return knownLanguageName(v) ?? v.trim();
}

/// La vecchia app salvava apostrofi e virgolette come "&quote;" e "&quotes;".
String? _clean(Object? v) {
  if (v is! String) return v?.toString();
  final s = v.replaceAll('&quotes;', '"').replaceAll('&quote;', "'").trim();
  return s.isEmpty ? null : s;
}

DateTime? _unix(Object? v) =>
    v is int && v > 0 ? DateTime.fromMillisecondsSinceEpoch(v * 1000, isUtc: true) : null;

/// Importa il backup di una vecchia app di catalogazione: lo .zip esportato
/// dall'app (un database .sqlite + cartella covers/), il solo file .sqlite, oppure
/// uno .zip con gli stessi dati in JSON (biblioteca.json + covers/), che si
/// legge ovunque.
Future<List<ImportedItem>> importOldAppBackup(
  Uint8List bytes,
  CommonSqlite3 sqlite, {
  required bool isZip,
}) async {
  Uint8List dbBytes = bytes;
  final covers = <int, Uint8List>{};
  if (isZip) {
    final archive = ZipDecoder().decodeBytes(bytes);
    ArchiveFile? dbFile;
    ArchiveFile? jsonFile;
    for (final f in archive.files) {
      if (!f.isFile) continue;
      final name = f.name.replaceAll('\\', '/');
      if (name.toLowerCase().endsWith('.sqlite')) dbFile = f;
      if (name.toLowerCase().endsWith('biblioteca.json')) jsonFile = f;
      final m = RegExp(r'(?:^|/)covers/(\d+)\.(?:jpe?g|png)$', caseSensitive: false).firstMatch(name);
      if (m != null) covers[int.parse(m.group(1)!)] = f.content;
    }
    if (jsonFile != null) {
      return [
        for (final (book, _) in importLibraryJson(utf8.decode(jsonFile.content)))
          if (covers[book.legacyId] case final cover?) (book..hasCover = true, cover) else (book, null),
      ];
    }
    if (dbFile == null) throw ImportException(tr.importNoDatabase);
    dbBytes = dbFile.content;
  }
  return _readDatabase(dbBytes, covers, sqlite);
}

List<ImportedItem> _readDatabase(Uint8List dbBytes, Map<int, Uint8List> covers, CommonSqlite3 sqlite) {
  final vfs = InMemoryFileSystem(name: 'import-${DateTime.now().microsecondsSinceEpoch}');
  vfs.fileData['/backup.sqlite'] = Uint8Buffer()..addAll(dbBytes);
  sqlite.registerVirtualFileSystem(vfs);
  CommonDatabase? db;
  try {
    db = sqlite.open('/backup.sqlite', vfs: vfs.name, mode: OpenMode.readOnly);
    final tables = db.select("select name from sqlite_master where type='table'").map((r) => r['name']).toSet();
    if (!tables.containsAll(['book', 'author'])) {
      throw ImportException(tr.importUnknownDatabase);
    }
    final authors = <int, String>{
      for (final r in db.select('select author_id, fname, lastname from author'))
        r['author_id'] as int: [_clean(r['fname']), _clean(r['lastname'])].whereType<String>().join(' '),
    };
    final publishers = tables.contains('editor')
        ? {for (final r in db.select('select editor_id, e_name from editor')) r['editor_id'] as int: _clean(r['e_name'])}
        : <int, String?>{};
    final bookAuthors = <int, List<int>>{};
    if (tables.contains('book_author')) {
      for (final r in db.select('select book_id, author_id from book_author order by book_id, rowid')) {
        bookAuthors.putIfAbsent(r['book_id'] as int, () => []).add(r['author_id'] as int);
      }
    }
    final cols = db.select('pragma table_info(book)').map((r) => r['name'] as String).toSet();
    Object? col(Row r, String name) => cols.contains(name) ? r[name] : null;

    return [
      for (final r in db.select('select * from book order by id'))
        _toItem(r, col, authors, publishers, bookAuthors, covers),
    ];
  } on SqliteException catch (e) {
    // Byte 56-59 dell'intestazione: 1 = UTF-8, 2/3 = UTF-16. Android salvava
    // spesso in UTF-16, che la versione web di SQLite non sa leggere.
    final utf16 = dbBytes.length >= 60 && dbBytes[59] != 1;
    if (utf16) {
      throw ImportException(tr.importWebUnsupported);
    }
    throw ImportException(tr.importDatabaseError(e.message));
  } finally {
    db?.close();
    sqlite.unregisterVirtualFileSystem(vfs);
  }
}

ImportedItem _toItem(
  Row r,
  Object? Function(Row, String) col,
  Map<int, String> authors,
  Map<int, String?> publishers,
  Map<int, List<int>> bookAuthors,
  Map<int, Uint8List> covers,
) {
  final id = r['id'] as int;
  final authorIds = bookAuthors[id] ?? [if (col(r, 'author_id') is int) col(r, 'author_id') as int];
  final pages = _clean(col(r, 'pages'));
  final rating = col(r, 'rating');
  final cover = covers[id];
  final book = Item(
    title: _clean(col(r, 'title')) ?? tr.untitled,
    subtitle: _clean(col(r, 'subtitle')),
    authors: [for (final a in authorIds) if (authors[a]?.isNotEmpty ?? false) authors[a]!],
    publisher: publishers[col(r, 'editor_id')],
    isbn: _clean(col(r, 'isbn')),
    // Nel vecchio formato la data di pubblicazione stava nella colonna "copy".
    published: _clean(col(r, 'copy')) ?? _clean(col(r, 'year')),
    pages: pages == null ? null : int.tryParse(pages),
    language: normalizeLanguage(_clean(col(r, 'language'))),
    format: _clean(col(r, 'format')),
    read: col(r, 'read') == 1,
    wishlist: col(r, 'inwishlist') == 1,
    rating: rating is int && rating > 0 ? rating : null,
    series: _clean(col(r, 'series')),
    genre: _clean(col(r, 'genre')),
    legacyPlacement: _clean(col(r, 'placement')),
    notes: _clean(col(r, 'notes')),
    loanedTo: _clean(col(r, 'lease_detail')),
    loanDue: _unix(col(r, 'lease_end_date')),
    readDate: _unix(col(r, 'read_date')),
    addedOn: _unix(col(r, 'insert_date')),
    description: _clean(col(r, 'descr')),
    hasCover: cover != null,
    legacyId: id,
  );
  return (book, cover);
}

/// Importa un file biblioteca.json: l'elenco dei volumi della vecchia app, in JSON.
List<ImportedItem> importLibraryJson(String text) {
  final Object? data;
  try {
    data = jsonDecode(text);
  } on FormatException {
    throw ImportException(tr.importJsonInvalid);
  }
  final list = data is Map ? data['books'] : data;
  if (list is! List) throw ImportException(tr.importJsonEmpty);
  DateTime? d(Object? v) => v is String ? DateTime.tryParse(v) : null;
  return [
    for (final m in list.whereType<Map>())
      (
        Item(
          title: m['title'] as String? ?? tr.untitled,
          subtitle: m['subtitle'] as String?,
          authors: (m['authors'] as List?)?.whereType<String>().toList() ?? [],
          publisher: m['publisher'] as String?,
          isbn: m['isbn'] as String?,
          published: m['published']?.toString(),
          pages: (m['pages'] is num) ? (m['pages'] as num).toInt() : int.tryParse('${m['pages']}'),
          language: normalizeLanguage(m['language'] as String?),
          format: m['format'] as String?,
          read: m['read'] == true,
          wishlist: m['wishlist'] == true,
          rating: (m['rating'] as num?)?.toInt(),
          series: m['series'] as String?,
          genre: m['genre'] as String?,
          legacyPlacement: m['placement'] as String? ?? m['location'] as String?,
          notes: m['notes'] as String?,
          loanedTo: m['loaned_to'] as String?,
          loanDue: d(m['loan_end']),
          readDate: d(m['read_date']),
          addedOn: d(m['added_on']),
          description: m['description'] as String?,
          legacyId: (m['id'] as num?)?.toInt(),
        ),
        null,
      ),
  ];
}
