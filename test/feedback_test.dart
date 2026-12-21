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

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kataloga/data/library.dart';
import 'package:kataloga/l10n/app_localizations.dart';
import 'package:kataloga/main.dart';
import 'package:kataloga/ui/feedback.dart';
import 'package:kataloga/ui/legal.dart';
import 'package:kataloga/ui/linked_text.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sembast/sembast_memory.dart';

void main() {
  final opened = <Uri>[];
  var opens = true;
  setUp(() {
    opened.clear();
    opens = true;
    openLink = (uri) async {
      opened.add(uri);
      return opens;
    };
  });

  Future<void> open(WidgetTester tester) async {
    final library = (await tester.runAsync(() async {
      final library = Library(await newDatabaseFactoryMemory().openDatabase('suggerimenti'));
      await library.load();
      await library.acceptLegalNotes(legalNotesVersion);
      return library;
    }))!;
    tester.view.physicalSize = const Size(420, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.localesTestValue = const [Locale('it', 'IT')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await tester.pumpWidget(KatalogaApp(library: library));
    await tester.tap(find.byTooltip('Altro'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Suggerimenti').last);
    await tester.pumpAndSettle();
  }

  bool enabled(WidgetTester tester, String label) =>
      tester.widget<ButtonStyleButton>(find.ancestor(of: find.text(label), matching: find.bySubtype<ButtonStyleButton>())).enabled;

  testWidgets('dal menu si scrive un\'idea, e l\'app di posta si apre con il messaggio pronto', (tester) async {
    await open(tester);
    expect(enabled(tester, 'Apri la posta'), isFalse);
    await tester.enterText(find.byType(TextField), 'Più colori & temi + icone\nGrazie!');
    await tester.pump();
    await tester.tap(find.text('Apri la posta'));
    await tester.pumpAndSettle();
    final uri = opened.single;
    expect(uri.scheme, 'mailto');
    expect(uri.path, feedbackAddress);
    expect('$uri', isNot(contains('+')));
    expect(uri.queryParameters.keys, ['subject', 'body']);
    expect(uri.queryParameters['subject'], 'Katáloga: Un\'idea');
    // Solo ciò che si è scritto e la versione, come dice la pagina.
    expect(
      uri.queryParameters['body']!.replaceAll('\r\n', '\n'),
      'Più colori & temi + icone\nGrazie!\n\nKatáloga sviluppo (app Android)',
    );
    expect(find.text('In fondo al messaggio Katáloga aggiunge solo: «Katáloga sviluppo (app Android)».'), findsOneWidget);
  });

  testWidgets('per un\'altra app basta il nome', (tester) async {
    await open(tester);
    await tester.tap(find.text('Importare da un\'altra app'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Nome dell\'app'), 'Libri di prova');
    await tester.pump();
    await tester.tap(find.text('Apri la posta'));
    await tester.pumpAndSettle();
    expect(opened.single.queryParameters['subject'], 'Katáloga: Importare da un\'altra app (Libri di prova)');
    expect(opened.single.queryParameters['body'], startsWith('Nome dell\'app: Libri di prova'));
  });

  testWidgets('senza app di posta lo si dice, e il messaggio si copia con l\'indirizzo', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') copied = (call.arguments as Map)['text'] as String;
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
    opens = false;
    await open(tester);
    await tester.enterText(find.byType(TextField), 'Non si apre');
    await tester.pump();
    await tester.tap(find.text('Apri la posta'));
    await tester.pump();
    expect(find.textContaining('Non trovo un\'app di posta'), findsOneWidget);
    await tester.tap(find.text('Copia il messaggio'));
    await tester.pumpAndSettle();
    expect(copied, startsWith('giaflogit@gmail.com\nKatáloga: Un\'idea\n\nNon si apre'));
  });

  test('un messaggio lungo quanto si può resta un indirizzo che si apre, in ogni lingua', () async {
    for (final locale in AppLocalizations.supportedLocales) {
      final t = await AppLocalizations.delegate.load(locale);
      for (final kind in FeedbackKind.values) {
        final mail = composeFeedback(t, kind, 'a' * feedbackMaxLength, appName: 'b' * 80);
        expect('${feedbackUri(mail)}'.length, lessThan(2000), reason: '$locale $kind');
      }
    }
  });
}
