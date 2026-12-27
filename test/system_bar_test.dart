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
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:kataloga/data/library.dart';
import 'package:kataloga/import/book_list.dart';
import 'package:kataloga/import/table_file.dart';
import 'package:kataloga/main.dart';
import 'package:kataloga/models/furniture.dart';
import 'package:kataloga/models/item.dart';
import 'package:kataloga/models/location.dart';
import 'package:kataloga/sync/cloud_store.dart';
import 'package:kataloga/sync/sync_controller.dart';
import 'package:kataloga/ui/add_item.dart';
import 'package:kataloga/ui/book_list_page.dart';
import 'package:kataloga/ui/bookcase_colors.dart';
import 'package:kataloga/ui/bookcase_editor.dart';
import 'package:kataloga/ui/bulk_edit.dart';
import 'package:kataloga/ui/feedback.dart';
import 'package:kataloga/ui/item_detail.dart';
import 'package:kataloga/ui/item_form.dart';
import 'package:kataloga/ui/item_status.dart';
import 'package:kataloga/ui/legal.dart';
import 'package:kataloga/ui/place_picker.dart';
import 'package:kataloga/ui/privacy.dart';
import 'package:kataloga/ui/scan_page.dart';
import 'package:kataloga/ui/share_page.dart';
import 'package:kataloga/ui/shelf_photo.dart';
import 'package:kataloga/ui/statistics_page.dart';
import 'package:kataloga/ui/sync_page.dart';
import 'package:kataloga/ui/theme.dart';
import 'package:kataloga/ui/view_settings.dart';
import 'package:kataloga/ui/view_styles.dart';
import 'package:material_ui/material_ui.dart';

import 'library_test.dart' show newLibrary;
import 'sync_page_test.dart' show FakeAuth;

