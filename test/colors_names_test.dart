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
import 'package:kataloga/models/location.dart';
import 'package:kataloga/ui/bookcase_paint.dart';
import 'package:kataloga/ui/legal.dart';
import 'package:kataloga/ui/place_dialog.dart';
import 'package:kataloga/ui/theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sembast/sembast_memory.dart';

Future<Library> newLibrary(String name) async {
  final library = Library(await newDatabaseFactoryMemory().openDatabase(name));
  await library.load();
  return library;
}

void main() {
  group('colori delle librerie', () {
    test('si salvano come #RRGGBB e si rileggono; quelli scritti male si ignorano', () {
      final loc = Location(name: 'Libreria', colors: BookcaseColors({BookcasePart.frame: 0xF3EFE6, BookcasePart.wall: 0x2F3E55}));
      final map = loc.toMap();
      expect(map['colors'], {'frame': '#F3EFE6', 'wall': '#2F3E55'});
      final again = Location.fromMap(map);
      expect(again.colors?[BookcasePart.frame], 0xF3EFE6);
      expect(again.colors?[BookcasePart.wall], 0x2F3E55);
      expect(Location.fromMap({'name': 'X', 'colors': {'frame': 'rosso', 'back': '#12345'}}).colors, isNull);
      expect(Location(name: 'Senza').toMap().containsKey('colors'), isFalse);
      expect(Location(name: 'Vuoti', colors: BookcaseColors()).toMap().containsKey('colors'), isFalse);
    });

    test('senza colori scelti il disegno è quello di sempre; i ripiani seguono la struttura', () {
      final usual = BookcasePaint.of(null);
      expect(usual.frame, Palette.wood);
      expect(usual.shelves, Palette.wood);
      expect(usual.wall, BookcasePaint.defaultWall);
      expect(usual.backGradient, const [Color(0xFFB08A60), Color(0xFFCBA77B)]);

      final white = BookcasePaint.of(BookcaseColors({BookcasePart.frame: 0xF3EFE6}));
      expect(white.shelves, const Color(0xFFF3EFE6));
      final mixed = BookcasePaint.of(BookcaseColors({BookcasePart.frame: 0xF3EFE6, BookcasePart.shelves: 0xA47148}));
      expect(mixed.shelves, const Color(0xFFA47148));
      expect(mixed.frame, const Color(0xFFF3EFE6));
    });
  });

  group('nomi dei luoghi', () {
    test('le mensole a parete si chiamano «Mensola», anche quelle salvate prima come «Ripiano»', () async {
      final library = await newLibrary('mensole');
      final wall = await library.saveBookcase(Location(name: 'Mensole', sides: Location.wallShelves(count: 2, widthCm: 60)));
      expect(library.childrenOf(wall.id).map((l) => l.name), ['Mensola 1', 'Mensola 2']);
      expect(library.childrenOf(wall.id).first.label, 'Mensola 1');

      // Come le salvava la 1.1.3: si sistemano alla prossima apertura.
      for (final l in library.childrenOf(wall.id)) {
        await library.saveLocation(l..name = l.name.replaceFirst('Mensola', 'Ripiano'));
      }
      final reloaded = Library(library.dbForTests);
      await reloaded.load();
      expect(reloaded.childrenOf(wall.id).map((l) => l.name), ['Mensola 1', 'Mensola 2']);
      expect(Library.isAutoShelfName('Lato 2, mensola 3'), isTrue);
      expect(Location(name: 'Lato 2, mensola 3').label, 'Lato 2, mensola 3');
    });

    test('i nomi dei ripiani si danno tutti insieme; vuoto vuol dire automatico', () async {
      final library = await newLibrary('nomi');
      final bookcase = await library.saveBookcase(Location(
        name: 'Libreria',
        sides: Location.uniformLayout(columns: 1, rows: 3, widthCm: 80, heightCm: 120),
      ));
      final keys = bookcase.sides!.single.ordered.map((s) => s.key).toList();
      await library.saveBookcase(bookcase, names: {keys[0]: ' Dizionari ', keys[1]: ''});
      expect(library.childrenOf(bookcase.id).map((l) => l.name), ['Dizionari', 'Ripiano 2', 'Ripiano 3']);

      // Senza nomi indicati, quelli scelti restano.
      await library.saveBookcase(bookcase);
      expect(library.shelfByKey(bookcase.id!, keys[0])!.name, 'Dizionari');

      await library.saveBookcase(bookcase, names: {keys[0]: ''});
      expect(library.shelfByKey(bookcase.id!, keys[0])!.name, 'Ripiano 1');

      final shelf = library.shelfByKey(bookcase.id!, keys[2])!;
      await library.saveLocation(shelf..name = 'Gialli');
      await library.resetShelfName(shelf);
      expect(library.shelfByKey(bookcase.id!, keys[2])!.name, 'Ripiano 3');
    });

    test('un nome pronto che c\'è già riceve un numero', () {
      expect(uniquePlaceName('Libreria', []), 'Libreria');
      expect(uniquePlaceName('Libreria', ['libreria']), 'Libreria 2');
      expect(uniquePlaceName('Libreria', ['Libreria', 'Libreria 2']), 'Libreria 3');
    });
  });

  group('nell\'app', () {
    Future<Library> pumpApp(WidgetTester tester, Future<void> Function(Library) setup) async {
      final library = (await tester.runAsync(() async {
        final library = await newLibrary('app');
        await library.acceptLegalNotes(legalNotesVersion);
        await setup(library);
        return library;
      }))!;
      tester.view.physicalSize = const Size(900, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.localesTestValue = const [Locale('it', 'IT')];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      await tester.pumpWidget(KatalogaApp(library: library));
      await tester.tap(find.text('Librerie'));
      await tester.pumpAndSettle();
      return library;
    }

    testWidgets('un nuovo mobile ha già il nome, e una stanza si chiama con un tocco', (tester) async {
      final library = await pumpApp(tester, (_) async {});
      await tester.tap(find.text('Aggiungi stanza'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ActionChip, 'Studio'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Salva'));
      await tester.pumpAndSettle();
      expect(library.childrenOf(null).single.name, 'Studio');

      await tester.tap(find.text('Studio'));
      await tester.pumpAndSettle();
      // Sul computer «Aggiungi mobile» c'è in alto e in fondo all'elenco.
      await tester.tap(find.text('Aggiungi mobile').first);
      await tester.pumpAndSettle();
      expect(find.widgetWithText(TextFormField, 'Libreria'), findsOneWidget);
      await tester.tap(find.text('Avanti'));
      await tester.pumpAndSettle();
      // La pagina delle misure: il primo ripiano prende un nome.
      await tester.enterText(find.widgetWithText(TextFormField, 'Nome (facoltativo)').first, 'Dizionari');
      await tester.tap(find.text('Salva'));
      await tester.pumpAndSettle();
      final bookcase = library.locations.singleWhere((l) => l.isBookcase);
      expect(bookcase.name, 'Libreria');
      expect(library.childrenOf(bookcase.id).first.name, 'Dizionari');
      expect(library.childrenOf(bookcase.id)[1].name, 'Ripiano 2');
    });

    testWidgets('il nome si cambia con la matita, e i colori dalla pagina «Colori»', (tester) async {
      final library = await pumpApp(tester, (library) async {
        final room = await library.saveLocation(Location(name: 'Studio'));
        await library.saveBookcase(Location(
          name: 'Libreria di prova',
          parentId: room.id,
          sides: Location.uniformLayout(columns: 1, rows: 2, widthCm: 80, heightCm: 100),
        ));
      });
      await tester.tap(find.text('Studio'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Libreria di prova'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Rinomina'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ActionChip, 'Libreria grande'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Salva'));
      await tester.pumpAndSettle();
      final bookcase = library.locations.singleWhere((l) => l.isBookcase);
      expect(bookcase.name, 'Libreria grande');

      await tester.tap(find.text('Colori'));
      await tester.pumpAndSettle();
      expect(find.text('Struttura del mobile'), findsOneWidget);
      expect(find.text('Muro'), findsNothing, reason: 'non ci sono mensole a parete');
      await tester.tap(find.descendant(of: find.byKey(const ValueKey('colors-frame')), matching: find.byTooltip('Bianco')));
      await tester.pumpAndSettle();
      expect(bookcase.colors, isNull, reason: 'si salva solo con «Salva»');
      await tester.tap(find.text('Salva'));
      await tester.pumpAndSettle();
      expect(bookcase.colors?[BookcasePart.frame], 0xF3EFE6);
      expect(bookcase.colors?[BookcasePart.shelves], isNull);
    });
  });
}
