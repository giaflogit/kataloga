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

import 'package:flutter_test/flutter_test.dart';
import 'package:kataloga/data/library.dart';
import 'package:kataloga/l10n/l10n.dart';
import 'package:kataloga/lookup/languages.dart';
import 'package:kataloga/main.dart';
import 'package:kataloga/models/item.dart';
import 'package:kataloga/models/location.dart';
import 'package:kataloga/sync/sync_engine.dart';
import 'package:kataloga/ui/home_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sembast/sembast_memory.dart';

Future<Library> newLibrary(String name) async {
  final library = Library(await newDatabaseFactoryMemory().openDatabase(name));
  await library.load();
  return library;
}

/// Aspetta che la lingua scelta sia salvata e l'app ridisegnata.
Future<void> settleLanguage(WidgetTester tester, Library library, String code) async {
  for (var i = 0; i < 50 && library.language.value != code; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
  }
  await tester.pumpAndSettle();
  expect(library.language.value, code);
}

/// Le chiavi e i segnaposto di un file di traduzioni.
Map<String, Set<String>> arbKeys(String file) {
  final json = jsonDecode(File('lib/l10n/$file').readAsStringSync()) as Map<String, Object?>;
  // {nome} e {nome, plural, ...}, non il testo dei casi come {1 volume}.
  final placeholders = RegExp(r'\{([a-z]\w*)(?=[,}])');
  return {
    for (final MapEntry(:key, :value) in json.entries)
      if (!key.startsWith('@')) key: placeholders.allMatches('$value').map((m) => m.group(1)!).toSet(),
  };
}