/// Da Android 15 le app arrivano fin sotto la barra di sistema: quello che sta
/// in fondo a una pagina deve fermarsi prima. Qui la barra è alta come quella a
/// tre tasti (48) o come quella dei gesti (24).
void main() {
  const screen = Size(412, 915);

  void bar(WidgetTester tester, double height) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = screen;
    tester.view.padding = tester.view.viewPadding = FakeViewPadding(top: 40, bottom: height);
    addTearDown(tester.view.reset);
  }

  /// Scorre tutto fino in fondo e controlla che nessun comando e nessun testo
  /// arrivi sotto la barra.
  Future<void> expectClear(WidgetTester tester, String page, double bar) async {
    for (var again = 0; again < 3; again++) {
      for (final s in tester.stateList<ScrollableState>(find.byType(Scrollable).hitTestable())) {
        if (s.position.axis == Axis.vertical && s.position.hasContentDimensions) {
          s.position.jumpTo(s.position.maxScrollExtent);
        }
      }
      await tester.pump(const Duration(milliseconds: 300));
    }
    // Neanche a metà scorrimento: quello che scorre si ferma sopra la barra.
    // (La pagina delle licenze è di Flutter: ci passa sotto, ma lascia lo
    // spazio in fondo.)
    if (page != 'licenze') {
      for (final e in find.byType(Scrollable).hitTestable().evaluate()) {
        final box = e.renderObject! as RenderBox;
        final bottom = box.localToGlobal(Offset(0, box.size.height)).dy;
        expect(bottom, lessThanOrEqualTo(screen.height - bar), reason: '$page: scorre sotto la barra');
      }
    }
    final controls = find.byWidgetPredicate((w) =>
        w is ButtonStyleButton || w is IconButton || w is FloatingActionButton || w is ListTile || w is RawChip ||
        w is TextField || w is Switch || w is InkResponse || w is RichText).hitTestable();
    expect(controls, findsWidgets, reason: page);
    for (final e in controls.evaluate()) {
      final box = e.renderObject! as RenderBox;
      final bottom = box.localToGlobal(Offset(0, box.size.height)).dy;
      expect(bottom, lessThanOrEqualTo(screen.height - bar), reason: '$page: ${e.widget} finisce sotto la barra');
    }
  }

  Future<(Library, Location)> sample(String name) async {
    final library = await newLibrary('barra-$name');
    final built = FurniturePlan.standard(FurnitureType.shelving).build();
    final bookcase = await library.saveLocation(Location(name: 'Libreria', sides: built.sides, furniture: built.furniture));
    for (var i = 0; i < 30; i++) {
      await library.save(Item(
        title: 'Libro $i', authors: ['Nino Serra'], publisher: 'Molo', published: '2005', genre: 'Viaggi',
        language: 'Italiano', isbn: '', pages: 200, notes: 'Nota\n' * 6, tags: ['mare'], read: i.isEven, rating: 4));
    }
    return (library, bookcase);
  }

  BookList list() => readBookList(readTables(utf8.encode(
      'titolo,autore\n${[for (var i = 20; i < 50; i++) 'Libro $i,Nino Serra'].join('\n')}\n')));

  final pages = <String, void Function(BuildContext, Library, Location)>{
    'scheda': (c, l, _) => openItem(c, l, l.items.first),
    'modulo': (c, l, _) => editItem(c, l, l.items.first),
    'posizione': (c, l, _) => pickPlace(c, l, null),
    'misure del mobile': (c, l, b) => editBookcase(c, l, b),
    'colori del mobile': (c, l, b) => editBookcaseColors(c, l, b),
    'statistiche': (c, l, _) => openStatistics(c, l),
    'condividi': (c, l, _) => openShare(c, l),
    'scegli i libri': (c, l, _) => push(c, ChooseBooksPage(library: l, chosen: const {})),
    'spara e continua': (c, l, _) => push(c, ScanPage(library: l)),
    'foto': (c, l, _) => push(c, ShelfPhotoPage(library: l)),
    'libri della foto': (c, l, _) => push(c, PhotoReviewPage(library: l, list: list())),
    'elenco da importare': (c, l, _) => push(c, BookListPage(library: l, list: list())),
    'sincronizzazione': (c, l, _) =>
        openSyncPage(c, SyncController(l, store: MemoryCloudStore(), auth: FakeAuth())),
    'suggerimenti': (c, _, _) => openFeedback(c),
    'licenze': (c, _, _) => showLicensePage(context: c),
    'note legali': (c, _, _) => showLegalNotes(c),
    'privacy': (c, l, _) => showPrivacy(c, l),
    'aggiungi': (c, l, _) => pickAddMode(c, l),
    'vista': (c, _, _) => showViewSettings(c, const ViewSettings(), (_) {}, wide: false),
    'stato': (c, _, _) => pickStatus(c),
    'modifica insieme': (c, l, _) => bulkEdit(c, l, l.items.take(3).toList()),
  };

  for (final height in [48.0, 24.0]) {
    for (final MapEntry(key: name, value: open) in pages.entries) {
      testWidgets('$name: niente sotto la barra di sistema alta $height', (tester) async {
        bar(tester, height);
        final (library, bookcase) = (await tester.runAsync(() => sample('$name-$height')))!;
        late BuildContext context;
        await tester.pumpWidget(MaterialApp(
          theme: buildTheme(Brightness.light),
          home: Scaffold(body: Builder(builder: (c) {
            context = c;
            return const SizedBox();
          })),
        ));
        open(context, library, bookcase);
        for (var i = 0; i < 6; i++) {
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
          await tester.pump(const Duration(milliseconds: 200));
        }
        await expectClear(tester, name, height);
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
      });
    }

    testWidgets('le quattro sezioni: niente sotto la barra di sistema alta $height', (tester) async {
      bar(tester, height);
      final (library, _) = (await tester.runAsync(() async {
        final s = await sample('sezioni-$height');
        await s.$1.acceptLegalNotes(legalNotesVersion);
        return s;
      }))!;
      await tester.pumpWidget(KatalogaApp(library: library));
      await tester.pumpAndSettle();
      expect(find.byType(NavigationDestination), findsNWidgets(4));
      for (var n = 0; n < 4; n++) {
        await tester.tap(find.byType(NavigationDestination).at(n));
        await tester.pumpAndSettle();
        await expectClear(tester, 'sezione $n', height);
      }
    });
  }
}

void push(BuildContext context, Widget page) =>
    Navigator.of(context).push<void>(MaterialPageRoute(builder: (_) => page));
