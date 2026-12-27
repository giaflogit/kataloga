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

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kataloga/lookup/book_lookup.dart';
import 'package:kataloga/lookup/online_lookup.dart';
import 'package:kataloga/models/item.dart';
import 'package:kataloga/models/location.dart';
import 'package:kataloga/ui/scan_page.dart';
import 'package:material_ui/material_ui.dart';

import 'library_test.dart' show newLibrary;

const _onde = '9788804567899', _isole = '9788804567820', _maree = '9788804567837';

/// Un catalogo finto, con libri inventati. Risponde quando si completa [wait].
class _Catalogs extends BookLookup {
  _Catalogs([this.wait]);
  final Future<void>? wait;
  final asked = <String>[];
  bool offline = false;

  @override
  Future<LookupResult> lookup(String isbn) async {
    asked.add(isbn);
    await wait;
    if (!onlineLookup.value) return LookupResult(isbn: isbn, disabled: true);
    if (offline) return LookupResult(isbn: isbn, unreachable: CatalogSource.values);
    return LookupResult(
      isbn: isbn,
      book: isbn == _maree
          ? null
          : BookRecord(
              sources: const [CatalogSource.sbn],
              title: isbn == _onde ? 'Onde' : 'Isole',
              authors: const ['Nino Serra'],
              year: '2001',
            ),
    );
  }
}

