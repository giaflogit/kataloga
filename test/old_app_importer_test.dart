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

import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kataloga/data/library.dart';
import 'package:kataloga/import/old_app_importer.dart';
import 'package:kataloga/models/item.dart';
import 'package:sembast/sembast_memory.dart';
import 'package:sqlite3/sqlite3.dart';

/// Crea un piccolo database con lo stesso schema del vecchio formato.
Uint8List buildFixture() {
  final dir = Directory.systemTemp.createTempSync('kataloga');
  final path = '${dir.path}/archivio.sqlite';
  final db = sqlite3.open(path);
  db.execute('''
    CREATE TABLE "editor" ("editor_id" INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL, "e_name" VARCHAR, "city" VARCHAR, "address" VARCHAR, "phone" VARCHAR, "link" VARCHAR, "descr" TEXT);
    CREATE TABLE "book_author" ("book_id" INTEGER NOT NULL, "author_id" INTEGER NOT NULL);
    CREATE TABLE "db_info" ("version" VARCHAR);
    CREATE TABLE "author" ("author_id" INTEGER PRIMARY KEY NOT NULL,"fname" VARCHAR,"lastname" VARCHAR,"tname" VARCHAR,"descr" TEXT,"link" VARCHAR, "bio" TEXT, "rating" INTEGER);
    CREATE TABLE "book" ("id" INTEGER PRIMARY KEY NOT NULL,"title" VARCHAR,"author_id" INTEGER,"descr" TEXT,"editor_id" INTEGER,"isbn" VARCHAR,"copy" VARCHAR,"format" VARCHAR,"rating" INTEGER,"year" VARCHAR,"pages" VARCHAR,"status" INTEGER,"read" BOOL,"link" VARCHAR,"genre" VARCHAR,"series" VARCHAR,"language" VARCHAR,"notes" TEXT,"inwishlist" BOOL,"cat_id" INTEGER,"insert_date" INTEGER, 'lease_detail' VARCHAR, 'lease_end_date' INTEGER, 'placement' VARCHAR, 'subtitle' VARCHAR, "read_date" INTEGER, "custom_field1" TEXT, "custom_field2" TEXT, "custom_field3" TEXT, "custom_field4" TEXT, "custom_field5" TEXT, "is_edition" INTEGER);
    INSERT INTO db_info VALUES ('1.5');
    INSERT INTO editor (editor_id, e_name) VALUES (1, 'Edizioni Esempio');
    INSERT INTO author (author_id, fname, lastname) VALUES (1, 'Anna', 'Rossi'), (2, 'Marco', 'Bianchi'), (3, 'Lucia', 'Verdi');
    INSERT INTO book (id, title, author_id, descr, editor_id, isbn, copy, format, rating, year, pages, read, language, inwishlist, insert_date, lease_end_date, subtitle, read_date)
      VALUES (2, 'L&quote;orto del faro', 1, 'Un &quotes;classico&quotes;', 1, '9780000000002', '2011', '', 0, '', '', 0, 'Italian', 0, 1420070400, 0, '', 0),
             (3, 'Mappe di nebbia', 2, '', 0, '', '', 'BOOK', 4, '1995', '480', 1, 'en', 1, 1420156800, 0, 'Racconti', 0),
             (4, 'Raccolta senza autore', 0, NULL, 0, NULL, NULL, NULL, 0, NULL, NULL, 1, '', 0, 0, 0, NULL, 0);
    INSERT INTO book_author VALUES (2, 1), (3, 2), (3, 3);
  ''');
  db.close();
  final bytes = File(path).readAsBytesSync();
  dir.deleteSync(recursive: true);
  return bytes;
}

Uint8List zip(Uint8List db) {
  final a = Archive()
    ..add(ArchiveFile.bytes('archivio.sqlite', db))
    ..add(ArchiveFile.bytes('covers/2.jpg', Uint8List.fromList([0xFF, 0xD8, 1, 2, 3])));
  return Uint8List.fromList(ZipEncoder().encode(a));
}

