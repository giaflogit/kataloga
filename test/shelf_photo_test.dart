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

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kataloga/data/library.dart';
import 'package:kataloga/main.dart';
import 'package:kataloga/models/item.dart';
import 'package:kataloga/models/location.dart';
import 'package:kataloga/models/volume_match.dart';
import 'package:kataloga/ui/legal.dart';
import 'package:kataloga/ui/shelf_photo.dart';
import 'package:material_ui/material_ui.dart';

import 'library_test.dart' show newLibrary;

Item book(String title, [String? author, String? publisher, String? isbn]) =>
    Item(title: title, authors: [?author], publisher: publisher, isbn: isbn);

void main() {
  group('riconosce i libri di una foto (tutti inventati)', () {
    final library = [
      book('Il faro di carta', 'Giulia Marin', 'Molo'),
      Item(title: 'Vento di terra', subtitle: 'Una storia di famiglia', authors: ['Dario Volpi'], publisher: 'Molo'),
      book('Onde', 'Nino Serra', 'Alga'),
      book('Storia delle maree. Volume 1', 'Lia Conti'),
      book('Storia delle maree. Volume 2', 'Lia Conti'),
      book('Isole', 'Nino Serra', 'Alga', '9788804567899'),
      book('Isole', 'Nino Serra', 'Molo'),
      book('Isole lontane', 'Piero Alba'),
      book('Il giardino d\'inverno', 'Giulia Marin'),
      book('Racconti', 'Giulia Marin'),
      book('Racconti', 'Piero Alba'),
    ];
    (PhotoMatchKind, String?) one(Item seen) {
      final m = matchPhoto([seen], library).single;
      return (m.kind, m.item == null ? null : '${m.item!.title}/${m.item!.publisher ?? m.item!.authorsLabel}');
    }

    test('titolo esatto, senza articolo, con errori di lettura o senza sottotitolo', () {
      const sure = PhotoMatchKind.sure;
      expect(one(book('Il faro di carta', 'Giulia Marin')), (sure, 'Il faro di carta/Molo'));
      expect(one(book('FARO DI CARTA', 'G. Marin')), (sure, 'Il faro di carta/Molo'));
      expect(one(book('Il faro di carfa', 'Marin')), (sure, 'Il faro di carta/Molo'));
      expect(one(book('Vento di terra: una storia di famiglia', 'Volpi')), (sure, 'Vento di terra/Molo'));
      expect(one(book('Vento di terra', 'Dario Volpi')), (sure, 'Vento di terra/Molo'));
      expect(one(book('Il giardino d’inverno')), (sure, 'Il giardino d\'inverno/Giulia Marin'));
      expect(one(book('Storia delle maree vol. 2', 'Conti')), (sure, 'Storia delle maree. Volume 2/Lia Conti'));
    });

    test('quando non è sicuro lo dice', () {
      const unsure = PhotoMatchKind.unsure;
      expect(one(book('Racconti')).$1, unsure, reason: 'due libri con lo stesso titolo');
      expect(one(book('Il faro di carta', 'Piero Alba')).$1, unsure, reason: 'un altro autore');
      expect(one(book('Storia delle maree', 'Lia Conti')).$1, unsure, reason: 'quale volume?');
      expect(matchPhoto([book('Racconti')], library).single.candidates, hasLength(2));
      final wished = Item(title: 'Coralli', authors: ['Lia Conti'], wishlist: true);
      expect(matchPhoto([book('Coralli', 'Lia Conti')], [wished]).single.kind, unsure, reason: 'non risultava in casa');
    });

    test('due copie: ISBN ed editore le distinguono, e ogni volume si usa una volta', () {
      expect(one(book('Isole', 'Nino Serra', null, '978-88-04-56789-9')), (PhotoMatchKind.sure, 'Isole/Alga'));
      expect(one(book('Isole', 'Nino Serra', 'Edizioni Molo')), (PhotoMatchKind.sure, 'Isole/Molo'));
      final both = matchPhoto([book('Isole', 'Nino Serra'), book('Isole', 'Nino Serra')], library);
      expect({for (final m in both) m.item}, hasLength(2));
      final three = matchPhoto([for (var i = 0; i < 3; i++) book('Onde', 'Nino Serra')], library);
      expect([for (final m in three) m.kind].where((k) => k == PhotoMatchKind.missing), hasLength(2));
    });

    test('un libro che non c\'è non diventa un altro', () {
      for (final b in [
        book('Le barche', 'Giulia Marin'),
        book('Terra', 'Anna Riva'),
        book('Il faro', 'Anna Riva'),
        book('Storia del pane', 'Anna Riva'),
        book('Un'),
      ]) {
        expect(one(b).$1, isNot(PhotoMatchKind.sure), reason: b.title);
      }
      expect(one(book('Le barche', 'Giulia Marin')).$1, PhotoMatchKind.missing);
      expect(one(book('Storia del pane', 'Anna Riva')).$1, PhotoMatchKind.missing);
    });

    test('è veloce anche con una biblioteca grande', () {
      const words = ['mare', 'vento', 'casa', 'notte', 'strada', 'fiume', 'isola', 'giorno', 'porta', 'luce', 'pane', 'neve'];
      String title(int n) => '${words[n % 12]} ${words[n ~/ 12 % 12]} ${words[n ~/ 144 % 12]} ${n ~/ 1728}';
      final many = [for (var n = 0; n < 5000; n++) book(title(n), 'Autore Numero$n')];
      final watch = Stopwatch()..start();
      final found = matchPhoto([for (var n = 0; n < 60; n++) book(title(n * 71), 'Numero${n * 71}')], many);
      expect(watch.elapsedMilliseconds, lessThan(5000));
      expect([for (final m in found) m.item?.authors.single], [for (var n = 0; n < 60; n++) 'Autore Numero${n * 71}']);
    });
  });

  test('riconosce i volumi già in biblioteca di un elenco importato', () {
    final known = KnownVolumes([book('Onde', 'Nino Serra', null, '9788804567899'), book('Isole', 'Lia Conti')]);
    expect(known.find(book('Altro titolo', null, null, '8804567899'))?.title, 'Onde');
    expect(known.find(book('ONDE', 'Serra, Nino'))?.title, 'Onde');
    expect(known.find(book('Onde', 'Nino Serra', null, '9788804567820')), isNull, reason: 'un\'altra edizione');
    expect(known.find(book('Isole', 'Piero Alba')), isNull);
    expect(known.find(book('Isole'))?.title, 'Isole');
  });

  test('sistemare i libri cambia solo il posto, e si può annullare', () async {
    final library = await newLibrary('sistema');
    final a = await library.saveLocation(Location(name: 'Ripiano 1'));
    final b = await library.saveLocation(Location(name: 'Ripiano 2'));
    final one = await library.save(Item(title: 'Uno', locationId: a.id, shelfPosition: 1, notes: 'mia'));
    await library.save(Item(title: 'Due', locationId: a.id, shelfPosition: 2));
    final three = await library.save(Item(title: 'Tre', locationId: b.id, shelfPosition: 1));
    final four = await library.save(Item(title: 'Quattro', ownership: ItemStatus.gone, goneTo: 'Lia'));
    List<Object?> state() => [for (final i in library.items) i.toMap()];
    final before = state();
    final done = await library.arrange({
      a.id!: [three, four, one, Item(title: 'Nuovo')],
    });
    expect([for (final i in library.itemsAt(a.id!)) i.title], ['Tre', 'Quattro', 'Uno', 'Nuovo', 'Due']);
    expect([for (final i in library.itemsAt(a.id!)) i.shelfPosition], [1, 2, 3, 4, 5]);
    expect(library.itemsAt(a.id!)[1].status, ItemStatus.have);
    expect(library.itemsAt(a.id!)[2].notes, 'mia');
    await library.undoArrange(done);
    expect(state(), before);
  });

  test('in un mobile a colonne si scende nella stessa colonna', () async {
    final library = await newLibrary('colonne');
    final furniture = await library.saveBookcase(
      Location(
        name: 'Libreria',
        sides: [
          BookcaseSide(
            widthCm: 160,
            heightCm: 100,
            shelves: [
              for (final (n, x) in [(0, 2.0), (1, 81.0)])
                for (var row = 0; row < 3; row++)
                  ShelfSpec(key: n * 3 + row + 1, xCm: x, yCm: 70.0 - row * 30, widthCm: 76, heightCm: 25),
            ],
          ),
        ],
      ),
    );
    final all = library.shelvesInOrder(furniture);
    List<int> keysDown(int index) => [for (final l in library.shelvesDown(all[index])) l.shelfKey!];
    expect([for (final l in all) l.shelfKey], [1, 4, 2, 5, 3, 6]);
    expect(keysDown(0), [1, 2, 3]);
    expect(keysDown(1), [4, 5, 6]);
    expect(keysDown(3), [5, 6]);
    final box = await library.saveLocation(Location(name: 'Scatola'));
    expect(library.shelvesDown(box), [box]);
  });

  // --------------------------------------------------------------- schermate

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
      await tester.pumpAndSettle();
    }
  }

  Future<(Library, Location, Location)> openApp(WidgetTester tester, String name) async {
    tester.platformDispatcher.localesTestValue = const [Locale('it', 'IT')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    tester.view.physicalSize = const Size(620, 1500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final result = (await tester.runAsync(() async {
      final library = await newLibrary('foto-$name');
      await library.acceptLegalNotes(legalNotesVersion);
      final room = await library.saveLocation(Location(name: 'Studio'));
      final furniture = await library.saveBookcase(
        Location(
          name: 'Libreria nera',
          parentId: room.id,
          sides: [
            BookcaseSide(
              widthCm: 80,
              heightCm: 100,
              shelves: [
                ShelfSpec(key: 1, xCm: 2, yCm: 60, widthCm: 76, heightCm: 30),
                ShelfSpec(key: 2, xCm: 2, yCm: 10, widthCm: 76, heightCm: 30),
              ],
            ),
          ],
        ),
      );
      final shelves = library.shelvesInOrder(furniture);
      await library.save(Item(title: 'Il faro di carta', authors: ['Giulia Marin']));
      await library.save(Item(title: 'Vento di terra', authors: ['Dario Volpi'], locationId: room.id));
      await library.save(Item(title: 'Racconti', authors: ['Giulia Marin']));
      await library.save(Item(title: 'Racconti', authors: ['Piero Alba']));
      await library.save(Item(title: 'Onde', authors: ['Nino Serra'], locationId: shelves[0].id, shelfPosition: 1));
      await library.markBackedUp();
      return (library, shelves[0], shelves[1]);
    }))!;
    await tester.pumpWidget(KatalogaApp(library: result.$1));
    await tester.pumpAndSettle();
    return result;
  }

  Future<void> paste(WidgetTester tester, String text) async {
    await tester.tap(find.text('Incolla un elenco'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, text);
    await tester.tap(find.text('Continua'));
    await tester.pumpAndSettle();
  }

  testWidgets('dal menu: richiesta da copiare, elenco incollato, libri sui ripiani', (tester) async {
    final (library, top, bottom) = await openApp(tester, 'menu');
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') copied = (call.arguments as Map)['text'] as String;
      return null;
    });
    await tester.tap(find.byTooltip('Altro'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sistema i libri da una foto'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Katáloga non la riceve e non la invia'), findsOneWidget);
    await tester.tap(find.text('Copia la richiesta'));
    await tester.pumpAndSettle();
    expect(copied, contains('ripiano,posizione,titolo,autore,editore,collana,isbn,affidabilita_isbn,note'));

    await paste(
      tester,
      'ripiano,posizione,titolo,autore,isbn,affidabilita_isbn\n'
      '1,2,"Vento di terra","Dario Volpi",,\n'
      '1,1,"Il faro di carta","Giulia Marin",,\n'
      '2,1,"Racconti",,,\n'
      '2,2,"Le barche","Anna Riva",9788804567899,Da verificare\n',
    );
    expect(find.text('Da controllare (1)'), findsOneWidget);
    expect(find.text('Non sono nella tua biblioteca (1)'), findsOneWidget);
    expect(find.text('Riconosciuti (2)'), findsOneWidget);

    // Manca il ripiano: il pulsante lo chiede, e il secondo si riempie da solo.
    await tester.tap(find.widgetWithText(FilledButton, 'Scegli il ripiano'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Studio'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Libreria nera'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Metti in "Libreria nera"'));
    await tester.pumpAndSettle();
    expect(find.text('Studio › Libreria nera › Ripiano 1'), findsOneWidget);
    expect(find.text('Studio › Libreria nera › Ripiano 2'), findsOneWidget);

    // Il libro dubbio si sceglie, quello che manca si aggiunge.
    await tester.tap(find.byTooltip('Quale libro è?').first);
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Piero Alba'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Checkbox).at(1));
    await tester.pumpAndSettle();
    expect(find.textContaining('1 è ora in un altro posto'), findsOneWidget);
    expect(find.textContaining('1 è nuovo e si aggiunge.'), findsOneWidget);
    await tester.tap(find.text('Sistema 4 libri'));
    await settle(tester);

    expect([for (final i in library.itemsAt(top.id!)) i.title], ['Il faro di carta', 'Vento di terra', 'Onde']);
    expect([for (final i in library.itemsAt(bottom.id!)) i.authorsLabel], ['Piero Alba', 'Anna Riva']);
    final added = library.items.singleWhere((i) => i.title == 'Le barche');
    expect((added.isbn, added.notes), (null, 'ISBN da verificare: 9788804567899'));
    expect(library.items, hasLength(6));

    await tester.tap(find.text('Annulla'));
    await settle(tester);
    expect(library.items, hasLength(5));
    expect([for (final i in library.itemsAt(top.id!)) i.title], ['Onde']);
  });

  testWidgets('«Importa libri»: si controlla l\'elenco e i doppioni restano fuori', (tester) async {
    final (library, top, _) = await openApp(tester, 'importa');
    await tester.tap(find.byTooltip('Altro'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Importa libri'));
    await tester.pumpAndSettle();
    await paste(tester, 'niente');
    expect(find.textContaining('«Titolo»'), findsOneWidget);
    await tester.enterText(
      find.byType(TextField).last,
      'Titolo;Autore;ISBN;Affidabilità ISBN;Colore\nOnde;Serra, Nino;;;blu\nCoralli;Conti, Lia;9788804567899;Media;rosso\nCoralli;Conti, Lia;;;\n',
    );
    await tester.tap(find.text('Continua'));
    await tester.pumpAndSettle();
    expect(find.text('3 libri nell\'elenco'), findsOneWidget);
    expect(find.text('Già in biblioteca'), findsOneWidget);
    expect(find.text('Ripetuto nell\'elenco'), findsOneWidget);
    expect(find.textContaining('Colore'), findsOneWidget);
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Aggiungi 1 libro'));
    await settle(tester);
    final added = library.items.singleWhere((i) => i.title == 'Coralli');
    expect((added.authorsLabel, added.isbn, added.notes), ('Lia Conti', '9788804567899', null));
    expect(library.itemsAt(top.id!), hasLength(1));
    await tester.tap(find.text('Annulla'));
    await settle(tester);
    expect(library.items, hasLength(5));
  });

  testWidgets('libri già sul ripiano ma in disordine: cambia solo l\'ordine', (tester) async {
    final (library, top, _) = await openApp(tester, 'ordine');
    await tester.runAsync(() async {
      final items = library.items;
      Item named(String title, String author) =>
          items.singleWhere((i) => i.title == title && i.authorsLabel == author);
      await library.moveAll([
        named('Racconti', 'Piero Alba'),
        named('Il faro di carta', 'Giulia Marin'),
        named('Vento di terra', 'Dario Volpi'),
      ], top.id);
    });
    await tester.pumpAndSettle();
    expect([for (final i in library.itemsAt(top.id!)) i.title], ['Onde', 'Racconti', 'Il faro di carta', 'Vento di terra']);

    // Dal ripiano stesso: è già scelto.
    unawaited(openShelfPhoto(tester.element(find.byType(Scaffold).first), library, place: top.id));
    await tester.pumpAndSettle();
    await paste(
      tester,
      'ripiano,posizione,titolo,autore\n1,1,Vento di terra,Volpi\n1,2,Racconti,\n1,3,,\n1,4,Il faro di carta,Marin\n',
    );
    expect(find.text('Studio › Libreria nera › Ripiano 1'), findsOneWidget);
    expect(find.text('Su questo ripiano, dal posto 4 al posto 1'), findsOneWidget);
    // Dei due «Racconti» vale quello che su questo ripiano c'è già.
    expect(find.text('È già al suo posto'), findsNWidgets(2));
    expect(find.text('Piero Alba'), findsOneWidget);
    expect(find.text('1 cambia posto sul suo ripiano.'), findsOneWidget);
    expect(find.textContaining('non ha il titolo'), findsOneWidget);
    expect(find.text('Sul ripiano, ma non nella foto (1)'), findsOneWidget);
    expect(find.text('Onde · Nino Serra'), findsOneWidget);
    await tester.tap(find.text('Sistema 3 libri'));
    await settle(tester);
    expect([for (final i in library.itemsAt(top.id!)) i.title], ['Vento di terra', 'Racconti', 'Il faro di carta', 'Onde']);
    expect(library.items, hasLength(5));
  });
}
