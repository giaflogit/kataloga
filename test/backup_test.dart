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
import 'package:kataloga/data/backup.dart';
import 'package:kataloga/data/library.dart';
import 'package:kataloga/models/item.dart';
import 'package:kataloga/models/location.dart';
import 'package:kataloga/ui/backup_actions.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sembast/sembast_memory.dart';

Future<Library> newLibrary(String name) async {
  final library = Library(await newDatabaseFactoryMemory().openDatabase(name));
  await library.load();
  return library;
}

void main() {
  test('un backup riporta tutto com\'era: volumi, luoghi, librerie, copertine, tag', () async {
    final a = await newLibrary('a');
    final room = await a.saveLocation(Location(name: 'Stanza di prova'));
    final bookcase = await a.saveBookcase(Location(
        name: 'Libreria di prova',
        parentId: room.id,
        sides: Location.uniformLayout(columns: 1, rows: 2, widthCm: 80, heightCm: 80)));
    final shelf = a.childrenOf(bookcase.id).first;
    final item = await a.save(Item(title: 'Libro inventato', tags: ['prova']), cover: Uint8List.fromList([1, 2, 3]));
    await a.placeItem(item, shelf.id, 1);
    expect(a.backupDue, isTrue);

    final bytes = await buildBackup(a);
    await a.markBackedUp();
    expect(a.backupDue, isFalse);
    expect(isKatalogaBackup(bytes), isTrue);

    final b = await newLibrary('b');
    await b.save(Item(title: 'Da sostituire'));
    final contents = readBackup(bytes);
    expect(contents.items, hasLength(1));
    await b.replaceAll(items: contents.items, locations: contents.locations, covers: contents.covers);
    expect(b.items.single.title, 'Libro inventato');
    expect(b.items.single.tags, ['prova']);
    expect(b.pathLabel(b.items.single.locationId), 'Stanza di prova › Libreria di prova › Ripiano 1');
    expect(await b.cover(b.items.single.id!), [1, 2, 3]);
    expect(b.location(bookcase.id)!.isBookcase, isTrue);
  });

  test('un file qualunque non viene preso per un backup', () {
    expect(isKatalogaBackup(Uint8List.fromList([1, 2, 3])), isFalse);
    expect(() => readBackup(Uint8List.fromList([1, 2, 3])), throwsA(isA<BackupException>()));
  });

  testWidgets('sul sito il promemoria del backup dice che i dati stanno solo nel browser', (tester) async {
    final library = (await tester.runAsync(() => newLibrary('promemoria')))!;
    await tester.runAsync(() => library.save(Item(title: 'Libro inventato')));
    Future<void> show({required bool web}) =>
        tester.pumpWidget(MaterialApp(home: Scaffold(body: BackupReminder(library: library, web: web))));

    await show(web: true);
    expect(find.text('Non hai ancora salvato un backup.'), findsOneWidget);
    expect(find.textContaining('la biblioteca sta solo nella memoria di questo browser'), findsOneWidget);

    // Nell'app Android i dati stanno nella memoria del dispositivo: niente avviso.
    await show(web: false);
    expect(find.textContaining('memoria di questo browser'), findsNothing);
  });

  test('sul sito il file scaricato conta come backup salvato; nell\'app solo se si sceglie dove', () {
    // Sul sito il browser scarica il file da solo e il salvataggio risponde
    // sempre null: prima per questo il promemoria non spariva mai.
    expect(backupFileSaved(null, web: true), isTrue);
    expect(backupFileSaved(null, web: false), isFalse);
    expect(backupFileSaved(Uri.parse('content://documenti/kataloga-backup.zip'), web: false), isTrue);
  });

  for (final web in [true, false]) {
    testWidgets('dopo il salvataggio il promemoria sparisce (${web ? 'sito' : 'app'})', (tester) async {
      final library = (await tester.runAsync(() => newLibrary('promemoria-salvato-$web')))!;
      await tester.runAsync(() => library.save(Item(title: 'Libro inventato')));
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: ListenableBuilder(
            listenable: library,
            builder: (context, _) => BackupReminder(
              library: library,
              web: web,
              // Come risponde davvero il salvataggio: sul sito sempre null.
              saveFile: (bytes, {required dialogTitle, required web}) async =>
                  backupFileSaved(web ? null : Uri.parse('content://documenti/backup.zip'), web: web),
            ),
          ),
        ),
      ));
      expect(find.text('Non hai ancora salvato un backup.'), findsOneWidget);

      await tester.tap(find.text('Salva backup'));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pumpAndSettle();
      expect(find.text('Non hai ancora salvato un backup.'), findsNothing);
      expect(library.lastBackup, isNotNull);
      expect(find.textContaining(web ? 'Backup scaricato: 1 volume' : 'Backup salvato: 1 volume'), findsOneWidget);
    });
  }

  testWidgets('se si rinuncia a salvare, il promemoria resta', (tester) async {
    final library = (await tester.runAsync(() => newLibrary('promemoria-rinuncia')))!;
    await tester.runAsync(() => library.save(Item(title: 'Libro inventato')));
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: BackupReminder(
          library: library,
          web: false,
          saveFile: (bytes, {required dialogTitle, required web}) async => backupFileSaved(null, web: web),
        ),
      ),
    ));
    await tester.tap(find.text('Salva backup'));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pumpAndSettle();
    expect(find.text('Non hai ancora salvato un backup.'), findsOneWidget);
    expect(library.lastBackup, isNull);
  });
}
