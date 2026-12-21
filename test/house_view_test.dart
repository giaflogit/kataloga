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
import 'package:kataloga/ui/house_view.dart';
import 'package:kataloga/ui/legal.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sembast/sembast_memory.dart';

/// Una casa inventata: un soggiorno con una libreria disegnata (con un libro
/// sul primo ripiano) e una scatola, e uno studio vuoto.
Future<Library> _house(String name) async {
  final library = Library(await newDatabaseFactoryMemory().openDatabase(name));
  await library.load();
  await library.acceptLegalNotes(legalNotesVersion);
  final living = await library.saveLocation(Location(name: 'Soggiorno'));
  final bookcase = await library.saveBookcase(
    Location(
      name: 'Libreria alta',
      parentId: living.id,
      sides: Location.uniformLayout(columns: 1, rows: 3, widthCm: 80, heightCm: 200),
    ),
  );
  await library.saveLocation(Location(name: 'Scatola blu', parentId: living.id, order: 1));
  await library.saveLocation(Location(name: 'Studio', order: 1));
  final shelf = library.childrenOf(bookcase.id).first;
  await library.save(Item(title: 'Il faro di carta', locationId: shelf.id));
  return library;
}

Future<Library> _pump(WidgetTester tester, Size size, [Library? existing]) async {
  final library = existing ?? (await tester.runAsync(() => _house('casa')))!;
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.localesTestValue = const [Locale('it', 'IT')];
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  await tester.pumpWidget(KatalogaApp(library: library));
  await tester.tap(find.text('Librerie'));
  await tester.pumpAndSettle();
  return library;
}

void main() {
  testWidgets('sul computer si aggiunge dall\'alto e dal riquadro in fondo, non dall\'angolo', (tester) async {
    await _pump(tester, const Size(1300, 900));
    expect(find.byType(FloatingActionButton), findsNothing);
    expect(find.widgetWithText(FilledButton, 'Aggiungi stanza'), findsOneWidget);
    expect(find.widgetWithText(AddTile, 'Aggiungi stanza'), findsOneWidget);

    await tester.tap(find.widgetWithText(AddTile, 'Aggiungi stanza'));
    await tester.pumpAndSettle();
    expect(find.text('Salva'), findsOneWidget);
    await tester.tap(find.text('Annulla'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Soggiorno'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(FilledButton, 'Aggiungi mobile'), findsOneWidget);
    expect(find.widgetWithText(AddTile, 'Aggiungi mobile'), findsOneWidget);
  });

  testWidgets('sullo schermo piccolo resta il pulsante in basso a destra', (tester) async {
    await _pump(tester, const Size(420, 900));
    expect(find.widgetWithText(FloatingActionButton, 'Aggiungi stanza'), findsOneWidget);
    expect(find.byType(AddTile), findsNothing);
  });

  testWidgets('«Tutta la casa» disegna i mobili, apre ripiani e mobili, e resta scelta', (tester) async {
    final library = await _pump(tester, const Size(1300, 1200));
    expect(library.shelvesView, isNull);
    expect(find.byType(HouseView), findsNothing);

    await tester.tap(find.text('Tutta la casa'));
    await tester.pumpAndSettle();
    expect(find.byType(HouseView), findsOneWidget);
    expect(library.shelvesView, 'drawings');
    expect(find.text('Libreria alta'), findsOneWidget);
    expect(find.text('Non disegnato'), findsOneWidget); // la scatola
    // Un riquadro «Aggiungi mobile» per stanza, e uno per una nuova stanza.
    expect(find.widgetWithText(AddTile, 'Aggiungi mobile'), findsNWidgets(2));
    expect(find.widgetWithText(AddTile, 'Aggiungi stanza'), findsOneWidget);

    // Toccando un ripiano si apre il suo primo piano.
    final semantics = tester.ensureSemantics();
    await tester.tap(find.bySemanticsLabel(RegExp('^Ripiano 1: 1 volume')));
    semantics.dispose();
    await tester.pumpAndSettle();
    expect(find.text('Il faro di carta'), findsWidgets);
    expect(find.text('Ripiano 1'), findsWidgets);

    // Tornando in cima la vista è ancora «Tutta la casa»; il nome apre il mobile.
    await tester.tap(find.text('Librerie').last);
    await tester.pumpAndSettle();
    expect(find.byType(HouseView), findsOneWidget);
    await tester.tap(find.text('Libreria alta'));
    await tester.pumpAndSettle();
    expect(find.text('Misure e posizione dei ripiani'), findsOneWidget);

    // Dentro una stanza la vista si chiama «Tutta la stanza».
    await tester.tap(find.text('Soggiorno').last);
    await tester.pumpAndSettle();
    expect(find.text('Tutta la stanza'), findsOneWidget);
    expect(find.byType(HouseView), findsOneWidget);
    await tester.tap(find.text('Elenco'));
    await tester.pumpAndSettle();
    expect(find.byType(HouseView), findsNothing);
    expect(library.shelvesView, 'list');
  });
}
