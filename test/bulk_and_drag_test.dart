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

import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kataloga/data/library.dart';
import 'package:kataloga/lookup/book_lookup.dart';
import 'package:kataloga/lookup/online_lookup.dart';
import 'package:kataloga/main.dart';
import 'package:kataloga/models/item.dart';
import 'package:kataloga/models/location.dart';
import 'package:kataloga/ui/bulk_edit.dart';
import 'package:kataloga/ui/legal.dart';
import 'package:kataloga/ui/shelf_strip.dart';
import 'package:material_ui/material_ui.dart';

import 'isbn_lookup_test.dart' show italianIsbn, sbnBrief, sbnFull;
import 'library_test.dart' show newLibrary;

// Tutti i libri di queste prove sono inventati.

/// Una libreria con due ripiani uno sopra l'altro (1 in alto, 2 in basso):
/// sul primo Alfa, Bravo e Charlie, sul secondo Delta ed Echo.
Future<(Library, Location, Location)> twoShelves(String name) async {
  final library = await newLibrary(name);
  await library.acceptLegalNotes(legalNotesVersion);
  final bookcase = await library.saveBookcase(
    await library.saveLocation(
      Location(
        name: 'Libreria di prova',
        sides: [
          BookcaseSide(
            widthCm: 84,
            heightCm: 80,
            shelves: [
              ShelfSpec(key: 1, xCm: 2, yCm: 42, widthCm: 80, heightCm: 34),
              ShelfSpec(key: 2, xCm: 2, yCm: 2, widthCm: 80, heightCm: 34),
            ],
          ),
        ],
      ),
    ),
  );
  final top = library.shelfByKey(bookcase.id!, 1)!, bottom = library.shelfByKey(bookcase.id!, 2)!;
  for (final title in ['Alfa', 'Bravo', 'Charlie']) {
    await library.placeItem(await library.save(Item(title: title, pages: 300)), top.id, 99);
  }
  for (final title in ['Delta', 'Echo']) {
    await library.placeItem(await library.save(Item(title: title, pages: 300)), bottom.id, 99);
  }
  return (library, top, bottom);
}

List<String> titles(Library library, Location shelf) => library.itemsAt(shelf.id!).map((i) => i.title).toList();

Item byTitle(Library library, String title) => library.items.firstWhere((i) => i.title == title);

