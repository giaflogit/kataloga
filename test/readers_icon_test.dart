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
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kataloga/data/library.dart';
import 'package:kataloga/main.dart';
import 'package:kataloga/models/item.dart';
import 'package:kataloga/ui/legal.dart';
import 'package:kataloga/ui/readers_icon.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sembast/sembast_memory.dart';

void main() {
  testWidgets('la sezione «Lettori» ha l\'icona della famiglia, vuota e piena quando è scelta', (tester) async {
    tester.platformDispatcher.localesTestValue = const [Locale('it', 'IT')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final library = Library((await tester.runAsync(() => newDatabaseFactoryMemory().openDatabase('icona')))!);
    await tester.runAsync(library.load);
    await tester.runAsync(() => library.acceptLegalNotes(legalNotesVersion));
    await tester.runAsync(() => library.setPeople(['Anna', 'Marco']));
    await tester.runAsync(() => library.save(Item(title: 'Libro inventato')));
    await tester.pumpWidget(KatalogaApp(library: library));
    await tester.pumpAndSettle();

    final bar = find.byType(NavigationBar);
    Iterable<ReadersIcon> icons() =>
        tester.widgetList<ReadersIcon>(find.descendant(of: bar, matching: find.byType(ReadersIcon)));
    // Le icone Material con due uomini non ci sono più, né in basso né nel filtro.
    expect(find.byIcon(Icons.group), findsNothing);
    expect(find.byIcon(Icons.group_outlined), findsNothing);
    expect(icons().where((i) => !i.filled), isNotEmpty);
    expect(find.widgetWithText(ActionChip, 'Lettori'), findsOneWidget);
    expect(
      find.descendant(of: find.widgetWithText(ActionChip, 'Lettori'), matching: find.byType(ReadersIcon)),
      findsOneWidget,
    );

    await tester.tap(find.descendant(of: bar, matching: find.text('Lettori')));
    await tester.pumpAndSettle();
    expect(icons().where((i) => i.filled), isNotEmpty);
  });

  testWidgets('l\'icona vuota e quella piena hanno la stessa misura', (tester) async {
    Future<({int ink, Rect box})> draw(bool filled) async {
      final key = GlobalKey();
      await tester.pumpWidget(
        Center(
          child: RepaintBoundary(
            key: key,
            child: ReadersIcon(filled: filled, size: 48, color: const Color(0xFF000000)),
          ),
        ),
      );
      final bytes = (await tester.runAsync(() async {
        final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage();
        return image.toByteData(format: ui.ImageByteFormat.rawRgba);
      }))!;
      var ink = 0;
      double left = 48, top = 48, right = 0, bottom = 0;
      for (var y = 0; y < 48; y++) {
        for (var x = 0; x < 48; x++) {
          if (bytes.getUint8((y * 48 + x) * 4 + 3) > 128) {
            ink++;
            left = x < left ? x.toDouble() : left;
            top = y < top ? y.toDouble() : top;
            right = x > right ? x.toDouble() : right;
            bottom = y > bottom ? y.toDouble() : bottom;
          }
        }
      }
      return (ink: ink, box: Rect.fromLTRB(left, top, right, bottom));
    }

    final empty = await draw(false);
    final full = await draw(true);
    expect(empty.ink, greaterThan(0));
    expect(full.ink, greaterThan(empty.ink));
    expect(empty.box, full.box);
    // Come le icone Material: dentro la griglia, con un po' di margine.
    expect(full.box.top, greaterThan(4));
    expect(full.box.bottom, lessThan(44));
  });
}
