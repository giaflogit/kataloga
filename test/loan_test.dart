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
import 'package:kataloga/main.dart';
import 'package:kataloga/models/item.dart';
import 'package:kataloga/ui/item_form.dart';
import 'package:kataloga/ui/legal.dart';
import 'package:kataloga/ui/loan.dart';
import 'package:material_ui/material_ui.dart';

import 'library_test.dart' show newLibrary;

DateTime _inDays(int days) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day + days);
}

void main() {
  test('quando un prestito è in ritardo', () {
    final now = DateTime(2027, 3, 28, 23, 50);
    Item lent(DateTime? due, {String? to = 'Marco'}) => Item(title: 'Libro', loanedTo: to, loanDue: due);
    expect(lent(DateTime(2027, 3, 28)).isOverdue(now), isFalse, reason: 'oggi è ancora in tempo');
    expect(lent(DateTime(2027, 3, 28)).loanDaysLeft(now), 0);
    expect(lent(DateTime(2027, 3, 27)).isOverdue(now), isTrue);
    expect(lent(DateTime(2027, 3, 29)).loanDaysLeft(now), 1, reason: 'anche quando cambia l\'ora');
    expect(lent(DateTime(2027, 3, 29, 1)).loanDaysLeft(now), 1);
    expect(lent(null).isOverdue(now), isFalse);
    expect(lent(DateTime(2020), to: null).isOverdue(now), isFalse, reason: 'non è prestato');
    // La data resta la stessa dopo il salvataggio.
    expect(Item.fromMap(lent(DateTime(2027, 3, 29)).toMap()).loanDueDay, DateTime(2027, 3, 29));
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
      await tester.pumpAndSettle();
    }
  }

  Future<Library> openApp(WidgetTester tester, String name, List<Item> items) async {
    tester.platformDispatcher.localesTestValue = const [Locale('it', 'IT')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    tester.view.physicalSize = const Size(620, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final library = (await tester.runAsync(() async {
      final library = await newLibrary('prestiti-$name');
      await library.acceptLegalNotes(legalNotesVersion);
      for (final i in items) {
        await library.save(i);
      }
      await library.markBackedUp();
      return library;
    }))!;
    await tester.pumpWidget(KatalogaApp(library: library));
    await tester.pumpAndSettle();
    return library;
  }

  testWidgets('i prestiti in ritardo si vedono in cima, nell\'elenco e nella scheda', (tester) async {
    final library = await openApp(tester, 'ritardo', [
      Item(title: 'In ritardo', loanedTo: 'Marco', loanDue: _inDays(-3)),
      Item(title: 'In tempo', loanedTo: 'Anna', loanDue: _inDays(5)),
      Item(title: 'Senza data', loanedTo: 'Luca'),
      Item(title: 'In casa'),
    ]);
    expect(find.text('Un libro prestato doveva già essere tornato.'), findsOneWidget);
    expect(find.textContaining('In prestito a Marco · in ritardo'), findsOneWidget);
    expect(find.textContaining('In prestito a Anna · entro il'), findsOneWidget);
    expect(find.text('In prestito a Luca'), findsOneWidget);

    await tester.tap(find.text('Mostra'));
    await tester.pumpAndSettle();
    expect(find.text('In tempo'), findsNothing);
    await tester.tap(find.text('In ritardo').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('In ritardo di 3 giorni'), findsOneWidget);

    await tester.tap(find.text('Restituito'));
    await settle(tester);
    final item = library.items.firstWhere((i) => i.title == 'In ritardo');
    expect((item.loanedTo, item.loanDue), (null, null));
    expect(find.byType(LoanCard), findsNothing);
    await tester.tap(find.text('Annulla'));
    await settle(tester);
    expect(library.byId(item.id!)!.isOverdue(), isTrue);

    // Tornato davvero: il filtro «In ritardo» sparisce insieme all'avviso.
    await tester.tap(find.text('Restituito'));
    await settle(tester);
    await tester.tap(find.byTooltip('Indietro'));
    await settle(tester);
    expect(find.text('Un libro prestato doveva già essere tornato.'), findsNothing);
    expect(find.widgetWithText(ChoiceChip, 'In ritardo'), findsNothing);
    expect(find.text('In tempo'), findsWidgets);
  });

  testWidgets('la data di restituzione si sceglie nel modulo, insieme al nome', (tester) async {
    final library = await openApp(tester, 'modulo', [Item(title: 'Libro nuovo')]);
    await tester.tap(find.text('Libro nuovo').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Modifica'));
    await tester.tap(find.text('Modifica'));
    await tester.pumpAndSettle();
    final date = find.descendant(of: find.byType(ItemForm), matching: find.text('Da restituire entro'));
    await tester.ensureVisible(date);
    await tester.pumpAndSettle();
    await tester.tap(date);
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Salva'));
    await settle(tester);
    expect(find.text('Scrivi a chi l\'hai prestato, o togli la data.'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextFormField, 'Prestato a'), 'Marco');
    await tester.tap(find.text('Salva'));
    await settle(tester);
    final item = library.items.single;
    expect((item.loanedTo, item.loanDaysLeft()), ('Marco', 30));
    expect(find.textContaining('Mancano 30 giorni'), findsOneWidget);
  });
}
