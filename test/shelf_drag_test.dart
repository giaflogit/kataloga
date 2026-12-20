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

import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kataloga/data/library.dart';
import 'package:kataloga/main.dart';
import 'package:kataloga/models/item.dart';
import 'package:kataloga/models/location.dart';
import 'package:kataloga/ui/legal.dart';
import 'package:kataloga/ui/shelf_strip.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sembast/sembast_memory.dart';

/// Un ripiano con quattro libri inventati, A B C D da sinistra.
Future<(Library, Location)> shelfWithBooks(String name) async {
  final library = Library(await newDatabaseFactoryMemory().openDatabase(name));
  await library.load();
  // Note legali già accettate: altrimenti all'avvio dell'app vera la loro
  // finestra copre tutto.
  await library.acceptLegalNotes(legalNotesVersion);
  final shelf = await library.saveLocation(Location(name: 'Ripiano di prova'));
  for (final title in ['Alfa', 'Bravo', 'Charlie', 'Delta']) {
    await library.placeItem(await library.save(Item(title: title, pages: 300)), shelf.id, 99);
  }
  return (library, shelf);
}

List<String> titles(Library library, Location shelf) => library.itemsAt(shelf.id!).map((i) => i.title).toList();

void main() {
  Future<List<(String, int)>> pumpStrip(
    WidgetTester tester,
    List<Item> items, {
    ShelfAlign align = ShelfAlign.left,
  }) async {
    final moves = <(String, int)>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 500,
              child: ShelfStrip(
                items: items,
                height: 150,
                align: align,
                onReorder: (item, i) => moves.add((item.title, i)),
              ),
            ),
          ),
        ),
      ),
    );
    return moves;
  }

  testWidgets('col mouse un libro si prende e si porta subito più a destra', (tester) async {
    final (library, shelf) = (await tester.runAsync(() => shelfWithBooks('mouse')))!;
    final moves = await pumpStrip(tester, library.itemsAt(shelf.id!));
    final from = tester.getCenter(find.text('Alfa'));
    final to = tester.getCenter(find.text('Charlie'));
    final gesture = await tester.startGesture(from, kind: PointerDeviceKind.mouse);
    await tester.pump();
    for (var i = 1; i <= 10; i++) {
      await gesture.moveTo(Offset.lerp(from, to + const Offset(12, 0), i / 10)!);
      await tester.pump(const Duration(milliseconds: 16));
    }
    await gesture.up();
    await tester.pumpAndSettle();
    expect(moves, [('Alfa', 2)]);
  });

  for (final align in [ShelfAlign.center, ShelfAlign.right]) {
    testWidgets(
      'con i libri allineati ${align.name == 'center' ? 'al centro' : 'a destra'} si trascinano al posto giusto',
      (tester) async {
        final (library, shelf) = (await tester.runAsync(() => shelfWithBooks('allineati-${align.name}')))!;
        final moves = await pumpStrip(tester, library.itemsAt(shelf.id!), align: align);
        final from = tester.getCenter(find.text('Alfa'));
        final to = tester.getCenter(find.text('Charlie'));
        final gesture = await tester.startGesture(from, kind: PointerDeviceKind.mouse);
        await tester.pump();
        for (var i = 1; i <= 10; i++) {
          await gesture.moveTo(Offset.lerp(from, to + const Offset(12, 0), i / 10)!);
          await tester.pump(const Duration(milliseconds: 16));
        }
        await gesture.up();
        await tester.pumpAndSettle();
        expect(moves, [('Alfa', 2)]);
      },
    );
  }

  testWidgets('col dito uno scorrimento veloce non sposta nulla, la pressione lunga sì', (tester) async {
    final (library, shelf) = (await tester.runAsync(() => shelfWithBooks('dito')))!;
    final moves = await pumpStrip(tester, library.itemsAt(shelf.id!));

    // Scorrimento senza fermarsi: nessun libro preso.
    await tester.dragFrom(tester.getCenter(find.text('Delta')), const Offset(-150, 0));
    await tester.pumpAndSettle();
    expect(moves, isEmpty);

    // Tieni premuto, poi porta Delta in cima.
    final from = tester.getCenter(find.text('Delta'));
    final to = tester.getCenter(find.text('Alfa'));
    final gesture = await tester.startGesture(from);
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
    for (var i = 1; i <= 10; i++) {
      await gesture.moveTo(Offset.lerp(from, to - const Offset(20, 0), i / 10)!);
      await tester.pump(const Duration(milliseconds: 16));
    }
    await gesture.up();
    await tester.pumpAndSettle();
    expect(moves, [('Delta', 0)]);
  });

  testWidgets('nella pagina del ripiano si trascinano i dorsi e le righe dell\'elenco', (tester) async {
    final (library, shelf) = (await tester.runAsync(() => shelfWithBooks('pagina')))!;
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // Un dispositivo in italiano, la lingua dei testi cercati qui sotto.
    tester.platformDispatcher.localesTestValue = const [Locale('it', 'IT')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    // L'app vera: lì anche il mouse fa scorrere le file di lato, e non deve
    // rubare il trascinamento dei libri.
    await tester.pumpWidget(KatalogaApp(library: library));
    await tester.tap(find.text('Scaffali'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ripiano di prova'));
    await tester.pumpAndSettle();
    expect(find.text('Da sinistra a destra'), findsOneWidget);

    // I puntini della prima riga, portata sotto la terza.
    final handles = find.byIcon(Icons.drag_indicator);
    expect(handles, findsNWidgets(4));
    final from = tester.getCenter(handles.at(0));
    final to = tester.getCenter(handles.at(2)) + const Offset(0, 20);
    final gesture = await tester.startGesture(from);
    await tester.pump();
    for (var i = 1; i <= 10; i++) {
      await gesture.moveTo(Offset.lerp(from, to, i / 10)!);
      await tester.pump(const Duration(milliseconds: 16));
    }
    await gesture.up();
    await tester.pumpAndSettle();
    expect(titles(library, shelf), ['Bravo', 'Charlie', 'Alfa', 'Delta']);
    expect(find.text('3° da sinistra'), findsOneWidget);

    // Sul disegno del ripiano, col mouse: Delta in cima.
    final strip = find.byType(ShelfStrip);
    final spineFrom = tester.getCenter(find.descendant(of: strip, matching: find.text('Delta')));
    final spineTo = tester.getCenter(find.descendant(of: strip, matching: find.text('Bravo'))) - const Offset(20, 0);
    final mouse = await tester.startGesture(spineFrom, kind: PointerDeviceKind.mouse);
    await tester.pump();
    for (var i = 1; i <= 10; i++) {
      await mouse.moveTo(Offset.lerp(spineFrom, spineTo, i / 10)!);
      await tester.pump(const Duration(milliseconds: 16));
    }
    await mouse.up();
    await tester.pumpAndSettle();
    expect(titles(library, shelf), ['Delta', 'Bravo', 'Charlie', 'Alfa']);

    // Un tocco semplice apre ancora la scheda del libro.
    await tester.tap(find.descendant(of: strip, matching: find.text('Charlie')));
    await tester.pumpAndSettle();
    expect(find.text('Dove si trova'), findsOneWidget);
  });
}
