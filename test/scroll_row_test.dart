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


import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kataloga/ui/scroll_row.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<ScrollController> pumpRow(WidgetTester tester, double width, List<String> labels) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: width,
            child: ScrollRow(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                for (final l in labels)
                  Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(label: Text(l), selected: false)),
              ],
            ),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    return tester.widget<SingleChildScrollView>(find.byType(SingleChildScrollView)).controller!;
  }

  final labels = ['Tutti', 'Libri', 'Riviste', 'Da leggere', 'Letti', 'In prestito', 'Desideri', 'Letti in prestito', 'Ceduti'];

  testWidgets('se i filtri ci stanno tutti, niente frecce', (tester) async {
    final controller = await pumpRow(tester, 390, labels.take(2).toList());
    expect(controller.position.maxScrollExtent, 0);
    expect(find.byIcon(Icons.chevron_right), findsNothing);
    expect(find.byIcon(Icons.chevron_left), findsNothing);
  });

  testWidgets('se non ci stanno, la freccia sul bordo dice che si può scorrere e ci porta avanti', (tester) async {
    final controller = await pumpRow(tester, 390, labels);
    // All'inizio: la freccia solo a destra, con il suggerimento.
    expect(find.byIcon(Icons.chevron_right), findsOneWidget);
    expect(find.byIcon(Icons.chevron_left), findsNothing);
    expect(find.byTooltip('Altri filtri a destra'), findsOneWidget);

    // Un tocco sulla freccia va avanti; ora c'è anche quella a sinistra.
    await tester.tap(find.byIcon(Icons.chevron_right));
    await tester.pumpAndSettle();
    expect(controller.offset, greaterThan(0));
    expect(find.byIcon(Icons.chevron_left), findsOneWidget);

    // In fondo la freccia di destra sparisce e «Ceduti» si vede tutto.
    while (find.byIcon(Icons.chevron_right).evaluate().isNotEmpty) {
      await tester.tap(find.byIcon(Icons.chevron_right));
      await tester.pumpAndSettle();
    }
    expect(controller.offset, controller.position.maxScrollExtent);
    expect(tester.getRect(find.text('Ceduti')).right, lessThanOrEqualTo(390));

    // E la freccia di sinistra riporta all'inizio.
    while (find.byIcon(Icons.chevron_left).evaluate().isNotEmpty) {
      await tester.tap(find.byIcon(Icons.chevron_left));
      await tester.pumpAndSettle();
    }
    expect(controller.offset, 0);
  });

  testWidgets('con il mouse: la rotella e il trascinamento fanno scorrere di lato', (tester) async {
    final controller = await pumpRow(tester, 390, labels);
    final center = tester.getCenter(find.text('Libri'));

    final mouse = TestPointer(1, PointerDeviceKind.mouse);
    await tester.sendEventToBinding(mouse.hover(center));
    await tester.sendEventToBinding(mouse.scroll(const Offset(0, 120)));
    await tester.pumpAndSettle();
    expect(controller.offset, greaterThan(0));

    final before = controller.offset;
    final drag = await tester.startGesture(center, kind: PointerDeviceKind.mouse);
    await drag.moveBy(const Offset(-100, 0));
    await drag.up();
    await tester.pumpAndSettle();
    expect(controller.offset, greaterThan(before));
  });

  testWidgets('la sfumatura non copre i tocchi: il filtro sotto si sceglie lo stesso', (tester) async {
    var tapped = '';
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: SizedBox(
          width: 390,
          child: ScrollRow(children: [
            for (final l in labels)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(label: Text(l), selected: false, onSelected: (_) => tapped = l),
              ),
          ]),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    // Un filtro a metà sotto la sfumatura di destra, lontano dalla freccia.
    final chip = labels.firstWhere((l) {
      final r = tester.getRect(find.text(l));
      return r.left < 390 - 40 && r.right > 390 - 64;
    });
    await tester.tapAt(Offset(390 - 50, tester.getRect(find.text(chip)).top + 2));
    await tester.pump();
    expect(tapped, chip);
  });

  testWidgets('un filtro scelto vicino al bordo si sposta e si vede tutto, fuori dalla sfumatura', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: SizedBox(
          width: 390,
          child: ScrollRow(children: [
            for (final l in labels)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Builder(
                  builder: (chip) => ChoiceChip(label: Text(l), selected: false, onSelected: (_) => ScrollRow.reveal(chip)),
                ),
              ),
          ]),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    // Il primo filtro tagliato dal bordo destro.
    final cut = labels.firstWhere((l) => tester.getRect(find.widgetWithText(ChoiceChip, l)).right > 390 - ScrollRow.edge);
    await tester.tap(find.text(cut), warnIfMissed: false);
    await tester.pumpAndSettle();
    final rect = tester.getRect(find.widgetWithText(ChoiceChip, cut));
    expect(rect.right, lessThanOrEqualTo(390 - ScrollRow.edge + 0.5));
    expect(rect.left, greaterThanOrEqualTo(ScrollRow.edge - 0.5));
  });
}
