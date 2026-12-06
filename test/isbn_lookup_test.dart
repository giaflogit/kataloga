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
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:image/image.dart' as img;
import 'package:kataloga/data/library.dart';
import 'package:kataloga/lookup/book_lookup.dart';
import 'package:kataloga/lookup/cover_image.dart';
import 'package:kataloga/lookup/isbn.dart';
import 'package:kataloga/lookup/languages.dart';
import 'package:kataloga/lookup/online_lookup.dart';
import 'package:kataloga/models/item.dart';
import 'package:kataloga/ui/add_item.dart';
import 'package:kataloga/ui/item_form.dart';
import 'package:material_ui/material_ui.dart';

import 'catalog_mock.dart';
import 'library_test.dart' show newLibrary;

// Tutti i libri di queste prove sono inventati.

/// Un ISBN italiano valido (prefisso 978-88) con la sua cifra di controllo.
final italianIsbn = () {
  const first12 = '978880000001';
  return first12 + ean13CheckDigit(first12);
}();

/// Un ISBN inglese valido (prefisso 978-0).
final englishIsbn = () {
  const first12 = '978000000002';
  return first12 + ean13CheckDigit(first12);
}();

Uint8List pngCover(int width, int height) =>
    img.encodePng(img.Image(width: width, height: height)..clear(img.ColorRgb8(120, 80, 40)));

Map<String, Object?> sbnBrief(String isbn) => {
      'codiceIdentificativo': r'IT\ICCU\XXX\0000001',
      'isbn': isbn,
      'autorePrincipale': 'Verdi, Anna <1970-    >',
      'titolo': '\u0088Il \u0089giardino delle prove : romanzo breve / Anna Verdi ; con una nota di Luca Neri',
      'pubblicazione': 'Milano : Edizioni Esempio, 2019 (stampa 2020)',
    };

const sbnFull = {
  'descrizioneFisica': 'XII, 245 p. ; 21 cm',
  'linguaPubblicazione': 'ITALIANO',
  'collezione': 'Narratori di prova ; 42',
};

