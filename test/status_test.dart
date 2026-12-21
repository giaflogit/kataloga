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
import 'package:intl/date_symbol_data_local.dart';
import 'package:kataloga/data/backup.dart';
import 'package:kataloga/data/library.dart';
import 'package:kataloga/import/handylib_importer.dart';
import 'package:kataloga/lookup/isbn.dart';
import 'package:kataloga/models/duplicate.dart';
import 'package:kataloga/models/item.dart';
import 'package:kataloga/models/location.dart';
import 'package:kataloga/sync/cloud_store.dart';
import 'package:kataloga/sync/merge.dart';
import 'package:kataloga/sync/snapshot.dart';
import 'package:kataloga/sync/sync_engine.dart';
import 'package:kataloga/ui/add_item.dart';
import 'package:kataloga/ui/home_page.dart';
import 'package:kataloga/ui/item_status.dart';
import 'package:sembast/sembast_memory.dart';

var _dbCount = 0;

Future<Library> newLibrary() async {
  final library = Library(await newDatabaseFactoryMemory().openDatabase('status-${_dbCount++}'));
  await library.load();
  return library;
}

Item byTitle(Library l, String title) => l.items.singleWhere((i) => i.title == title);

const _noDetails = (borrowedFrom: null, goneHow: null, goneOn: null, goneTo: null);

