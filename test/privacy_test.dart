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
  tearDown(() {
    onlineLookup.value = false;
    onlineLookupAsked.value = false;
  });

  Future<void> open(WidgetTester tester, Library library) async {
    tester.view.physicalSize = const Size(900, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(Brightness.light),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(onPressed: () => showPrivacy(context, library), child: const Text('Apri')),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Apri'));
    await tester.pumpAndSettle();
  }

  testWidgets('la pagina privacy spiega il proxy, con le parti importanti in grassetto', (tester) async {
    final db = await tester.runAsync(() => newDatabaseFactoryMemory().openDatabase('privacy'));
    final library = Library(db!);
    await tester.runAsync(library.load);
    await open(tester, library);
    // L'informativa si apre con questa frase, sopra l'interruttore.
    final opening = find.text('Per Katáloga la tua privacy è fondamentale!');
    expect(opening, findsOneWidget);
    expect(
      tester.getTopLeft(opening).dy,
      lessThan(tester.getTopLeft(find.widgetWithText(SwitchListTile, 'Ricerca online nei cataloghi')).dy),
    );
    // Subito dopo, l'impegno del titolare, sempre sopra l'interruttore.
    final commitment = find.textContaining('privacy by design', findRichText: true);
    expect(commitment, findsOneWidget);
    expect(tester.getTopLeft(commitment).dy, greaterThan(tester.getTopLeft(opening).dy));
    expect(
      tester.getTopLeft(commitment).dy,
      lessThan(tester.getTopLeft(find.widgetWithText(SwitchListTile, 'Ricerca online nei cataloghi')).dy),
    );
    // Le sezioni, nell'ordine: ogni cosa è detta una volta sola.
    final sections = [
      'Ricerca per ISBN',
      'Il proxy di Katáloga',
      'Google Drive',
      'Sito, browser e fotocamera',
      'Se scrivi al titolare',
      'I tuoi diritti',
    ];
    for (var i = 0; i < sections.length; i++) {
      final top = tester.getTopLeft(find.text(sections[i])).dy;
      if (i > 0) expect(top, greaterThan(tester.getTopLeft(find.text(sections[i - 1])).dy));
    }
    // Dall'app e dal sito tutto passa dal proxy: i cataloghi non vedono l'IP.
    expect(find.textContaining('tutte le richieste ai cataloghi passano dal proxy', findRichText: true), findsOneWidget);
    expect(find.textContaining('arrivare dal proxy e non vedono il tuo indirizzo IP', findRichText: true), findsOneWidget);
    // L'informativa completa è a un tocco, in fondo.
    expect(find.textContaining('kataloga/blob/main/PRIVACY.md', findRichText: true), findsOneWidget);

    final bridge = find.textContaining('non vengono salvati', findRichText: true);
    expect(bridge, findsOneWidget);
    final bold = <String?>[];
    tester.widget<RichText>(bridge).text.visitChildren((span) {
      if (span is TextSpan && span.style?.fontWeight == FontWeight.bold) bold.add(span.text);
      return true;
    });
    expect(bold, ['a ogni ricerca tramite ISBN, e solo per quella', 'non vengono salvati', 'non il libro cercato']);
    // Gli asterischi non si vedono.
    expect(find.textContaining('**', findRichText: true), findsNothing);
  });

  testWidgets('in cima alla privacy la ricerca online si accende e si spegne, e la scelta resta', (tester) async {
    final db = await tester.runAsync(() => newDatabaseFactoryMemory().openDatabase('interruttore'));
    final library = Library(db!);
    await tester.runAsync(library.load);
    await open(tester, library);
    final toggle = find.widgetWithText(SwitchListTile, 'Ricerca online nei cataloghi');
    // Spenta finché non si dà il consenso.
    expect(tester.widget<SwitchListTile>(toggle).value, isFalse);
    expect(find.textContaining('Accendendola dai il consenso'), findsOneWidget);

    Future<void> tapToggle() async {
      await tester.runAsync(() async {
        await tester.tap(toggle);
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pump();
    }

    await tapToggle();
    expect(onlineLookup.value, isTrue);
    expect(library.onlineLookupConsent!.via, 'switch');
    expect(find.textContaining('Spegnendola revochi il consenso'), findsOneWidget);

    await tapToggle();
    expect(onlineLookup.value, isFalse);
    expect(library.onlineLookupConsent!.granted, isFalse);
    expect(find.textContaining('Spenta: Katáloga non contatta né il proxy né i cataloghi'), findsOneWidget);

    // Riaprendo l'app (stesso database) è ancora spenta, e non si richiede.
    onlineLookup.value = true;
    await tester.runAsync(Library(db).load);
    expect(onlineLookup.value, isFalse);
    expect(onlineLookupAsked.value, isTrue);
  });

  test('in ogni lingua gli asterischi del grassetto sono a coppie', () async {
    for (final locale in AppLocalizations.supportedLocales) {
      final t = await AppLocalizations.delegate.load(locale);
      expect('**'.allMatches(t.privacyBridge).length, 6, reason: locale.toString());
    }
  });
}
