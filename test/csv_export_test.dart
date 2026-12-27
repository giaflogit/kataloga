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

import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:kataloga/data/csv_export.dart';
import 'package:kataloga/data/library.dart';
import 'package:kataloga/import/book_list.dart';
import 'package:kataloga/import/handylib_importer.dart';
import 'package:kataloga/import/table_file.dart';
import 'package:kataloga/l10n/l10n.dart';
import 'package:kataloga/lookup/languages.dart';
import 'package:kataloga/models/item.dart';
import 'package:kataloga/models/location.dart';
import 'package:sembast/sembast_memory.dart';

Future<Library> newLibrary() async {
  final library = Library(await newDatabaseFactoryMemory().openDatabase('csv'));
  await library.load();
  return library;
}

/// Una biblioteca inventata che usa tutti i campi.
Future<Library> fullLibrary() async {
  final library = await newLibrary();
  await library.setPeople(['Lia', 'Nino']);
  final room = await library.saveLocation(Location(name: 'Studio'));
  final shelf = await library.saveLocation(Location(name: 'Ripiano 1', parentId: room.id));
  await library.save(Item(
    title: 'Il faro; "di carta"',
    subtitle: 'Storie\ndi mare',
    authors: ['Giulia Marin', 'Dario Volpi'],
    publisher: 'Molo, editore',
    published: '2005-03-01',
    isbn: '9788804567899',
    pages: 210,
    language: languageName('it'),
    format: 'Brossura',
    series: 'Onde, 3',
    genre: 'Narrativa',
    tags: ['mare', 'da regalare'],
    locationId: shelf.id,
    shelfPosition: 2,
    read: true,
    readDate: DateTime(2020, 1, 2),
    rating: 4,
    readBy: ['Lia', 'Nino'],
    readOn: {'Lia': DateTime(2020, 1, 2)},
    owners: ['Nino'],
    loanedTo: 'Paolo',
    loanDue: DateTime(2026, 5, 4),
    purchasePrice: 12.5,
    purchaseCurrency: 'EUR',
    purchaseDate: DateTime(2006, 7, 8),
    purchaseStore: 'Libreria del porto',
    heightCm: 21.5,
    thicknessCm: 2,
    notes: '=una nota che sembra una formula',
    description: 'Prima riga\n\nSeconda riga',
    addedOn: DateTime(2019, 9, 10),
  ));
  await library.save(Item(
    kind: ItemKind.magazine,
    title: 'Vele',
    issueNumber: '12',
    issn: '1234-5679',
    locationId: shelf.id,
    shelfPosition: 1,
    addedOn: DateTime(2019, 9, 11),
  ));
  await library.save(Item(
    title: 'Vento di terra',
    ownership: ItemStatus.gone,
    goneHow: GoneHow.sold,
    goneOn: DateTime(2021, 2, 3),
    goneTo: 'Mercatino',
    addedOn: DateTime(2019, 9, 12),
  ));
  await library.save(Item(
    title: 'Isole',
    ownership: ItemStatus.notMine,
    borrowedFrom: 'Biblioteca civica',
    addedOn: DateTime(2019, 9, 13),
  ));
  await library.save(Item(title: 'Maree', wishlist: true, addedOn: DateTime(2019, 9, 14)));
  return library;
}

/// I dati di un volume, senza quelli che cambiano da una biblioteca all'altra.
Map<String, Object?> data(Library library, Item i) =>
    {...i.toMap(), 'locationId': library.pathLabel(i.locationId)}..remove('uid');

void main() {
  tearDown(() => setCurrentLocale(const Locale('it')));

  for (final language in ['it', 'en']) {
    test('l\'elenco CSV si rilegge uguale ($language)', () async {
      setCurrentLocale(Locale(language));
      final library = await fullLibrary();
      final bytes = buildCsv(library);
      final list = readBookList(readTables(bytes));
      expect(list.source, BookListSource.kataloga);
      expect(list.unknownColumns, isEmpty);
      expect(list.books, hasLength(5));

      final other = await newLibrary();
      final added = await other.addListed([for (final b in list.books) b.item]);
      expect([for (final i in other.items) data(other, i)], [for (final i in library.items) data(library, i)]);
      expect(other.people, unorderedEquals(['Lia', 'Nino']));

      // Annullando spariscono i libri e i luoghi creati per loro.
      await other.undoImport(added);
      expect(other.items, isEmpty);
      expect(other.locations, isEmpty);
    });
  }

  test('il CSV è fatto per Excel: separatore, testi e formule', () async {
    final library = await fullLibrary();
    final it = utf8.decode(buildCsv(library));
    final bytes = buildCsv(library);
    expect(bytes.take(3), [0xEF, 0xBB, 0xBF]);
    expect(it, contains('Tipo;Titolo;Sottotitolo;Autori;'));
    expect(it, contains('978-8804567899'));
    expect(it, contains("'=una nota"));
    expect(it, contains('"Il faro; ""di carta"""'));
    expect(it, contains(';12,5;EUR;2006-07-08;'));
    setCurrentLocale(const Locale('en'));
    expect(utf8.decode(buildCsv(library)), contains('Type,Title,Subtitle,Authors,'));
    expect(csvFileName(DateTime(2026, 1, 2)), 'kataloga-list-2026-01-02.csv');
  });

  test('ogni colonna dell\'elenco ha un nome suo in italiano e in inglese', () {
    for (final c in BookColumn.values) {
      expect(BookColumn.of(c.names[0]), c, reason: c.names[0]);
      expect(BookColumn.of(c.names[1]), c, reason: c.names[1]);
    }
    for (final (locale, n) in [('it', 0), ('en', 1)]) {
      final t = lookupAppLocalizations(Locale(locale));
      expect(BookColumn.title.names[n], t.fieldTitle);
      expect(BookColumn.loanDue.names[n], t.fieldLoanDue);
      expect(BookColumn.position.names[n], t.fieldPosition);
      expect(BookColumn.owners.names[n], t.fieldOwners);
      expect(BookColumn.readBy.names[n], t.fieldReadBy);
      expect(BookColumn.store.names[n], t.fieldPurchaseStore);
    }
  });

  test('un ripiano importato in inglese trova quello che c\'è già', () async {
    final library = await newLibrary();
    final room = await library.saveLocation(Location(name: 'Studio'));
    final shelf = await library.saveLocation(Location(name: 'Ripiano 2', parentId: room.id));
    final there = await library.save(Item(title: 'Isole', locationId: shelf.id, shelfPosition: 1));
    setCurrentLocale(const Locale('en'));
    final list = readBookList([
      parseCsv('Title,Place,Position on the shelf,Borrowed from,Gone: how\nTides,Studio › Shelf 2,2,,\nWinds,Studio › Shelf 2,1,,\n'),
    ]);
    await library.addListed([for (final b in list.books) b.item]);
    expect(library.locations, hasLength(2));
    expect([for (final i in library.itemsAt(shelf.id!)) (i.title, i.shelfPosition)], [('Isole', 1), ('Winds', 2), ('Tides', 3)]);
    expect(there.shelfPosition, 1);
  });
}
