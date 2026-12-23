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
import 'package:kataloga/models/furniture.dart';
import 'package:kataloga/models/item.dart';
import 'package:kataloga/models/location.dart';
import 'package:kataloga/sync/snapshot.dart';
import 'package:kataloga/ui/bookcase_view.dart';
import 'package:kataloga/ui/furniture_paint.dart';
import 'package:kataloga/ui/item_cover.dart';
import 'package:kataloga/ui/legal.dart';
import 'package:kataloga/ui/place_dialog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sembast/sembast_memory.dart';

Future<Library> _newLibrary(String name) async {
  final library = Library(await newDatabaseFactoryMemory().openDatabase(name));
  await library.load();
  await library.acceptLegalNotes(legalNotesVersion);
  return library;
}

Location _standard(FurnitureType type, {String? name, int? parentId}) {
  final built = FurniturePlan.standard(type).build();
  return Location(name: name ?? type.name, parentId: parentId, sides: built.sides, furniture: built.furniture);
}

List<String> _names(Library library, Location furniture) =>
    [for (final l in library.childrenOf(furniture.id)) l.name];

void main() {
  group('la forma di un mobile', () {
    test('ogni tipo ha i suoi posti, dentro le sue misure e senza sovrapporsi', () {
      for (final type in FurnitureType.values) {
        final loc = _standard(type);
        final side = loc.sides!.single, shape = loc.shape!;
        expect(side.shelves, isNotEmpty, reason: type.name);
        for (final s in side.shelves) {
          expect(s.xCm, greaterThanOrEqualTo(0), reason: '${type.name} ${s.key}');
          expect(s.xCm + s.widthCm, lessThanOrEqualTo(side.widthCm + 0.2), reason: '${type.name} ${s.key}');
          expect(s.heightCm, greaterThan(10), reason: '${type.name} ${s.key}');
          if (!side.onTop(s)) expect(s.yCm + s.heightCm, lessThanOrEqualTo(side.heightCm), reason: '${type.name} ${s.key}');
          for (final o in side.shelves.where((o) => o.key > s.key)) {
            final apart = o.xCm >= s.xCm + s.widthCm ||
                s.xCm >= o.xCm + o.widthCm ||
                o.yCm >= s.yCm + s.heightCm ||
                s.yCm >= o.yCm + o.heightCm;
            expect(apart, isTrue, reason: '${type.name}: ${s.key} e ${o.key} si sovrappongono');
          }
        }
        expect(side.shelves.any((s) => shape.partOf(side, s) == FurniturePart.top), type.hasTop, reason: type.name);
        final drawing = FurnitureDrawing.of(loc)!;
        expect(drawing.widthCm, greaterThan(side.widthCm));
        expect(drawing.heightCm, greaterThanOrEqualTo(type == FurnitureType.chest ? 50 : side.heightCm));
      }
    });

    test('dalle misure si ritrovano le scelte fatte', () {
      for (final type in FurnitureType.values) {
        final plan = FurniturePlan.standard(type), found = FurniturePlan.of(_standard(type))!;
        expect(
          (found.columns, found.shelves, found.drawers, found.widthCm, found.heightCm),
          (plan.columns, plan.shelves, plan.drawers, plan.widthCm, plan.heightCm),
          reason: type.name,
        );
      }
      for (final where in DeskDrawers.values) {
        final built = (FurniturePlan.standard(FurnitureType.desk)..deskDrawers = where).build();
        final desk = Location(name: 'Scrivania', sides: built.sides, furniture: built.furniture);
        expect(built.furniture.drawers, hasLength(where == DeskDrawers.both ? 6 : 3));
        expect(FurniturePlan.of(desk)!.deskDrawers, where);
        expect(FurniturePlan.of(desk)!.drawers, 3);
      }
    });

    test('si salva e si rilegge; un tipo sconosciuto si disegna come una libreria', () {
      final desk = _standard(FurnitureType.desk);
      final again = Location.fromMap(desk.toMap());
      expect(again.shape!.type, FurnitureType.desk);
      expect(again.shape!.drawers, desk.furniture!.drawers);
      expect(desk.toMap()['furniture'], {'type': 'desk', 'drawers': [2, 3, 4]});
      expect(Location.fromMap({...desk.toMap(), 'furniture': {'type': 'amaca'}}).shape, isNull);
      // Una libreria non ha niente in più di prima.
      final bookcase = Location(name: 'L', sides: Location.uniformLayout(columns: 1, rows: 2, widthCm: 80, heightCm: 80));
      expect(bookcase.toMap().containsKey('furniture'), isFalse);
      // Se una versione vecchia dell'app le ha aggiunto un lato, resta una libreria ad angolo.
      expect((again..sides = [...again.sides!, ...bookcase.sides!]).shape, isNull);
    });

    test('la versione dei campi sincronizzati conosce la forma', () {
      expect(locationFieldsSince['furniture'], locationFieldsVersion);
      // Un'app più vecchia che rimanda il mobile senza la forma non la cancella.
      final base = {'name': 'Scrivania', 'furniture': {'type': 'desk'}, 'fv': locationFieldsVersion};
      final old = {'name': 'Scrivania di Anna', 'fv': 2};
      final merged = withFieldsFrom(old, base, version: locationFieldsVersion, since: locationFieldsSince);
      expect(merged['furniture'], {'type': 'desk'});
      expect(merged['name'], 'Scrivania di Anna');
    });
  });

  group('i posti di un mobile', () {
    test('hanno un nome che dice che cosa sono', () async {
      final library = await _newLibrary('nomi');
      Future<List<String>> names(FurnitureType type) async => _names(library, await library.saveBookcase(_standard(type)));
      expect(await names(FurnitureType.desk), ['Sul piano', 'Cassetto 1', 'Cassetto 2', 'Cassetto 3']);
      expect(await names(FurnitureType.nightstand), ['Sul piano', 'Cassetto', 'Vano']);
      expect(await names(FurnitureType.wardrobe), ['Ripiano 1', 'Ripiano 2', 'Ripiano 3', 'Ripiano 4']);
      expect(await names(FurnitureType.cabinet), ['Ripiano 1', 'Ripiano 2', 'Ripiano 3', 'Ripiano 4', 'Cassetto']);
      expect(await names(FurnitureType.chest), ['Interno']);
      expect(await names(FurnitureType.magazineRack), ['Tasca 1', 'Tasca 2']);
    });

    test('«Cassetto 1» scritto dall\'utente su una libreria resta suo', () async {
      final library = await _newLibrary('miei');
      final bookcase = await library.saveBookcase(
        Location(name: 'Libreria', sides: Location.uniformLayout(columns: 1, rows: 2, widthCm: 80, heightCm: 80)),
        names: {2: 'Cassetto 1'},
      );
      await library.load();
      expect(_names(library, library.location(bookcase.id)!), ['Ripiano 1', 'Cassetto 1']);
    });

    test('i ripiani pieni di un portariviste non contano per la taratura', () async {
      final library = await _newLibrary('taratura');
      final rack = await library.saveBookcase(_standard(FurnitureType.magazineRack));
      final pocket = library.childrenOf(rack.id).first;
      await library.saveLocation(pocket..full = true);
      await library.save(Item(title: 'Rivista', kind: ItemKind.magazine, locationId: pocket.id));
      expect(library.fullShelves(), isEmpty);
    });
  });

  group('cambiare forma', () {
    test('una libreria diventa un comodino e i libri restano, dall\'alto in basso', () async {
      final library = await _newLibrary('cambia');
      final bookcase = await library.saveBookcase(
        Location(
          name: 'Comodino',
          colors: BookcaseColors({BookcasePart.frame: 0xF3EFE6}),
          sides: Location.uniformLayout(columns: 1, rows: 5, widthCm: 80, heightCm: 200),
        ),
        names: {4: 'Gialli'},
      );
      final shelves = library.childrenOf(bookcase.id);
      final second = await library.save(Item(title: 'Sul secondo', locationId: shelves[1].id));
      final fourth = await library.save(Item(title: 'Sul quarto', locationId: shelves[3].id));

      final (bookcase: shaped, :names) =
          library.reshaped(bookcase, plan: FurniturePlan.standard(FurnitureType.nightstand));
      expect(library.volumesOnRemovedShelves(bookcase, shaped.sides!), 0);
      final saved = await library.saveBookcase(shaped, names: names);
      expect(library.location(bookcase.id), same(saved));
      expect(saved.colors![BookcasePart.frame], 0xF3EFE6);
      // I due ripiani con dei libri restano; il nome scelto dall'utente anche.
      expect(_names(library, saved), hasLength(3));
      expect(_names(library, saved), contains('Gialli'));
      expect(library.location(fourth.locationId)!.name, 'Gialli');
      final order = [for (final l in library.childrenOf(saved.id)) l.id];
      expect(order.indexOf(second.locationId), lessThan(order.indexOf(fourth.locationId)));

      // E torna una libreria, con i nomi di una libreria.
      final (bookcase: back, names: backNames) = library.reshaped(
        saved,
        sides: Location.uniformLayout(columns: 1, rows: 4, widthCm: 80, heightCm: 150),
      );
      final again = await library.saveBookcase(back, names: backNames);
      expect(again.shape, isNull);
      expect(_names(library, again).where((n) => n != 'Gialli'), everyElement(startsWith('Ripiano ')));
      expect(library.countIn(again.id!), 2);
    });

    test('se i posti non bastano si sa quanti volumi restano senza un posto preciso', () async {
      final library = await _newLibrary('troppi');
      final bookcase = await library.saveBookcase(
        Location(name: 'Baule', sides: Location.uniformLayout(columns: 1, rows: 3, widthCm: 80, heightCm: 120)),
      );
      for (final shelf in library.childrenOf(bookcase.id)) {
        await library.save(Item(title: 'Uno', locationId: shelf.id));
      }
      final (bookcase: chest, :names) = library.reshaped(bookcase, plan: FurniturePlan.standard(FurnitureType.chest));
      expect(library.volumesOnRemovedShelves(bookcase, chest.sides!), 2);
      final saved = await library.saveBookcase(chest, names: names);
      expect(library.countIn(saved.id!), 3, reason: 'nessun volume si perde');
      expect(_names(library, saved), ['Interno']);
    });

    test('più cassetti: quelli di prima restano con i loro volumi', () async {
      final library = await _newLibrary('cassetti');
      final desk = await library.saveBookcase(_standard(FurnitureType.desk));
      final last = library.childrenOf(desk.id).last;
      final item = await library.save(Item(title: 'In fondo', locationId: last.id));
      final (bookcase: more, :names) =
          library.reshaped(desk, plan: FurniturePlan.of(desk)!..deskDrawers = DeskDrawers.both);
      final saved = await library.saveBookcase(more, names: names);
      expect(library.childrenOf(saved.id), hasLength(7));
      expect(library.location(item.locationId)!.parentId, saved.id);
      expect(library.location(item.locationId)!.name, startsWith('Cassetto'));
    });
  });

  group('nell\'app', () {
    Future<Library> pump(WidgetTester tester, Future<void> Function(Library, Location room) setup,
        {Size size = const Size(1000, 1700)}) async {
      final library = (await tester.runAsync(() async {
        final library = await _newLibrary('app');
        await setup(library, await library.saveLocation(Location(name: 'Studio')));
        return library;
      }))!;
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.localesTestValue = const [Locale('it', 'IT')];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      await tester.pumpWidget(KatalogaApp(library: library));
      await tester.tap(find.text('Librerie'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Studio'));
      await tester.pumpAndSettle();
      return library;
    }

    testWidgets('si aggiunge una scrivania scegliendola dal disegno', (tester) async {
      final library = await pump(tester, (_, _) async {});
      await tester.tap(find.text('Aggiungi mobile').first);
      await tester.pumpAndSettle();
      expect(find.text('Portariviste'), findsOneWidget);
      await tester.tap(find.text('Scrivania'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(TextFormField, 'Scrivania'), findsOneWidget, reason: 'il nome è già scritto');
      await tester.enterText(find.widgetWithText(TextFormField, 'Cassetti'), '2');
      await tester.tap(find.text('A sinistra'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Salva'));
      await tester.pumpAndSettle();
      final desk = library.locations.singleWhere((l) => l.isBookcase);
      expect(desk.shape!.type, FurnitureType.desk);
      expect(FurniturePlan.of(desk)!.deskDrawers, DeskDrawers.left);
      // Si apre la scrivania, con i suoi posti in elenco.
      expect(find.text('Cassetto 2'), findsOneWidget);
      expect(find.text('Misure del mobile'), findsOneWidget);
    });

    testWidgets('un «Comodino» disegnato come una libreria si ridisegna con due tocchi', (tester) async {
      final library = await pump(tester, (library, room) async {
        final b = await library.saveBookcase(Location(
          name: 'Comodino',
          parentId: room.id,
          sides: Location.uniformLayout(columns: 1, rows: 5, widthCm: 80, heightCm: 200),
        ));
        await library.save(Item(title: 'Da leggere', locationId: library.childrenOf(b.id).first.id));
      });
      await tester.tap(find.text('Comodino'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tipo di mobile'));
      await tester.pumpAndSettle();
      // Il comodino è già scelto, con le sue misure.
      expect(find.widgetWithText(TextFormField, '45'), findsOneWidget);
      await tester.tap(find.text('Disegna così'));
      await tester.pumpAndSettle();
      final nightstand = library.locations.singleWhere((l) => l.isBookcase);
      expect(nightstand.shape!.type, FurnitureType.nightstand);
      expect(library.pathLabel(library.items.single.locationId), 'Studio › Comodino › Sul piano');
    });

    testWidgets('scegliere di nuovo «Libreria» per una libreria non cambia niente', (tester) async {
      await pump(tester, (library, room) async {
        await library.saveBookcase(Location(
          name: 'Libreria',
          parentId: room.id,
          sides: Location.uniformLayout(columns: 1, rows: 2, widthCm: 80, heightCm: 80),
        ));
      });
      await tester.tap(find.text('Libreria'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tipo di mobile'));
      await tester.pumpAndSettle();
      expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Disegna così')).onPressed, isNull);
    });

    testWidgets('un cassetto e il piano si aprono toccandoli, e le riviste si vedono di fronte', (tester) async {
      final library = await pump(tester, (library, room) async {
        await library.saveBookcase(_standard(FurnitureType.desk, name: 'Scrivania', parentId: room.id));
        final rack =
            await library.saveBookcase(_standard(FurnitureType.magazineRack, name: 'Portariviste', parentId: room.id));
        for (var i = 0; i < 20; i++) {
          await library.save(
              Item(title: 'Numero $i', kind: ItemKind.magazine, locationId: library.childrenOf(rack.id).first.id));
        }
      });
      expect(find.byType(PlaceThumb), findsNWidgets(2));
      await tester.tap(find.text('Scrivania'));
      await tester.pumpAndSettle();
      final semantics = tester.ensureSemantics();
      await tester.tap(find.bySemanticsLabel(RegExp('^Cassetto 2: ')).first);
      await tester.pumpAndSettle();
      expect(find.text('Ancora vuoto'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel(RegExp('^Sul piano: ')).first);
      await tester.pumpAndSettle();
      expect(find.text('Sul piano'), findsWidgets);
      semantics.dispose();

      await tester.tap(find.text('Studio').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Portariviste'));
      await tester.pumpAndSettle();
      // Tutte e venti, una sull'altra, dentro la tasca.
      final covers = find.descendant(of: find.byType(BookcaseView), matching: find.byType(ItemCover));
      expect(covers, findsNWidgets(20));
      final view = tester.getRect(find.byType(BookcaseView));
      expect(tester.getRect(covers.last).right, lessThan(view.right));
      await tester.tap(covers.last);
      await tester.pumpAndSettle();
      expect(find.text('Numero ${library.itemsAt(library.items.first.locationId!).last.title.split(' ').last}'),
          findsWidgets);
    });

    testWidgets('cambiando la larghezza del mobile le parti si adattano', (tester) async {
      final library = await pump(tester, (library, room) async {
        await library.saveBookcase(_standard(FurnitureType.desk, name: 'Scrivania', parentId: room.id));
      });
      await tester.tap(find.text('Scrivania'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Misure del mobile'));
      await tester.pumpAndSettle();
      expect(find.text('Aggiungi un ripiano'), findsNothing);
      expect(find.text('Aggiungi un lato ad angolo'), findsNothing);
      await tester.enterText(find.widgetWithText(TextFormField, 'Larghezza mobile'), '180');
      await tester.enterText(find.widgetWithText(TextFormField, 'Altezza mobile'), '150');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Salva'));
      await tester.pumpAndSettle();
      final desk = library.locations.singleWhere((l) => l.isBookcase);
      final side = desk.sides!.single;
      final top = side.shelves.singleWhere(side.onTop);
      expect((side.widthCm, side.heightCm, top.widthCm, top.yCm), (180, 150, 180, 150));
      expect(top.heightCm, wallShelfDefaultHeightCm);
      expect(side.shelves.where((s) => !side.onTop(s)).every((s) => s.xCm > 100 && s.xCm + s.widthCm <= 180), isTrue);
    });
  });
}
