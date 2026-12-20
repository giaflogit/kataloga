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

import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:kataloga/data/library.dart';
import 'package:kataloga/main.dart';
import 'package:kataloga/models/book_size.dart';
import 'package:kataloga/models/item.dart';
import 'package:kataloga/models/location.dart';
import 'package:kataloga/ui/cover_color.dart';
import 'package:kataloga/ui/bookcase_view.dart';
import 'package:kataloga/ui/legal.dart';
import 'package:kataloga/ui/shelf_strip.dart';
import 'package:kataloga/ui/spine_style.dart';
import 'package:kataloga/ui/theme.dart';
import 'package:material_ui/material_ui.dart';

import 'library_test.dart' show newLibrary;

// Tutti i libri di queste prove sono inventati.

/// Una libreria con un solo ripiano largo [widthCm], e il ripiano.
Future<(Location, Location)> bookcaseWithShelf(Library library, {double widthCm = 30}) async {
  final bookcase = await library.saveBookcase(
    await library.saveLocation(
      Location(
        name: 'Libreria di prova',
        sides: [
          BookcaseSide(
            widthCm: widthCm + 4,
            heightCm: 40,
            shelves: [ShelfSpec(key: 1, xCm: 2, yCm: 2, widthCm: widthCm, heightCm: 30)],
          ),
        ],
      ),
    ),
  );
  return (bookcase, library.shelfByKey(bookcase.id!, 1)!);
}

