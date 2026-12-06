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

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kataloga/data/library.dart';
import 'package:kataloga/lookup/book_lookup.dart';
import 'package:kataloga/lookup/isbn.dart';
import 'package:kataloga/lookup/online_lookup.dart';
import 'package:kataloga/models/item.dart';
import 'package:kataloga/ui/cover_search.dart';
import 'package:material_ui/material_ui.dart';

import 'catalog_mock.dart';
import 'isbn_lookup_test.dart' show englishIsbn, italianIsbn, pngCover;
import 'library_test.dart' show newLibrary;

// Tutti i libri di queste prove sono inventati.

/// Un altro ISBN valido, per un libro di cui i cataloghi non hanno la copertina.
final bareIsbn = () {
  const first12 = '978000000003';
  return first12 + ean13CheckDigit(first12);
}();

/// Un catalogo finto, raggiunto dal proxy: Open Library ha la copertina di
/// [italianIsbn], Google Books quella di [englishIsbn], nessuno quella di
/// [bareIsbn]. Annota ogni richiesta in [requests].
MockClient fakeCatalogs(List<Uri> requests, {Future<void> Function()? before}) => catalogMock((request) async {
  requests.add(request.url);
  await before?.call();
  final url = request.url;
  switch (url.path) {
    case '/api/books':
      final keys = url.queryParameters['bibkeys']!;
      if (keys.contains(italianIsbn)) {
        return http.Response(
          jsonEncode({
            'ISBN:$italianIsbn': {
              'title': 'Il giardino delle prove',
              'cover': {'large': 'https://covers.openlibrary.org/b/id/1-L.jpg'},
            },
          }),
          200,
        );
      }
      return http.Response('{}', 200);
    case '/books/v1/volumes':
      if (url.queryParameters['q'] == 'isbn:$englishIsbn') {
        return http.Response(
          jsonEncode({
            'items': [
              {
                'volumeInfo': {
                  'title': 'The Test Garden',
                  'industryIdentifiers': [
                    {'type': 'ISBN_13', 'identifier': englishIsbn},
                  ],
                  'imageLinks': {'thumbnail': 'http://books.google.com/books/content?id=X&printsec=frontcover&img=1&zoom=1'},
                },
              },
            ],
          }),
          200,
        );
      }
      return http.Response('{}', 200);
    case '/cover':
      return http.Response.bytes(pngCover(200, 300), 200);
  }
  return http.Response('', 404);
});