void main() {
  test('importa uno zip della vecchia app con autori, editori e copertine', () async {
    final books = await importOldAppBackup(zip(buildFixture()), sqlite3, isZip: true);
    expect(books, hasLength(3));

    final (orto, cover) = books[0];
    expect(orto.title, "L'orto del faro");
    expect(orto.description, 'Un "classico"');
    expect(orto.authors, ['Anna Rossi']);
    expect(orto.publisher, 'Edizioni Esempio');
    expect(orto.published, '2011');
    expect(orto.language, 'Italiano');
    expect(orto.read, isFalse);
    expect(orto.addedOn.toUtc().year, 2015);
    expect(orto.legacyId, 2);
    expect(cover, isNotNull);
    expect(orto.hasCover, isTrue);

    final (mappe, mappeCover) = books[1];
    expect(mappe.authors, ['Marco Bianchi', 'Lucia Verdi']);
    expect(mappe.subtitle, 'Racconti');
    expect(mappe.pages, 480);
    expect(mappe.rating, 4);
    expect(mappe.read, isTrue);
    expect(mappe.wishlist, isTrue);
    expect(mappe.language, 'Inglese');
    expect(mappe.publisher, isNull);
    expect(mappeCover, isNull);

    final (bibbia, _) = books[2];
    expect(bibbia.authors, isEmpty);
    expect(bibbia.language, isNull);
  });

  test('importa anche il solo file .sqlite', () async {
    final books = await importOldAppBackup(buildFixture(), sqlite3, isZip: false);
    expect(books, hasLength(3));
  });

  test('rifiuta uno zip senza database', () async {
    final a = Archive()..add(ArchiveFile.string('foo.txt', 'ciao'));
    expect(
      () => importOldAppBackup(Uint8List.fromList(ZipEncoder().encode(a)), sqlite3, isZip: true),
      throwsA(isA<ImportException>()),
    );
  });

  test('tiene due copie dello stesso libro nello stesso backup', () async {
    final library = Library(await newDatabaseFactoryMemory().openDatabase('c'));
    await library.load();
    final a = Item(title: 'Libro doppio', isbn: '9780000000019', legacyId: 1);
    final b = Item(title: 'Libro doppio', isbn: '9780000000019', legacyId: 2);
    expect(await library.addAll([(a, null), (b, null)]), 2);
    expect(await library.addAll([(Item(title: 'Libro doppio', isbn: '978-0-00-000001-9'), null)]), 0);
  });

  test('importa lo zip del recupero (biblioteca.json + copertine)', () async {
    final a = Archive()
      ..add(ArchiveFile.string('recupero/biblioteca.json',
          '{"books":[{"id":2,"title":"L\'orto del faro","authors":["Anna Rossi"]},{"id":3,"title":"Mappe di nebbia"}]}'))
      ..add(ArchiveFile.bytes('recupero/covers/2.jpg', Uint8List.fromList([9, 9])));
    final books = await importOldAppBackup(Uint8List.fromList(ZipEncoder().encode(a)), sqlite3, isZip: true);
    expect(books, hasLength(2));
    expect(books[0].$2, [9, 9]);
    expect(books[0].$1.hasCover, isTrue);
    expect(books[1].$2, isNull);
  });

  test('importa il biblioteca.json recuperato', () {
    final books = importRecoveredJson(
        '{"books":[{"id":7,"title":"Titolo di prova","authors":["Autore di prova"],"pages":311,"language":"Italian","read":true,"added_on":"2015-03-21"}]}');
    expect(books.single.$1.title, 'Titolo di prova');
    expect(books.single.$1.language, 'Italiano');
    expect(books.single.$1.pages, 311);
    expect(books.single.$1.addedOn, DateTime(2015, 3, 21));
  });

  test('la biblioteca salva i libri importati e salta i doppioni', () async {
    final db = await newDatabaseFactoryMemory().openDatabase('t');
    final library = Library(db);
    await library.load();
    final books = await importOldAppBackup(zip(buildFixture()), sqlite3, isZip: true);
    expect(await library.addAll(books), 3);
    final again = await importOldAppBackup(zip(buildFixture()), sqlite3, isZip: true);
    expect(await library.addAll(again), 0);
    expect(library.items, hasLength(3));
    final orto = library.items.firstWhere((b) => b.legacyId == 2);
    expect(await library.cover(orto.id!), [0xFF, 0xD8, 1, 2, 3]);

    // Ricaricando dal database i dati restano.
    final reloaded = Library(db);
    await reloaded.load();
    expect(reloaded.items.map((b) => b.title), containsAll(['Mappe di nebbia', 'Raccolta senza autore']));
  });

  final realBackup = Platform.environment['KATALOGA_TEST_BACKUP'];
  test('importa un backup reale (solo se KATALOGA_TEST_BACKUP è impostato)', () async {
    final books = await importOldAppBackup(File(realBackup!).readAsBytesSync(), sqlite3, isZip: true);
    // ignore: avoid_print
    print('Libri: ${books.length}, copertine: ${books.where((b) => b.$2 != null).length}');
    expect(books, isNotEmpty);
    final library = Library(await newDatabaseFactoryMemory().openDatabase('r'));
    await library.load();
    expect(await library.addAll(books), books.length, reason: 'nessun libro deve andare perso');
    expect(books.any((b) => b.$1.title.contains('&quote')), isFalse);
  }, skip: realBackup == null);
}
