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

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kataloga/data/library.dart';
import 'package:kataloga/lookup/book_lookup.dart';
import 'package:kataloga/lookup/online_lookup.dart';
import 'package:kataloga/main.dart';
import 'package:kataloga/models/duplicate.dart';
import 'package:kataloga/models/item.dart';
import 'package:kataloga/models/location.dart';
import 'package:kataloga/ui/item_detail.dart';
import 'package:kataloga/ui/item_form.dart';
import 'package:material_ui/material_ui.dart';

import 'bulk_and_drag_test.dart' show twoShelves, titles;
import 'isbn_lookup_test.dart' show italianIsbn, sbnBrief, sbnFull;

// Tutti i libri di queste prove sono inventati.

/// Il primo volume di un'opera inventata, con tutti i dati, messo sul
/// ripiano [shelf] tra Alfa e Bravo.
Future<Item> firstVolume(Library library, Location shelf) async {
  final item = await library.save(Item(
    title: 'Storia di prova, vol. 1',
    subtitle: 'Dalle origini',
    authors: ['Mario Rossi'],
    publisher: 'Altro Editore',
    published: '2001',
    isbn: '9788800000017',
    pages: 300,
    language: 'italiano',
    format: 'rilegato',
    series: 'Opere di prova, 1',
    genre: 'storia',
    tags: ['saggi'],
    heightCm: 24,
    thicknessCm: 3,
    spineColor: 0xFF6C1E2A,
    read: true,
    rating: 4,
    notes: 'Regalo di compleanno',
    loanedTo: 'Paolo',
    description: 'Il primo volume.',
  ));
  await library.placeItem(item, shelf.id, 2);
  return item;
}