void main() {
  group('stato di un volume', () {
    test('di solito «Ce l\'ho»; la lista desideri è uno degli stati', () {
      expect(Item(title: 'Mio').status, ItemStatus.have);
      expect(Item(title: 'Vorrei', wishlist: true).status, ItemStatus.wishlist);
      final i = Item(title: 'Libro')..status = ItemStatus.wishlist;
      expect(i.wishlist, isTrue);
      i.status = ItemStatus.have;
      expect(i.wishlist, isFalse);
      expect(i.toMap().containsKey('ownership'), isFalse);
    });

    test('«Letto in prestito» e «Ceduto» tolgono posto e prestito; ogni stato tiene solo i suoi dettagli', () {
      final i = Item(title: 'Libro', locationId: 3, shelfPosition: 2, loanedTo: 'Marco', loanDue: DateTime(2026, 1, 1));
      applyStatus(i, ItemStatus.notMine, (
        borrowedFrom: ' Biblioteca civica ',
        goneHow: null,
        goneOn: null,
        goneTo: null,
      ));
      expect(i.status, ItemStatus.notMine);
      expect(i.borrowedFrom, 'Biblioteca civica');
      expect([i.locationId, i.shelfPosition, i.loanedTo, i.loanDue], everyElement(isNull));

      applyStatus(i, ItemStatus.gone, (
        borrowedFrom: null,
        goneHow: GoneHow.gift,
        goneOn: DateTime(2026, 3, 3),
        goneTo: 'Sara',
      ));
      expect(i.status, ItemStatus.gone);
      expect(i.borrowedFrom, isNull);
      expect((i.goneHow, i.goneOn, i.goneTo), (GoneHow.gift, DateTime(2026, 3, 3), 'Sara'));

      // Un volume perso non è andato a nessuno.
      applyStatus(i, ItemStatus.gone, (borrowedFrom: null, goneHow: GoneHow.lost, goneOn: null, goneTo: 'Sara'));
      expect(i.goneTo, isNull);

      i.status = ItemStatus.have;
      expect([i.goneHow, i.goneOn, i.goneTo, i.ownership], everyElement(isNull));
    });

    test('si salva e si rilegge; un dato contraddittorio si rimette in ordine', () {
      final i = Item(title: 'Ceduto')
        ..status = ItemStatus.gone
        ..goneHow = GoneHow.notReturned
        ..goneOn = DateTime(2025, 6, 7)
        ..goneTo = 'Marco';
      final map = i.toMap();
      expect(map['ownership'], 'gone');
      expect(map['goneHow'], 'notReturned');
      expect(map['goneOn'], '2025-06-07');
      final back = Item.fromMap(map);
      expect(back.status, ItemStatus.gone);
      expect((back.goneHow, back.goneOn, back.goneTo), (GoneHow.notReturned, DateTime(2025, 6, 7), 'Marco'));

      // Per esempio dopo modifiche fatte su due dispositivi: ceduto su uno,
      // messo su un ripiano e nella lista desideri sull'altro.
      final mixed = Item.fromMap({
        'title': 'Misto',
        'ownership': 'notMine',
        'wishlist': true,
        'locationId': 4,
        'shelfPosition': 1,
        'goneTo': 'Sara',
      });
      expect(mixed.status, ItemStatus.notMine);
      expect([mixed.locationId, mixed.shelfPosition, mixed.goneTo], everyElement(isNull));
      expect(mixed.wishlist, isFalse);
      // Un valore sconosciuto (di un'app futura) vale come «Ce l'ho».
      expect(Item.fromMap({'title': 'X', 'ownership': 'boh'}).status, ItemStatus.have);
    });

    test('«Duplica» tiene lo stato con i suoi dettagli', () {
      final i = Item(title: 'Storia, vol. 1')
        ..status = ItemStatus.notMine
        ..borrowedFrom = 'Biblioteca civica';
      final copy = duplicateOf(i);
      expect(copy.title, 'Storia, vol. 2');
      expect(copy.status, ItemStatus.notMine);
      expect(copy.borrowedFrom, 'Biblioteca civica');
    });

    test('la ricerca trova anche «Preso da» e «A chi»', () {
      expect(
        (Item(title: 'X')
              ..status = ItemStatus.notMine
              ..borrowedFrom = 'Biblioteca civica')
            .searchText,
        contains('biblioteca civica'),
      );
      expect(
        (Item(title: 'X')
              ..status = ItemStatus.gone
              ..goneTo = 'Mercatino')
            .searchText,
        contains('mercatino'),
      );
    });
  });

  group('filtri', () {
    final mine = Item(title: 'Mio');
    final mineRead = Item(title: 'Mio letto', read: true);
    final magazine = Item(title: 'Rivista', kind: ItemKind.magazine);
    final library = Item(title: 'Biblioteca')..status = ItemStatus.notMine;
    final libraryRead = Item(title: 'Biblioteca letto', read: true)..status = ItemStatus.notMine;
    final gone = Item(title: 'Ceduto')..status = ItemStatus.gone;
    final goneRead = Item(title: 'Ceduto letto', read: true)..status = ItemStatus.gone;
    final wish = Item(title: 'Desiderio', wishlist: true);
    final all = [mine, mineRead, magazine, library, libraryRead, gone, goneRead, wish];

    List<String> shown(ItemFilter f) => [
      for (final i in all)
        if (f.matches(i)) i.title,
    ];

    test('«Tutti», «Libri» e «Riviste» mostrano anche i letti in prestito e i ceduti, non i desideri', () {
      expect(shown(ItemFilter.all), [
        'Mio',
        'Mio letto',
        'Rivista',
        'Biblioteca',
        'Biblioteca letto',
        'Ceduto',
        'Ceduto letto',
      ]);
      expect(shown(ItemFilter.books), ['Mio', 'Mio letto', 'Biblioteca', 'Biblioteca letto', 'Ceduto', 'Ceduto letto']);
      expect(shown(ItemFilter.magazines), ['Rivista']);
    });

    test('«Letti» è il catalogo delle letture: tuoi, non tuoi e ceduti', () {
      expect(shown(ItemFilter.read), ['Mio letto', 'Biblioteca letto', 'Ceduto letto']);
    });

    test('«Da leggere» comprende i libri presi in prestito, non i ceduti', () {
      expect(shown(ItemFilter.toRead), ['Mio', 'Rivista', 'Biblioteca']);
    });

    test('«Letti in prestito», «Ceduti» e «Desideri»', () {
      expect(shown(ItemFilter.notMine), ['Biblioteca', 'Biblioteca letto']);
      expect(shown(ItemFilter.gone), ['Ceduto', 'Ceduto letto']);
      expect(shown(ItemFilter.wishlist), ['Desiderio']);
    });
  });

  group('biblioteca', () {
    test('il numero dei volumi conta anche i letti in prestito e i ceduti, non i desideri', () async {
      final l = await newLibrary();
      await l.setPeople(['Anna']);
      await l.save(Item(title: 'Mio', owners: ['Anna'])..setReadBy('Anna', true));
      await l.save(
        Item(title: 'Biblioteca')
          ..status = ItemStatus.notMine
          ..setReadBy('Anna', true),
      );
      await l.save(
        Item(title: 'Ceduto', owners: ['Anna'])
          ..status = ItemStatus.gone
          ..setReadBy('Anna', true),
      );
      await l.save(Item(title: 'Desiderio', wishlist: true));
      expect(l.volumeCount, 3);
      expect(l.ownedBy('Anna'), 2);
      expect(l.readByCount('Anna'), 3);
    });

    test('scegliendo «Ceduto» il volume lascia il ripiano; rimesso su un ripiano torna «Ce l\'ho»', () async {
      final l = await newLibrary();
      final shelf = await l.saveLocation(Location(name: 'Ripiano'));
      final a = await l.save(Item(title: 'A'));
      final b = await l.save(Item(title: 'B'));
      await l.placeItem(a, shelf.id, 1);
      await l.placeItem(b, shelf.id, 2);

      final updated = byTitle(l, 'A').copy();
      applyStatus(updated, ItemStatus.gone, (borrowedFrom: null, goneHow: GoneHow.sold, goneOn: null, goneTo: null));
      await l.save(updated);
      expect(l.itemsAt(shelf.id!).map((i) => i.title), ['B']);
      expect(byTitle(l, 'A').locationId, isNull);

      await l.placeItem(byTitle(l, 'A'), shelf.id, 1);
      expect(byTitle(l, 'A').status, ItemStatus.have);
      expect(byTitle(l, 'A').goneHow, isNull);
      expect(l.itemsAt(shelf.id!).map((i) => i.title), ['A', 'B']);

      final c = await l.save(Item(title: 'C')..status = ItemStatus.notMine);
      await l.moveAll([c], shelf.id);
      expect(byTitle(l, 'C').status, ItemStatus.have);
    });

    test('i suggerimenti di «Preso da» e «A chi» vengono da quelli già scritti', () async {
      final l = await newLibrary();
      for (final from in ['Biblioteca civica', 'biblioteca civica', 'Biblioteca civica', 'Marco']) {
        await l.save(
          Item(title: from)
            ..status = ItemStatus.notMine
            ..borrowedFrom = from,
        );
      }
      await l.save(
        Item(title: 'Dato')
          ..status = ItemStatus.gone
          ..goneTo = 'Sara',
      );
      expect(l.borrowedFromSuggestions, ['Biblioteca civica', 'Marco']);
      expect(l.goneToSuggestions, ['Sara']);
    });

    test('il backup porta lo stato', () async {
      final a = await newLibrary();
      await a.save(
        Item(title: 'Biblioteca')
          ..status = ItemStatus.notMine
          ..borrowedFrom = 'Biblioteca civica',
      );
      await a.save(
        Item(title: 'Ceduto')
          ..status = ItemStatus.gone
          ..goneHow = GoneHow.donated
          ..goneOn = DateTime(2026, 2, 1),
      );
      final b = await newLibrary();
      final contents = readBackup(await buildBackup(a));
      await b.replaceAll(items: contents.items, locations: contents.locations, covers: contents.covers);
      expect(byTitle(b, 'Biblioteca').borrowedFrom, 'Biblioteca civica');
      expect(byTitle(b, 'Ceduto').goneHow, GoneHow.donated);
      expect(byTitle(b, 'Ceduto').goneOn, DateTime(2026, 2, 1));
      expect(b.volumeCount, 2);
    });
  });

  group('sincronizzazione', () {
    late MemoryCloudStore cloud;
    late Library phone, laptop;
    late SyncEngine phoneSync, laptopSync;

    setUp(() async {
      cloud = MemoryCloudStore();
      phone = await newLibrary();
      laptop = await newLibrary();
      phoneSync = SyncEngine(phone, cloud);
      laptopSync = SyncEngine(laptop, cloud);
    });

    Future<void> syncAll() async {
      await laptopSync.sync();
      await phoneSync.sync();
      await laptopSync.sync();
    }

    test('lo stato e i suoi dettagli arrivano sull\'altro dispositivo', () async {
      await laptop.save(
        Item(title: 'Biblioteca')
          ..status = ItemStatus.notMine
          ..borrowedFrom = 'Biblioteca civica',
      );
      await syncAll();
      expect(byTitle(phone, 'Biblioteca').status, ItemStatus.notMine);
      expect(byTitle(phone, 'Biblioteca').borrowedFrom, 'Biblioteca civica');

      final gone = byTitle(phone, 'Biblioteca').copy();
      applyStatus(gone, ItemStatus.gone, (
        borrowedFrom: null,
        goneHow: GoneHow.lost,
        goneOn: DateTime(2026, 4, 5),
        goneTo: null,
      ));
      await phone.save(gone);
      await syncAll();
      final i = byTitle(laptop, 'Biblioteca');
      expect(i.status, ItemStatus.gone);
      expect(i.borrowedFrom, isNull);
      expect((i.goneHow, i.goneOn), (GoneHow.lost, DateTime(2026, 4, 5)));
      expect(SyncSnapshot.decode(cloud.library!).volumeCount, 1);
    });

    test('un dispositivo con l\'app di prima (1.1.7) non fa perdere lo stato', () async {
      await laptop.save(
        Item(title: 'Comune')
          ..status = ItemStatus.gone
          ..goneHow = GoneHow.gift
          ..goneTo = 'Sara',
      );
      await laptopSync.sync();
      // Il file del cloud riscritto dall'app 1.1.7: non conosce lo stato,
      // quindi lo perde, e intanto cambia le note.
      final snapshot = SyncSnapshot.decode(cloud.library!);
      for (final item in snapshot.items.values) {
        item.removeWhere((k, _) => (itemFieldsSince[k] ?? 0) > 3);
        item['fv'] = 3;
        item['notes'] = 'scritta con l\'app 1.1.7';
      }
      await cloud.writeLibrary(snapshot.encode());

      await syncAll();
      for (final l in [laptop, phone]) {
        final i = byTitle(l, 'Comune');
        expect(i.notes, 'scritta con l\'app 1.1.7');
        expect(i.status, ItemStatus.gone);
        expect((i.goneHow, i.goneTo), (GoneHow.gift, 'Sara'));
      }
    });

    test('ceduto da una parte e messo su un ripiano dall\'altra: vince «Ceduto», senza posto', () {
      SyncRecord book(Map<String, Object?> extra) => {'title': 'Libro', ...extra, 'fv': itemFieldsVersion};
      final merged = mergeSnapshots(
        SyncSnapshot(
          items: {'a': book({})},
          locations: {
            's': {'name': 'Ripiano', 'fv': locationFieldsVersion},
          },
        ),
        SyncSnapshot(
          items: {
            'a': book({'ownership': 'gone'}),
          },
          locations: {
            's': {'name': 'Ripiano', 'fv': locationFieldsVersion},
          },
        ),
        SyncSnapshot(
          items: {
            'a': book({'location': 's', 'shelfPosition': 1}),
          },
          locations: {
            's': {'name': 'Ripiano', 'fv': locationFieldsVersion},
          },
        ),
      );
      final record = merged.items['a']!;
      expect(record['ownership'], 'gone');
      final item = Item.fromMap(itemFromRecord('a', record, locationId: 7));
      expect(item.status, ItemStatus.gone);
      expect(item.locationId, isNull);
      expect(item.shelfPosition, isNull);
    });
  });

  group('importazione da HandyLib', () {
    setUpAll(() => initializeDateFormatting('it'));

    test('un libro preso in prestito diventa «Letto in prestito», con la persona in «Preso da»', () {
      const header = 'Title,Author,Transaction Type,Person,Due Date,Location,BookShelf,Page Read';
      final csv =
          '$header\nUno,"Rossi, Anna",Borrowed,Elena,09/30/2026,Studio,Ripiano A,0\n'
          'Due,"Rossi, Anna",Lent,Marco,09/30/2026,Studio,Ripiano A,0';
      final books = importHandyLibCsv(csv).map((r) => r.$1).toList();
      final borrowed = books.first;
      expect(borrowed.status, ItemStatus.notMine);
      expect(borrowed.borrowedFrom, 'Elena');
      expect(borrowed.loanedTo, isNull);
      expect(borrowed.legacyPlacement, isNull);
      expect(borrowed.notes, 'Da restituire entro il 30/09/2026\nPosizione in HandyLib: Studio › Ripiano A');
      final lent = books.last;
      expect(lent.status, ItemStatus.have);
      expect(lent.loanedTo, 'Marco');
      expect(lent.legacyPlacement, 'Studio › Ripiano A');
    });
  });

  test('con «Leggi un altro» il nuovo volume parte con lo stato di quello prima', () async {
    final l = await newLibrary();
    final before = Item(title: 'Primo')
      ..status = ItemStatus.notMine
      ..borrowedFrom = 'Biblioteca civica';
    final next = draftFromCode(l, const IsbnCode('9788800000000'), like: before);
    expect(next.status, ItemStatus.notMine);
    expect(next.borrowedFrom, 'Biblioteca civica');
    expect(draftFromCode(l, const IsbnCode('9788800000000'), like: Item(title: 'Mio')).status, ItemStatus.have);
    expect(draftFromCode(l, const IsbnCode('9788800000000')).status, ItemStatus.have);
  });

  test('«Letto in prestito» segna il libro come letto, ma solo quando lo si sceglie', () {
    final i = Item(title: 'Dalla biblioteca');
    applyStatus(i, ItemStatus.notMine, _noDetails);
    expect(i.read, isTrue);
    // Ancora da finire: si toglie «Letto», e cambiare i dettagli non lo rimette.
    i.read = false;
    applyStatus(i, ItemStatus.notMine, (borrowedFrom: 'Marco', goneHow: null, goneOn: null, goneTo: null));
    expect(i.read, isFalse);
    expect(i.borrowedFrom, 'Marco');
    // «Ceduto» non cambia la lettura.
    final g = Item(title: 'Dato via');
    applyStatus(g, ItemStatus.gone, _noDetails);
    expect(g.read, isFalse);
  });

  test('senza dettagli, «Letto in prestito» e «Ceduto» bastano da soli', () {
    final i = Item(title: 'X');
    applyStatus(i, ItemStatus.notMine, _noDetails);
    expect(i.status, ItemStatus.notMine);
    expect(i.borrowedFrom, isNull);
    applyStatus(i, ItemStatus.gone, _noDetails);
    expect(i.status, ItemStatus.gone);
    expect(i.toMap().keys.where((k) => k.startsWith('gone')), isEmpty);
  });
}
