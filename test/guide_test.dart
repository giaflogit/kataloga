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

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kataloga/data/library.dart';
import 'package:kataloga/l10n/app_localizations.dart';
import 'package:kataloga/main.dart';
import 'package:kataloga/ui/guide.dart';
import 'package:kataloga/ui/home_page.dart';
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
      expect(items, {'sync', 'backup', 'restore', 'import', 'export', 'share', 'stats', 'photo', 'covers', 'language', 'feedback', 'about', 'privacy', 'legal'});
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
    final list = find.descendant(
      of: find.descendant(of: find.byType(GuidePage), matching: find.byType(ListView)),
      matching: find.byType(Scrollable),
    ).first;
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

  testWidgets('la casella in cima propone il paragrafo giusto e apre l\'argomento', (tester) async {
    await openApp(tester, 'guida-cerca', const Size(412, 860));
    await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text('Guida')));
    await tester.pumpAndSettle();
    final page = find.byType(GuidePage);
    final box = find.descendant(of: page, matching: find.byType(TextField));

    // Parole che nella Guida non ci sono: «cellulare».
    await tester.enterText(box, 'ho cambiato cellulare');
    await tester.pumpAndSettle();
    expect(find.text('Il paragrafo più adatto'), findsOneWidget);
    expect(find.text('Per cominciare'), findsNothing);
    expect(find.textContaining('Con un backup puoi anche portare', findRichText: true), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Una voce di un elenco si vede con la frase che la introduce, e le altre
    // voci arrivano con «Leggi tutto l'argomento».
    await tester.enterText(box, 'recensione');
    await tester.pumpAndSettle();
    expect(find.textContaining('Qui puoi:', findRichText: true), findsOneWidget);
    expect(find.textContaining('dare un voto da 1 a 5 stelle', findRichText: true), findsOneWidget);
    expect(find.textContaining('cambiargli posto con «Sposta»', findRichText: true), findsNothing);
    await tester.tap(find.text('Leggi tutto l\'argomento').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('cambiargli posto con «Sposta»', findRichText: true), findsOneWidget);
    await tester.ensureVisible(find.text('Mostra solo il paragrafo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mostra solo il paragrafo'));
    await tester.pumpAndSettle();
    expect(find.textContaining('cambiargli posto con «Sposta»', findRichText: true), findsNothing);

    // Se non trova niente lo dice, e indica dove chiedere.
    await tester.enterText(box, 'ricetta della torta');
    await tester.pumpAndSettle();
    expect(find.textContaining('non trovo un paragrafo per «ricetta della torta»'), findsOneWidget);
    expect(find.descendant(of: page, matching: find.text('Suggerimenti')), findsNWidgets(2));

    // Con la X, o finché non c'è una parola da cercare, si vedono gli argomenti.
    await tester.tap(find.descendant(of: page, matching: find.byIcon(Icons.close)));
    await tester.pumpAndSettle();
    expect(find.text('Per cominciare'), findsOneWidget);
    await tester.enterText(box, 'come si fa');
    await tester.pumpAndSettle();
    expect(find.text('Per cominciare'), findsOneWidget);
  });

  testWidgets('Ctrl+F cerca nella Guida quando è aperta, nei libri quando si torna a Libri', (tester) async {
    await openApp(tester, 'guida-tastiera', const Size(1200, 900));
    Future<void> ctrlF() async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
    }

    bool writing(Type page) => tester
        .widget<EditableText>(
          find
              .descendant(
                of: find.byType(page, skipOffstage: false),
                matching: find.byType(EditableText, skipOffstage: false),
                skipOffstage: false,
              )
              .first,
        )
        .focusNode
        .hasFocus;

    final rail = find.byType(NavigationRail);
    await tester.tap(find.descendant(of: rail, matching: find.text('Guida')));
    await tester.pumpAndSettle();
    await ctrlF();
    expect((writing(GuidePage), writing(LibraryTab)), (true, false));
    await tester.tap(find.descendant(of: rail, matching: find.text('Libri')));
    await tester.pumpAndSettle();
    await ctrlF();
    expect((writing(GuidePage), writing(LibraryTab)), (false, true));
  });
}
