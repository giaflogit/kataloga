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
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kataloga/data/catalog_pdf.dart';
import 'package:kataloga/data/library.dart';
import 'package:kataloga/models/item.dart';
import 'package:kataloga/models/location.dart';
import 'package:kataloga/ui/share_page.dart';
import 'package:kataloga/ui/share_picture.dart';
import 'package:material_ui/material_ui.dart';

import 'library_test.dart' show newLibrary;

/// Quattro volumi inventati, con tutto quello che non si deve vedere per caso.
Future<Library> sample(String name) async {
  final library = await newLibrary('condividi-$name');
  final study = await library.saveLocation(Location(name: 'Studio'));
  for (final i in [
    Item(title: 'Onde', authors: ['Nino Serra'], publisher: 'Molo', published: '2005', rating: 5, read: true,
        locationId: study.id, loanedTo: 'Paolo', notes: 'Regalo della zia', owners: ['Lia'],
        purchasePrice: 10, purchaseCurrency: 'EUR', spineColor: 0xFF2040C0),
    Item(title: 'Isole', authors: ['Lia Conti'], read: true, rating: 2, spineColor: 0xFFC02020),
    Item(title: 'Maree', authors: ['Ada Riva'], spineColor: 0xFFF0F0F0),
    Item(title: 'Alghe', authors: ['Ugo Brina'], wishlist: true),
  ]) {
    await library.save(i);
  }
  return library;
}

