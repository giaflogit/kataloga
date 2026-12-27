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

import 'package:flutter_test/flutter_test.dart';
import 'package:kataloga/data/statistics.dart';
import 'package:kataloga/models/item.dart';
import 'package:kataloga/models/location.dart';
import 'package:kataloga/ui/statistics_page.dart';
import 'package:material_ui/material_ui.dart';

import 'library_test.dart' show newLibrary;

void main() {
  Future<LibraryStatistics Function([String? reader])> sample(String name) async {
    final library = await newLibrary('statistiche-$name');
    await library.setPeople(['Lia', 'Nino']);
    final study = await library.saveLocation(Location(name: 'Studio'));
    final shelf = await library.saveLocation(Location(name: 'Ripiano 1', parentId: study.id));
    for (final i in [
      Item(title: 'Onde', authors: ['Nino Serra'], publisher: 'Molo', genre: 'Storia, Viaggi', published: '2005-03-01',
          language: 'Italiano', pages: 200, locationId: shelf.id, rating: 5,
          readBy: ['Lia', 'Nino'], readOn: {'Lia': DateTime(2020, 5, 1), 'Nino': DateTime(2023, 5, 1)}, read: true,
          purchasePrice: 10, purchaseCurrency: 'EUR'),
      Item(title: 'Isole', authors: ['Nino Serra', 'Lia Conti'], publisher: 'MOLO', genre: 'viaggi', published: '1987',
          language: 'Italiano', pages: 100, read: true, readDate: DateTime(2023), rating: 4,
          purchasePrice: 5.5, purchaseCurrency: 'EUR'),
      Item(title: 'Maree', authors: ['Lia Conti'], publisher: 'Molo', published: '1850', language: 'Inglese',
          read: true, loanedTo: 'Paolo', loanDue: DateTime(2020)),
      Item(kind: ItemKind.magazine, title: 'Vele', issueNumber: '3'),
      // Fuori casa: conta tra i letti, non tra i volumi.
      Item(title: 'Coralli', authors: ['Nino Serra'], pages: 50, read: true, readDate: DateTime(2021),
          ownership: ItemStatus.notMine),
      Item(title: 'Alghe', authors: ['Nino Serra'], wishlist: true),
    ]) {
      await library.save(i);
    }
    return ([reader]) => LibraryStatistics(library, reader: reader, now: DateTime(2024, 6, 1));
  }

  test('i conti della biblioteca', () async {
    final s = (await sample('conti'))();
    expect((s.atHome.length, s.books, s.magazines, s.wished), (4, 3, 1, 1));
    expect((s.loaned, s.overdue), (1, 1));
    expect((s.read.length, s.toRead, s.pagesRead), (4, 1, 350));
    // Un anno senza letture non si salta.
    expect(s.readPerYear, [(year: 2023, count: 2), (year: 2022, count: 0), (year: 2021, count: 1)]);
    expect(s.readWithoutDate, 1);
    expect([for (final r in s.ratings) r.count], [1, 1, 0, 0, 0]);
    expect(s.averageRating, 4.5);
    expect(s.authors, [(label: 'Lia Conti', count: 2), (label: 'Nino Serra', count: 2)]);
    expect(s.publishers, [(label: 'Molo', count: 3)], reason: '«MOLO» è lo stesso editore');
    expect(s.genres, [(label: 'Viaggi', count: 2), (label: 'Storia', count: 1), (label: null, count: 2)]);
    expect(s.languages.first, (label: 'Italiano', count: 2));
    expect(s.places, [(label: 'Studio', count: 1), (label: null, count: 3)]);
    expect(s.decades, [(decade: 2000, count: 1), (decade: 1980, count: 1), (decade: 0, count: 1), (decade: null, count: 1)]);
    expect(s.spent.single, (currency: 'EUR', total: 15.5, count: 2));
  });

  test('le letture di una persona sola', () async {
    final of = await sample('persona');
    final lia = of('Lia');
    expect((lia.read.length, lia.toRead), (1, 3));
    expect(lia.readPerYear, [(year: 2020, count: 1)]);
  });

  test('una data sbagliata non allunga il grafico', () async {
    final library = await newLibrary('statistiche-date');
    for (final y in [1919, 2022, 2024]) {
      await library.save(Item(title: '$y', read: true, readDate: DateTime(y)));
    }
    expect(LibraryStatistics(library).readPerYear, hasLength(15));
  });

  for (final size in [const Size(360, 800), const Size(1300, 900)]) {
    testWidgets('la pagina sta in uno schermo di ${size.width.round()}', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final of = (await tester.runAsync(() => sample('pagina${size.width}')))!;
      await tester.pumpWidget(MaterialApp(home: StatisticsPage(library: of().library)));
      await tester.pumpAndSettle();
      expect(find.text('In casa'), findsOneWidget);
      expect(find.text('Letti per anno'), findsOneWidget);
      await tester.tap(find.text('Lia'));
      await tester.pumpAndSettle();
      expect(find.text('2020'), findsOneWidget);
      expect(find.text('2023'), findsNothing);
      await tester.scrollUntilVisible(find.text('Spesa per gli acquisti'), 300,
          scrollable: find.byType(Scrollable).first);
      expect(find.textContaining('15,50'), findsOneWidget);
    });
  }

  testWidgets('senza libri spiega che cosa si vedrà', (tester) async {
    final library = (await tester.runAsync(() => newLibrary('statistiche-vuota')))!;
    await tester.pumpWidget(MaterialApp(home: StatisticsPage(library: library)));
    expect(find.textContaining('Quando avrai aggiunto'), findsOneWidget);
  });
}
