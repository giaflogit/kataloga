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
import 'package:kataloga/ui/legal.dart';
import 'package:kataloga/ui/linked_text.dart';
import 'package:kataloga/ui/privacy.dart';
import 'package:kataloga/ui/theme.dart';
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

  test('i link nei testi: indirizzi web ed email, senza il punto finale', () {
    String links(String s) => findLinks(s).map((l) => '${s.substring(l.start, l.end)} → ${l.uri}').join(' | ');
    expect(
      links('Scrivi a giaflogit@gmail.com. Il codice è su github.com/giaflogit/kataloga.'),
      'giaflogit@gmail.com → mailto:giaflogit@gmail.com | github.com/giaflogit/kataloga → https://github.com/giaflogit/kataloga',
    );
    expect(links('(ICCU, opac.sbn.it)'), 'opac.sbn.it → https://opac.sbn.it');
    expect(
      links('vedi https://www.gnu.org/licenses/.'),
      'https://www.gnu.org/licenses/ → https://www.gnu.org/licenses/',
    );
    expect(links('art. 6.1.f GDPR, Art. 6(1)(f), sezione 15, ⋮ › Note legali, Katáloga 0.2.13'), '');
  });

  test('tutti gli indirizzi dei testi dell\'app diventano link, in ogni lingua', () async {
    for (final locale in AppLocalizations.supportedLocales) {
      final t = await AppLocalizations.delegate.load(locale);
      final texts = [
        t.aboutLegalese,
        t.privacyIntro,
        t.privacyDrive,
        t.privacyIsbn,
        t.privacyCatalogData,
        t.privacyCatalogUse,
        t.privacyBridge,
        t.privacyCamera,
        t.privacyHosting,
        t.privacyStorage,
        t.privacySecurity,
        t.privacyRights,
        t.legalIntro,
        t.legalNoWarranty,
        t.legalData,
        t.legalDrive,
        t.legalOthers,
        t.legalLiability,
        t.legalLicense,
        t.legalContact,
        t.consentText,
      ];
      final uris = {for (final s in texts) ...findLinks(s).map((l) => '${l.uri}')};
      expect(uris, {
        'mailto:giaflogit@gmail.com',
        'https://github.com/giaflogit/kataloga',
        'https://github.com/giaflogit/kataloga/blob/main/PRIVACY.md',
        'https://github.com/giaflogit/kataloga/commits/main/PRIVACY.md',
        'https://opac.sbn.it',
        'https://kataloga-ponte.giaflogit.workers.dev',
        'https://cloudflare.com/privacypolicy',
        'https://policies.google.com/privacy',
        'https://garanteprivacy.it',
        'https://github.com/giaflogit/kataloga/tree/main/tools/catalog-bridge',
      }, reason: locale.toString());
    }
  });

  test('ogni «⋮ › …» dei testi è una voce del menu che esiste, in ogni lingua', () async {
    for (final locale in AppLocalizations.supportedLocales) {
      final t = await AppLocalizations.delegate.load(locale);
      final texts = [
        t.aboutLegalese,
        t.consentText,
        t.legalData,
        t.legalDrive,
        t.legalLicense,
        t.onlineLookupOffNotice,
      ];
      for (final s in texts) {
        final cited = '⋮ › '.allMatches(s).length;
        expect(cited, greaterThan(0), reason: s);
        expect(findMenuLinks(s, t).length, cited, reason: '$locale: $s');
      }
      final items = {for (final s in texts) ...findMenuLinks(s, t).map((m) => m.item)};
      expect(items, {'backup', 'about', 'privacy', 'legal'}, reason: locale.toString());
    }
  });

  Future<void> open(WidgetTester tester, Future<void> Function(BuildContext) show) async {
    tester.view.physicalSize = const Size(900, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(Brightness.light),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(onPressed: () => show(context), child: const Text('Apri')),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Apri'));
    await tester.pumpAndSettle();
  }

  testWidgets('nella privacy i link si aprono con un tocco', (tester) async {
    final db = await tester.runAsync(() => newDatabaseFactoryMemory().openDatabase('link'));
    final library = Library(db!);
    await tester.runAsync(library.load);
    await open(tester, (context) => showPrivacy(context, library));
    // L'interruttore in cima allunga la pagina: si scorre fino ai diritti.
    await tester.ensureVisible(find.textContaining('garanteprivacy.it', findRichText: true));
    await tester.pumpAndSettle();
    await tester.tapOnText(find.textRange.ofSubstring('garanteprivacy.it'));
    await tester.tapOnText(find.textRange.ofSubstring('github.com/giaflogit/kataloga/blob/main/PRIVACY.md'));
    expect(opened, [
      Uri.parse('https://garanteprivacy.it'),
      Uri.parse('https://github.com/giaflogit/kataloga/blob/main/PRIVACY.md'),
    ]);
  });

  testWidgets('nelle note legali i link si aprono anche se il testo si può selezionare', (tester) async {
    await open(tester, showLegalNotes);
    await tester.tapOnText(find.textRange.ofSubstring('giaflogit@gmail.com'));
    await tester.tapOnText(find.textRange.ofSubstring('github.com/giaflogit/kataloga'));
    expect(opened, [Uri.parse('mailto:giaflogit@gmail.com'), Uri.parse('https://github.com/giaflogit/kataloga')]);
  });

  testWidgets('nelle note legali le voci del menu citate si aprono con un tocco', (tester) async {
    final tapped = <String>[];
    for (final item in ['backup', 'about', 'privacy', 'legal']) {
      menuLinks[item] = () => tapped.add(item);
    }
    addTearDown(menuLinks.clear);
    await open(tester, showLegalNotes);
    await tester.tapOnText(find.textRange.ofSubstring('⋮ › Salva un backup'));
    await tester.tapOnText(find.textRange.ofSubstring('⋮ › Privacy'));
    await tester.tapOnText(find.textRange.ofSubstring('⋮ › Informazioni e versione'));
    expect(tapped, ['backup', 'privacy', 'about']);
    expect(opened, isEmpty);
  });

  testWidgets('se il link non si apre, l\'indirizzo viene copiato', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') copied = (call.arguments as Map)['text'] as String?;
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
    opens = false;
    await open(tester, showLegalNotes);
    await tester.tapOnText(find.textRange.ofSubstring('giaflogit@gmail.com'));
    await tester.pump();
    expect(copied, 'giaflogit@gmail.com');
    expect(find.text('Non riesco ad aprire il link: ho copiato giaflogit@gmail.com'), findsOneWidget);
  });
}
