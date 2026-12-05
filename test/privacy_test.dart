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
import 'package:kataloga/l10n/app_localizations.dart';
import 'package:kataloga/lookup/online_lookup.dart';
import 'package:kataloga/ui/privacy.dart';
import 'package:kataloga/ui/theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sembast/sembast_memory.dart';

void main() {
  tearDown(() => onlineLookup.value = true);

  Future<void> open(WidgetTester tester, Library library) async {
    tester.view.physicalSize = const Size(900, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: buildTheme(Brightness.light),
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(onPressed: () => showPrivacy(context, library), child: const Text('Apri')),
        ),
      ),
    ));
    await tester.tap(find.text('Apri'));
    await tester.pumpAndSettle();
  }

  testWidgets('la pagina privacy spiega il proxy, con le parti importanti in grassetto', (tester) async {
    final db = await tester.runAsync(() => newDatabaseFactoryMemory().openDatabase('privacy'));
    final library = Library(db!);
    await tester.runAsync(library.load);
    await open(tester, library);
    expect(find.text('Il proxy di Katáloga'), findsOneWidget);
    expect(find.text('Cosa ricevono i cataloghi'), findsOneWidget);
    expect(find.text('Come trattano questi dati'), findsOneWidget);
    // Per ogni tipo di ricerca, chi vede l'indirizzo IP.
    expect(find.textContaining('Ricerca dall\'app Android', findRichText: true), findsOneWidget);
    expect(find.textContaining('Ricerca dal sito web', findRichText: true), findsOneWidget);
    expect(find.text('Titolare e diritti'), findsOneWidget);
    expect(find.text('Memoria del browser e cookie'), findsOneWidget);
    expect(find.text('Sicurezza, minori e modifiche'), findsOneWidget);

    final bridge = find.textContaining('non vengono salvati', findRichText: true);
    expect(bridge, findsOneWidget);
    final bold = <String?>[];
    tester.widget<RichText>(bridge).text.visitChildren((span) {
      if (span is TextSpan && span.style?.fontWeight == FontWeight.bold) bold.add(span.text);
      return true;
    });
    expect(bold, ['a ogni ricerca tramite ISBN, e solo per quella', 'non vengono salvati']);
    // Gli asterischi non si vedono.
    expect(find.textContaining('**', findRichText: true), findsNothing);
  });

  testWidgets('in cima alla privacy si spegne la ricerca online, e resta spenta', (tester) async {
    final db = await tester.runAsync(() => newDatabaseFactoryMemory().openDatabase('interruttore'));
    final library = Library(db!);
    await tester.runAsync(library.load);
    await open(tester, library);
    final toggle = find.widgetWithText(SwitchListTile, 'Ricerca online nei cataloghi');
    expect(tester.widget<SwitchListTile>(toggle).value, isTrue);
    expect(find.textContaining('Accesa:'), findsOneWidget);

    await tester.runAsync(() async {
      await tester.tap(toggle);
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pump();
    expect(onlineLookup.value, isFalse);
    expect(tester.widget<SwitchListTile>(toggle).value, isFalse);
    expect(find.textContaining('Spenta: Katáloga non contatta né il proxy né i cataloghi'), findsOneWidget);

    // Riaprendo l'app (stesso database) è ancora spenta.
    onlineLookup.value = true;
    await tester.runAsync(Library(db).load);
    expect(onlineLookup.value, isFalse);
  });

  test('in ogni lingua gli asterischi del grassetto sono a coppie', () async {
    for (final locale in AppLocalizations.supportedLocales) {
      final t = await AppLocalizations.delegate.load(locale);
      expect('**'.allMatches(t.privacyBridge).length, 4, reason: locale.toString());
    }
  });
}