void main() {
  group('misure dei volumi', () {
    test('senza misure tutti i libri sono alti uguali; quelle vere vincono', () {
      expect(spineHeightCm(Item(title: 'Alfa')), defaultBookHeightCm);
      expect(spineHeightCm(Item(title: 'Un titolo molto diverso')), defaultBookHeightCm);
      expect(spineHeightCm(Item(title: 'Rivista', kind: ItemKind.magazine)), defaultMagazineHeightCm);
      expect(spineHeightCm(Item(title: 'Alto', heightCm: 24)), 24);
      expect(spineThicknessCm(Item(title: 'Pagine', pages: 300)), closeTo(2.1, 0.001));
      expect(spineThicknessCm(Item(title: 'Pagine', pages: 300), factor: 1.5), closeTo(3.15, 0.001));
      expect(spineThicknessCm(Item(title: 'Misurato', pages: 300, thicknessCm: 4), factor: 1.5), 4);
    });

    test('le misure, il colore e lo stile del ripiano si salvano e si rileggono', () {
      final item = Item.fromMap(
        Item(title: 'Alfa', heightCm: 21.5, thicknessCm: 2.4, spineColor: 0xFFB2312C, coverColor: 0xFF102030).toMap(),
      );
      expect((item.heightCm, item.thicknessCm, item.spineColor, item.coverColor), (21.5, 2.4, 0xFFB2312C, 0xFF102030));
      expect(Item.fromMap(Item(title: 'Beta').toMap()).heightCm, isNull);

      final shelf = Location.fromMap(Location(name: 'R', full: true, align: ShelfAlign.center).toMap());
      expect((shelf.full, shelf.align), (true, ShelfAlign.center));
      final plain = Location(name: 'R');
      expect(plain.toMap().containsKey('full'), isFalse);
      expect(Location.fromMap(plain.toMap()).align, ShelfAlign.left);
    });

    test('su un ripiano normale i libri che non ci stanno restano fuori', () {
      final items = [for (var i = 0; i < 5; i++) Item(title: 'L$i', pages: 300)]; // 2,1 cm l'uno
      final fit = fitShelf(items, 9);
      expect(fit.widthsCm.length, 4);
      expect(fit.hidden, 1);
    });

    test('su un ripiano pieno i dorsi lo riempiono, quelli misurati restano com\'erano', () {
      final items = [Item(title: 'A', pages: 300), Item(title: 'B', pages: 300), Item(title: 'C', thicknessCm: 3)];
      final fit = fitShelf(items, 20, full: true);
      expect(fit.hidden, 0);
      expect(fit.usedCm, closeTo(20 - 2 * shelfSideGapCm, 0.001));
      expect(fit.widthsCm[2], 3);
      expect(fit.widthsCm[0], closeTo(fit.widthsCm[1], 0.001));

      // Anche troppi libri: si stringono tutti e ci stanno.
      final crowded = fitShelf([for (var i = 0; i < 20; i++) Item(title: 'L$i', pages: 300)], 20, full: true);
      expect(crowded.hidden, 0);
      expect(crowded.usedCm, closeTo(20 - 2 * shelfSideGapCm, 0.001));
    });

    test('la taratura impara dai ripiani pieni e ignora quelli poco credibili', () {
      final ten = [for (var i = 0; i < 10; i++) Item(title: 'L$i', pages: 300)]; // stima: 21 cm
      final room = 21 * 1.2 + 2 * shelfSideGapCm;
      expect(thicknessCalibration([]), 1);
      expect(thicknessCalibration([(widthCm: room, items: ten)]), closeTo(1.2, 0.001));
      // Un ripiano di 90 cm con tre libri registrati non conta.
      final few = (widthCm: 90.0, items: ten.take(3).toList());
      expect(countsForCalibration(few), isFalse);
      expect(thicknessCalibration([(widthCm: room, items: ten), few]), closeTo(1.2, 0.001));
    });

    test('la biblioteca usa i ripiani segnati pieni per correggere gli spessori', () async {
      final library = await newLibrary('taratura');
      final (_, shelf) = await bookcaseWithShelf(library, widthCm: 21 * 1.2 + 2 * shelfSideGapCm);
      for (var i = 0; i < 10; i++) {
        await library.placeItem(await library.save(Item(title: 'L$i', pages: 300)), shelf.id, 99);
      }
      expect(library.thicknessFactor, 1);
      await library.saveLocation(shelf..full = true);
      expect(library.thicknessFactor, closeTo(1.2, 0.001));

      // Il segno "pieno" resta dopo il riavvio.
      final reloaded = Library(library.dbForTests);
      await reloaded.load();
      expect(reloaded.thicknessFactor, closeTo(1.2, 0.001));
    });
  });

  group('colore dei dorsi', () {
    test('si prende il colore che occupa più spazio nella copertina', () {
      // Tre quarti rosso, un quarto blu.
      final pixels = Uint8List.fromList([
        for (var i = 0; i < 100; i++) ...(i % 4 == 3 ? [20, 40, 200, 255] : [200, 30, 30, 255]),
      ]);
      final argb = dominantColor(pixels, 10)!;
      final c = Color(argb);
      expect((c.r * 255).round(), 200);
      expect((c.b * 255).round(), lessThan(60));
      expect(dominantColor(Uint8List(0), 0), isNull);
    });

    testWidgets('dal file della copertina al colore', (tester) async {
      final png = img.encodePng(img.Image(width: 60, height: 90)..clear(img.ColorRgb8(40, 120, 80)));
      final argb = (await tester.runAsync(() => extractCoverColor(png)))!;
      expect(argb, isNotNull);
      final c = Color(argb);
      expect(((c.r * 255).round(), (c.g * 255).round(), (c.b * 255).round()), (40, 120, 80));
    });

    test('vince il colore scelto, poi quello della copertina, poi uno di riserva', () {
      final chosen = Item(title: 'A', hasCover: true, coverColor: 0xFF102030, spineColor: 0xFFB2312C);
      expect(spineColorOf(chosen).toARGB32(), 0xFFB2312C);
      final cover = Item(title: 'A', hasCover: true, coverColor: 0xFF102030);
      expect(spineColorOf(cover).toARGB32(), 0xFF102030);
      expect(spineColorOf(Item(title: 'A')), spineColor('A'));
      // Sui dorsi chiari il titolo si scrive scuro.
      expect(spineInkOn(const Color(0xFFF3EFE6)), Palette.ink);
      expect(spineInkOn(const Color(0xFF1E2D54)), Colors.white);
    });

    test('la biblioteca ricava in sottofondo il colore delle copertine che non ce l\'hanno', () async {
      final library = await newLibrary('colori');
      final cover = Uint8List.fromList([1, 2, 3]);
      final old = await library.save(Item(title: 'Vecchio'), cover: cover);
      expect(old.coverColor, isNull);
      library.coverColorOf = (_) async => 0xFF336699;
      // Salvando una copertina nuova il colore arriva subito.
      final fresh = await library.save(Item(title: 'Nuovo'), cover: cover);
      expect(fresh.coverColor, 0xFF336699);
      await library.fillCoverColors();
      expect(library.byId(old.id!)!.coverColor, 0xFF336699);
    });
  });

  testWidgets('nella pagina del ripiano si segna pieno e si sceglie l\'allineamento', (tester) async {
    final library = (await tester.runAsync(() async {
      final library = await newLibrary('stile');
      await library.acceptLegalNotes(legalNotesVersion);
      final (_, shelf) = await bookcaseWithShelf(library);
      await library.placeItem(await library.save(Item(title: 'Alfa', pages: 300)), shelf.id, 1);
      return library;
    }))!;
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.localesTestValue = const [Locale('it', 'IT')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await tester.pumpWidget(KatalogaApp(library: library));
    await tester.tap(find.text('Librerie'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Libreria di prova'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ripiano 1'));
    await tester.pumpAndSettle();

    // Scelto il ripiano, se ne vedono le misure.
    expect(find.text('Ripiano 1: larghezza 30 cm, altezza libera 30 cm'), findsOneWidget);

    final shelf = library.locations.firstWhere((l) => l.shelfKey == 1);
    await tester.tap(find.byTooltip('Al centro'));
    await tester.pumpAndSettle();
    expect(shelf.align, ShelfAlign.center);

    await tester.tap(find.text('Ripiano pieno'));
    await tester.pumpAndSettle();
    expect(shelf.full, isTrue);
    // Un solo libro non può riempire 30 cm: il ripiano non conta per la taratura.
    expect(find.textContaining('non serve alla taratura'), findsOneWidget);
  });

  testWidgets('di una mensola senza niente sopra si dice solo la larghezza', (tester) async {
    final (library, bookcase) = (await tester.runAsync(() async {
      final library = await newLibrary('mensole');
      final bookcase = await library.saveBookcase(
        await library.saveLocation(
          Location(name: 'Mensole di prova', sides: Location.wallShelves(count: 2, widthCm: 60, gapCm: 30)),
        ),
      );
      return (library, bookcase);
    }))!;
    final shelves = library.childrenOf(bookcase.id)
      ..sort((a, b) => library.shelfSpec(b)!.yCm.compareTo(library.shelfSpec(a)!.yCm));
    Future<void> show(int? shelfId) => tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BookcaseView(library: library, bookcase: bookcase, highlightShelfId: shelfId),
        ),
      ),
    );

    // Nessun ripiano scelto: solo le misure del mobile.
    await show(null);
    expect(find.textContaining('larghezza'), findsNothing);
    // La mensola in alto non ha niente sopra: l'altezza non c'è.
    await show(shelves.first.id);
    expect(find.text('${shelves.first.label}: larghezza 60 cm'), findsOneWidget);
    // Quella in basso arriva fino alla mensola sopra.
    await show(shelves.last.id);
    expect(find.text('${shelves.last.label}: larghezza 60 cm, altezza libera 28,2 cm'), findsOneWidget);
  });

  testWidgets('nel ripiano visto da vicino i libri appoggiano sulla mensola', (tester) async {
    // Un libro senza misure (alto come tutti) e uno più basso: nessuno dei
    // due arriva in cima allo spazio dei dorsi, ma entrambi devono toccare
    // il legno sotto, non restare sospesi in alto.
    for (final height in [78.0, 150.0]) {
      for (final draggable in [false, true]) {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: ListView(
                children: [
                  ShelfStrip(
                    height: height,
                    items: [
                      Item(id: 1, title: 'Alfa'),
                      Item(id: 2, title: 'Beta', heightCm: 18),
                    ],
                    onReorder: draggable ? (_, _) {} : null,
                  ),
                ],
              ),
            ),
          ),
        );
        // Il legno del ripiano è la striscia alta 8 in fondo.
        final board = tester.getRect(find.byType(ShelfStrip)).bottom - 8;
        for (final title in ['Alfa', 'Beta']) {
          final spine = tester.getRect(find.byWidgetPredicate((w) => w is Tooltip && w.message == title));
          expect(spine.bottom, moreOrLessEquals(board), reason: '$title, alto $height, trascinabile $draggable');
          expect(spine.height, lessThan(height));
        }
      }
    }
  });

  testWidgets('nel ripiano visto da vicino i libri sono allineati come scelto', (tester) async {
    final books = [Item(id: 1, title: 'Alfa'), Item(id: 2, title: 'Beta')];
    Rect spine(String title) => tester.getRect(find.byWidgetPredicate((w) => w is Tooltip && w.message == title));
    for (final align in ShelfAlign.values) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListView(
              children: [ShelfStrip(height: 150, items: books, align: align, onReorder: (_, _) {})],
            ),
          ),
        ),
      );
      final strip = tester.getRect(find.byType(ShelfStrip));
      final (first, last) = (spine('Alfa'), spine('Beta'));
      // Tra il bordo del ripiano e il primo dorso (con il suo spazio
      // attorno): 4 di bordo e 6 di margine della fila.
      switch (align) {
        case ShelfAlign.left:
          expect(first.left, moreOrLessEquals(strip.left + 10));
        case ShelfAlign.center:
          expect((first.left + last.right) / 2, moreOrLessEquals(strip.center.dx));
        case ShelfAlign.right:
          expect(last.right, moreOrLessEquals(strip.right - 10));
      }
    }
  });
}