void main() {
  // Le prove che passano all'inglese tornano all'italiano, la lingua di
  // partenza delle altre prove.
  tearDown(() => setCurrentLocale(const Locale('it')));

  test('italiano e inglese hanno gli stessi testi, con gli stessi segnaposto', () {
    final it = arbKeys('app_it.arb'), en = arbKeys('app_en.arb');
    expect(en.keys.toSet(), it.keys.toSet());
    for (final key in it.keys) {
      expect(en[key], it[key], reason: key);
    }
  });

  test('la lingua segue il dispositivo, con l\'inglese per le lingue che mancano', () {
    expect(resolveAppLocale(null, const [Locale('it', 'IT')]), const Locale('it'));
    expect(resolveAppLocale(null, const [Locale('en', 'GB')]), const Locale('en'));
    expect(resolveAppLocale(null, const [Locale('de'), Locale('it')]), const Locale('it'));
    expect(resolveAppLocale(null, const [Locale('fr')]), const Locale('en'));
    expect(resolveAppLocale(null, null), const Locale('en'));
    expect(resolveAppLocale('it', const [Locale('en')]), const Locale('it'), reason: 'vale la scelta nel menu');
  });

  test('i nomi automatici dei ripiani restano in italiano ma si mostrano tradotti', () async {
    final library = await newLibrary('ripiani');
    final room = await library.saveLocation(Location(name: 'Studio'));
    final bookcase = await library.saveBookcase(
      Location(
        name: 'Libreria',
        parentId: room.id,
        sides: Location.uniformLayout(columns: 1, rows: 2, widthCm: 80, heightCm: 80),
      ),
    );
    final shelf = library.childrenOf(bookcase.id).first;
    expect(shelf.name, 'Ripiano 1');
    expect(library.pathLabel(shelf.id), 'Studio › Libreria › Ripiano 1');

    setCurrentLocale(const Locale('en'));
    expect(shelf.name, 'Ripiano 1', reason: 'il dato salvato non cambia');
    expect(shelf.label, 'Shelf 1');
    expect(library.pathLabel(shelf.id), 'Studio › Libreria › Shelf 1');
    expect(Location(name: 'Lato 2, ripiano 3').label, 'Side 2, shelf 3');
    expect(Location(name: 'Il mio ripiano').label, 'Il mio ripiano', reason: 'i nomi scelti restano come sono');
  });

  test('testi fuori dalle schermate in inglese', () {
    setCurrentLocale(const Locale('en'));
    expect(Item(title: 'Example', kind: ItemKind.magazine, issueNumber: '42').displayTitle, 'Example no. 42');
    expect(ItemKind.magazine.label, 'Magazine');
    expect(languageName('ita'), 'Italian');
    expect(const SyncResult(added: 1, updated: 2).summary, 'From the cloud: 1 new, 2 updated.');
    expect(tr.ordinal(1), '1st');
    expect(tr.ordinal(2), '2nd');
    expect(tr.ordinal(3), '3rd');
    expect(tr.ordinal(4), '4th');
    expect(tr.ordinal(11), '11th');
    expect(tr.ordinal(12), '12th');
    expect(tr.ordinal(22), '22nd');
    expect(tr.joinAnd(['A', 'B', 'C']), 'A, B and C');

    setCurrentLocale(const Locale('it'));
    expect(tr.ordinal(3), '3°');
    expect(languageName('eng'), 'Inglese');
    expect(const SyncResult(added: 1, updated: 2).summary, 'Dal cloud: 1 nuovo, 2 aggiornati.');
  });

  testWidgets('l\'app è in inglese su un dispositivo inglese e si può passare all\'italiano', (tester) async {
    tester.platformDispatcher.localesTestValue = const [Locale('en', 'US')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    // Uno schermo da telefono.
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final library = (await tester.runAsync(() => newLibrary('lingua')))!;
    await tester.pumpWidget(KatalogaApp(library: library));
    await tester.pumpAndSettle();

    // Al primo avvio, le note legali in inglese.
    expect(find.text('Before you start'), findsOneWidget);
    expect(find.text('No warranty'), findsOneWidget);
    expect(find.text('Limitation of liability'), findsOneWidget);
    // Dalle bandierine si cambia lingua già qui, e si torna indietro.
    final inDialog = find.byType(AlertDialog);
    await tester.tap(find.descendant(of: inDialog, matching: find.byTooltip('Italiano')));
    await settleLanguage(tester, library, 'it');
    expect(find.text('Prima di iniziare'), findsOneWidget);
    expect(find.text('Nessuna garanzia'), findsOneWidget);
    await tester.tap(find.descendant(of: inDialog, matching: find.byTooltip('English')));
    await settleLanguage(tester, library, 'en');
    expect(find.text('Before you start'), findsOneWidget);
    await tester.tap(find.text('I have read and accept'));
    for (var i = 0; i < 50 && find.text('Before you start').evaluate().isNotEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(find.text('Before you start'), findsNothing);

    expect(find.text('My library'), findsOneWidget);
    expect(find.text('Your library is empty'), findsOneWidget);
    expect(find.text('Bookcases'), findsOneWidget);
    expect(find.text('Readers'), findsOneWidget);
    expect(tr.myLibrary, 'My library', reason: 'anche i testi fuori dalle schermate');

    await tester.tap(find.byTooltip('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Language'));
    await tester.pumpAndSettle();
    expect(find.text('App language'), findsOneWidget);
    expect(find.text('Now: English'), findsOneWidget);
    await tester.tap(find.text('Italiano'));
    await settleLanguage(tester, library, 'it');

    expect(find.text('La mia biblioteca'), findsOneWidget);
    expect(find.text('Librerie'), findsOneWidget);
    expect(find.text('Lettori'), findsOneWidget);
    // Le note legali dal menu, ora in italiano.
    await tester.tap(find.byTooltip('Altro'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Note legali'));
    await tester.pumpAndSettle();
    expect(find.text('Nessuna garanzia'), findsOneWidget);
    // Le voci del menu citate nelle note si aprono con un tocco, sopra le note.
    await tester.ensureVisible(find.textContaining('⋮ › Privacy', findRichText: true));
    await tester.pumpAndSettle();
    await tester.tapOnText(find.textRange.ofSubstring('⋮ › Privacy'));
    await tester.pumpAndSettle();
    expect(find.text('Per Katáloga la tua privacy è fondamentale!'), findsOneWidget);
    await tester.tap(find.text('Chiudi').last);
    await tester.pumpAndSettle();
    expect(find.text('Per Katáloga la tua privacy è fondamentale!'), findsNothing);
    await tester.ensureVisible(find.textContaining('⋮ › Informazioni e versione', findRichText: true));
    await tester.pumpAndSettle();
    await tester.tapOnText(find.textRange.ofSubstring('⋮ › Informazioni e versione'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Versione '), findsOneWidget);
    await tester.tap(find.text('Chiudi').last);
    await tester.pumpAndSettle();
    expect(find.text('Nessuna garanzia'), findsOneWidget);
    await tester.tap(find.text('Chiudi'));
    await tester.pumpAndSettle();
    // Anche i componenti Material parlano italiano.
    expect(MaterialLocalizations.of(tester.element(find.byType(HomePage))).backButtonTooltip, 'Indietro');

    // La scelta resta dopo un riavvio.
    final again = Library(library.dbForTests);
    await tester.runAsync(again.load);
    expect(again.language.value, 'it');

    // La bandierina inglese in cima alla biblioteca riporta l'inglese.
    await tester.tap(find.byTooltip('English'));
    await settleLanguage(tester, library, 'en');
    expect(find.text('My library'), findsOneWidget);
  });
}
