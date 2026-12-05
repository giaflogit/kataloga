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
import 'package:kataloga/l10n/app_localizations.dart';
import 'package:kataloga/ui/privacy.dart';
import 'package:kataloga/ui/theme.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('la pagina privacy spiega il ponte, con le parti importanti in grassetto', (tester) async {
    tester.view.physicalSize = const Size(900, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: buildTheme(Brightness.light),
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(onPressed: () => showPrivacy(context), child: const Text('Apri')),
        ),
      ),
    ));
    await tester.tap(find.text('Apri'));
    await tester.pumpAndSettle();
    expect(find.text('Il ponte di Katáloga'), findsOneWidget);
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

  test('in ogni lingua gli asterischi del grassetto sono a coppie', () async {
    for (final locale in AppLocalizations.supportedLocales) {
      final t = await AppLocalizations.delegate.load(locale);
      expect('**'.allMatches(t.privacyBridge).length, 4, reason: locale.toString());
    }
  });
}