void main() {
  // Le ricerche delle prove partono come se l'utente avesse dato il consenso.
  setUp(() => onlineLookup.value = true);
  tearDown(() {
    onlineLookup.value = false;
    onlineLookupAsked.value = false;
  });

  group('ISBN e ISSN', () {
    test('ISBN-10 e ISBN-13 si convertono e si controllano', () {
      expect(toIsbn13('0-306-40615-2'), '9780306406157');
      expect(toIsbn13('978-0-306-40615-7'), '9780306406157');
      expect(toIsbn13('080442957x'), '9780804429573');
      expect(toIsbn10('9780804429573'), '080442957X');
      expect(toIsbn13('9780306406158'), isNull, reason: 'cifra di controllo sbagliata');
      expect(toIsbn13('9770317847001'), isNull, reason: 'è una rivista');
      expect(sameIsbn('0-306-40615-2', '9780306406157'), isTrue);
      expect(isItalianIsbn(italianIsbn), isTrue);
      expect(isItalianIsbn(englishIsbn), isFalse);
    });

    test('il codice a barre di una rivista dà l\'ISSN', () {
      const first12 = '977031784700';
      final ean = first12 + ean13CheckDigit(first12);
      expect(issnFromEan(ean), '0317-8471');
      expect(BookCode.parse(ean), isA<IssnCode>());
      expect(BookCode.parse(italianIsbn), isA<IsbnCode>());
      expect(BookCode.parse('4006381333931'), isNull, reason: 'un prodotto qualsiasi');
    });

    test('i codici delle lingue diventano nomi italiani', () {
      expect(languageName('it'), 'Italiano');
      expect(languageName('/languages/eng'), 'Inglese');
      expect(languageName('ITALIANO'), 'Italiano');
      expect(languageName('und'), isNull);
      expect(languageName('xyz'), 'XYZ');
    });
  });

  group('lettura dei cataloghi', () {
    test('SBN: titolo, autore, editore, anno, pagine, lingua e collana', () {
      final book = parseSbn(sbnBrief(italianIsbn), sbnFull)!;
      expect(book.title, 'Il giardino delle prove');
      expect(book.subtitle, 'Romanzo breve');
      expect(book.authors, ['Anna Verdi']);
      expect(book.publisher, 'Edizioni Esempio');
      expect(book.year, '2019');
      expect(book.pages, 245);
      expect(book.language, 'Italiano');
      expect(book.series, 'Narratori di prova, 42');
      expect(book.heightCm, 21);
    });

    test('SBN: campi nella forma etichetta e valore, editore sconosciuto', () {
      final book = parseSbn({
        'titolo': 'Quaderno [di appunti] / a cura di Piero Blu',
        'pubblicazione': '[S.l.] : s.n., c2001',
      }, [
        {'label': 'Descrizione fisica', 'value': '2 v. (1200 p. complessive) ; 24x17 cm'},
      ])!;
      expect(book.title, 'Quaderno');
      expect(book.subtitle, isNull);
      expect(book.authors, isEmpty);
      expect(book.publisher, isNull);
      expect(book.year, '2001');
      expect(book.pages, 1200);
      expect(book.heightCm, 24);
    });

    test('Google Books: sceglie la voce con lo stesso ISBN e pulisce la descrizione', () {
      final book = parseGoogle({
        'items': [
          {
            'volumeInfo': {
              'title': 'Un altro libro',
              'industryIdentifiers': [
                {'type': 'ISBN_13', 'identifier': englishIsbn},
              ],
            },
          },
          {
            'volumeInfo': {
              'title': 'Il giardino delle prove',
              'authors': ['Anna Verdi', 'Luca Neri'],
              'publisher': 'Esempio',
              'publishedDate': '2019-03-01',
              'pageCount': 240,
              'language': 'it',
              'dimensions': {'height': '24.00 cm', 'width': '16.00 cm', 'thickness': '2.50 cm'},
              'description': '<p>Una storia <b>inventata</b>.</p><p>Per le prove &amp; basta.</p>',
              'imageLinks': {
                'thumbnail': 'http://books.google.com/books/content?id=x&printsec=frontcover&img=1&zoom=1&edge=curl',
              },
              'industryIdentifiers': [
                {'type': 'ISBN_10', 'identifier': toIsbn10(italianIsbn)},
              ],
            },
          },
        ],
      }, italianIsbn)!;
      expect(book.title, 'Il giardino delle prove');
      expect(book.authors, ['Anna Verdi', 'Luca Neri']);
      expect(book.year, '2019');
      expect(book.pages, 240);
      expect(book.language, 'Italiano');
      expect(book.description, 'Una storia inventata.\nPer le prove & basta.');
      expect(book.coverUrls.single, 'https://books.google.com/books/content?id=x&printsec=frontcover&img=1&zoom=1');
      expect((book.heightCm, book.thicknessCm), (24.0, 2.5));
    });

    test('Google Books: una voce con un ISBN diverso non vale', () {
      expect(
        parseGoogle({
          'items': [
            {
              'volumeInfo': {
                'title': 'Un altro libro',
                'industryIdentifiers': [
                  {'type': 'ISBN_13', 'identifier': englishIsbn},
                ],
              },
            },
          ],
        }, italianIsbn),
        isNull,
      );
    });

    test('Open Library: autori, editore, anno e copertina grande', () {
      final book = parseOpenLibrary({
        'ISBN:$englishIsbn': {
          'title': 'The Garden of Trials',
          'authors': [
            {'name': 'Ann Green', 'url': 'https://openlibrary.org/authors/OL1A'},
          ],
          'publishers': [
            {'name': 'Example Press'},
          ],
          'publish_date': 'March 2001',
          'number_of_pages': 310,
          'cover': {'large': 'https://covers.openlibrary.org/b/id/1-L.jpg'},
        },
      }, englishIsbn)!;
      expect(book.title, 'The Garden of Trials');
      expect(book.authors, ['Ann Green']);
      expect(book.publisher, 'Example Press');
      expect(book.year, '2001');
      expect(book.pages, 310);
      expect(book.coverUrls, ['https://covers.openlibrary.org/b/id/1-L.jpg']);
    });

    test('Open Library: un\'edizione registrata solo con l\'ISBN a 10 cifre', () {
      final book = parseOpenLibrary({
        'ISBN:${toIsbn10(englishIsbn)}': {'title': 'The Garden of Trials'},
      }, englishIsbn)!;
      expect(book.title, 'The Garden of Trials');
    });

    test('SBN: vale solo la scheda con lo stesso ISBN', () {
      // Per un ISBN che non ha, SBN risponde con quello più simile.
      final nearMiss = {
        'numFound': 1,
        'briefRecords': [
          {...sbnBrief('978-88-0000-002-4'), 'titolo': 'Un altro libro dello stesso editore'},
        ],
      };
      expect(toIsbn13('978-88-0000-002-4'), isNotNull, reason: 'un ISBN valido, ma diverso');
      expect(sameIsbn('978-88-0000-002-4', italianIsbn), isFalse);
      expect(matchingSbnRecord(nearMiss, italianIsbn), isNull);

      // Con trattini, insieme ad altri ISBN o in una lista: si trova.
      final hyphenated = '978-88-0000-001-${italianIsbn[12]}';
      for (final field in [
        hyphenated,
        '978-88-0000-002-4 (broch.) ; $hyphenated',
        ['978-88-0000-002-4', hyphenated],
        toIsbn10(italianIsbn)!,
      ]) {
        final json = {
          'briefRecords': [
            {...sbnBrief('978-88-0000-002-4'), 'titolo': 'Un altro libro'},
            {...sbnBrief(italianIsbn), 'isbn': field},
          ],
        };
        expect(matchingSbnRecord(json, italianIsbn)?['isbn'], field, reason: '$field');
      }
      expect(matchingSbnRecord({'numFound': 0}, italianIsbn), isNull);
    });

    test('unione: per i libri italiani vince SBN, gli autori dalla lista più lunga', () {
      final sbn = parseSbn(sbnBrief(italianIsbn), sbnFull)!;
      final google = BookRecord(
        sources: const [CatalogSource.google],
        title: 'Il giardino delle prove. Romanzo breve',
        authors: const ['Anna Verdi', 'Luca Neri'],
        publisher: 'Esempio',
        description: 'Una storia inventata.',
        coverUrls: const ['https://example.org/g.jpg'],
      );
      final merged = mergeRecords({CatalogSource.sbn: sbn, CatalogSource.google: google}, italian: true)!;
      expect(merged.title, 'Il giardino delle prove');
      expect(merged.subtitle, 'Romanzo breve');
      expect(merged.authors, ['Anna Verdi', 'Luca Neri']);
      expect(merged.publisher, 'Edizioni Esempio');
      expect(merged.description, 'Una storia inventata.');
      expect(merged.sources, [CatalogSource.sbn, CatalogSource.google]);

      final foreign = mergeRecords({CatalogSource.sbn: sbn, CatalogSource.google: google}, italian: false)!;
      expect(foreign.title, 'Il giardino delle prove. Romanzo breve');
      expect(foreign.subtitle, isNull);
      expect(foreign.publisher, 'Esempio');
    });
  });

  group('ricerca', () {
    test('mette insieme i cataloghi che rispondono e scarica la copertina, tutto dal proxy', () async {
      final requested = <String>[];
      final lookup = BookLookup(client: catalogMock((request) async {
        requested.add(request.url.host + request.url.path);
        return switch (request.url.path) {
          '/opacmobilegw/search.json' => http.Response(
              jsonEncode({
                'numFound': 1,
                'briefRecords': [sbnBrief(italianIsbn)],
              }),
              200),
          '/opacmobilegw/full.json' => http.Response(jsonEncode(sbnFull), 200),
          '/books/v1/volumes' => http.Response('{"error": {"code": 429}}', 429),
          '/api/books' => http.Response(
              jsonEncode({
                'ISBN:$italianIsbn': {
                  'title': 'Il giardino delle prove',
                  'cover': {'large': 'https://covers.openlibrary.org/b/id/1-L.jpg'},
                },
              }),
              200),
          '/cover' => http.Response.bytes(pngCover(400, 1200), 200),
          _ => http.Response('', 404),
        };
      }));
      final result = await lookup.lookup(italianIsbn);
      expect(result.found, isTrue);
      expect(result.book!.title, 'Il giardino delle prove');
      expect(result.book!.pages, 245);
      expect(result.book!.sources, [CatalogSource.sbn, CatalogSource.openLibrary]);
      expect(result.unreachable, [CatalogSource.google]);
      final cover = img.decodeJpg(result.cover!)!;
      expect(cover.height, coverMaxHeight);
      expect(cover.width, 200);
      // Dal telefono come dal sito, ogni richiesta va al proxy e a nessun
      // altro: i cataloghi non vedono l'indirizzo IP di chi cerca.
      final proxy = Uri.parse(catalogBridge).host;
      expect(requested, contains('$proxy/opacmobilegw/full.json'));
      expect(requested, containsAll(['$proxy/books/v1/volumes', '$proxy/api/books', '$proxy/cover']));
      expect(requested.map((r) => r.split('/').first).toSet(), {proxy});
    });

    test('al proxy la ricerca va nel corpo della richiesta, mai nell\'indirizzo', () async {
      // Cloudflare tiene per il titolare un registro delle richieste al proxy
      // con l'indirizzo chiamato: lì deve esserci solo il catalogo, non il
      // libro cercato.
      final sent = <http.Request>[];
      final lookup = BookLookup(client: MockClient((request) async {
        sent.add(request);
        return switch (request.url.path) {
          '/opacmobilegw/search.json' => http.Response(
              jsonEncode({
                'numFound': 1,
                'briefRecords': [sbnBrief(italianIsbn)],
              }),
              200),
          '/opacmobilegw/full.json' => http.Response(jsonEncode(sbnFull), 200),
          '/api/books' => http.Response(
              jsonEncode({
                'ISBN:$italianIsbn': {
                  'title': 'Il giardino delle prove',
                  'cover': {'large': 'https://covers.openlibrary.org/b/id/1-L.jpg'},
                },
              }),
              200),
          '/cover' => http.Response.bytes(pngCover(400, 1200), 200),
          _ => http.Response('{}', 200),
        };
      }));
      final result = await lookup.lookup(italianIsbn);
      expect(result.cover, isNotNull);
      expect(sent.map((r) => r.url.path).toSet(),
          {'/opacmobilegw/search.json', '/opacmobilegw/full.json', '/books/v1/volumes', '/api/books', '/cover'});
      for (final request in sent) {
        expect(request.method, 'POST', reason: request.url.path);
        expect(request.url.hasQuery, isFalse, reason: request.url.path);
        expect(request.url.toString(), isNot(contains(italianIsbn)));
        expect(request.bodyFields, hasLength(1), reason: request.url.path);
      }
      final bodies = {for (final r in sent) r.url.path: r.bodyFields};
      expect(bodies['/opacmobilegw/search.json'], {'isbn': italianIsbn});
      expect(bodies['/books/v1/volumes'], {'q': 'isbn:$italianIsbn'});
      expect(bodies['/api/books']!['bibkeys'], startsWith('ISBN:$italianIsbn'));
      expect(bodies['/cover'], {'url': 'https://covers.openlibrary.org/b/id/1-L.jpg'});
    });

    test('senza proxy (solo nelle prove) le richieste restano normali GET', () async {
      final sent = <http.Request>[];
      await BookLookup(web: false, bridge: '', client: MockClient((request) async {
        sent.add(request);
        return http.Response('{}', 200);
      })).lookup(englishIsbn);
      expect(sent, isNotEmpty);
      expect(sent.map((r) => r.method).toSet(), {'GET'});
    });

    test('senza rete lo dice, senza un catalogo che conosce il libro no', () async {
      final offline = BookLookup(client: catalogMock((_) async => throw http.ClientException('nessuna rete')));
      final r1 = await offline.lookup(englishIsbn);
      expect(r1.found, isFalse);
      expect(r1.offline, isTrue);

      final unknown = BookLookup(client: catalogMock((request) async {
        if (request.url.host == 'opac.sbn.it') return http.Response('{"numFound": 0, "briefRecords": []}', 200);
        if (request.url.host == 'openlibrary.org') return http.Response('{}', 200);
        return http.Response('{}', 200);
      }));
      final r2 = await unknown.lookup(englishIsbn);
      expect(r2.found, isFalse);
      expect(r2.offline, isFalse);
    });

    test('con la ricerca online spenta non parte nessuna richiesta', () async {
      var requests = 0;
      final lookup = BookLookup(client: catalogMock((_) async {
        requests++;
        return http.Response('{}', 200);
      }));
      onlineLookup.value = false;
      final result = await lookup.lookup(italianIsbn);
      expect(requests, 0);
      expect(result.disabled, isTrue);
      expect(result.found, isFalse);
      // Non è un problema di rete: l'app non dice «sei offline».
      expect(result.offline, isFalse);

      // Riaccesa, si cerca di nuovo (niente risultato «spento» in memoria).
      onlineLookup.value = true;
      expect((await lookup.lookup(italianIsbn)).disabled, isFalse);
      expect(requests, greaterThan(0));
    });

    test('se SBN risponde con un altro libro, non lo prende', () async {
      final lookup = BookLookup(client: catalogMock((request) async {
        if (request.url.path == '/opacmobilegw/search.json') {
          return http.Response(
              jsonEncode({
                'numFound': 1,
                'briefRecords': [sbnBrief('978-88-0000-002-4')],
              }),
              200);
        }
        return http.Response('{}', 200);
      }));
      final result = await lookup.lookup(italianIsbn);
      expect(result.found, isFalse);
      expect(result.unreachable, isEmpty);
    });

    test('Google Books passa dal proxy, e se il proxy non risponde non si chiede direttamente', () async {
      final asked = <Uri>[];
      BookLookup lookupWith({required bool bridgeUp, String bridge = 'https://proxy.example.org'}) => BookLookup(
            web: false,
            bridge: bridge,
            client: catalogMock((request) async {
              if (request.url.path != '/books/v1/volumes') return http.Response('{}', 200);
              asked.add(request.url);
              if (request.url.host == 'proxy.example.org' && !bridgeUp) throw http.ClientException('proxy spento');
              return http.Response(
                  jsonEncode({
                    'items': [
                      {
                        'volumeInfo': {
                          'title': 'Un libro di prova',
                          'industryIdentifiers': [
                            {'type': 'ISBN_13', 'identifier': englishIsbn},
                          ],
                        },
                      },
                    ],
                  }),
                  200);
            }),
          );

      final viaBridge = await lookupWith(bridgeUp: true).lookup(englishIsbn);
      expect(viaBridge.book!.title, 'Un libro di prova');
      // Al proxy va solo la ricerca per ISBN: niente chiave, niente altro.
      expect(asked.single.host, 'proxy.example.org');
      expect(asked.single.queryParameters, {'q': 'isbn:$englishIsbn'});

      asked.clear();
      final bridgeDown = await lookupWith(bridgeUp: false).lookup(englishIsbn);
      expect(bridgeDown.book, isNull);
      expect(bridgeDown.unreachable, [CatalogSource.google], reason: 'si dice che Google Books non ha risposto');
      expect(asked.map((u) => u.host), ['proxy.example.org'], reason: 'Google non deve vedere l\'IP di chi cerca');

      asked.clear();
      await lookupWith(bridgeUp: true, bridge: '').lookup(englishIsbn);
      expect(asked.single.host, 'www.googleapis.com');
      expect(asked.single.queryParameters.containsKey('key'), isFalse);
    });

    test('Open Library passa dal proxy, e se il proxy non risponde non si chiede direttamente', () async {
      final asked = <Uri>[];
      BookLookup lookupWith({required bool proxyUp, String bridge = 'https://proxy.example.org'}) => BookLookup(
            web: false,
            bridge: bridge,
            client: catalogMock((request) async {
              if (request.url.path != '/api/books') return http.Response('{}', 200);
              asked.add(request.url);
              if (request.url.host == 'proxy.example.org' && !proxyUp) throw http.ClientException('proxy spento');
              return http.Response(
                  jsonEncode({
                    'ISBN:$englishIsbn': {'title': 'Un libro di prova'},
                  }),
                  200);
            }),
          );

      final viaProxy = await lookupWith(proxyUp: true).lookup(englishIsbn);
      expect(viaProxy.book!.title, 'Un libro di prova');
      // Al proxy vanno solo i due ISBN: il resto della richiesta lo aggiunge lui.
      expect(asked.single.host, 'proxy.example.org');
      expect(asked.single.queryParameters, {'bibkeys': 'ISBN:$englishIsbn,ISBN:${toIsbn10(englishIsbn)}'});

      asked.clear();
      final proxyDown = await lookupWith(proxyUp: false).lookup(englishIsbn);
      expect(proxyDown.book, isNull);
      expect(proxyDown.unreachable, [CatalogSource.openLibrary]);
      expect(asked.map((u) => u.host), ['proxy.example.org'], reason: 'Open Library non deve vedere l\'IP di chi cerca');

      asked.clear();
      await lookupWith(proxyUp: true, bridge: '').lookup(englishIsbn);
      expect(asked.single.host, 'openlibrary.org');
      expect(asked.single.queryParameters['jscmd'], 'data');
    });

    test('le copertine passano solo dal proxy, dal sito e dal telefono', () async {
      const coverUrl = 'https://covers.openlibrary.org/b/id/1-L.jpg';
      final asked = <Uri>[];
      BookLookup lookupWith({required bool web, bool bridgeGivesCover = true, String bridge = 'https://proxy.example.org'}) =>
          BookLookup(
            web: web,
            bridge: bridge,
            client: catalogMock((request) async {
              final url = request.url;
              if (url.path == '/api/books') {
                return http.Response(
                    jsonEncode({
                      'ISBN:$englishIsbn': {
                        'title': 'Un libro di prova',
                        'cover': {'large': coverUrl},
                      },
                    }),
                    200);
              }
              if (url.path == '/cover' || url.host == 'covers.openlibrary.org') {
                asked.add(url);
                if (url.path == '/cover' && !bridgeGivesCover) return http.Response('', 502);
                return http.Response.bytes(pngCover(200, 300), 200);
              }
              return http.Response('{}', 200);
            }),
          );

      final site = await lookupWith(web: true).lookup(englishIsbn);
      expect(site.cover, isNotNull);
      expect(asked.single.host, 'proxy.example.org');
      expect(asked.single.queryParameters, {'url': coverUrl});

      asked.clear();
      final bridgeDown = await lookupWith(web: true, bridgeGivesCover: false).lookup(englishIsbn);
      expect(bridgeDown.book!.title, 'Un libro di prova');
      expect(bridgeDown.cover, isNull);
      expect(asked.map((u) => u.host), ['proxy.example.org'], reason: 'niente copertina diretta dal sito');

      asked.clear();
      final phone = await lookupWith(web: false).lookup(englishIsbn);
      expect(phone.cover, isNotNull);
      expect(asked.single.host, 'proxy.example.org');
      expect(asked.single.queryParameters, {'url': coverUrl});

      asked.clear();
      final phoneProxyDown = await lookupWith(web: false, bridgeGivesCover: false).lookup(englishIsbn);
      expect(phoneProxyDown.cover, isNull);
      expect(asked.map((u) => u.host), ['proxy.example.org'], reason: 'niente copertina diretta dal telefono');

      // Senza proxy (solo nei test) si scarica direttamente.
      asked.clear();
      await lookupWith(web: false, bridge: '').lookup(englishIsbn);
      expect(asked.single.toString(), coverUrl);
    });

    test('spegnendo la ricerca online mentre cerca, non parte più nessuna richiesta', () async {
      final asked = <String>[];
      final lookup = BookLookup(
        web: false,
        bridge: 'https://proxy.example.org',
        client: catalogMock((request) async {
          asked.add(request.url.path);
          if (request.url.path == '/api/books') {
            // Proprio mentre arriva la risposta, l'utente spegne la ricerca.
            onlineLookup.value = false;
            return http.Response(
                jsonEncode({
                  'ISBN:$englishIsbn': {
                    'title': 'Un libro di prova',
                    'cover': {'large': 'https://covers.openlibrary.org/b/id/1-L.jpg'},
                  },
                }),
                200);
          }
          if (request.url.path == '/cover') return http.Response.bytes(pngCover(200, 300), 200);
          return http.Response('{}', 200);
        }),
      );
      final result = await lookup.lookup(englishIsbn);
      expect(asked, isNot(contains('/cover')), reason: 'la copertina non si scarica più');
      expect(result.disabled, isTrue);
      expect(result.found, isFalse, reason: 'quello che era arrivato non si usa');

      // Riaccesa, si cerca di nuovo: il risultato interrotto non è stato ricordato.
      onlineLookup.value = true;
      asked.clear();
      await lookup.lookup(englishIsbn);
      expect(asked, contains('/api/books'));
    });

    test('SBN passa dal proxy, dal sito e dal telefono; dal sito senza proxy non si cerca', () async {
      expect(BookLookup(web: false, bridge: '').sbn, Uri.https('opac.sbn.it'));
      expect(BookLookup(web: false, bridge: 'https://proxy.example.org').sbn, Uri.parse('https://proxy.example.org'));
      expect(BookLookup(web: true, bridge: '').sbn, isNull);
      expect(BookLookup(web: true, bridge: 'https://proxy.example.org').sbn, Uri.parse('https://proxy.example.org'));

      final requested = <Uri>[];
      final lookup = BookLookup(
        web: true,
        bridge: 'https://proxy.example.org',
        client: catalogMock((request) async {
          requested.add(request.url);
          return switch (request.url.path) {
            '/opacmobilegw/search.json' => http.Response(jsonEncode({'briefRecords': [sbnBrief(italianIsbn)]}), 200),
            '/opacmobilegw/full.json' => http.Response(jsonEncode(sbnFull), 200),
            _ => http.Response('{}', 200),
          };
        }),
      );
      final result = await lookup.lookup(italianIsbn);
      expect(result.book!.title, 'Il giardino delle prove');
      expect(result.book!.pages, 245);
      expect(requested.where((u) => u.path.startsWith('/opacmobilegw')).map((u) => u.host).toSet(),
          {'proxy.example.org'});
      expect(requested.any((u) => u.host == 'opac.sbn.it'), isFalse);
      expect(requested.firstWhere((u) => u.path.endsWith('search.json')).queryParameters, {'isbn': italianIsbn});

      // Senza SBN, se gli altri due non rispondono si è davvero senza rete.
      final noSbn = LookupResult(
        isbn: englishIsbn,
        searched: const [CatalogSource.google, CatalogSource.openLibrary],
        unreachable: const [CatalogSource.google, CatalogSource.openLibrary],
      );
      expect(noSbn.offline, isTrue);
    });

    test('l\'intestazione con il nome dell\'app passa davvero dalla rete del telefono', () async {
      // Con "Katáloga" (accento) dart:io rifiutava la richiesta prima di
      // spedirla: sull'app Android nessun catalogo rispondeva.
      final seen = <String?>[];
      final lookup = BookLookup(client: catalogMock((request) async {
        seen.add(request.headers['User-Agent']);
        return http.Response('{}', 200);
      }));
      await lookup.lookup(englishIsbn);
      expect(seen, everyElement(catalogUserAgent));

      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      server.listen((request) {
        request.response
          ..write(request.headers.value('user-agent'))
          ..close();
      });
      // Il vero HttpClient di dart:io, non quello finto delle prove di Flutter.
      final response = await HttpOverrides.runWithHttpOverrides(() async {
        final client = http.Client();
        try {
          return await client.get(Uri.http('127.0.0.1:${server.port}', '/'), headers: {'User-Agent': catalogUserAgent});
        } finally {
          client.close();
        }
      }, _RealHttp());
      expect(response.body, catalogUserAgent);
    });

    test('le immagini piccole restano come sono, i segnaposto si scartano', () async {
      expect(await prepareCover(pngCover(1, 1)), isNull);
      expect(await prepareCover(Uint8List.fromList(utf8.encode('non è un\'immagine'))), isNull);
      final small = img.decodeJpg((await prepareCover(pngCover(120, 180)))!)!;
      expect(small.height, 180);
    });
  });

  group('modulo', () {
    testWidgets('scrivendo un ISBN in un libro nuovo i campi si compilano da soli', (tester) async {
      final library = await tester.runAsync(() => newLibrary('isbn-form'));
      await tester.runAsync(() => library!.setOnlineLookup(true));
      await tester.runAsync(() => library!.save(Item(title: 'Il giardino delle prove', isbn: italianIsbn)));
      final lookup = BookLookup(client: catalogMock((request) async {
        if (request.url.path == '/opacmobilegw/search.json') {
          return http.Response(jsonEncode({'briefRecords': [sbnBrief(italianIsbn)]}), 200);
        }
        if (request.url.path == '/opacmobilegw/full.json') return http.Response(jsonEncode(sbnFull), 200);
        return http.Response('{}', 200);
      }));
      // Abbastanza alto da mostrare tutti i campi del modulo.
      tester.view.physicalSize = const Size(900, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(home: ItemForm(library: library!, lookup: lookup)));
      await tester.enterText(find.widgetWithText(TextFormField, 'ISBN'), italianIsbn);
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
      await tester.pump();
      expect(find.text('Il giardino delle prove'), findsOneWidget);
      expect(find.text('Anna Verdi'), findsOneWidget);
      expect(find.text('Edizioni Esempio'), findsOneWidget);
      expect(find.text('245'), findsOneWidget);
      expect(find.text('Narratori di prova, 42'), findsOneWidget);
      // L'altezza della descrizione fisica ("; 21 cm") va nel suo campo.
      expect(find.widgetWithText(TextFormField, '21'), findsOneWidget);
      expect(find.textContaining('Dati trovati su catalogo SBN'), findsOneWidget);
      expect(find.textContaining('Hai già questo libro'), findsOneWidget);
    });

    testWidgets('un ISBN con una cifra sbagliata viene segnalato e non cercato', (tester) async {
      final library = await tester.runAsync(() => newLibrary('isbn-errato'));
      var requests = 0;
      final lookup = BookLookup(client: catalogMock((_) async {
        requests++;
        return http.Response('{}', 200);
      }));
      await tester.pumpWidget(MaterialApp(home: ItemForm(library: library!, lookup: lookup)));
      await tester.enterText(find.widgetWithText(TextFormField, 'ISBN'), '978-88-00-00001-8');
      await tester.pump();
      expect(find.text('Codice non valido: controlla le cifre'), findsOneWidget);
      expect(requests, 0);
    });

    testWidgets('se un catalogo non risponde lo dice, e si può riprovare', (tester) async {
      final library = await tester.runAsync(() => newLibrary('isbn-parziale'));
      await tester.runAsync(() => library!.setOnlineLookup(true));
      var googleUp = false;
      final lookup = BookLookup(bridge: '', client: catalogMock((request) async {
        if (request.url.host != 'www.googleapis.com') return http.Response('{}', 200);
        if (!googleUp) return http.Response('', 503);
        return http.Response(
            jsonEncode({
              'items': [
                {
                  'volumeInfo': {
                    'title': 'The Garden of Trials',
                    'industryIdentifiers': [
                      {'type': 'ISBN_13', 'identifier': englishIsbn},
                    ],
                  },
                },
              ],
            }),
            200);
      }));
      tester.view.physicalSize = const Size(900, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(home: ItemForm(library: library!, lookup: lookup)));
      await tester.enterText(find.widgetWithText(TextFormField, 'ISBN'), englishIsbn);
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
      await tester.pump();
      expect(find.textContaining('Non ha risposto: Google Books.'), findsOneWidget);

      googleUp = true;
      await tester.tap(find.widgetWithText(TextButton, 'Riprova'));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
      await tester.pump();
      expect(find.text('The Garden of Trials'), findsOneWidget);
      expect(find.textContaining('Dati trovati su Google Books'), findsOneWidget);
    });

    testWidgets('dal sito SBN non si cerca, e per un libro italiano non trovato lo dice', (tester) async {
      final library = await tester.runAsync(() => newLibrary('isbn-sito'));
      await tester.runAsync(() => library!.setOnlineLookup(true));
      final hosts = <String>{};
      final lookup = BookLookup(
        web: true,
        bridge: '',
        client: catalogMock((request) async {
          hosts.add(request.url.host);
          return http.Response('{}', 200);
        }),
      );
      tester.view.physicalSize = const Size(900, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(home: ItemForm(library: library!, lookup: lookup)));
      await tester.enterText(find.widgetWithText(TextFormField, 'ISBN'), italianIsbn);
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
      await tester.pump();
      expect(hosts, isNot(contains('opac.sbn.it')));
      expect(find.textContaining('Questo ISBN non è nei cataloghi online'), findsOneWidget);
      expect(find.textContaining("l'app Android cerca anche lì"), findsOneWidget);

      // Per un libro straniero SBN conta poco: niente avviso.
      await tester.enterText(find.widgetWithText(TextFormField, 'ISBN'), englishIsbn);
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
      await tester.pump();
      expect(find.textContaining("l'app Android cerca anche lì"), findsNothing);
    });

    testWidgets('con la ricerca online spenta il modulo lo dice e non cerca', (tester) async {
      final library = await tester.runAsync(() => newLibrary('isbn-spenta'));
      // L'utente ha già detto di no: niente domanda, niente ricerca.
      await tester.runAsync(() => library!.setOnlineLookup(false));
      var requests = 0;
      final lookup = BookLookup(client: catalogMock((_) async {
        requests++;
        return http.Response('{}', 200);
      }));
      tester.view.physicalSize = const Size(900, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(home: ItemForm(library: library!, lookup: lookup)));
      await tester.enterText(find.widgetWithText(TextFormField, 'ISBN'), italianIsbn);
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
      await tester.pump();
      expect(requests, 0);
      expect(find.textContaining('La ricerca online nei cataloghi è spenta'), findsOneWidget);
      expect(find.textContaining('Non riesco a raggiungere i cataloghi'), findsNothing);
      expect(find.text('Cercare i dati del libro online?'), findsNothing);
    });

    Future<(Library, BookLookup, List<Uri>)> consentForm(WidgetTester tester, String name) async {
      final library = (await tester.runAsync(() => newLibrary(name)))!;
      final requests = <Uri>[];
      final lookup = BookLookup(client: catalogMock((request) async {
        requests.add(request.url);
        if (request.url.path == '/opacmobilegw/search.json') {
          return http.Response(jsonEncode({'briefRecords': [sbnBrief(italianIsbn)]}), 200);
        }
        if (request.url.path == '/opacmobilegw/full.json') return http.Response(jsonEncode(sbnFull), 200);
        return http.Response('{}', 200);
      }));
      tester.view.physicalSize = const Size(900, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(home: ItemForm(library: library, lookup: lookup)));
      await tester.enterText(find.widgetWithText(TextFormField, 'ISBN'), italianIsbn);
      await tester.pump();
      return (library, lookup, requests);
    }

    testWidgets('alla prima ricerca si chiede il consenso; con un sì la ricerca parte', (tester) async {
      final (library, _, requests) = await consentForm(tester, 'consenso-si');
      expect(find.text('Cercare i dati del libro online?'), findsOneWidget);
      expect(requests, isEmpty);
      // Le due risposte hanno lo stesso aspetto.
      expect(find.widgetWithText(TextButton, 'No, compilo a mano'), findsOneWidget);
      expect(find.widgetWithText(TextButton, 'Attiva la ricerca online'), findsOneWidget);
      // Subito sopra i pulsanti si dice che premere «Attiva» vale come consenso.
      expect(
        find.text("Premendo «Attiva la ricerca online» acconsenti al trattamento dei dati descritto nell'informativa privacy."),
        findsOneWidget,
      );

      await tester.runAsync(() async {
        await tester.tap(find.text('Attiva la ricerca online'));
        await Future<void>.delayed(const Duration(milliseconds: 200));
      });
      await tester.pump();
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
      await tester.pump();
      expect(onlineLookup.value, isTrue);
      expect(library.onlineLookupConsent!.via, 'dialog');
      expect(requests, isNotEmpty);
      expect(find.text('Anna Verdi'), findsOneWidget);
    });

    testWidgets('con un no la ricerca non parte e non si richiede più', (tester) async {
      final (library, _, requests) = await consentForm(tester, 'consenso-no');
      await tester.runAsync(() async {
        await tester.tap(find.text('No, compilo a mano'));
        await Future<void>.delayed(const Duration(milliseconds: 200));
      });
      await tester.pump();
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
      await tester.pump();
      expect(onlineLookup.value, isFalse);
      expect(library.onlineLookupConsent!.granted, isFalse);
      expect(requests, isEmpty);
      expect(find.textContaining('La ricerca online nei cataloghi è spenta'), findsOneWidget);

      // Un altro ISBN: nessuna nuova domanda.
      await tester.enterText(find.widgetWithText(TextFormField, 'ISBN'), englishIsbn);
      await tester.pump();
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump();
      expect(find.text('Cercare i dati del libro online?'), findsNothing);
      expect(requests, isEmpty);
    });

    testWidgets('chiudendo la domanda senza scegliere non si salva niente', (tester) async {
      final (library, _, requests) = await consentForm(tester, 'consenso-chiusa');
      await tester.tapAt(const Offset(5, 5));
      await tester.pump();
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump();
      expect(find.text('Cercare i dati del libro online?'), findsNothing);
      expect(library.onlineLookupConsent, isNull);
      expect(onlineLookupAsked.value, isFalse);
      expect(requests, isEmpty);
    });

    test('il codice di una rivista riprende la testata da un numero già in biblioteca', () async {
      final library = await newLibrary('rivista');
      await library.save(Item(kind: ItemKind.magazine, title: 'Rivista di prova', issn: '0317-8471', publisher: 'Esempio'));
      final draft = draftFromCode(library, const IssnCode('0317-8471'));
      expect(draft.kind, ItemKind.magazine);
      expect(draft.title, 'Rivista di prova');
      expect(draft.publisher, 'Esempio');
    });
  });
}

class _RealHttp extends HttpOverrides {}
