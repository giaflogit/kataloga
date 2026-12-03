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
import 'package:flutter/foundation.dart';
import 'package:kataloga/data/library.dart';
import 'package:kataloga/main.dart';
import 'package:kataloga/ui/legal.dart';
import 'package:kataloga/ui/theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sembast/sembast_memory.dart';

/// Una pagina con un pulsante che chiede di accettare le note legali.
Widget _app(Library library) => MaterialApp(
  theme: buildTheme(Brightness.light),
  home: Builder(
    builder: (context) => Scaffold(
      body: TextButton(onPressed: () => askToAcceptLegalNotes(context, library), child: const Text('Apri')),
    ),
  ),
);

void main() {
  testWidgets('le note legali si accettano una volta sola, e la scelta resta salvata', (tester) async {
    final factory = newDatabaseFactoryMemory();
    late Library library;
    await tester.runAsync(() async {
      library = Library(await factory.openDatabase('note'));
      await library.load();
    });
    expect(library.legalNotesAccepted, 0);

    await tester.pumpWidget(_app(library));
    await tester.tap(find.text('Apri'));
    await tester.pumpAndSettle();
    expect(find.text('Prima di iniziare'), findsOneWidget);
    expect(find.text('Limitazione di responsabilità'), findsOneWidget);

    // Toccando fuori o con "indietro" la finestra non si chiude.
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.text('Prima di iniziare'), findsOneWidget);

    await tester.tap(find.text('Ho letto e accetto'));
    for (var i = 0; i < 50 && find.text('Prima di iniziare').evaluate().isNotEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pumpAndSettle();
    }
    expect(find.text('Prima di iniziare'), findsNothing);
    expect(library.legalNotesAccepted, legalNotesVersion);

    // Riaprendo l'app (stesso database) non vengono più chieste.
    late Library reopened;
    await tester.runAsync(() async {
      reopened = Library(await factory.openDatabase('note'));
      await reopened.load();
    });
    expect(reopened.legalNotesAccepted, legalNotesVersion);
    await tester.pumpWidget(_app(reopened));
    await tester.tap(find.text('Apri'));
    await tester.pumpAndSettle();
    expect(find.text('Prima di iniziare'), findsNothing);
  });

  testWidgets('dal menu le note legali si leggono e si chiudono', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(Brightness.light),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(onPressed: () => showLegalNotes(context), child: const Text('Apri')),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Apri'));
    await tester.pumpAndSettle();
    expect(find.text('Note legali'), findsOneWidget);
    expect(find.text('Nessuna garanzia'), findsOneWidget);
    await tester.tap(find.text('Chiudi'));
    await tester.pumpAndSettle();
    expect(find.text('Note legali'), findsNothing);
  });

  testWidgets('il testo della GPLv3 di Katáloga è nell\'elenco delle licenze dell\'app', (tester) async {
    registerLicenses();
    final entries = await tester.runAsync(() => LicenseRegistry.licenses.toList());
    final kataloga = entries!.where((e) => e.packages.contains('Katáloga')).toList();
    expect(kataloga, hasLength(1));
    final text = kataloga.single.paragraphs.map((p) => p.text).join('\n');
    expect(text, contains('GNU GENERAL PUBLIC LICENSE'));
    expect(text, contains('15. Disclaimer of Warranty.'));
    expect(text, contains('16. Limitation of Liability.'));
    expect(text, contains('17. Interpretation of Sections 15 and 16.'));
  });
}