void main() {
  setUp(() => onlineLookup.value = true);
  tearDown(() {
    onlineLookup.value = false;
    onlineLookupAsked.value = false;
  });

  group('ricerca della sola copertina', () {
    test('prima Open Library, Google Books solo se lì non c\'è, mai SBN: tutto dal proxy', () async {
      final requests = <Uri>[];
      final lookup = BookLookup(client: fakeCatalogs(requests));

      final fromOpenLibrary = await lookup.findCover(italianIsbn);
      expect(fromOpenLibrary.found, isTrue);
      expect(requests.map((u) => u.path), ['/api/books', '/cover']);
      expect(requests.last.queryParameters['url'], 'https://covers.openlibrary.org/b/id/1-L.jpg');

      requests.clear();
      final fromGoogle = await lookup.findCover(englishIsbn);
      expect(fromGoogle.found, isTrue);
      expect(requests.map((u) => u.path), ['/api/books', '/books/v1/volumes', '/cover']);
      expect(requests.last.queryParameters['url'], startsWith('https://books.google.com/'));

      requests.clear();
      final none = await lookup.findCover(bareIsbn);
      expect(none.found || none.unreachable || none.offline, isFalse);
      expect(requests.map((u) => u.path), ['/api/books', '/books/v1/volumes']);

      // Ogni richiesta è andata al proxy, e a nessun catalogo direttamente.
      // Ripetendo la ricerca nella stessa sessione non si chiede più niente.
      requests.clear();
      for (final isbn in [italianIsbn, englishIsbn, bareIsbn]) {
        final again = await lookup.findCover(isbn);
        expect(again.cached, isTrue);
      }
      expect(requests, isEmpty);
    });

    test('tutte le richieste vanno al proxy', () async {
      final requests = <Uri>[];
      final lookup = BookLookup(client: fakeCatalogs(requests));
      for (final isbn in [italianIsbn, englishIsbn, bareIsbn]) {
        await lookup.findCover(isbn);
      }
      expect(requests.map((u) => u.host).toSet(), {Uri.parse(catalogBridge).host});
      expect(requests.where((u) => u.path.startsWith('/opacmobilegw')), isEmpty);
    });

    test('se nessun catalogo risponde lo dice, e si potrà riprovare', () async {
      var requests = 0;
      final lookup = BookLookup(
        client: catalogMock((_) async {
          requests++;
          throw http.ClientException('nessuna rete');
        }),
      );
      final r = await lookup.findCover(italianIsbn);
      expect(r.found, isFalse);
      expect(r.offline, isTrue);
      expect(r.unreachable, isTrue);
      // Non si ricorda: la volta dopo si chiede di nuovo.
      final before = requests;
      expect((await lookup.findCover(italianIsbn)).cached, isFalse);
      expect(requests, greaterThan(before));
    });

    test('se risponde solo un catalogo e la copertina non c\'è, si potrà riprovare', () async {
      final lookup = BookLookup(
        client: catalogMock((request) async {
          if (request.url.path == '/books/v1/volumes') return http.Response('', 429);
          return http.Response('{}', 200);
        }),
      );
      final r = await lookup.findCover(bareIsbn);
      expect(r.found, isFalse);
      expect(r.unreachable, isTrue);
      expect(r.offline, isFalse);
    });

    test('con la ricerca online spenta non parte nessuna richiesta', () async {
      onlineLookup.value = false;
      final requests = <Uri>[];
      final r = await BookLookup(client: fakeCatalogs(requests)).findCover(italianIsbn);
      expect(r.disabled, isTrue);
      expect(requests, isEmpty);
    });
  });

  test('le copertine trovate vanno solo ai volumi che non ne hanno', () async {
    final library = await newLibrary('copertine-aggiunte');
    final mine = Uint8List.fromList([1, 2, 3]);
    final withCover = await library.save(Item(title: 'Con copertina', isbn: italianIsbn), cover: mine);
    final without = await library.save(Item(title: 'Senza copertina', isbn: englishIsbn));
    final added = await library.addCovers({
      withCover.id!: Uint8List.fromList([9, 9]),
      without.id!: Uint8List.fromList([7, 7]),
      9999: Uint8List.fromList([5]),
    });
    expect(added, 1);
    expect(await library.cover(withCover.id!), mine);
    expect(await library.cover(without.id!), [7, 7]);
    expect(library.byId(without.id!)!.hasCover, isTrue);
  });

  group('⋮ › Cerca le copertine mancanti', () {
    /// La biblioteca delle prove: tre libri con ISBN senza copertina, uno
    /// con la copertina e uno senza ISBN.
    Future<Library> library(WidgetTester tester, String name, {bool? consent = true}) async =>
        (await tester.runAsync(() async {
          final library = await newLibrary(name);
          if (consent != null) await library.setOnlineLookup(consent);
          await library.save(Item(title: 'Il giardino delle prove', isbn: italianIsbn));
          await library.save(Item(title: 'The Test Garden', isbn: englishIsbn));
          await library.save(Item(title: 'Nessuna copertina', isbn: bareIsbn));
          await library.save(Item(title: 'Già con copertina', isbn: '9780306406157'), cover: Uint8List.fromList([1, 2, 3]));
          await library.save(Item(title: 'Senza codice'));
          return library;
        }))!;

    Future<void> open(WidgetTester tester, Library library, BookLookup lookup) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => findMissingCovers(context, library, lookup: lookup, interval: Duration.zero),
                child: const Text('via'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('via'));
      await tester.pumpAndSettle();
    }

    /// Lascia lavorare la ricerca (rete finta e preparazione delle immagini).
    Future<void> work(WidgetTester tester) async {
      for (var i = 0; i < 6; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
        await tester.pump();
      }
      await tester.pumpAndSettle();
    }

    Item byTitle(Library library, String title) => library.items.firstWhere((i) => i.title == title);

    testWidgets('cerca, mostra le copertine trovate e salva solo quelle tenute', (tester) async {
      final lib = await library(tester, 'copertine');
      final requests = <Uri>[];
      await open(tester, lib, BookLookup(client: fakeCatalogs(requests)));

      expect(find.text('Cercare le copertine mancanti?'), findsOneWidget);
      expect(find.textContaining('3 libri con ISBN non hanno la copertina'), findsOneWidget);
      expect(find.textContaining('Un altro volume senza copertina non ha un ISBN valido'), findsOneWidget);
      expect(find.textContaining('Le copertine che hai già non vengono mai cambiate'), findsOneWidget);
      expect(requests, isEmpty);

      await tester.tap(find.text('Cerca le copertine'));
      await tester.pump();
      await work(tester);

      expect(find.text('2 copertine trovate'), findsOneWidget);
      expect(find.textContaining('Cercati 3 libri su 3.'), findsOneWidget);
      expect(find.textContaining('Per 1 libro i cataloghi non hanno ancora una copertina'), findsOneWidget);
      expect(requests.where((u) => u.path.startsWith('/opacmobilegw')), isEmpty);

      // Una copertina sbagliata si scarta con un tocco.
      await tester.tap(find.text('The Test Garden'));
      await tester.pumpAndSettle();
      expect(find.text('Salva 1 copertina'), findsOneWidget);
      await tester.tap(find.text('Salva 1 copertina'));
      await tester.pump();
      await work(tester);

      expect(find.text('1 copertina salvata.'), findsOneWidget);
      expect(byTitle(lib, 'Il giardino delle prove').hasCover, isTrue);
      expect(byTitle(lib, 'The Test Garden').hasCover, isFalse);
      expect(byTitle(lib, 'Nessuna copertina').hasCover, isFalse);
      final kept = byTitle(lib, 'Già con copertina');
      expect(await tester.runAsync(() => lib.cover(kept.id!)), [1, 2, 3]);
    });

    testWidgets('«Non salvare» non cambia niente', (tester) async {
      final lib = await library(tester, 'copertine-no');
      await open(tester, lib, BookLookup(client: fakeCatalogs([])));
      await tester.tap(find.text('Cerca le copertine'));
      await tester.pump();
      await work(tester);
      await tester.tap(find.text('Non salvare'));
      await tester.pumpAndSettle();
      expect(lib.items.where((i) => i.hasCover), hasLength(1));
    });

    testWidgets('«Interrompi» si ferma dopo il libro in corso', (tester) async {
      final lib = await library(tester, 'copertine-stop');
      final gate = Completer<void>();
      final requests = <Uri>[];
      await open(tester, lib, BookLookup(client: fakeCatalogs(requests, before: () => gate.future)));
      await tester.tap(find.text('Cerca le copertine'));
      await tester.pump();
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump();
      expect(find.text('Cerco le copertine'), findsOneWidget);
      await tester.tap(find.text('Interrompi'));
      await tester.pump();
      expect(find.text('Mi fermo dopo questo libro…'), findsOneWidget);
      gate.complete();
      await work(tester);
      expect(find.textContaining('Cercato 1 libro su 3.'), findsOneWidget);
      expect(requests.map((u) => u.queryParameters['bibkeys']).nonNulls.length, 1);
    });

    testWidgets('senza rete si ferma da sola dopo tre libri', (tester) async {
      final lib = (await tester.runAsync(() async {
        final library = await newLibrary('copertine-offline');
        await library.setOnlineLookup(true);
        for (var n = 0; n < 5; n++) {
          await library.save(Item(title: 'Libro $n', isbn: italianIsbn));
        }
        return library;
      }))!;
      final lookup = BookLookup(client: catalogMock((_) async => throw http.ClientException('nessuna rete')));
      await open(tester, lib, lookup);
      await tester.tap(find.text('Cerca le copertine'));
      await tester.pump();
      await work(tester);
      expect(find.text('Nessuna copertina trovata'), findsOneWidget);
      expect(find.textContaining('Cercati 3 libri su 5.'), findsOneWidget);
      expect(find.textContaining('la rete o il proxy di Katáloga non rispondono'), findsOneWidget);
      expect(find.textContaining('Per 3 libri un catalogo non ha risposto'), findsOneWidget);
    });

    testWidgets('se la ricerca online è stata rifiutata non chiede niente a nessuno', (tester) async {
      final lib = await library(tester, 'copertine-rifiutate', consent: false);
      final requests = <Uri>[];
      await open(tester, lib, BookLookup(client: fakeCatalogs(requests)));
      expect(find.textContaining('La ricerca online nei cataloghi è spenta', findRichText: true), findsOneWidget);
      expect(find.text('Cercare le copertine mancanti?'), findsNothing);
      expect(requests, isEmpty);
    });

    testWidgets('senza una scelta sulla ricerca online, prima chiede il consenso', (tester) async {
      final lib = await library(tester, 'copertine-consenso', consent: null);
      final requests = <Uri>[];
      await open(tester, lib, BookLookup(client: fakeCatalogs(requests)));
      await tester.tap(find.text('Cerca le copertine'));
      await tester.pumpAndSettle();
      expect(find.text('Cercare i dati del libro online?'), findsOneWidget);
      await tester.tap(find.text('No, compilo a mano'));
      await tester.pump();
      await work(tester);
      expect(requests, isEmpty);
      expect(find.text('Cerco le copertine'), findsNothing);
      expect(onlineLookup.value, isFalse);
    });

    testWidgets('se tutti i volumi hanno la copertina lo dice', (tester) async {
      final lib = (await tester.runAsync(() async {
        final library = await newLibrary('copertine-tutte');
        await library.save(Item(title: 'Già con copertina', isbn: italianIsbn), cover: Uint8List.fromList([1]));
        return library;
      }))!;
      await open(tester, lib, BookLookup(client: fakeCatalogs([])));
      expect(find.text('Tutti i volumi hanno già una copertina.'), findsOneWidget);
    });

    testWidgets('senza ISBN spiega come aggiungere la copertina a mano', (tester) async {
      final lib = (await tester.runAsync(() async {
        final library = await newLibrary('copertine-senza-isbn');
        await library.save(Item(title: 'Senza codice'));
        await library.save(Item(title: 'Codice sbagliato', isbn: '1234567890'));
        return library;
      }))!;
      await open(tester, lib, BookLookup(client: fakeCatalogs([])));
      expect(
        find.textContaining('2 volumi non hanno la copertina, ma nessuno ha un ISBN valido', findRichText: true),
        findsOneWidget,
      );
    });
  });
}