void main() {
  group('il numero del volume dopo', () {
    test('nel titolo, annunciato da vol., n., tomo e simili', () {
      expect(nextVolume('Storia d\'Italia, vol. 3'), 'Storia d\'Italia, vol. 4');
      expect(nextVolume('Storia d\'Italia. Vol.9'), 'Storia d\'Italia. Vol.10');
      expect(nextVolume('Enciclopedia Volume II'), 'Enciclopedia Volume III');
      expect(nextVolume('Opere, tomo IV'), 'Opere, tomo V');
      expect(nextVolume('Racconti n. 007'), 'Racconti n. 008');
      expect(nextVolume('Racconti n° 12'), 'Racconti n° 13');
      expect(nextVolume('Saga #4'), 'Saga #5');
      expect(nextVolume('The Saga, Book 2'), 'The Saga, Book 3');
      // Se ce ne sono due, cambia l'ultimo: il tomo dentro lo stesso volume.
      expect(nextVolume('Storia, vol. 3, tomo 1'), 'Storia, vol. 3, tomo 2');
    });

    test('un numero che fa parte del titolo resta com\'è', () {
      expect(nextVolume('Fahrenheit 451'), 'Fahrenheit 451');
      expect(nextVolume('1984'), '1984');
      expect(nextVolume('Parte il treno'), 'Parte il treno');
      expect(nextVolume('Il volume di casa'), 'Il volume di casa');
      expect(nextVolume('Sant. 3'), 'Sant. 3');
    });

    test('nella collana conta anche il numero in fondo, come nei cataloghi', () {
      expect(nextInSeries('I Meridiani, 12'), 'I Meridiani, 13');
      expect(nextInSeries('Oscar classici ; 99'), 'Oscar classici ; 100');
      expect(nextInSeries('Biblioteca, vol. 2'), 'Biblioteca, vol. 3');
      expect(nextInSeries('Narratori italiani'), 'Narratori italiani');
    });

    test('il numero di una rivista', () {
      expect(nextIssue('42'), '43');
      expect(nextIssue('2024/5'), '2024/6');
      expect(nextIssue('12-13'), '14');
      expect(nextIssue('Speciale'), 'Speciale');
    });
  });

  group('la copia', () {
    test('tiene i dati in comune e lascia vuoti quelli di ogni volume', () {
      final original = Item(
        id: 7,
        uid: 'abc',
        title: 'Storia di prova, vol. 1',
        subtitle: 'Dalle origini',
        authors: ['Mario Rossi'],
        publisher: 'Altro Editore',
        published: '2001',
        isbn: '9788800000017',
        pages: 300,
        series: 'Opere di prova, 1',
        tags: ['saggi'],
        locationId: 3,
        shelfPosition: 2,
        heightCm: 24,
        thicknessCm: 3,
        read: true,
        rating: 4,
        notes: 'Regalo',
        loanedTo: 'Paolo',
        description: 'Il primo volume.',
        hasCover: true,
        coverColor: 0xFF112233,
        wishlist: true,
      );
      final copy = duplicateOf(original, shelfPosition: 3, spineColor: 0xFF112233);
      expect(copy.id, isNull);
      expect(copy.uid, isNull);
      expect(copy.title, 'Storia di prova, vol. 2');
      expect(copy.subtitle, isNull);
      expect(copy.authors, ['Mario Rossi']);
      expect(copy.publisher, 'Altro Editore');
      expect(copy.published, '2001');
      expect(copy.series, 'Opere di prova, 2');
      expect(copy.tags, ['saggi']);
      expect((copy.locationId, copy.shelfPosition), (3, 3));
      expect((copy.heightCm, copy.thicknessCm), (24, 3));
      expect(copy.spineColor, 0xFF112233);
      expect(copy.wishlist, isTrue);
      expect(copy.isbn, isNull);
      expect(copy.pages, isNull);
      expect(copy.description, isNull);
      expect(copy.notes, isNull);
      expect(copy.loanedTo, isNull);
      expect(copy.read, isFalse);
      expect(copy.rating, isNull);
      expect(copy.hasCover, isFalse);
      expect(copy.coverColor, isNull);
      // Le liste sono nuove: cambiare i tag della copia non tocca l'originale.
      copy.tags.add('altro');
      expect(original.tags, ['saggi']);
    });

    test('di una rivista: il numero dopo, la stessa testata, senza data', () {
      final copy = duplicateOf(Item(
        kind: ItemKind.magazine,
        title: 'Rivista di prova',
        issueNumber: '41',
        issn: '1234-5679',
        published: '2024-03',
        publisher: 'Editore di prova',
      ));
      expect(copy.isMagazine, isTrue);
      expect(copy.title, 'Rivista di prova');
      expect(copy.issueNumber, '42');
      expect(copy.issn, '1234-5679');
      expect(copy.publisher, 'Editore di prova');
      expect(copy.published, isNull);
    });
  });

  group('il modulo della copia', () {
    testWidgets('parte dai dati in comune e l\'ISBN del nuovo volume completa il resto', (tester) async {
      final (library, top, _) = (await tester.runAsync(() => twoShelves('copia-modulo')))!;
      final original = (await tester.runAsync(() => firstVolume(library, top)))!;
      // L'utente ha già dato il consenso alla ricerca online.
      await tester.runAsync(() => library.setOnlineLookup(true));
      addTearDown(() {
        onlineLookup.value = false;
        onlineLookupAsked.value = false;
      });
      final lookup = BookLookup(client: MockClient((request) async {
        if (request.url.host == 'opac.sbn.it' && request.url.path.endsWith('search.json')) {
          return http.Response(jsonEncode({'briefRecords': [sbnBrief(italianIsbn)]}), 200);
        }
        if (request.url.host == 'opac.sbn.it') return http.Response(jsonEncode(sbnFull), 200);
        return http.Response('{}', 200);
      }));
      tester.view.physicalSize = const Size(900, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      Item? saved;
      await tester.pumpWidget(MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => saved = await Navigator.of(context).push(MaterialPageRoute<Item>(
              builder: (_) => ItemForm(library: library, copyOf: original, lookup: lookup),
            )),
            child: const Text('apri'),
          ),
        ),
      ));
      await tester.tap(find.text('apri'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Copia di «Storia di prova, vol. 1»'), findsOneWidget);
      expect(find.text('Storia di prova, vol. 2'), findsOneWidget);
      expect(find.text('Opere di prova, 2'), findsOneWidget);
      expect(find.text('Mario Rossi'), findsOneWidget);
      expect(find.text('Dalle origini'), findsNothing);
      expect(find.widgetWithText(TextFormField, '24'), findsOneWidget);
      // Subito a destra dell'originale, che è il secondo.
      expect(find.widgetWithText(TextFormField, '3'), findsWidgets);
      expect(find.text('Regalo di compleanno'), findsNothing);
      expect(find.text('Il primo volume.'), findsNothing);

      // L'ISBN del nuovo volume: titolo, autori e anno arrivano dal catalogo
      // al posto di quelli copiati; editore, collana e misure restano.
      await tester.enterText(find.widgetWithText(TextFormField, 'ISBN'), italianIsbn);
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
      await tester.pump();
      expect(find.text('Il giardino delle prove'), findsOneWidget);
      expect(find.text('Romanzo breve'), findsOneWidget);
      expect(find.text('Anna Verdi'), findsOneWidget);
      expect(find.text('2019'), findsOneWidget);
      expect(find.text('245'), findsOneWidget);
      expect(find.text('Altro Editore'), findsOneWidget);
      expect(find.text('Opere di prova, 2'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, '24'), findsOneWidget);

      await tester.tap(find.text('Salva'));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pumpAndSettle();
      expect(saved, isNotNull);
      expect(saved!.id, isNot(original.id));
      expect(saved!.uid, isNot(original.uid));
      expect(saved!.isbn, italianIsbn);
      expect(saved!.tags, ['saggi']);
      expect(saved!.spineColor, 0xFF6C1E2A);
      expect(saved!.read, isFalse);
      expect(titles(library, top), ['Alfa', 'Storia di prova, vol. 1', 'Il giardino delle prove', 'Bravo', 'Charlie']);
      // L'originale non è cambiato.
      final first = library.byId(original.id!)!;
      expect(first.title, 'Storia di prova, vol. 1');
      expect(first.isbn, '9788800000017');
      expect(first.notes, 'Regalo di compleanno');
    });
  });

  group('Duplica nella scheda', () {
    testWidgets('si aggiungono di seguito i volumi di una collana', (tester) async {
      final (library, top, _) = (await tester.runAsync(() => twoShelves('copia-scheda')))!;
      await tester.runAsync(() => firstVolume(library, top));
      tester.view.physicalSize = const Size(500, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.localesTestValue = const [Locale('it', 'IT')];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      await tester.pumpWidget(KatalogaApp(library: library));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Storia di prova, vol. 1').last);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('Duplica'), 200,
          scrollable: find.descendant(of: find.byType(ItemDetail), matching: find.byType(Scrollable)).first);
      await tester.tap(find.text('Duplica'));
      await tester.pumpAndSettle();
      expect(find.text('Nuovo libro'), findsOneWidget);
      await tester.tap(find.text('Salva'));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pumpAndSettle();

      // Si vede la scheda della copia, con l'avviso per continuare.
      expect(find.text('Storia di prova, vol. 2'), findsWidgets);
      expect(find.text('«Storia di prova, vol. 2» è in biblioteca'), findsOneWidget);
      await tester.tap(find.text('Duplica ancora'));
      await tester.pumpAndSettle();
      expect(find.text('Storia di prova, vol. 3'), findsOneWidget);
      await tester.tap(find.text('Salva'));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pumpAndSettle();

      expect(titles(library, top), [
        'Alfa',
        'Storia di prova, vol. 1',
        'Storia di prova, vol. 2',
        'Storia di prova, vol. 3',
        'Bravo',
        'Charlie',
      ]);
      expect(library.items.where((i) => i.series == 'Opere di prova, 3'), hasLength(1));

      // Indietro si torna all'elenco, non a una pila di schede.
      await tester.tap(find.byTooltip('Indietro'));
      await tester.pumpAndSettle();
      expect(find.text('La mia biblioteca'), findsOneWidget);
    });
  });
}