void main() {
  tearDown(() => onlineLookup.value = false);

  test('divide quello che scrive una pistola', () {
    expect(splitCodes(_onde), [_onde]);
    expect(splitCodes('$_onde$_isole'), [_onde, _isole]);
    expect(splitCodes('${_onde}51234'), [_onde], reason: 'le cifre piccole a destra');
    expect(splitCodes('88-04-56789-9'), ['88-04-56789-9']);
    expect(splitCodes('  '), isEmpty);
    expect(splitCodes('12345678901234567'), ['12345678901234567']);
  });

  test('ogni libro si salva subito, in ordine, e i dati arrivano dopo', () async {
    final library = await newLibrary('spara-ordine');
    final shelf = await library.saveLocation(Location(name: 'Ripiano 1'));
    await library.save(Item(title: 'Già qui', locationId: shelf.id, shelfPosition: 1));
    onlineLookup.value = true;
    final answer = Completer<void>();
    final catalogs = _Catalogs(answer.future);
    final session = ScanSession(library, lookup: catalogs, interval: Duration.zero)..place = shelf.id;
    for (final code in [_onde, _isole, _maree]) {
      unawaited(session.add(code));
    }
    await session.add('8001234567890');
    // I cataloghi non hanno ancora risposto, ma i libri ci sono già.
    expect([for (final i in library.itemsAt(shelf.id!)) i.isbn], [null, _onde, _isole, _maree]);
    expect(library.itemsAt(shelf.id!)[1].needsTitle, isTrue);
    expect([for (final s in session.shots) s.state],
        [ShotState.wrong, ShotState.searching, ShotState.searching, ShotState.searching]);
    // Anche chiudendo la pagina le ricerche finiscono.
    session.dispose();
    answer.complete();
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect([for (final i in library.itemsAt(shelf.id!)) i.title],
        ['Già qui', 'Onde', 'Isole', 'Da completare (ISBN $_maree)']);
    expect(library.itemsAt(shelf.id!)[1].authors, ['Nino Serra']);
    expect(session.shots[1].state, ShotState.notFound);
  });

  test('doppioni, copie, riviste, desideri e rete assente', () async {
    final library = await newLibrary('spara-casi');
    onlineLookup.value = true;
    final catalogs = _Catalogs();
    final session = ScanSession(library, lookup: catalogs, interval: Duration.zero);
    Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 20));
    await session.add(_onde);
    expect((await session.add(_onde)).state, ShotState.already);
    expect((await session.add('88-04-56789-9')).state, ShotState.already, reason: 'il vecchio ISBN dello stesso libro');
    expect(library.items, hasLength(1));
    await session.add(_onde, copy: true);
    await settle();
    expect([for (final i in library.items) i.title], ['Onde', 'Onde']);

    // Una rivista: la testata si riprende da un numero che c'è già.
    await library.save(Item(kind: ItemKind.magazine, title: 'Vele', issn: '1234-5679', issueNumber: '3'));
    final magazine = await session.add('9771234567003');
    expect(magazine.state, ShotState.magazine);
    expect(library.byId(magazine.itemId!)!.title, 'Vele');

    // Era tra i desideri: con un tocco diventa «Ce l'ho».
    final wish = await library.save(Item(title: 'Isole', isbn: _isole, wishlist: true));
    final shot = await session.add(_isole);
    expect((shot.state, shot.itemId), (ShotState.already, wish.id));
    await session.nowHave(shot);
    expect(library.byId(wish.id!)!.status, ItemStatus.have);

    catalogs.offline = true;
    final lost = await session.add(_maree);
    await settle();
    expect(lost.state, ShotState.offline);
    await session.remove(lost);
    expect(library.items.any((i) => i.isbn == _maree), isFalse);

    // Ricerca spenta: niente richieste, si salva il solo ISBN.
    onlineLookup.value = false;
    catalogs.asked.clear();
    expect((await session.add(_maree)).state, ShotState.off);
    await settle();
    expect(catalogs.asked, isEmpty);
    session.dispose();
  });

  testWidgets('dopo ogni codice il campo riceve il prossimo senza toccarlo', (tester) async {
    final library = (await tester.runAsync(() => newLibrary('spara-campo')))!;
    onlineLookup.value = true;
    await tester.pumpWidget(
      MaterialApp(home: ScanPage(library: library, lookup: _Catalogs(), interval: Duration.zero)),
    );
    await tester.pumpAndSettle();
    // Come una pistola: scrive dove c'è il cursore, senza toccare lo schermo
    // (tester.enterText invece tocca il campo ogni volta).
    for (final code in [_onde, _isole, _maree]) {
      expect(tester.testTextInput.hasAnyClients, isTrue, reason: 'il campo aspetta $code');
      tester.testTextInput.enterText(code);
      await tester.testTextInput.receiveAction(TextInputAction.none);
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
      await tester.pumpAndSettle();
    }
    expect([for (final i in library.items) i.isbn], unorderedEquals([_onde, _isole, _maree]));
  });

  testWidgets('la pagina: Invio, Tab o niente, e il campo è subito pronto', (tester) async {
    tester.view.physicalSize = const Size(500, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final library = (await tester.runAsync(() => newLibrary('spara-pagina')))!;
    onlineLookup.value = true;
    await tester.pumpWidget(
      MaterialApp(home: ScanPage(library: library, lookup: _Catalogs(), interval: Duration.zero)),
    );
    await tester.pumpAndSettle();
    Future<void> settle() async {
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    String field() => tester.widget<TextField>(find.byType(TextField)).controller!.text;
    bool focused() => tester.widget<TextField>(find.byType(TextField)).focusNode!.hasFocus;

    // Con Invio.
    await tester.enterText(find.byType(TextField), _onde);
    await tester.testTextInput.receiveAction(TextInputAction.none);
    await settle();
    expect((field(), focused()), ('', true));
    expect(find.text('Nino Serra'), findsOneWidget);
    // Con Tab.
    await tester.enterText(find.byType(TextField), '88-04-56789-9');
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await settle();
    expect((field(), focused()), ('', true));
    expect(find.text('Ce l\'hai già: non l\'ho aggiunto'), findsOneWidget);
    // Senza niente: dopo un attimo.
    await tester.enterText(find.byType(TextField), _isole);
    await tester.pump(const Duration(milliseconds: 100));
    expect(field(), _isole);
    await tester.pump(const Duration(milliseconds: 100));
    await settle();
    expect((field(), focused()), ('', true));
    expect(find.text('Isole'), findsWidgets);
    expect(find.text('2 salvati'), findsOneWidget);
    // Un Invio in più non fa niente.
    await tester.testTextInput.receiveAction(TextInputAction.none);
    await settle();
    expect(library.items, hasLength(2));

    // Uno che i cataloghi non conoscono si completa a mano.
    await tester.enterText(find.byType(TextField), _maree);
    await tester.testTextInput.receiveAction(TextInputAction.none);
    await settle();
    expect(find.text('3 salvati · 1 da completare'), findsOneWidget);
    await tester.tap(find.text('Completa'));
    await tester.pumpAndSettle();
    final title = find.widgetWithText(TextFormField, 'Titolo *');
    expect(tester.widget<TextFormField>(title).controller!.text, isEmpty);
    await tester.enterText(title, 'Maree');
    await tester.tap(find.text('Salva').last);
    await settle();
    await tester.pumpAndSettle();
    expect(library.items.map((i) => i.title), containsAll(['Onde', 'Isole', 'Maree']));
    expect(find.text('3 salvati'), findsOneWidget);
    expect(focused(), isTrue);
  });
}