void main() {
  test('gli scaffali si riempiono da sinistra, e chi non ci sta si conta', () {
    List<Item> books(int n) => [for (var i = 0; i < n; i++) Item(title: 'Libro $i', pages: 200)..id = i];
    final few = layoutShelves(books(30), 900, 900);
    expect(few.hidden, 0);
    expect(few.rows.expand((r) => r).map((e) => e.$1.id), [for (var i = 0; i < 30; i++) i]);
    final many = layoutShelves(books(3000), 900, 900);
    expect(many.hidden, greaterThan(0));
    expect(many.rows.expand((r) => r).length + many.hidden, 3000);
  });

  test('il mosaico occupa lo spazio che c\'è', () {
    for (final n in [1, 2, 7, 40, 1000]) {
      final c = layoutCovers(n, 900, 1000);
      expect(c.shown, inInclusiveRange(1, n));
      expect(c.columns * c.rows, greaterThanOrEqualTo(c.shown));
      expect(c.columns * c.width, lessThanOrEqualTo(900));
      expect(c.rows * c.width * 1.5, lessThanOrEqualTo(1000 + c.width * 1.5));
    }
    expect(layoutCovers(40, 900, 1000).shown, 40);
  });

  test('i testi vanno a capo tra le parole, e se sono troppi finiscono con …', () {
    double width(String s) => s.length.toDouble();
    expect(wrapText('uno due tre', 3, 7, width), ['uno due', 'tre']);
    final cut = wrapText('uno due tre quattro cinque', 2, 7, width);
    expect(cut, hasLength(2));
    expect(cut.last, endsWith('…'));
    expect(cut.every((l) => l.length <= 7), isTrue);
    expect(wrapText('precipitevolissimevolmente', 1, 8, width).single.length, lessThanOrEqualTo(8));
  });

  test('nomi dei file e grandezze', () {
    expect(shareFileName('La mia biblioteca è qui!', '.png'), 'Kataloga-la-mia-biblioteca-e-qui.png');
    expect(shareFileName('本', '.pdf'), 'Kataloga.pdf');
    expect(fileSizeLabel(676400, 'it'), '676 kB');
    expect(fileSizeLabel(3440000, 'it'), '3,4 MB');
    expect(fileSizeLabel(3440000, 'en'), '3.4 MB');
  });

  test('in ordine di colore: prima i colori, poi i grigi', () {
    final items = [
      for (final (title, c) in [('nero', 0xFF101010), ('blu', 0xFF2040C0), ('bianco', 0xFFF0F0F0), ('rosso', 0xFFC02020)])
        Item(title: title, spineColor: c),
    ];
    expect(sortByColor(items).map((i) => i.title), ['rosso', 'blu', 'bianco', 'nero']);
  });

  testWidgets('il catalogo PDF: pagine, titolo, copertine e «Annulla»', (tester) async {
    await tester.runAsync(() async {
      final fonts = (
        title: await rootBundle.load('assets/fonts/Literata.ttf'),
        text: await rootBundle.load('assets/fonts/SourceSans3.ttf'),
      );
      final recorder = ui.PictureRecorder();
      Canvas(recorder).drawPaint(Paint()..color = Colors.teal);
      final image = await recorder.endRecording().toImage(40, 60);
      final jpeg = (await jpegOf(image))!;
      final entries = [
        for (var i = 0; i < 25; i++)
          CatalogEntry(title: 'Libro $i', authors: 'Nino Serra', details: 'Molo · 2005', color: Colors.teal, ink: Colors.white),
      ];
      final asked = <int>[];
      final bytes = await buildCatalogPdf(
        title: 'Prova',
        front: jpeg,
        entries: entries,
        cover: (n) async {
          asked.add(n);
          return n.isEven ? jpeg : null;
        },
        fonts: fonts,
      );
      final pdf = latin1.decode(bytes!);
      expect(pdf, startsWith('%PDF-'));
      expect(asked, [for (var i = 0; i < 25; i++) i]);
      // La prima pagina, poi dodici libri per pagina.
      expect(RegExp(r'/Type\s*/Page\b(?!s)').allMatches(pdf).length, 1 + (25 / (2 * catalogRowsPerPage(entries))).ceil());
      expect(
        await buildCatalogPdf(
          title: 'Prova', front: jpeg, entries: entries, cover: (_) async => null, fonts: fonts, cancelled: () => true),
        isNull,
      );
    });
  });

  test('più cose da scrivere, meno volumi per pagina', () {
    CatalogEntry entry({int stars = 0, List<String> more = const [], String notes = ''}) => CatalogEntry(
      title: 'Il giardino di carta', authors: 'Nino Serra', details: 'Molo · 2005', stars: stars, more: more,
      notes: notes, color: Colors.teal, ink: Colors.white);
    expect(catalogRowsPerPage([]), 6);
    expect(catalogRowsPerPage([entry()]), 6);
    expect(catalogRowsPerPage([entry(stars: 4, more: ['Studio', '10 €'])]), 6);
    final long = entry(stars: 4, more: ['Studio › Libreria', 'In prestito a Paolo', '10 €'], notes: 'parole ' * 40);
    expect(catalogRowsPerPage([long]), 4);
    // Uno solo tra tanti non cambia tutto il catalogo.
    expect(catalogRowsPerPage([for (var i = 0; i < 20; i++) entry(), long]), 6);
  });

  Future<(List<ShareableFile>, List<ShareableFile>)> open(
    WidgetTester tester, Library library, {bool canShare = true, List<Item>? chosen}) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final shared = <ShareableFile>[], saved = <ShareableFile>[];
    await tester.pumpWidget(MaterialApp(home: SharePage(
      library: library,
      chosen: chosen,
      canShare: (_, _) => canShare,
      share: (f) async => shared.add(f),
      save: (f) async {
        saved.add(f);
        return true;
      },
    )));
    await settle(tester);
    return (shared, saved);
  }

  Finder chip(String label) => find.widgetWithText(ChoiceChip, label);
  bool on(WidgetTester tester, String label) => tester.widget<FilterChip>(find.widgetWithText(FilterChip, label)).selected;

  testWidgets('si scelgono i libri, il titolo li segue, e si manda proprio l\'anteprima', (tester) async {
    final library = (await tester.runAsync(() => sample('pagina')))!;
    final (shared, saved) = await open(tester, library);
    expect(chip('In casa (3)'), findsOneWidget);
    expect(chip('Letti (2)'), findsOneWidget);
    expect(chip('Preferiti, 4 o 5 stelle (1)'), findsOneWidget);
    expect(chip('Lista desideri (1)'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'La mia biblioteca'), findsOneWidget);
    expect(find.byType(RawImage), findsOneWidget);

    await tester.tap(chip('Letti (2)'));
    await settle(tester);
    expect(find.widgetWithText(TextField, 'I libri che ho letto'), findsOneWidget);
    // Un titolo scritto a mano non si tocca più.
    await tester.enterText(find.byType(TextField), 'Estate');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(chip('Lista desideri (1)'));
    await settle(tester);
    expect(find.widgetWithText(TextField, 'Estate'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Condividi'));
    await settle(tester);
    expect(shared.single.name, 'Kataloga-estate.png');
    expect(shared.single.mimeType, 'image/png');
    expect(shared.single.bytes.sublist(1, 4), 'PNG'.codeUnits);
    await tester.tap(find.widgetWithText(OutlinedButton, 'Salva'));
    await settle(tester);
    expect(saved.single.bytes, shared.single.bytes);
  });

  testWidgets('dove non si può condividere c\'è solo «Salva»', (tester) async {
    final library = (await tester.runAsync(() => sample('salva')))!;
    await open(tester, library, canShare: false);
    expect(find.widgetWithText(FilledButton, 'Salva'), findsOneWidget);
    expect(find.text('Condividi'), findsNothing);
  });

  testWidgets('nel catalogo voti, posizione, note, prestiti e prezzi restano spenti', (tester) async {
    final library = (await tester.runAsync(() => sample('catalogo')))!;
    final (shared, saved) = await open(tester, library);
    // Nelle immagini non se ne parla nemmeno.
    expect(find.byType(FilterChip), findsNothing);
    await tester.tap(find.text('Catalogo'));
    await settle(tester);
    for (final more in ['Voto', 'Posizione in casa', 'Note', 'Prestiti', 'Prezzi']) {
      expect(on(tester, more), isFalse, reason: more);
    }
    expect(find.byType(FilterChip), findsNWidgets(5));
    expect(find.text('Restano fuori se non le scegli tu.'), findsOneWidget);
    expect(chip('Colore'), findsNothing);

    await tester.tap(find.widgetWithText(FilledButton, 'Crea il catalogo'));
    await settle(tester);
    expect(find.text('Il catalogo è pronto'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Condividi'));
    await settle(tester);
    expect(shared.single.name, 'Kataloga-la-mia-biblioteca.pdf');
    expect(saved, isEmpty);
    expect(String.fromCharCodes(shared.single.bytes.take(5)), '%PDF-');
  });

  testWidgets('quello che va nel catalogo', (tester) async {
    final library = (await tester.runAsync(() => sample('voci')))!;
    await open(tester, library);
    await tester.tap(find.text('Catalogo'));
    await settle(tester);
    CatalogEntry entry() => tester.state<SharePageState>(find.byType(SharePage)).entryOf(library.items.firstWhere((i) => i.title == 'Onde'));
    String all(CatalogEntry e) => [e.title, e.authors, e.details, '${e.stars}', ...e.more, e.notes].join('|');
    expect(all(entry()), 'Onde|Nino Serra|Molo · 2005|0|');
    for (final more in ['Voto', 'Posizione in casa', 'Note', 'Prestiti', 'Prezzi']) {
      await tester.tap(find.widgetWithText(FilterChip, more));
      await tester.pump();
    }
    expect(find.text('Chi riceve il catalogo le vedrà.'), findsOneWidget);
    expect(all(entry()), allOf(contains('|5|Studio|'), contains('Paolo'), contains('10'), contains('Regalo della zia')));
    // Di chi è non c'è mai.
    expect(all(entry()), isNot(contains('Lia')));
  });

  testWidgets('«Li scelgo io» e i volumi scelti in «Seleziona»', (tester) async {
    final library = (await tester.runAsync(() => sample('scelti')))!;
    await open(tester, library, chosen: [library.items.firstWhere((i) => i.title == 'Maree')]);
    expect(tester.widget<ChoiceChip>(chip('Scelti da me (1)')).selected, isTrue);
    await tester.tap(find.text('Li scelgo io…'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'conti isole');
    await tester.pump();
    expect(find.byType(CheckboxListTile), findsOneWidget);
    await tester.tap(find.byType(CheckboxListTile));
    await tester.pump();
    await tester.tap(find.text('Usa 2 libri'));
    await settle(tester);
    expect(tester.widget<ChoiceChip>(chip('Scelti da me (2)')).selected, isTrue);
    expect(find.widgetWithText(TextField, 'I miei libri'), findsOneWidget);
  });
}

/// L'immagine si disegna fuori dal tempo finto delle prove.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
    await tester.pump(const Duration(milliseconds: 60));
  }
}
