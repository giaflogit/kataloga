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
import 'package:kataloga/models/location.dart';
import 'package:kataloga/ui/bulk_edit.dart';
import 'package:kataloga/ui/item_form.dart';
import 'package:kataloga/ui/legal.dart';
import 'package:kataloga/ui/view_styles.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sembast/sembast_memory.dart' show newDatabaseFactoryMemory;

import 'purchase_test.dart' show openForm, save;

// Tutti i libri, le biblioteche e i nomi di queste prove sono inventati.

void main() {
  Future<Library> newLibrary(WidgetTester tester, String name, [Future<void> Function(Library)? fill]) async =>
      (await tester.runAsync(() async {
        final library = Library(await newDatabaseFactoryMemory().openDatabase(name));
        await library.load();
        await library.acceptLegalNotes(legalNotesVersion);
        await fill?.call(library);
        return library;
      }))!;

  /// Aspetta che il database abbia finito di salvare.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pumpAndSettle();
    }
  }

  testWidgets('nel modulo, «Letto in prestito» chiede da dove viene e toglie «Dove si trova»', (tester) async {
    final library = await newLibrary(tester, 'stato-modulo', (l) async {
      await l.save(Item(title: 'Già preso')
        ..status = ItemStatus.notMine
        ..borrowedFrom = 'Biblioteca di prova');
    });
    final saved = await openForm(tester, ItemForm(library: library));
    expect(find.text('Dove si trova'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Prestato a'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextFormField, 'Titolo *'), 'Dalla biblioteca');
    await tester.tap(find.widgetWithText(ChoiceChip, 'Letto in prestito'));
    await tester.pumpAndSettle();
    expect(find.text('Letto ma non tuo: preso in prestito da un amico o in biblioteca'), findsOneWidget);
    expect(find.text('Dove si trova'), findsNothing);
    expect(find.widgetWithText(TextFormField, 'Prestato a'), findsNothing);

    // «Preso da» suggerisce quelli già scritti.
    await tester.enterText(find.widgetWithText(TextFormField, 'Preso da'), 'bibl');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Biblioteca di prova').last);
    await tester.pumpAndSettle();
    await save(tester);
    final item = saved()!;
    expect(item.status, ItemStatus.notMine);
    expect(item.borrowedFrom, 'Biblioteca di prova');
    expect(item.locationId, isNull);
    expect(item.read, isTrue);
  });

  testWidgets('nel modulo, «Ceduto» avvisa che il volume lascia il ripiano e chiede come e a chi', (tester) async {
    late Location shelf;
    late Item book;
    final library = await newLibrary(tester, 'stato-ceduto', (l) async {
      shelf = await l.saveLocation(Location(name: 'Ripiano di prova'));
      book = await l.save(Item(title: 'Da regalare', loanedTo: 'Marco'));
      await l.placeItem(book, shelf.id, 1);
    });
    final saved = await openForm(tester, ItemForm(library: library, item: library.byId(book.id!)));
    await tester.tap(find.widgetWithText(ChoiceChip, 'Ceduto'));
    await tester.pumpAndSettle();
    expect(find.text('Lascerà il suo posto in Ripiano di prova.'), findsOneWidget);

    await tester.tap(find.text('Non indicato'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Regalato').last);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextFormField, 'A chi'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextFormField, 'A chi'), 'Sara');
    await save(tester);
    final item = saved()!;
    expect(item.status, ItemStatus.gone);
    expect((item.goneHow, item.goneTo), (GoneHow.gift, 'Sara'));
    expect(item.loanedTo, isNull);
    expect(library.byId(book.id!)!.locationId, isNull);
    expect(library.itemsAt(shelf.id!), isEmpty);
  });

  testWidgets('dalla scheda si cambia lo stato, e il volume resta in «Tutti» e va in «Letti in prestito»', (tester) async {
    tester.platformDispatcher.localesTestValue = const [Locale('it', 'IT')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final library = await newLibrary(tester, 'stato-scheda', (l) async {
      await l.save(Item(title: 'Libro inventato', authors: ['Anna Bianchi']));
      await l.save(Item(title: 'Altro libro', authors: ['Marco Neri']));
    });
    await tester.pumpWidget(KatalogaApp(library: library));
    await tester.pumpAndSettle();
    expect(find.textContaining('2 volumi'), findsOneWidget);

    await tester.tap(find.text('Libro inventato').first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ActionChip, "Ce l'ho"));
    await tester.pumpAndSettle();
    expect(find.text('Stato del volume'), findsOneWidget);
    expect(find.text('Non ce l\'hai più: regalato, venduto, perso…'), findsOneWidget);
    await tester.tap(find.text('Letto in prestito').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Preso da'), 'Biblioteca di prova');
    await tester.tap(find.widgetWithText(FilledButton, 'Salva'));
    await settle(tester);

    final item = library.items.singleWhere((i) => i.title == 'Libro inventato');
    expect(item.status, ItemStatus.notMine);
    expect(item.borrowedFrom, 'Biblioteca di prova');
    expect(find.text('I volumi «Letti in prestito» e «Ceduti» non hanno un posto negli scaffali.'), findsOneWidget);
    expect(find.textContaining('2 volumi'), findsOneWidget);

    // Resta in «Tutti», con «Preso da» al posto della posizione; in «Letti in
    // prestito» c'è solo lui. Ed è segnato come letto.
    expect(item.read, isTrue);
    Finder inList(String text) => find.descendant(of: find.byType(ItemsView), matching: find.text(text));
    expect(inList('Libro inventato'), findsWidgets);
    expect(inList('Preso da Biblioteca di prova'), findsOneWidget);
    expect(inList('Altro libro'), findsWidgets);
    // I filtri sono su una riga che scorre: «Letti in prestito» è in fondo.
    await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'Letti in prestito'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'Letti in prestito'));
    await tester.pumpAndSettle();
    expect(inList('Libro inventato'), findsWidgets);
    expect(inList('Altro libro'), findsNothing);
    expect(inList('Preso da Biblioteca di prova'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('«Cambia stato» su più volumi li segna tutti come ceduti', (tester) async {
    final library = await newLibrary(tester, 'stato-blocco', (l) async {
      await l.save(Item(title: 'Uno'));
      await l.save(Item(title: 'Due'));
    });
    String? message;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async => message = await bulkEdit(context, library, library.items),
              child: const Text('via'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('via'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Cambia stato'));
    await tester.tap(find.text('Cambia stato'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ceduto'));
    await tester.pumpAndSettle();
    expect(find.text('Quello che scrivi vale per tutti i volumi scelti. Quelli che hanno un posto negli scaffali lo lasciano.'),
        findsOneWidget);
    await tester.tap(find.text('Non indicato'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Donato').last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Salva'));
    await settle(tester);
    expect(library.items.map((i) => (i.status, i.goneHow)), everyElement((ItemStatus.gone, GoneHow.donated)));
    expect(message, 'Fatto: 2 volumi modificati');
  });
}
