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
import 'package:kataloga/data/backup.dart';
import 'package:kataloga/data/library.dart';
import 'package:kataloga/models/duplicate.dart';
import 'package:kataloga/models/item.dart';
import 'package:kataloga/sync/cloud_store.dart';
import 'package:kataloga/sync/merge.dart';
import 'package:kataloga/sync/snapshot.dart';
import 'package:kataloga/sync/sync_engine.dart';
import 'package:kataloga/ui/view_settings.dart';
import 'package:sembast/sembast_memory.dart';

var _dbCount = 0;

Future<Library> newLibrary() async {
  final library = Library(await newDatabaseFactoryMemory().openDatabase('readers-${_dbCount++}'));
  await library.load();
  return library;
}

Item byTitle(Library l, String title) => l.items.singleWhere((i) => i.title == title);

void main() {
  group('lettori di un volume', () {
    test('ognuno ha la sua data; «letto» vuol dire che qualcuno l\'ha letto', () {
      final i = Item(title: 'Libro inventato');
      i.setReadBy('Anna', true, date: DateTime(2025, 8, 14));
      i.setReadBy('Marco', true);
      expect(i.read, isTrue);
      expect(i.readBy, ['Anna', 'Marco']);
      expect(i.readOn, {'Anna': DateTime(2025, 8, 14)});
      i.setReadBy('Anna', false);
      expect(i.readBy, ['Marco']);
      expect(i.readOn, isEmpty);
      i.setReadBy('Marco', false);
      expect(i.read, isFalse);
    });

    test('il primo lettore di un libro già letto prende la sua data', () {
      final i = Item(title: 'Letto prima', read: true, readDate: DateTime(2020, 5, 1));
      i.setReadBy('Anna', true);
      expect(i.readOn['Anna'], DateTime(2020, 5, 1));
      i.setReadBy('Marco', true);
      expect(i.readOn.containsKey('Marco'), isFalse);
    });

    test('si salvano e si rileggono, e «Duplica» tiene di chi è ma non chi l\'ha letto', () {
      final i = Item(title: 'Volume 1', owners: ['Anna'])..setReadBy('Marco', true, date: DateTime(2024, 1, 2));
      final back = Item.fromMap(i.toMap());
      expect(back.owners, ['Anna']);
      expect(back.readBy, ['Marco']);
      expect(back.readOn, {'Marco': DateTime(2024, 1, 2)});
      expect(i.toMap()['readOn'], {'Marco': '2024-01-02'});
      final copy = duplicateOf(i);
      expect(copy.owners, ['Anna']);
      expect(copy.readBy, isEmpty);
      expect(Item(title: 'Senza').toMap().keys, isNot(contains('owners')));
    });
  });

  group('elenco dei lettori', () {
    test('cambiare o togliere un nome vale anche per i volumi', () async {
      final l = await newLibrary();
      expect(l.shared, isFalse);
      await l.setPeople([' Anna ', 'Marco', '', 'Anna']);
      expect(l.people, ['Anna', 'Marco']);
      expect(l.shared, isTrue);
      await l.save(Item(title: 'Comune', owners: ['Anna', 'Marco'])..setReadBy('Anna', true, date: DateTime(2025, 1, 1)));
      await l.save(Item(title: 'Di Marco', owners: ['Marco'])..setReadBy('Marco', true));

      await l.renamePerson('Anna', 'Annalisa');
      expect(l.people, ['Annalisa', 'Marco']);
      expect(byTitle(l, 'Comune').owners, ['Annalisa', 'Marco']);
      expect(byTitle(l, 'Comune').readOn, {'Annalisa': DateTime(2025, 1, 1)});
      expect(l.ownedBy('Marco'), 2);
      expect(l.readByCount('Annalisa'), 1);

      await l.removePerson('Marco');
      expect(l.people, ['Annalisa']);
      expect(byTitle(l, 'Comune').owners, ['Annalisa']);
      expect(byTitle(l, 'Di Marco').owners, isEmpty);
      expect(byTitle(l, 'Di Marco').read, isFalse);
      expect(l.items, hasLength(2));
      expect(l.inPeopleOrder(['Ignoto', 'Annalisa']), ['Annalisa', 'Ignoto']);
    });

    test('il backup porta anche i lettori', () async {
      final a = await newLibrary();
      await a.setPeople(['Anna', 'Marco']);
      await a.save(Item(title: 'Comune', owners: ['Anna'])..setReadBy('Marco', true, date: DateTime(2025, 3, 4)));
      final contents = readBackup(await buildBackup(a));
      expect(contents.people, ['Anna', 'Marco']);

      final b = await newLibrary();
      await b.replaceAll(
        items: contents.items,
        locations: contents.locations,
        covers: contents.covers,
        people: contents.people,
      );
      expect(b.people, ['Anna', 'Marco']);
      expect(byTitle(b, 'Comune').readOn, {'Marco': DateTime(2025, 3, 4)});

      // Un backup senza lettori lascia la biblioteca di una persona sola.
      final solo = await newLibrary();
      await solo.save(Item(title: 'Mio'));
      expect(readBackup(await buildBackup(solo)).people, isEmpty);
    });
  });

  group('sincronizzazione dei lettori', () {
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

    test('l\'elenco e i nomi nei volumi arrivano, anche cambiati o tolti', () async {
      await laptop.setPeople(['Anna', 'Marco']);
      await laptop.save(Item(title: 'Comune', owners: ['Anna'])..setReadBy('Marco', true, date: DateTime(2025, 8, 14)));
      await syncAll();
      expect(phone.people, ['Anna', 'Marco']);
      expect(byTitle(phone, 'Comune').owners, ['Anna']);
      expect(byTitle(phone, 'Comune').readOn, {'Marco': DateTime(2025, 8, 14)});
      expect(byTitle(phone, 'Comune').read, isTrue);

      await phone.renamePerson('Anna', 'Annalisa');
      await syncAll();
      expect(laptop.people, ['Annalisa', 'Marco']);
      expect(byTitle(laptop, 'Comune').owners, ['Annalisa']);

      await laptop.removePerson('Marco');
      await syncAll();
      expect(phone.people, ['Annalisa']);
      expect(byTitle(phone, 'Comune').readBy, isEmpty);
      expect(byTitle(phone, 'Comune').read, isFalse);
    });

    test('due persone che segnano lo stesso libro, ognuna dal suo telefono, restano tutte e due', () async {
      await laptop.setPeople(['Anna', 'Marco']);
      await laptop.save(Item(title: 'Comune'));
      await syncAll();

      await laptop.save(byTitle(laptop, 'Comune').copy()
        ..setReadBy('Anna', true, date: DateTime(2025, 1, 10))
        ..owners = ['Anna']);
      await phone.save(byTitle(phone, 'Comune').copy()
        ..setReadBy('Marco', true, date: DateTime(2025, 2, 20))
        ..owners = ['Marco']);
      await phone.addPerson('Sofia');
      await syncAll();
      for (final l in [laptop, phone]) {
        final i = byTitle(l, 'Comune');
        expect(i.readBy.toSet(), {'Anna', 'Marco'});
        expect(i.readOn, {'Anna': DateTime(2025, 1, 10), 'Marco': DateTime(2025, 2, 20)});
        expect(i.owners.toSet(), {'Anna', 'Marco'});
        expect(l.people, ['Anna', 'Marco', 'Sofia']);
      }
    });

    test('la prima volta, con «unisci», i lettori dei due dispositivi si sommano', () async {
      await laptop.setPeople(['Anna']);
      await laptop.save(Item(title: 'Sul computer'));
      await laptopSync.sync();
      await phone.setPeople(['Marco', 'Anna']);
      await phone.save(Item(title: 'Sul telefono'));
      await phoneSync.sync(chooseFirst: (_) async => FirstSyncChoice.merge);
      await laptopSync.sync();
      expect(phone.people, ['Marco', 'Anna']);
      expect(laptop.people.toSet(), {'Anna', 'Marco'});
    });

    test('un nome scritto in un libro fa tornare il lettore tolto dall\'altra parte', () {
      final base = SyncSnapshot(people: ['Anna', 'Marco'], items: {
        'a': {'title': 'Libro', 'read': false, 'fv': itemFieldsVersion},
      });
      final local = SyncSnapshot(people: ['Anna', 'Marco'], items: {
        'a': {'title': 'Libro', 'read': true, 'readBy': ['Marco'], 'fv': itemFieldsVersion},
      });
      final remote = SyncSnapshot(people: ['Anna'], items: {
        'a': {'title': 'Libro', 'read': false, 'fv': itemFieldsVersion},
      });
      final merged = mergeSnapshots(base, local, remote);
      expect(merged.people, ['Anna', 'Marco']);
      expect(merged.items['a']!['readBy'], ['Marco']);
    });

    test('se dalle due parti si tolgono lettori diversi e non ne resta nessuno, il libro non è più letto', () {
      SyncRecord book(List<String> readers) => {
        'title': 'Libro',
        'read': readers.isNotEmpty,
        if (readers.isNotEmpty) 'readBy': readers,
        if (readers.contains('Anna')) 'readOn': {'Anna': '2025-01-01'},
        'fv': itemFieldsVersion,
      };
      final merged = mergeSnapshots(
        SyncSnapshot(items: {'a': book(['Anna', 'Marco'])}),
        SyncSnapshot(items: {'a': book(['Marco'])}),
        SyncSnapshot(items: {'a': book(['Anna'])}),
      );
      final a = merged.items['a']!;
      expect(a.containsKey('readBy'), isFalse);
      expect(a.containsKey('readOn'), isFalse);
      expect(a['read'], isFalse);
    });

    test('unione dei nomi: vale la parte che li ha cambiati, nell\'ordine di qui', () {
      expect(mergeNames(['A'], ['A'], ['A', 'B']), ['A', 'B']);
      expect(mergeNames(['A', 'B'], ['B', 'A'], ['A', 'B']), ['B', 'A']);
      expect(mergeNames(['A', 'B'], ['A', 'B', 'C'], ['B', 'D']), ['B', 'C', 'D']);
      expect(mergeNames(['A'], ['A'], null), isNull);
      expect(mergeNames(null, ['A'], ['B']), ['A', 'B']);
      expect(mergePeople(['A'], ['A'], null), ['A']);
      expect(mergePeople(null, ['A'], ['B', 'A']), ['A', 'B']);
      expect(mergePeople(['A', 'B'], ['A', 'B'], []), isEmpty);
      expect(mergePeople(null, null, null), isNull);
    });

    group('con un dispositivo che ha ancora l\'app di prima (fino a 1.1.6)', () {
      /// Il file nel cloud riscritto dall'app 1.1.6: non conosce i lettori,
      /// quindi li perde (elenco e campi dei volumi), come fa davvero, e
      /// intanto cambia altro con [change].
      Future<void> oldAppWrites({void Function(SyncRecord item)? change}) async {
        final snapshot = SyncSnapshot.decode(cloud.library!)..people = null;
        for (final item in snapshot.items.values) {
          item.removeWhere((k, _) => (itemFieldsSince[k] ?? 0) > 2);
          item['fv'] = 2;
          change?.call(item);
        }
        await cloud.writeLibrary(snapshot.encode());
      }

      test('non fa perdere lettori, proprietari e date, e le sue modifiche arrivano', () async {
        await laptop.setPeople(['Anna', 'Marco']);
        await laptop.save(Item(title: 'Comune', owners: ['Anna'])..setReadBy('Marco', true, date: DateTime(2025, 8, 14)));
        await laptopSync.sync();
        await oldAppWrites(change: (item) => item['notes'] = 'scritta con l\'app 1.1.6');
        expect(SyncSnapshot.decode(cloud.library!).people, isNull);

        await syncAll();
        for (final l in [laptop, phone]) {
          final i = byTitle(l, 'Comune');
          expect(i.notes, 'scritta con l\'app 1.1.6');
          expect(i.owners, ['Anna']);
          expect(i.readOn, {'Marco': DateTime(2025, 8, 14)});
          expect(l.people, ['Anna', 'Marco']);
        }
        // E il cloud li ha di nuovo.
        final inCloud = SyncSnapshot.decode(cloud.library!);
        expect(inCloud.people, ['Anna', 'Marco']);
        expect(inCloud.items.values.single['owners'], ['Anna']);
      });

      test('un file del cloud dell\'app di prima si legge, e l\'app di prima legge quello nuovo', () {
        final old = SyncSnapshot.fromJson({'items': {}, 'locations': {}});
        expect(old.people, isNull);
        expect(old.toJson().containsKey('people'), isFalse);
        final now = SyncSnapshot(people: []);
        expect(SyncSnapshot.decode(now.encode()).people, isEmpty);
        expect(now.sameAs(old), isFalse);
      });
    });

    test('un dispositivo che si aggiorna dopo essersi sincronizzato con la 1.1.6 riprende i lettori', () async {
      await laptop.setPeople(['Anna']);
      await laptop.save(Item(title: 'Comune'));
      await syncAll();
      await laptop.save(byTitle(laptop, 'Comune').copy()
        ..owners = ['Anna']
        ..setReadBy('Anna', true, date: DateTime(2025, 5, 6)));
      await laptopSync.sync();
      await phoneSync.sync();
      // Come l'app 1.1.6: ha ricevuto i campi nella «base» ma non li ha salvati.
      await phone.applySync((w) async {
        for (final i in phone.items) {
          await w.putItem(i.id!, i.toMap()..removeWhere((k, _) => (itemFieldsSince[k] ?? 0) > 2));
        }
      });
      await phone.setSyncValue('fields', encodeFieldsVersions((items: 2, locations: 2)));
      expect(byTitle(phone, 'Comune').owners, isEmpty);

      await phoneSync.sync();
      await phone.save(byTitle(phone, 'Comune').copy()..notes = 'dal telefono');
      await phoneSync.sync();
      await laptopSync.sync();
      for (final l in [phone, laptop]) {
        final i = byTitle(l, 'Comune');
        expect(i.owners, ['Anna']);
        expect(i.readOn, {'Anna': DateTime(2025, 5, 6)});
        expect(i.notes, 'dal telefono');
      }
    });
  });

  group('vista dell\'elenco', () {
    Item book(String title, {String? author, String? year, DateTime? added}) => Item(
      title: title,
      authors: [?author],
      published: year,
      addedOn: added,
    );

    test('ordina per titolo, cognome dell\'autore, anno e data di aggiunta', () {
      final items = [
        book('Beta', author: 'Mario Rossi', year: '2001', added: DateTime(2024, 1, 1)),
        book('Alfa', author: 'Bianchi, Luisa', year: '1999', added: DateTime(2025, 1, 1)),
        book('Gamma', added: DateTime(2023, 1, 1)),
      ];
      List<String> titles(ViewSettings v) => sortItems(items, v).map((i) => i.title).toList();
      expect(titles(const ViewSettings()), ['Alfa', 'Beta', 'Gamma']);
      expect(titles(const ViewSettings(reverse: true)), ['Gamma', 'Beta', 'Alfa']);
      expect(titles(const ViewSettings(sort: SortBy.author)), ['Alfa', 'Beta', 'Gamma']);
      expect(titles(const ViewSettings(sort: SortBy.author, reverse: true)), ['Beta', 'Alfa', 'Gamma']);
      expect(titles(const ViewSettings(sort: SortBy.year)), ['Beta', 'Alfa', 'Gamma']);
      expect(titles(const ViewSettings(sort: SortBy.year, reverse: true)), ['Alfa', 'Beta', 'Gamma']);
      expect(titles(const ViewSettings(sort: SortBy.added)), ['Alfa', 'Beta', 'Gamma']);
      expect(titles(const ViewSettings(sort: SortBy.added, reverse: true)), ['Gamma', 'Beta', 'Alfa']);
    });

    test('le scelte si salvano sul dispositivo e una scelta sconosciuta torna quella di partenza', () async {
      const v = ViewSettings(style: ListStyle.table, sort: SortBy.year, detail: DetailPlacement.bottom, splitBottom: 0.7);
      final back = ViewSettings.decode(v.encode());
      expect(back.style, ListStyle.table);
      expect(back.sort, SortBy.year);
      expect(back.detail, DetailPlacement.bottom);
      expect(back.splitBottom, 0.7);
      expect(ViewSettings.decode('{"style":"nuovo"}').style, ListStyle.rows);
      expect(ViewSettings.decode('non json').sort, SortBy.title);

      final l = await newLibrary();
      await l.setViewSettings(v.encode());
      expect(ViewSettings.decode(l.viewSettings).style, ListStyle.table);
    });
  });
}
