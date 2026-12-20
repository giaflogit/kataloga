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
import 'package:kataloga/data/library.dart';
import 'package:kataloga/main.dart';
import 'package:kataloga/models/item.dart';
import 'package:kataloga/ui/legal.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sembast/sembast_memory.dart';

void main() {
  Future<Library> openApp(WidgetTester tester, String name, Size size) async {
    tester.platformDispatcher.localesTestValue = const [Locale('it', 'IT')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final library = Library((await tester.runAsync(() => newDatabaseFactoryMemory().openDatabase(name)))!);
    await tester.runAsync(library.load);
    await tester.runAsync(() => library.acceptLegalNotes(legalNotesVersion));
    await tester.runAsync(() => library.save(Item(title: 'Libro inventato', authors: ['Anna Bianchi'])));
    await tester.pumpWidget(KatalogaApp(library: library));
    await tester.pumpAndSettle();
    return library;
  }

  /// Aspetta che il database abbia finito di salvare.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pumpAndSettle();
    }
  }

  testWidgets('nella scheda «Lettori» si aggiunge un lettore, e nella scheda del libro si segna chi l\'ha letto', (
    tester,
  ) async {
    final library = await openApp(tester, 'lettori', const Size(1200, 900));
    final rail = find.byType(NavigationRail);
    final labels = ['Libri', 'Librerie', 'Lettori', 'Guida'];
    final tops = [for (final l in labels) tester.getTopLeft(find.descendant(of: rail, matching: find.text(l))).dy];
    expect(tops, orderedEquals([...tops]..sort()));

    await tester.tap(find.descendant(of: rail, matching: find.text('Lettori')));
    await tester.pumpAndSettle();
    expect(find.text('Nessun lettore: la biblioteca è di una persona sola.'), findsOneWidget);
    Future<void> add(String name) async {
      await tester.tap(find.text('Aggiungi un lettore'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), name);
      await tester.tap(find.text('Salva'));
      await settle(tester);
    }

    await add('Anna');
    expect(library.people, ['Anna']);
    expect(find.text('Suoi: 0 · Letti: 0'), findsOneWidget);
    await add('Anna');
    expect(find.text('Anna è già nell\'elenco.'), findsOneWidget);
    expect(library.people, ['Anna']);

    await tester.tap(find.descendant(of: rail, matching: find.text('Libri')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Libro inventato').first);
    await tester.pumpAndSettle();
    expect(find.text('Letto da'), findsOneWidget);
    expect(find.text('Di chi è'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilterChip, 'Anna'));
    await settle(tester);
    expect(library.items.single.readBy, ['Anna']);
    expect(library.items.single.read, isTrue);
    expect(find.text('Segnato come letto da Anna.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('con «Vista» l\'elenco diventa una tabella, e la scelta resta sul dispositivo', (tester) async {
    final library = await openApp(tester, 'vista', const Size(1200, 900));
    await tester.tap(find.text('Vista'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tabella'));
    await settle(tester);
    expect(library.viewSettings, contains('table'));
    await tester.tapAt(const Offset(600, 20));
    await tester.pumpAndSettle();
    expect(find.text('Titolo'), findsOneWidget);
    expect(find.text('Autore'), findsOneWidget);
    expect(find.text('Libro inventato'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('sul dispositivo stretto «Lettori» è in basso, prima della Guida', (tester) async {
    await openApp(tester, 'lettori-stretto', const Size(412, 860));
    final bar = find.byType(NavigationBar);
    final lefts = [
      for (final l in ['Libri', 'Librerie', 'Lettori', 'Guida'])
        tester.getTopLeft(find.descendant(of: bar, matching: find.text(l))).dx,
    ];
    expect(lefts, orderedEquals([...lefts]..sort()));
    expect(tester.takeException(), isNull);
  });
}
