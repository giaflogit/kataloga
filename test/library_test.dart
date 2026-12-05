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
import 'package:kataloga/lookup/online_lookup.dart';
import 'package:kataloga/models/item.dart';
import 'package:kataloga/models/location.dart';
import 'package:sembast/sembast_memory.dart';

Future<Library> newLibrary(String name) async {
  final library = Library(await newDatabaseFactoryMemory().openDatabase(name));
  await library.load();
  return library;
}

void main() {
  test('i luoghi formano un percorso stanza › mobile › ripiano', () async {
    final library = await newLibrary('a');
    final room = await library.saveLocation(Location(name: 'Studio'));
    final shelf = await library.saveLocation(Location(name: 'Libreria bianca', parentId: room.id));
    final row = await library.saveLocation(Location(name: 'Ripiano 2', parentId: shelf.id));
    expect(library.pathLabel(row.id), 'Studio › Libreria bianca › Ripiano 2');
    expect(library.subtreeIds(room.id!), {room.id, shelf.id, row.id});
    expect(library.childrenOf(null).map((l) => l.name), ['Studio']);
  });

  test('mettere un libro sul ripiano rinumera gli altri', () async {
    final library = await newLibrary('b');
    final row = await library.saveLocation(Location(name: 'Ripiano 1'));
    final a = await library.save(Item(title: 'Primo'));
    final b = await library.save(Item(title: 'Secondo'));
    final c = await library.save(Item(title: 'Terzo'));
    await library.placeItem(a, row.id, 1);
    await library.placeItem(b, row.id, 2);
    await library.placeItem(c, row.id, 1);
    expect(library.itemsAt(row.id!).map((i) => i.title), ['Terzo', 'Primo', 'Secondo']);
    expect(library.itemsAt(row.id!).map((i) => i.shelfPosition), [1, 2, 3]);

    // Spostandolo altrove, gli altri restano in ordine.
    await library.placeItem(c, null, null);
    expect(library.itemsAt(row.id!).map((i) => i.title), ['Primo', 'Secondo']);

    // I dati restano dopo il riavvio.
    final reloaded = Library(library.dbForTests);
    await reloaded.load();
    expect(reloaded.itemsAt(row.id!).map((i) => i.title), ['Primo', 'Secondo']);
  });

  test('trascinare un libro tra altri due lo sposta e fa scorrere gli altri', () async {
    final library = await newLibrary('h');
    final row = await library.saveLocation(Location(name: 'Ripiano 1'));
    for (final title in ['A', 'B', 'C', 'D']) {
      await library.placeItem(await library.save(Item(title: title)), row.id, 99);
    }
    List<String> order() => library.itemsAt(row.id!).map((i) => i.title).toList();
    Item get(String t) => library.items.firstWhere((i) => i.title == t);

    // Verso destra: A finisce al terzo posto.
    final saving = library.moveOnShelf(get('A'), 2);
    expect(order(), ['B', 'C', 'A', 'D'], reason: 'il nuovo ordine si vede subito, prima del salvataggio');
    await saving;
    // Verso sinistra, fino in cima.
    await library.moveOnShelf(get('D'), 0);
    expect(order(), ['D', 'B', 'C', 'A']);
    expect(library.itemsAt(row.id!).map((i) => i.shelfPosition), [1, 2, 3, 4]);
    // Oltre la fine vuol dire in fondo.
    await library.moveOnShelf(get('B'), 10);
    expect(order(), ['D', 'C', 'A', 'B']);

    // Un volume senza posto indicato riceve il suo posto anche se non si muove.
    final loose = await library.save(Item(title: 'E', locationId: row.id));
    expect(loose.shelfPosition, isNull);
    await library.moveOnShelf(loose, 4);
    expect(library.byId(loose.id!)!.shelfPosition, 5);

    final reloaded = Library(library.dbForTests);
    await reloaded.load();
    expect(reloaded.itemsAt(row.id!).map((i) => i.title), ['D', 'C', 'A', 'B', 'E']);
  });

  test('eliminando un mobile i suoi libri risalgono alla stanza', () async {
    final library = await newLibrary('c');
    final room = await library.saveLocation(Location(name: 'Camera'));
    final shelf = await library.saveLocation(Location(name: 'Comodino', parentId: room.id));
    final item = await library.save(Item(title: 'Libro sul comodino'));
    await library.placeItem(item, shelf.id, 1);
    expect(library.countIn(room.id!), 1);
    await library.deleteLocation(shelf);
    expect(library.location(shelf.id), isNull);
    expect(library.byId(item.id!)!.locationId, room.id);
    expect(library.byId(item.id!)!.shelfPosition, isNull);
  });

  test('una rivista mostra testata e numero', () {
    final m = Item(title: 'Rivista di esempio', kind: ItemKind.magazine, issueNumber: '42');
    expect(m.displayTitle, 'Rivista di esempio n. 42');
    final back = Item.fromMap(m.toMap());
    expect(back.isMagazine, isTrue);
    expect(back.issueNumber, '42');
  });

  test('una posizione testuale importata diventa un luogo', () async {
    final library = await newLibrary('d');
    final a = Item(title: 'Importato A', legacyPlacement: 'Cantina');
    final b = Item(title: 'Importato B', legacyPlacement: 'cantina');
    expect(await library.addAll([(a, null), (b, null)]), 2);
    expect(library.locations, hasLength(1));
    expect(library.countIn(library.locations.single.id!), 2);
  });

  test('una libreria crea i suoi ripiani e li segue quando cambiano', () async {
    final library = await newLibrary('e');
    final room = await library.saveLocation(Location(name: 'Ingresso'));
    final bookcase = await library.saveBookcase(Location(
      name: 'Libreria',
      parentId: room.id,
      sides: Location.uniformLayout(columns: 2, rows: 3, widthCm: 160, heightCm: 200),
    ));
    final shelves = library.childrenOf(bookcase.id);
    expect(shelves.map((l) => l.name), ['Ripiano 1', 'Ripiano 2', 'Ripiano 3', 'Ripiano 4', 'Ripiano 5', 'Ripiano 6']);

    // Un libro sull'ultimo ripiano, che poi viene tolto.
    final side = bookcase.sides!.single;
    final lowest = side.ordered.last;
    final item = await library.save(Item(title: 'Libro in basso'));
    await library.placeItem(item, library.shelfByKey(bookcase.id!, lowest.key)!.id, 1);
    final without = [BookcaseSide(widthCm: 160, heightCm: 200, shelves: [...side.shelves]..remove(lowest))];
    expect(library.volumesOnRemovedShelves(bookcase, without), 1);
    await library.saveBookcase(bookcase..sides = without);
    expect(library.childrenOf(bookcase.id), hasLength(5));
    expect(library.byId(item.id!)!.locationId, bookcase.id, reason: 'il libro resta nella libreria');

    // Un ripiano rinominato tiene il suo nome anche se cambia misura.
    final top = bookcase.sides!.single.ordered.first;
    await library.saveLocation(library.shelfByKey(bookcase.id!, top.key)!..name = 'Ripiano dei dizionari');
    top.widthCm = 50;
    await library.saveBookcase(bookcase);
    expect(library.shelfByKey(bookcase.id!, top.key)!.name, 'Ripiano dei dizionari');

    // Le misure restano dopo il riavvio.
    final reloaded = Library(library.dbForTests);
    await reloaded.load();
    final again = reloaded.location(bookcase.id)!;
    expect(again.sides!.single.shelves.firstWhere((s) => s.key == top.key).widthCm, 50);
  });

  test('ogni ripiano ha misure e posizione proprie, anche su più lati ad angolo', () async {
    final library = await newLibrary('g');
    final bookcase = await library.saveBookcase(Location(name: 'Angolo lettura', sides: [
      BookcaseSide(widthCm: 120, heightCm: 180, framed: false, shelves: [
        ShelfSpec(key: 1, xCm: 10, yCm: 150, widthCm: 60, heightCm: 25),
        ShelfSpec(key: 2, xCm: 30, yCm: 110, widthCm: 90, heightCm: 30),
      ]),
      BookcaseSide(widthCm: 80, heightCm: 180, shelves: [
        ShelfSpec(key: 3, xCm: 2, yCm: 100, widthCm: 76, heightCm: 35),
      ]),
    ]));
    expect(library.childrenOf(bookcase.id).map((l) => l.name), ['Lato 1, ripiano 1', 'Lato 1, ripiano 2', 'Lato 2, ripiano 1']);
    final reloaded = Library(library.dbForTests);
    await reloaded.load();
    final sides = reloaded.location(bookcase.id)!.sides!;
    expect(sides.first.framed, isFalse);
    expect(sides.first.shelves.map((s) => s.widthCm), [60, 90]);
    expect(sides.last.shelves.single.yCm, 100);
  });

  test('le librerie delle prime anteprime si leggono ancora', () {
    final old = Location.fromMap({'name': 'Vecchia', 'columns': 2, 'rows': 4, 'widthCm': 160, 'heightCm': 200});
    expect(old.sides!.single.shelves, hasLength(8));
    expect(Location.fromMap({'name': 'Colonna 1, ripiano 1', 'column': 1, 'row': 1}).isBookcaseShelf, isTrue);
    expect(Library.isAutoShelfName('Colonna 1, ripiano 1'), isTrue);
    expect(Library.isAutoShelfName('Ripiano dei dizionari'), isFalse);
  });

  test('i tag si salvano, si contano e si cercano', () async {
    final library = await newLibrary('f');
    await library.save(Item(title: 'Ricette di casa', tags: ['cucina', 'regalo di Anna']));
    await library.save(Item(title: 'Pane e lievito', tags: ['cucina']));
    expect(library.tags, {'cucina': 2, 'regalo di Anna': 1});
    final reloaded = Library(library.dbForTests);
    await reloaded.load();
    expect(reloaded.items.firstWhere((i) => i.title == 'Pane e lievito').tags, ['cucina']);
    expect(reloaded.items.where((i) => i.searchText.contains('regalo')).single.title, 'Ricette di casa');
  });

  test('l\'altezza libera non indicata si calcola fino al ripiano sopra', () {
    final low = ShelfSpec(key: 1, xCm: 2, yCm: 2, widthCm: 76, heightCm: 0, autoHeight: true);
    final mid = ShelfSpec(key: 2, xCm: 2, yCm: 40, widthCm: 76, heightCm: 30);
    final top = ShelfSpec(key: 3, xCm: 2, yCm: 100, widthCm: 76, heightCm: 0, autoHeight: true);
    final side = BookcaseSide(widthCm: 80, heightCm: 150, shelves: [low, mid, top])..resolveHeights();
    expect(low.heightCm, 40 - bookcasePlankCm - 2);
    expect(mid.heightCm, 30);
    expect(top.heightCm, 150 - bookcaseFrameCm - 100);
    final wall = BookcaseSide(widthCm: 100, heightCm: 250, framed: false, shelves: [
      ShelfSpec(key: 1, xCm: 10, yCm: 120, widthCm: 60, heightCm: 0, autoHeight: true),
    ])..resolveHeights();
    expect(wall.shelves.single.heightCm, wallShelfDefaultHeightCm);
    expect(ShelfSpec.fromMap(top.toMap()).autoHeight, isTrue);
    expect(ShelfSpec.fromMap(mid.toMap()).autoHeight, isFalse);
    expect(side.shelves.length, 3);
  });

  test('la ricerca online è spenta finché non si dà il consenso, che resta salvato solo qui', () async {
    addTearDown(() {
      onlineLookup.value = false;
      onlineLookupAsked.value = false;
    });
    final db = await newDatabaseFactoryMemory().openDatabase('ricerca-online');
    final library = Library(db);
    await library.load();
    expect(onlineLookup.value, isFalse);
    expect(onlineLookupAsked.value, isFalse);
    expect(library.onlineLookupConsent, isNull);

    final before = DateTime.now().toUtc().subtract(const Duration(seconds: 1));
    await library.setOnlineLookup(true, via: 'dialog');
    expect(onlineLookup.value, isTrue);
    expect(onlineLookupAsked.value, isTrue);

    // Riaprendo l'app (stesso database) il consenso c'è, con data, informativa,
    // versione dell'app e da dove è stato dato.
    onlineLookup.value = false;
    final reopened = Library(db);
    await reopened.load();
    expect(onlineLookup.value, isTrue);
    final consent = reopened.onlineLookupConsent!;
    expect(consent.granted, isTrue);
    expect(consent.via, 'dialog');
    expect(consent.notice, privacyNoticeVersion);
    expect(consent.app, isNotEmpty);
    expect(consent.at.isAfter(before), isTrue);

    // Revocato con l'interruttore: spento anche alla riapertura, e non si
    // richiede più.
    await reopened.setOnlineLookup(false);
    onlineLookup.value = true;
    await Library(db).load();
    expect(onlineLookup.value, isFalse);
    expect(onlineLookupAsked.value, isTrue);

    // La vecchia impostazione (accesa di serie) non vale come consenso.
    final old = await newDatabaseFactoryMemory().openDatabase('vecchia');
    await StoreRef<String, String>('meta').record('onlineLookup').put(old, 'on');
    await Library(old).load();
    expect(onlineLookup.value, isFalse);
    expect(onlineLookupAsked.value, isFalse);

    // Un'altra biblioteca (un altro dispositivo) parte spenta e chiede.
    await newLibrary('altro-dispositivo');
    expect(onlineLookup.value, isFalse);
    expect(onlineLookupAsked.value, isFalse);
  });
}
