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
import 'package:kataloga/data/library.dart';
import 'package:kataloga/models/item.dart';
import 'package:kataloga/models/location.dart';
import 'package:kataloga/sync/cloud_store.dart';
import 'package:kataloga/sync/merge.dart';
import 'package:kataloga/sync/snapshot.dart';
import 'package:kataloga/sync/sync_engine.dart';
import 'package:sembast/sembast_memory.dart';

var _dbCount = 0;

Future<Library> newLibrary() async {
  final library = Library(await newDatabaseFactoryMemory().openDatabase('sync-${_dbCount++}'));
  await library.load();
  return library;
}

Item byTitle(Library l, String title) => l.items.singleWhere((i) => i.title == title);

void main() {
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

  Future<Location> shelfOf(Library l) async {
    final room = await l.saveLocation(Location(name: 'Studio'));
    final bookcase = await l.saveBookcase(
      Location(
        name: 'Libreria',
        parentId: room.id,
        sides: Location.uniformLayout(columns: 1, rows: 2, widthCm: 80, heightCm: 80),
      ),
    );
    return l.childrenOf(bookcase.id).first;
  }

  test('un dispositivo nuovo riceve tutto: volumi, luoghi, librerie, posizioni, copertine', () async {
    final shelf = await shelfOf(phone);
    final a = await phone.save(
      Item(title: 'Primo', authors: ['Autore Uno'], tags: ['prova']),
      cover: Uint8List.fromList([1, 2, 3]),
    );
    await phone.placeItem(a, shelf.id, 1);
    await phone.save(Item(title: 'Secondo'));

    final messages = <String>[];
    final up = await phoneSync.sync(onProgress: messages.add);
    expect(up.uploaded, isTrue);
    expect(cloud.covers, hasLength(1));
    expect(messages, contains('Carico le copertine nel Cloud di prova: 1 di 1'));

    messages.clear();
    final down = await laptopSync.sync(onProgress: messages.add);
    expect(down.added, greaterThan(0));
    expect(messages, contains('Scarico le copertine: 1 di 1'));
    expect(laptop.items.map((i) => i.title), containsAll(['Primo', 'Secondo']));
    final primo = byTitle(laptop, 'Primo');
    expect(primo.tags, ['prova']);
    expect(primo.uid, byTitle(phone, 'Primo').uid);
    expect(laptop.pathLabel(primo.locationId), 'Studio › Libreria › Ripiano 1');
    expect(primo.shelfPosition, 1);
    expect(await laptop.cover(primo.id!), [1, 2, 3]);
    expect(laptop.location(laptop.location(primo.locationId)!.parentId)!.isBookcase, isTrue);

    // Subito dopo, nessuna delle due parti ha niente di nuovo.
    final again = await laptopSync.sync();
    expect(again.uploaded, isFalse);
    expect(again.receivedChanges, isFalse);
  });

  test('modifiche a campi diversi dello stesso libro si uniscono', () async {
    await phone.save(Item(title: 'Comune'));
    await phoneSync.sync();
    await laptopSync.sync();

    await phone.save(byTitle(phone, 'Comune').copy()..notes = 'nota dal telefono');
    await laptop.save(byTitle(laptop, 'Comune').copy()..rating = 4);
    await phoneSync.sync();
    await laptopSync.sync();
    await phoneSync.sync();

    for (final l in [phone, laptop]) {
      final i = byTitle(l, 'Comune');
      expect(i.notes, 'nota dal telefono');
      expect(i.rating, 4);
      expect(l.items, hasLength(1));
    }
  });

  test('un\'eliminazione arriva sull\'altro dispositivo, ma una modifica vince su un\'eliminazione', () async {
    await phone.save(Item(title: 'Da togliere'));
    await phone.save(Item(title: 'Da salvare'));
    await phoneSync.sync();
    await laptopSync.sync();

    await phone.delete(byTitle(phone, 'Da togliere'));
    await phone.delete(byTitle(phone, 'Da salvare'));
    await laptop.save(byTitle(laptop, 'Da salvare').copy()..read = true);
    await phoneSync.sync();
    await laptopSync.sync();
    await phoneSync.sync();

    for (final l in [phone, laptop]) {
      expect(l.items.map((i) => i.title), ['Da salvare']);
      expect(l.items.single.read, isTrue);
    }
  });

  test('un libro messo in un luogo eliminato sull\'altro dispositivo fa tornare il luogo', () async {
    final shelf = await shelfOf(phone);
    await phone.save(Item(title: 'Libro'));
    await phoneSync.sync();
    await laptopSync.sync();

    final room = phone.locations.singleWhere((l) => l.name == 'Studio');
    await phone.deleteLocation(room);
    final laptopShelf = laptop.locations.singleWhere((l) => l.uid == shelf.uid);
    await laptop.placeItem(byTitle(laptop, 'Libro'), laptopShelf.id, 1);
    await phoneSync.sync();
    await laptopSync.sync();
    await phoneSync.sync();

    for (final l in [phone, laptop]) {
      expect(l.pathLabel(byTitle(l, 'Libro').locationId), 'Studio › Libreria › Ripiano 1');
    }
  });

  test('prima volta con due biblioteche già piene: "unisci" non crea doppioni', () async {
    for (final l in [phone, laptop]) {
      final shelf = await shelfOf(l);
      final a = await l.save(Item(title: 'Il nome della rosa', isbn: '978-88-452-0000-0'));
      await l.placeItem(a, shelf.id, 1);
      await l.save(Item(title: 'Importato', legacyId: 7));
    }
    await laptop.save(Item(title: 'Solo sul portatile'));
    await phoneSync.sync();

    FirstSyncInfo? asked;
    final r = await laptopSync.sync(
      chooseFirst: (info) async {
        asked = info;
        return FirstSyncChoice.merge;
      },
    );
    expect(asked, (localVolumes: 3, remoteVolumes: 2));
    expect(r.uploaded, isTrue);
    await phoneSync.sync();

    for (final l in [phone, laptop]) {
      expect(l.items.map((i) => i.title).toSet(), {'Il nome della rosa', 'Importato', 'Solo sul portatile'});
      expect(l.items, hasLength(3));
      expect(l.locations.where((x) => x.name == 'Studio'), hasLength(1));
      expect(l.pathLabel(byTitle(l, 'Il nome della rosa').locationId), 'Studio › Libreria › Ripiano 1');
    }
    expect(byTitle(phone, 'Importato').uid, byTitle(laptop, 'Importato').uid);
  });

  test('prima volta: si può tenere solo la biblioteca del cloud o solo quella del dispositivo', () async {
    await phone.save(Item(title: 'Del telefono'));
    await phoneSync.sync();
    await laptop.save(Item(title: 'Del portatile'));

    final cancelled = await laptopSync.sync(chooseFirst: (_) async => null);
    expect(cancelled.cancelled, isTrue);
    expect(laptop.items.single.title, 'Del portatile');

    await laptopSync.sync(chooseFirst: (_) async => FirstSyncChoice.useRemote);
    expect(laptop.items.single.title, 'Del telefono');

    final other = await newLibrary();
    await other.save(Item(title: 'Del tablet'));
    await SyncEngine(other, cloud).sync(chooseFirst: (_) async => FirstSyncChoice.useLocal);
    await phoneSync.sync();
    expect(phone.items.single.title, 'Del tablet');
  });

  test('senza conferma non elimina in un colpo molti volumi', () async {
    for (var n = 0; n < 20; n++) {
      await phone.save(Item(title: 'Libro $n'));
    }
    await phoneSync.sync();
    await laptopSync.sync();
    for (final i in laptop.items.toList()) {
      await laptop.delete(i);
    }
    await laptopSync.sync(allowMassDelete: true);

    await expectLater(phoneSync.sync(), throwsA(isA<MassDeleteException>()));
    expect(phone.items, hasLength(20));
    await phoneSync.sync(allowMassDelete: true);
    expect(phone.items, isEmpty);
  });

  test('se un altro dispositivo scrive nello stesso momento, non si perde nulla', () async {
    await phone.save(Item(title: 'Base'));
    await phoneSync.sync();
    await laptopSync.sync();

    await laptop.save(Item(title: 'Dal portatile'));
    await phone.save(Item(title: 'Dal telefono'));
    // Il telefono legge il cloud, e prima che scriva il portatile scrive le sue modifiche.
    cloud.afterRead = () => laptopSync.sync();
    await phoneSync.sync();
    expect(phone.items.map((i) => i.title).toSet(), {'Base', 'Dal portatile', 'Dal telefono'});
    await laptopSync.sync();
    expect(laptop.items.map((i) => i.title).toSet(), {'Base', 'Dal portatile', 'Dal telefono'});
  });

  test('una copertina eliminata sparisce anche dall\'altro dispositivo e dal cloud', () async {
    final a = await phone.save(Item(title: 'Con copertina'), cover: Uint8List.fromList([1, 1, 1]));
    await phoneSync.sync();
    await laptopSync.sync();
    expect(byTitle(laptop, 'Con copertina').hasCover, isTrue);

    await phone.save(a.copy(), removeCover: true);
    await phoneSync.sync();
    await laptopSync.sync();
    final onLaptop = byTitle(laptop, 'Con copertina');
    expect(onLaptop.hasCover, isFalse);
    expect(await laptop.cover(onLaptop.id!), isNull);
    expect(cloud.covers, isEmpty);
  });

  group('un dispositivo con l\'app di prima (fino a 1.1.1)', () {
    /// Il file nel cloud riscritto da un'app che non conosce i dati di
    /// acquisto: li perde, come fa davvero, e può cambiare altro con [change].
    Future<void> oldAppWrites({void Function(SyncRecord item)? change}) async {
      final snapshot = SyncSnapshot.decode(cloud.library!);
      for (final item in snapshot.items.values) {
        item.removeWhere((k, _) => itemFieldsSince.containsKey(k) || k == 'fv');
        change?.call(item);
      }
      await cloud.writeLibrary(snapshot.encode());
    }

    test('non fa perdere i dati di acquisto, e le sue modifiche arrivano', () async {
      await laptop.save(Item(
        title: 'Comprato',
        purchasePrice: 12.5,
        purchaseCurrency: 'EUR',
        purchaseDate: DateTime(2026, 3, 14),
        purchaseStore: 'Libreria di prova',
      ));
      await laptopSync.sync();
      await oldAppWrites(change: (item) => item['notes'] = 'scritta con l\'app vecchia');

      await laptopSync.sync();
      await phoneSync.sync();
      for (final l in [laptop, phone]) {
        final i = byTitle(l, 'Comprato');
        expect(i.notes, 'scritta con l\'app vecchia');
        expect(i.purchasePrice, 12.5);
        expect(i.purchaseCurrency, 'EUR');
        expect(i.purchaseDate, DateTime(2026, 3, 14));
        expect(i.purchaseStore, 'Libreria di prova');
      }
      // E il cloud li ha di nuovo, per l'altro dispositivo appena si aggiorna.
      final inCloud = SyncSnapshot.decode(cloud.library!).items.values.single;
      expect(inCloud['purchasePrice'], 12.5);
    });

    test('un prezzo tolto con l\'app nuova resta tolto', () async {
      final item = await laptop.save(Item(title: 'Comprato', purchasePrice: 9.9, purchaseCurrency: 'EUR'));
      await laptopSync.sync();
      await oldAppWrites();
      await laptop.save(item.copy()
        ..purchasePrice = null
        ..purchaseCurrency = null);
      await laptopSync.sync();
      expect(byTitle(laptop, 'Comprato').purchasePrice, isNull);
      expect(SyncSnapshot.decode(cloud.library!).items.values.single.containsKey('purchasePrice'), isFalse);
    });

    test('un volume eliminato con l\'app vecchia sparisce anche qui', () {
      // L'ultima sincronizzazione l'aveva fatta l'app vecchia (niente «fv»);
      // qui il volume non è cambiato, nel cloud non c'è più.
      final base = SyncSnapshot(items: {
        'a': {'title': 'Tolto', 'kind': 'book'},
        'b': {'title': 'Resta', 'kind': 'book'},
      });
      final local = SyncSnapshot(items: {
        'a': {'title': 'Tolto', 'kind': 'book', 'fv': itemFieldsVersion},
        'b': {'title': 'Resta', 'kind': 'book', 'fv': itemFieldsVersion},
      });
      final remote = SyncSnapshot(items: {
        'b': {'title': 'Resta', 'kind': 'book'},
      });
      final merged = mergeSnapshots(base, local, remote);
      expect(merged.items.keys, ['b']);
    });
  });

  group('un dispositivo con l\'app di prima (fino a 1.1.3)', () {
    test('non fa perdere i colori di una libreria, e un nuovo nome arriva', () async {
      final room = await laptop.saveLocation(Location(name: 'Studio'));
      final bookcase = await laptop.saveBookcase(Location(
        name: 'Libreria',
        parentId: room.id,
        sides: Location.uniformLayout(columns: 1, rows: 2, widthCm: 80, heightCm: 100),
        colors: BookcaseColors({BookcasePart.frame: 0xF4F1EA, BookcasePart.wall: 0xC9DCE6}),
      ));
      await laptopSync.sync();
      // L'app vecchia non conosce i colori: li perde, e intanto rinomina.
      final snapshot = SyncSnapshot.decode(cloud.library!);
      for (final loc in snapshot.locations.values) {
        loc.removeWhere((k, _) => locationFieldsSince.containsKey(k) || k == 'fv');
        if (loc['name'] == 'Libreria') loc['name'] = 'Libreria bianca';
      }
      await cloud.writeLibrary(snapshot.encode());

      await laptopSync.sync();
      await phoneSync.sync();
      for (final l in [laptop, phone]) {
        final b = l.locations.singleWhere((x) => x.isBookcase);
        expect(b.name, 'Libreria bianca');
        expect(b.colors?[BookcasePart.frame], 0xF4F1EA);
        expect(b.colors?[BookcasePart.wall], 0xC9DCE6);
      }
      expect(laptop.location(bookcase.id)!.colors?[BookcasePart.frame], 0xF4F1EA);
    });

    test('i colori tolti con l\'app nuova restano tolti', () async {
      final b = await laptop.saveBookcase(Location(
        name: 'Mensole',
        sides: Location.wallShelves(count: 2, widthCm: 60),
        colors: BookcaseColors({BookcasePart.wall: 0xC9DCE6}),
      ));
      await laptopSync.sync();
      await phoneSync.sync();
      expect(phone.locations.singleWhere((x) => x.isBookcase).colors?[BookcasePart.wall], 0xC9DCE6);
      await laptop.saveLocation(laptop.location(b.id)!..colors = null);
      await laptopSync.sync();
      await phoneSync.sync();
      expect(phone.locations.singleWhere((x) => x.isBookcase).colors, isNull);
    });
  });

  group('un dispositivo che si aggiorna dopo essersi sincronizzato con l\'app di prima', () {
    /// Come l'app di prima quando riceve dal cloud dati che non conosce: li
    /// ha nella «base» ma non li salva, e non segna quali campi conosce.
    Future<void> phoneHadOldApp() async {
      await phone.applySync((w) async {
        for (final l in phone.locations) {
          await w.putLocation(l.id!, l.toMap()..removeWhere((k, _) => locationFieldsSince.containsKey(k)));
        }
        for (final i in phone.items) {
          await w.putItem(i.id!, i.toMap()..removeWhere((k, _) => itemFieldsSince.containsKey(k)));
        }
      });
      await phone.setSyncValue('fields', null);
    }

    Location wallShelves(Library l) => l.locations.singleWhere((x) => x.isBookcase);

    Future<Location> coloredWallShelves() async {
      final b = await laptop.saveBookcase(Location(name: 'Mensole', sides: Location.wallShelves(count: 2, widthCm: 60)));
      await laptopSync.sync();
      await phoneSync.sync();
      // Sul computer (app nuova) sceglie i colori, il telefono ha l'app di prima.
      await laptop.saveLocation(laptop.location(b.id)!
        ..colors = BookcaseColors({BookcasePart.wallShelves: 0xF4F1EA, BookcasePart.wall: 0xC9DCE6}));
      await laptopSync.sync();
      await phoneSync.sync();
      await phoneHadOldApp();
      expect(wallShelves(phone).colors, isNull);
      return b;
    }

    test('i colori di mensole e muro arrivano appena si aggiorna, e non si cancellano', () async {
      await coloredWallShelves();

      // Alla prima sincronizzazione con l'app nuova arrivano, anche se nel
      // frattempo nessuno ha cambiato niente...
      final first = await phoneSync.sync();
      expect(first.updated, greaterThan(0));
      expect(wallShelves(phone).colors?[BookcasePart.wallShelves], 0xF4F1EA);
      expect(wallShelves(phone).colors?[BookcasePart.wall], 0xC9DCE6);

      // ...e dopo altre modifiche da tutte e due le parti restano ovunque.
      await laptop.save(Item(title: 'Dal computer'));
      await phone.save(Item(title: 'Dal telefono'));
      await laptopSync.sync();
      await phoneSync.sync();
      await laptopSync.sync();
      for (final l in [phone, laptop]) {
        expect(wallShelves(l).colors?[BookcasePart.wall], 0xC9DCE6);
        expect(l.items.map((i) => i.title).toSet(), {'Dal computer', 'Dal telefono'});
      }
      expect(SyncSnapshot.decode(cloud.library!).locations.values.where((m) => m['colors'] != null), hasLength(1));
    });

    test('colori cambiati sul computer intanto arrivano', () async {
      final b = await coloredWallShelves();
      await laptop.saveLocation(laptop.location(b.id)!..colors = BookcaseColors({BookcasePart.wall: 0x223344}));
      await laptopSync.sync();
      await phoneSync.sync();
      expect(wallShelves(phone).colors?.values, {BookcasePart.wall: 0x223344});
    });

    test('dopo l\'aggiornamento i colori tolti sul telefono restano tolti', () async {
      await coloredWallShelves();
      await phoneSync.sync();
      await phone.saveLocation(wallShelves(phone)..colors = null);
      await phoneSync.sync();
      await laptopSync.sync();
      expect(wallShelves(laptop).colors, isNull);
      expect(wallShelves(phone).colors, isNull);
    });

    test('le mensole eliminate sul computer spariscono anche dal telefono', () async {
      final b = await coloredWallShelves();
      await laptop.deleteLocation(laptop.location(b.id)!);
      await laptopSync.sync();
      await phoneSync.sync();
      expect(phone.locations.where((x) => x.isBookcase), isEmpty);
      expect(SyncSnapshot.decode(cloud.library!).locations, isEmpty);
    });

    test('vale anche per i dati di acquisto (app fino alla 1.1.1)', () async {
      await laptop.save(Item(title: 'Comprato'));
      await laptopSync.sync();
      await phoneSync.sync();
      await laptop.save(byTitle(laptop, 'Comprato').copy()
        ..purchasePrice = 12.5
        ..purchaseStore = 'Libreria di prova');
      await laptopSync.sync();
      await phoneSync.sync();
      await phoneHadOldApp();
      expect(byTitle(phone, 'Comprato').purchasePrice, isNull);

      await phoneSync.sync();
      await phone.save(byTitle(phone, 'Comprato').copy()..notes = 'dal telefono');
      await phoneSync.sync();
      await laptopSync.sync();
      for (final l in [phone, laptop]) {
        final i = byTitle(l, 'Comprato');
        expect(i.purchasePrice, 12.5);
        expect(i.purchaseStore, 'Libreria di prova');
        expect(i.notes, 'dal telefono');
      }
    });

    test('un valore che c\'è sul dispositivo non viene sostituito', () {
      final base = {'name': 'Mensole', 'colors': {'wall': '#C9DCE6'}};
      final mine = {'name': 'Mensole', 'colors': {'wall': '#112233'}, 'fv': locationFieldsVersion};
      expect(withMissingFieldsFrom(mine, base, knew: 1, since: locationFieldsSince)['colors'], {'wall': '#112233'});
      final without = {'name': 'Mensole', 'fv': locationFieldsVersion};
      expect(withMissingFieldsFrom(without, base, knew: 1, since: locationFieldsSince)['colors'], {'wall': '#C9DCE6'});
      expect(withMissingFieldsFrom(without, base, knew: 2, since: locationFieldsSince).containsKey('colors'), isFalse);
    });
  });

  test('una copertina cambiata arriva e quella vecchia sparisce dal cloud', () async {
    final a = await phone.save(Item(title: 'Con copertina'), cover: Uint8List.fromList([1, 1, 1]));
    await phoneSync.sync();
    await laptopSync.sync();
    final old = cloud.covers.keys.single;

    await phone.save(a.copy(), cover: Uint8List.fromList([2, 2, 2]));
    await phoneSync.sync();
    await laptopSync.sync();
    expect(await laptop.cover(byTitle(laptop, 'Con copertina').id!), [2, 2, 2]);
    expect(cloud.covers.keys, isNot(contains(old)));
    expect(cloud.covers, hasLength(1));
  });

  test('se il file nel cloud viene cancellato, il dispositivo lo ricrea senza perdere niente', () async {
    await phone.save(Item(title: 'Al sicuro'));
    await phoneSync.sync();
    cloud.library = null;
    cloud.covers.clear();
    await phoneSync.sync();
    expect(phone.items.single.title, 'Al sicuro');
    expect(SyncSnapshot.decode(cloud.library!).items, hasLength(1));
  });

  test('i volumi senza identificativo ne ricevono uno stabile', () async {
    final db = await newDatabaseFactoryMemory().openDatabase('senza-uid');
    await intMapStoreFactory.store('items').add(db, {'title': 'Senza identificativo', 'kind': 'book'});
    final l = Library(db);
    await l.load();
    final uid = l.items.single.uid;
    expect(uid, isNotNull);
    await l.load();
    expect(l.items.single.uid, uid);
  });

  test('80 e 80.0 sono la stessa misura (il web non li distingue)', () {
    expect(
      deepEquals(
        {
          'w': 80,
          'l': [1.0],
        },
        {
          'w': 80.0,
          'l': [1],
        },
      ),
      isTrue,
    );
    expect(deepEquals({'w': 80}, {'w': 81}), isFalse);
  });

  test('molte copertine passano tutte, anche in parallelo', () async {
    for (var n = 0; n < 40; n++) {
      await phone.save(Item(title: 'Libro $n'), cover: Uint8List.fromList([n, n + 1, n + 2]));
    }
    await phoneSync.sync();
    expect(cloud.covers, hasLength(40));
    await laptopSync.sync();
    for (final i in laptop.items) {
      final n = int.parse(i.title.split(' ').last);
      expect(await laptop.cover(i.id!), [n, n + 1, n + 2]);
    }
  });
}