void main() {
  group('biblioteca', () {
    test('un libro lasciato su un altro ripiano ci va nel punto giusto', () async {
      final (library, top, bottom) = await twoShelves('lascia');
      await library.dropItem(byTitle(library, 'Bravo'), bottom.id!, 1);
      expect(titles(library, top), ['Alfa', 'Charlie']);
      expect(titles(library, bottom), ['Delta', 'Bravo', 'Echo']);
      expect(library.itemsAt(bottom.id!).map((i) => i.shelfPosition), [1, 2, 3]);
      // Sullo stesso ripiano cambia solo posto: Alfa dopo Charlie.
      await library.dropItem(byTitle(library, 'Alfa'), top.id!, 2);
      expect(titles(library, top), ['Charlie', 'Alfa']);
    });

    test('più volumi spostati insieme vanno in fondo, nell\'ordine dato', () async {
      final (library, top, bottom) = await twoShelves('blocco');
      await library.moveAll([byTitle(library, 'Charlie'), byTitle(library, 'Alfa')], bottom.id);
      expect(titles(library, top), ['Bravo']);
      expect(titles(library, bottom), ['Delta', 'Echo', 'Charlie', 'Alfa']);
      expect(library.itemsAt(bottom.id!).map((i) => i.shelfPosition), [1, 2, 3, 4]);

      await library.moveAll([byTitle(library, 'Echo')], null);
      expect(byTitle(library, 'Echo').locationId, isNull);
      expect(byTitle(library, 'Echo').shelfPosition, isNull);

      await library.deleteAll([byTitle(library, 'Echo'), byTitle(library, 'Delta')]);
      expect(library.items.map((i) => i.title), unorderedEquals(['Alfa', 'Bravo', 'Charlie']));

      // Tutto resta dopo il riavvio.
      final reloaded = Library(library.dbForTests);
      await reloaded.load();
      expect(titles(reloaded, bottom), ['Charlie', 'Alfa']);
    });
  });

  group('scegliere più volumi', () {
    testWidgets('si scelgono più libri e si segnano come letti in un colpo', (tester) async {
      final (library, _, _) = (await tester.runAsync(() => twoShelves('letti')))!;
      tester.view.physicalSize = const Size(500, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.localesTestValue = const [Locale('it', 'IT')];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      await tester.pumpWidget(KatalogaApp(library: library));
      await tester.pumpAndSettle();

      // Una pressione lunga comincia la scelta, un tocco aggiunge un altro libro.
      await tester.longPress(find.text('Alfa').last);
      await tester.pumpAndSettle();
      expect(find.text('1 selezionato'), findsOneWidget);
      await tester.tap(find.text('Charlie').last);
      await tester.pumpAndSettle();
      expect(find.text('2 selezionati'), findsOneWidget);

      await tester.tap(find.text('Modifica (2)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Segna come letti'));
      await tester.pumpAndSettle();
      expect(byTitle(library, 'Alfa').read, isTrue);
      expect(byTitle(library, 'Charlie').read, isTrue);
      expect(byTitle(library, 'Bravo').read, isFalse);
      expect(find.text('Fatto: 2 volumi modificati'), findsOneWidget);
      // Finita la modifica si esce dalla scelta.
      expect(find.text('La mia biblioteca'), findsOneWidget);

      // "Seleziona" e "Seleziona tutti" prendono tutto l'elenco.
      await tester.tap(find.text('Seleziona'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Seleziona tutti'));
      await tester.pumpAndSettle();
      expect(find.text('5 selezionati'), findsOneWidget);
      await tester.tap(find.byTooltip('Esci dalla selezione'));
      await tester.pumpAndSettle();
      expect(find.text('La mia biblioteca'), findsOneWidget);
    });

    testWidgets('le misure mancanti si cercano nei cataloghi per tutti i libri scelti', (tester) async {
      addTearDown(() {
        onlineLookup.value = false;
        onlineLookupAsked.value = false;
      });
      final library = (await tester.runAsync(() async {
        final library = await newLibrary('misure');
        await library.setOnlineLookup(true);
        await library.save(Item(title: 'Il giardino delle prove', isbn: italianIsbn));
        await library.save(Item(title: 'Senza codice'));
        return library;
      }))!;
      final lookup = BookLookup(
        client: MockClient((request) async {
          if (request.url.host == 'opac.sbn.it' && request.url.path.endsWith('search.json')) {
            return http.Response(
              jsonEncode({
                'briefRecords': [sbnBrief(italianIsbn)],
              }),
              200,
            );
          }
          if (request.url.host == 'opac.sbn.it') return http.Response(jsonEncode(sbnFull), 200);
          return http.Response('{}', 200);
        }),
      );
      String? message;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async => message = await bulkEdit(context, library, library.items, lookup: lookup),
                child: const Text('via'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('via'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cerca le misure nei cataloghi'));
      await tester.pump();
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
      await tester.pumpAndSettle();
      expect(library.items.firstWhere((i) => i.isbn != null).heightCm, 21);
      expect(message, 'Misure trovate per 1 libro (cercati: 1).');
    });

    testWidgets('con la ricerca online spenta le misure non si cercano', (tester) async {
      final library = (await tester.runAsync(() async {
        final library = await newLibrary('misure-spente');
        // L'utente ha già detto di no alla ricerca online.
        await library.setOnlineLookup(false);
        await library.save(Item(title: 'Il giardino delle prove', isbn: italianIsbn));
        return library;
      }))!;
      var requests = 0;
      final lookup = BookLookup(
        client: MockClient((_) async {
          requests++;
          return http.Response('{}', 200);
        }),
      );
      addTearDown(() => onlineLookupAsked.value = false);
      String? message;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async => message = await bulkEdit(context, library, library.items, lookup: lookup),
                child: const Text('via'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('via'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cerca le misure nei cataloghi'));
      await tester.pumpAndSettle();
      expect(requests, 0);
      expect(message, 'La ricerca online nei cataloghi è spenta (⋮ › Privacy): compila i campi a mano.');
    });
  });

  group('trascinare su un altro ripiano', () {
    Future<void> openTopShelf(WidgetTester tester, Library library) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.localesTestValue = const [Locale('it', 'IT')];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      await tester.pumpWidget(KatalogaApp(library: library));
      await tester.tap(find.text('Scaffali'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Libreria di prova'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ripiano 1'));
      await tester.pumpAndSettle();
    }

    Future<void> drag(WidgetTester tester, Offset from, Offset to) async {
      final mouse = await tester.startGesture(from, kind: PointerDeviceKind.mouse);
      await tester.pump();
      for (var i = 1; i <= 12; i++) {
        await mouse.moveTo(Offset.lerp(from, to, i / 12)!);
        await tester.pump(const Duration(milliseconds: 16));
      }
      await mouse.up();
      await tester.pumpAndSettle();
    }

    testWidgets('dal ripiano visto da vicino al disegno della libreria, e indietro con Annulla', (tester) async {
      final (library, top, bottom) = (await tester.runAsync(() => twoShelves('disegno')))!;
      await openTopShelf(tester, library);

      // Bravo, preso dal ripiano grande, lasciato in fondo al ripiano di sotto nel disegno.
      final strip = find.byType(ShelfStrip);
      final from = tester.getCenter(find.descendant(of: strip, matching: find.text('Bravo')));
      final drawing = find.bySemanticsLabel(RegExp('^Ripiano 2:'));
      final target = tester.getRect(drawing).centerRight - const Offset(4, 0);
      await drag(tester, from, target);
      expect(titles(library, top), ['Alfa', 'Charlie']);
      expect(titles(library, bottom), ['Delta', 'Echo', 'Bravo']);
      expect(find.textContaining('spostato in'), findsOneWidget);

      await tester.tap(find.text('Annulla'));
      await tester.pumpAndSettle();
      expect(titles(library, top), ['Alfa', 'Bravo', 'Charlie']);
      expect(titles(library, bottom), ['Delta', 'Echo']);
    });

    testWidgets('nel disegno della libreria, col mouse, da un ripiano all\'altro', (tester) async {
      final (library, top, bottom) = (await tester.runAsync(() => twoShelves('libreria')))!;
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.localesTestValue = const [Locale('it', 'IT')];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      await tester.pumpWidget(KatalogaApp(library: library));
      await tester.tap(find.text('Scaffali'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Libreria di prova'));
      await tester.pumpAndSettle();

      // Echo, dal ripiano di sotto, all'inizio di quello di sopra.
      final from = tester.getCenter(find.bySemanticsLabel(RegExp('Echo')).last);
      final shelf = tester.getRect(find.bySemanticsLabel(RegExp('^Ripiano 1:')));
      await drag(tester, from, shelf.centerLeft + const Offset(3, 0));
      expect(titles(library, top), ['Echo', 'Alfa', 'Bravo', 'Charlie']);
      expect(titles(library, bottom), ['Delta']);
    });
  });
}
