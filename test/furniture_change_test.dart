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
import 'package:kataloga/l10n/l10n.dart';
import 'package:kataloga/models/furniture.dart';
import 'package:kataloga/models/item.dart';
import 'package:kataloga/models/location.dart';
import 'package:kataloga/ui/place_dialog.dart';
import 'package:kataloga/ui/shelf_strip.dart';
import 'package:kataloga/ui/shelves_page.dart';
import 'package:kataloga/ui/theme.dart';
import 'package:material_ui/material_ui.dart';

import 'library_test.dart' show newLibrary;

/// Le segnalazioni di chi ha provato la 1.1.13: volumi rimasti fuori dal
/// disegno, colori del mobile nel ripiano da vicino, mensole che diventano una
/// libreria.
void main() {
  Future<Location> withBooks(Library library, Location furniture, {int books = 3}) async {
    final room = await library.saveLocation(Location(name: 'Studio'));
    furniture.parentId = room.id;
    await (furniture.isBookcase ? library.saveBookcase(furniture) : library.saveLocation(furniture));
    for (var i = 1; i <= books; i++) {
      await library.placeItem(await library.save(Item(title: 'Libro $i')), furniture.id, null);
    }
    return furniture;
  }

  FurniturePlan rack(int pockets) => FurniturePlan.standard(FurnitureType.magazineRack)..pockets = pockets;

  test('i volumi messi nel mobile passano nella sua unica parte', () async {
    for (final sides in [null, Location.uniformLayout(columns: 1, rows: 1, widthCm: 25, heightCm: 25)]) {
      final library = await newLibrary('sciolti-${sides == null}');
      final loc = await withBooks(library, Location(name: 'Portariviste', sides: sides));
      final (:bookcase, :names) = library.reshaped(loc, plan: rack(1));
      final saved = await library.saveBookcase(bookcase, names: names, collectLoose: true);
      expect(library.itemsAt(saved.id!), isEmpty);
      final pocket = library.childrenOf(saved.id).single;
      expect([for (final i in library.itemsAt(pocket.id!)) (i.title, i.shelfPosition)],
          [('Libro 1', 1), ('Libro 2', 2), ('Libro 3', 3)]);
    }
  });

  test('con più parti restano nel mobile, finché non li si mette nella prima', () async {
    final library = await newLibrary('sciolti-molti');
    final loc = await withBooks(library, Location(name: 'Portariviste'));
    final (:bookcase, :names) = library.reshaped(loc, plan: rack(2));
    final saved = await library.saveBookcase(bookcase, names: names, collectLoose: true);
    expect(library.itemsAt(saved.id!), hasLength(3));
    await library.placeLoose(saved);
    expect(library.itemsAt(saved.id!), isEmpty);
    expect(library.itemsAt(library.firstPart(saved)!.id!), hasLength(3));
  });

  test('da mensole a libreria e ritorno: ripiani, misure, nomi e volumi restano', () async {
    final library = await newLibrary('mensole');
    final loc = await withBooks(library, Location(name: 'Mensole', sides: Location.wallShelves(count: 4, widthCm: 90)), books: 0);
    final shelves = library.childrenOf(loc.id);
    await library.saveLocation(shelves[1]..name = 'Gialli');
    await library.placeItem(await library.save(Item(title: 'Terzo')), shelves[2].id, 1);
    String layout(Location l) => [for (final s in l.allShelves) (s.key, s.xCm, s.yCm, s.widthCm)].join();
    final before = layout(loc);

    final bookcase = await library.saveBookcase(Library.withFrame(loc, framed: true));
    expect(PlaceKind.of(bookcase), PlaceKind.bookcase);
    expect(layout(bookcase), before);
    expect([for (final l in library.childrenOf(loc.id)) l.name], ['Ripiano 1', 'Gialli', 'Ripiano 3', 'Ripiano 4']);
    expect(library.itemsAt(shelves[2].id!).single.title, 'Terzo');

    final wall = await library.saveBookcase(Library.withFrame(bookcase, framed: false));
    expect(PlaceKind.of(wall), PlaceKind.wall);
    expect(layout(wall), before);
    expect([for (final l in library.childrenOf(loc.id)) l.name], ['Mensola 1', 'Gialli', 'Mensola 3', 'Mensola 4']);
  });

  Future<void> show(WidgetTester tester, Library library) async {
    tester.view.physicalSize = const Size(620, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('it'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: appLocalizationsDelegates,
      theme: buildTheme(Brightness.light),
      home: ShelvesPage(library: library),
    ));
    await tester.pumpAndSettle();
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
      await tester.pumpAndSettle();
    }
  }

  testWidgets('«Tipo di mobile» da mensole a libreria non chiede quanti ripiani', (tester) async {
    final library = (await tester.runAsync(() async {
      final library = await newLibrary('mensole-app');
      final loc = await withBooks(library, Location(name: 'Parete', sides: Location.wallShelves(count: 4, widthCm: 90)), books: 0);
      await library.placeItem(await library.save(Item(title: 'Quarto')), library.childrenOf(loc.id)[3].id, 1);
      return library;
    }))!;
    await show(tester, library);
    await tester.tap(find.text('Studio'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Parete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tipo di mobile'));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: find.byType(PlaceDialog), matching: find.text('Libreria')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Ripiani, misure e libri restano come sono'), findsOneWidget);
    expect(find.descendant(of: find.byType(PlaceDialog), matching: find.byType(TextFormField)), findsNothing);
    await tester.tap(find.text('Disegna così'));
    await settle(tester);
    final loc = library.locations.firstWhere((l) => l.name == 'Parete');
    expect(PlaceKind.of(loc), PlaceKind.bookcase);
    expect(library.childrenOf(loc.id), hasLength(4));
    expect(library.itemsAt(library.childrenOf(loc.id)[3].id!).single.title, 'Quarto');
  });

  testWidgets('i volumi fuori dal disegno si mettono nella prima parte con un tocco', (tester) async {
    final library = (await tester.runAsync(() async {
      final library = await newLibrary('sciolti-app');
      final built = rack(2).build();
      await withBooks(library, Location(name: 'Portariviste', sides: built.sides, furniture: built.furniture));
      return library;
    }))!;
    await show(tester, library);
    await tester.tap(find.text('Studio'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Portariviste'));
    await tester.pumpAndSettle();
    expect(find.textContaining('nel disegno non si vedono'), findsOneWidget);
    await tester.tap(find.text('Metti in «Tasca 1»'));
    await settle(tester);
    final loc = library.locations.firstWhere((l) => l.name == 'Portariviste');
    expect(library.itemsAt(loc.id!), isEmpty);
    expect(library.itemsAt(library.childrenOf(loc.id).first.id!), hasLength(3));
    expect(find.textContaining('nel disegno non si vedono'), findsNothing);
  });

  testWidgets('il ripiano da vicino ha i colori scelti per il mobile', (tester) async {
    final library = (await tester.runAsync(() => newLibrary('colori-ripiano')))!;
    Future<List<Color>> colors(Location? furniture) async {
      await tester.pumpWidget(MaterialApp(
        locale: const Locale('it'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: appLocalizationsDelegates,
        home: ShelfStrip(items: [Item(id: 1, title: 'Uno')], thicknessFactor: library.thicknessFactor, furniture: furniture),
      ));
      final boxes = tester.widgetList<Container>(
          find.descendant(of: find.byType(ShelfStrip), matching: find.byType(Container)));
      return [(boxes.first.decoration! as BoxDecoration).color!, boxes.last.color!];
    }

    final plain = Location(name: 'Libreria', sides: Location.uniformLayout(columns: 1, rows: 3, widthCm: 80, heightCm: 120));
    expect(await colors(null), [Palette.woodLight, Palette.wood]);
    expect(await colors(plain), [Palette.woodLight, Palette.wood]);
    final painted = plain.copy()
      ..colors = BookcaseColors({BookcasePart.frame: 0x112233, BookcasePart.back: 0xAABBCC});
    expect(await colors(painted), [const Color(0xFFAABBCC), const Color(0xFF112233)]);
    final wall = Location(
      name: 'Mensole',
      sides: Location.wallShelves(count: 2, widthCm: 80),
      colors: BookcaseColors({BookcasePart.wall: 0x445566, BookcasePart.wallShelves: 0x778899}),
    );
    expect(await colors(wall), [const Color(0xFF445566), const Color(0xFF778899)]);
  });
}
