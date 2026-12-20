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
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kataloga/data/library.dart';
import 'package:kataloga/l10n/app_localizations.dart';
import 'package:kataloga/main.dart';
import 'package:kataloga/ui/guide.dart';
import 'package:kataloga/ui/legal.dart';
import 'package:kataloga/ui/linked_text.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sembast/sembast_memory.dart';

/// GUIDE.md com'è scritto dai testi dell'app: lo stesso testo, in italiano e
/// in inglese, per chi legge il progetto su GitHub.
Future<String> guideMarkdown() async {
  final it = await AppLocalizations.delegate.load(const Locale('it'));
  final en = await AppLocalizations.delegate.load(const Locale('en'));
  String body(String s) => s.split('\n').map((l) => l.startsWith('• ') ? '- ${l.substring(2)}' : l).join('\n');
  String language(String heading, String note, AppLocalizations t) => [
    '## $heading',
    t.guideIntro,
    note,
    for (final s in guideSections(t)) '### ${s.title}\n\n${body(s.body)}',
  ].join('\n\n');
  final parts = [
    '# Katáloga: ${it.guideTab} · ${en.guideTab}',
    '[Italiano](#italiano) · [English](#english)',
    language('Italiano', 'Lo stesso testo è nell\'app, nella sezione «${it.guideTab}».', it),
    language('English', 'The same text is in the app, in the “${en.guideTab}” section.', en),
  ];
  return '${parts.join('\n\n')}\n';
}

void main() {
  test('GUIDE.md ha lo stesso testo della guida nell\'app', () async {
    final expected = await guideMarkdown();
    final file = File('GUIDE.md');
    // Dopo aver cambiato i testi: UPDATE_GUIDE=1 flutter test test/guide_test.dart
    if (Platform.environment['UPDATE_GUIDE'] == '1') file.writeAsStringSync(expected);
    expect(
      file.readAsStringSync(),
      expected,
      reason: 'rigenera GUIDE.md con UPDATE_GUIDE=1 flutter test test/guide_test.dart',
    );
  });

  test('nella guida i rimandi sono giusti, in ogni lingua', () async {
    for (final locale in AppLocalizations.supportedLocales) {
      final t = await AppLocalizations.delegate.load(locale);
      final sections = guideSections(t);
      expect(sections.map((s) => s.id).toSet(), hasLength(sections.length));
      final titles = {for (final s in sections) s.title};
      final texts = [t.guideIntro, t.guideIntroHint, for (final s in sections) s.body];
      for (final s in texts) {
        // Ogni «⋮ › …» è una voce del menu che esiste, e si apre con un tocco.
        expect(findMenuLinks(s, t).length, '⋮ › '.allMatches(s).length, reason: '$locale: $s');
        // Ogni «vedi …» nomina un argomento della guida.
        for (final m in RegExp(r'(?:vedi «|see “)([^»”]+)[»”]').allMatches(s)) {
          expect(titles, contains(m[1]), reason: '$locale: $s');
        }
        // Gli asterischi del grassetto sono a coppie.
        expect('**'.allMatches(s).length.isEven, isTrue, reason: s);
        // Le parole scelte per Katáloga.
        expect(s, isNot(matches(RegExp(r'telefon|ponte|\bphone|bridge', caseSensitive: false))), reason: s);
      }
      final items = {for (final s in texts) ...findMenuLinks(s, t).map((m) => m.item)};
      expect(items, {'sync', 'backup', 'restore', 'import', 'covers', 'language', 'about', 'privacy', 'legal'});
      final links = {for (final s in texts) ...findLinks(s).map((l) => '${l.uri}')};
      expect(links, {'https://giaflogit.github.io/kataloga/', 'mailto:giaflogit@gmail.com'}, reason: '$locale');
    }
  });

  Future<Library> openApp(WidgetTester tester, String name, Size size) async {
    tester.platformDispatcher.localesTestValue = const [Locale('it', 'IT')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final library = Library((await tester.runAsync(() => newDatabaseFactoryMemory().openDatabase(name)))!);
    await tester.runAsync(library.load);
    await tester.runAsync(() => library.acceptLegalNotes(legalNotesVersion));
    await tester.pumpWidget(KatalogaApp(library: library));
    await tester.pumpAndSettle();
    return library;
  }

  testWidgets('la Guida è la quarta sezione, sotto Libri, Librerie e Lettori', (tester) async {
    await openApp(tester, 'guida', const Size(1200, 900));
    // Sugli schermi larghi le sezioni stanno una sotto l'altra, a sinistra.
    final rail = find.byType(NavigationRail);
    final labels = ['Libri', 'Librerie', 'Lettori', 'Guida'];
    final tops = [for (final l in labels) tester.getTopLeft(find.descendant(of: rail, matching: find.text(l))).dy];
    expect(tops, orderedEquals([...tops]..sort()));

    await tester.tap(find.descendant(of: rail, matching: find.text('Guida')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Katáloga ti aiuta a catalogare'), findsOneWidget);
    final list = find.descendant(of: find.byType(GuidePage), matching: find.byType(Scrollable)).first;
    // «Per cominciare» è già aperto, gli altri argomenti si aprono con un tocco.
    expect(find.textContaining('Katáloga ha quattro sezioni', findRichText: true), findsOneWidget);
    expect(find.textContaining('Per inserire in fretta i volumi', findRichText: true), findsNothing);
    Future<void> openTopic(String title) async {
      await tester.scrollUntilVisible(find.text(title), 200, scrollable: list);
      // Tutto il titolo sullo schermo, non solo un pezzetto in fondo.
      await tester.ensureVisible(find.text(title));
      await tester.pumpAndSettle();
      await tester.tap(find.text(title));
      await tester.pumpAndSettle();
    }

    await openTopic('Duplicare un volume, per le collane');
    expect(find.textContaining('Per inserire in fretta i volumi', findRichText: true), findsOneWidget);

    // Le voci del menu citate nella guida si aprono con un tocco.
    await openTopic('Backup e ripristino');
    await tester.ensureVisible(find.textContaining('⋮ › Ripristina da un backup', findRichText: true));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('La ricerca online nei cataloghi'), -200, scrollable: list);
    // Tutto il titolo sullo schermo, come in openTopic.
    await tester.ensureVisible(find.text('La ricerca online nei cataloghi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('La ricerca online nei cataloghi'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.textContaining('⋮ › Privacy', findRichText: true));
    await tester.pumpAndSettle();
    await tester.tapOnText(find.textRange.ofSubstring('⋮ › Privacy').first);
    await tester.pumpAndSettle();
    expect(find.text('Per Katáloga la tua privacy è fondamentale!'), findsOneWidget);
    await tester.tap(find.text('Chiudi').last);
    await tester.pumpAndSettle();
    expect(find.text('Per Katáloga la tua privacy è fondamentale!'), findsNothing);
    expect(find.text('La ricerca online nei cataloghi'), findsOneWidget);
  });

  testWidgets('sul dispositivo stretto la Guida è in basso, accanto ai Lettori, e in inglese «Guide»', (
    tester,
  ) async {
    final library = await openApp(tester, 'guida-stretta', const Size(412, 860));
    final bar = find.byType(NavigationBar);
    expect(find.descendant(of: bar, matching: find.text('Guida')), findsOneWidget);
    await tester.tap(find.descendant(of: bar, matching: find.text('Guida')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.runAsync(() => library.setLanguage('en'));
    await tester.pumpAndSettle();
    expect(find.descendant(of: bar, matching: find.text('Guide')), findsOneWidget);
    expect(find.text('Getting started'), findsOneWidget);
  });
}
