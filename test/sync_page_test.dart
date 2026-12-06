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
import 'package:kataloga/models/item.dart';
import 'package:kataloga/sync/cloud_store.dart';
import 'package:kataloga/sync/google_auth.dart';
import 'package:kataloga/sync/sync_controller.dart';
import 'package:kataloga/sync/sync_engine.dart';
import 'package:kataloga/ui/sync_page.dart';
import 'package:kataloga/ui/theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sembast/sembast_memory.dart';

/// Accesso a Google finto: dà sempre un token, senza finestre.
class FakeAuth implements GoogleDriveAuth {
  FakeAuth({this.configured = true});
  var disconnected = false, warmedUp = 0;
  @override
  final bool configured;
  @override
  void warmUp() => warmedUp++;
  @override
  bool get needsUserGesture => false;
  @override
  Future<bool> hasFreshToken() async => true;
  @override
  Future<String> token({bool interactive = false}) async => 'token';
  @override
  Future<void> forget(String token) async {}
  @override
  Future<void> disconnect() async => disconnected = true;
}

/// Lascia lavorare il database (vero asincrono) finché [done] non è vero.
Future<void> waitFor(WidgetTester tester, bool Function() done) async {
  for (var i = 0; i < 100 && !done(); i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump(const Duration(milliseconds: 100));
  }
  expect(done(), isTrue);
}

void main() {
  testWidgets('collegare Google Drive con una biblioteca già nel Drive: si sceglie di unirle', (tester) async {
    final cloud = MemoryCloudStore();
    late Library library;
    await tester.runAsync(() async {
      final other = Library(await newDatabaseFactoryMemory().openDatabase('altro'));
      await other.load();
      await other.save(Item(title: 'Libro del Drive'));
      await other.save(Item(title: 'Comune', isbn: '9788845200000'));
      await SyncEngine(other, cloud).sync();
      library = Library(await newDatabaseFactoryMemory().openDatabase('questo'));
      await library.load();
      await library.save(Item(title: 'Comune', isbn: '978-88-452-0000-0'));
    });
    final auth = FakeAuth();
    final sync = SyncController(library, store: cloud, auth: auth);

    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(Brightness.light),
        home: SyncPage(sync: sync),
      ),
    );
    expect(find.text('Collega Google Drive'), findsOneWidget);

    await tester.tap(find.text('Collega Google Drive'));
    await waitFor(tester, () => find.text('Nel tuo Drive c\'è già una biblioteca').evaluate().isNotEmpty);
    expect(find.textContaining('Nel Drive ci sono 2 volumi, su questo dispositivo 1'), findsOneWidget);

    await tester.tap(find.text('Unisci le due (consigliato)'));
    await waitFor(tester, () => sync.status == SyncStatus.idle);
    await tester.pump(const Duration(seconds: 1));

    expect(library.items.map((i) => i.title).toSet(), {'Libro del Drive', 'Comune'});
    expect(find.text('prova@example.com'), findsOneWidget);
    expect(find.textContaining('Ultima sincronizzazione oggi alle'), findsOneWidget);
    expect(find.text('Sincronizza ora'), findsOneWidget);

    await tester.tap(find.text('Scollega'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Scollega'));
    await waitFor(tester, () => auth.disconnected);
    await tester.pumpAndSettle();
    expect(find.text('Collega Google Drive'), findsOneWidget);
    expect(library.items, hasLength(2), reason: 'scollegando i libri restano');
    sync.dispose();
  });

  testWidgets('l\'accesso a Google si prepara solo aprendo la pagina della sincronizzazione', (tester) async {
    late Library library;
    await tester.runAsync(() async {
      library = Library(await newDatabaseFactoryMemory().openDatabase('mai'));
      await library.load();
    });
    final auth = FakeAuth();
    final sync = SyncController(library, store: MemoryCloudStore(), auth: auth);
    await tester.runAsync(sync.start);
    expect(auth.warmedUp, 0, reason: 'senza sincronizzazione attiva non si contatta Google');

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(onPressed: () => openSyncPage(context, sync), child: const Text('apri')),
        ),
      ),
    );
    await tester.tap(find.text('apri'));
    await tester.pumpAndSettle();
    expect(find.text('Collega Google Drive'), findsOneWidget);
    expect(auth.warmedUp, 1);
    sync.dispose();
  });

  testWidgets('senza configurazione Google la pagina lo dice', (tester) async {
    late Library library;
    await tester.runAsync(() async {
      library = Library(await newDatabaseFactoryMemory().openDatabase('vuota'));
      await library.load();
    });
    final sync = SyncController(library, store: MemoryCloudStore(), auth: FakeAuth(configured: false));
    await tester.pumpWidget(MaterialApp(home: SyncPage(sync: sync)));
    expect(find.textContaining('non è ancora attiva'), findsOneWidget);
    expect(find.text('Collega Google Drive'), findsNothing);
  });
}
