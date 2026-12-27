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

import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:kataloga/data/backup.dart';
import 'package:kataloga/main.dart';
import 'package:kataloga/models/duplicate.dart';
import 'package:kataloga/models/item.dart';
import 'package:kataloga/models/purchase.dart';
import 'package:kataloga/ui/bulk_edit.dart';
import 'package:kataloga/ui/item_detail.dart';
import 'package:kataloga/ui/item_form.dart';
import 'package:kataloga/ui/legal.dart';
import 'package:kataloga/ui/purchase_fields.dart';
import 'package:material_ui/material_ui.dart';

import 'library_test.dart' show newLibrary;

// Tutti i libri, i negozi e i prezzi di queste prove sono inventati.

Item boughtBook() => Item(
      title: 'Il libro comprato',
      purchasePrice: 12.5,
      purchaseCurrency: 'EUR',
      purchaseDate: DateTime(2026, 3, 14),
      purchaseStore: 'Libreria di prova',
    );

/// Apre [form] da un pulsante e restituisce dove finisce l'oggetto salvato.
Future<Item? Function()> openForm(WidgetTester tester, Widget form) async {
  Item? saved;
  tester.view.physicalSize = const Size(900, 3000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    home: Builder(
      builder: (context) => TextButton(
        onPressed: () async =>
            saved = await Navigator.of(context).push(MaterialPageRoute<Item>(builder: (_) => form)),
        child: const Text('apri'),
      ),
    ),
  ));
  await tester.tap(find.text('apri'));
  await tester.pumpAndSettle();
  return () => saved;
}

Future<void> save(WidgetTester tester) async {
  await tester.tap(find.text('Salva'));
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
  await tester.pumpAndSettle();
}

void main() {
  group('il prezzo scritto a mano', () {
    test('con la virgola o il punto, con o senza valuta e migliaia', () {
      expect(parsePrice('12,50'), 12.5);
      expect(parsePrice('12.50'), 12.5);
      expect(parsePrice(' € 12,5 '), 12.5);
      expect(parsePrice('12 €'), 12);
      expect(parsePrice('EUR 9,90'), 9.9);
      expect(parsePrice('1.234,50'), 1234.5);
      expect(parsePrice('1,234.50'), 1234.5);
      expect(parsePrice('1.200'), 1200);
      expect(parsePrice('1.234.567'), 1234567);
      expect(parsePrice('0'), 0);
    });

    test('quello che non è un prezzo resta senza prezzo', () {
      for (final s in ['', 'gratis', '12,', '1.2.3', '12,50,1', '-3', '1,2.3,4']) {
        expect(parsePrice(s), isNull, reason: s);
      }
    });

    test('si mostra nella lingua dell\'app, con la sua valuta', () {
      expect(formatPrice(12.5, 'EUR', 'it'), '12,50 €');
      expect(formatPrice(12.5, 'EUR', 'en'), '€12.50');
      expect(formatPrice(12.5, 'USD', 'en'), r'$12.50');
      expect(formatPrice(1200, 'JPY', 'it'), contains('1.200'));
      expect(priceInput(12.5, 'it'), '12,50');
      expect(priceInput(12.5, 'en'), '12.50');
      expect(priceInput(12, 'it'), '12');
      expect(currencySymbol('EUR', 'it'), '€');
      expect(currencySymbol('CHF', 'it'), 'CHF');
    });

    test('la valuta proposta: la più usata, altrimenti quella del paese', () {
      expect(defaultCurrency(['GBP', 'EUR', 'GBP']), 'GBP');
      expect(defaultCurrency([], deviceLocale: const Locale('it', 'IT')), 'EUR');
      expect(defaultCurrency([], deviceLocale: const Locale('en', 'GB')), 'GBP');
      expect(defaultCurrency([], deviceLocale: const Locale('de', 'CH')), 'CHF');
      expect(defaultCurrency([], deviceLocale: const Locale('it')), 'EUR');
    });
  });

  group('i dati di acquisto', () {
    test('si salvano e si rileggono; i valori non validi si ignorano', () {
      final map = boughtBook().toMap();
      expect(map['purchasePrice'], 12.5);
      expect(map['purchaseCurrency'], 'EUR');
      expect(map['purchaseDate'], '2026-03-14');
      expect(map['purchaseStore'], 'Libreria di prova');
      final back = Item.fromMap(map);
      expect(back.purchasePrice, 12.5);
      expect(back.purchaseCurrency, 'EUR');
      expect(back.purchaseDate, DateTime(2026, 3, 14));
      expect(back.purchaseStore, 'Libreria di prova');

      final odd = Item.fromMap({'title': 'X', 'purchasePrice': -2, 'purchaseCurrency': 'euro', 'purchaseDate': 'ieri'});
      expect(odd.purchasePrice, isNull);
      expect(odd.purchaseCurrency, isNull);
      expect(odd.purchaseDate, isNull);
      // Senza prezzo la valuta non si salva.
      expect((Item(title: 'Y', purchaseCurrency: 'EUR')).toMap().containsKey('purchaseCurrency'), isFalse);
      // Un volume di prima, senza questi dati, resta com'era.
      expect(Item.fromMap({'title': 'Vecchio'}).purchasePrice, isNull);
    });

    test('passano nel backup e tornano con il ripristino', () async {
      final a = await newLibrary('acquisto-backup');
      await a.save(boughtBook());
      final contents = readBackup(await buildBackup(a));
      final b = await newLibrary('acquisto-ripristino');
      await b.replaceAll(items: contents.items, locations: contents.locations, covers: contents.covers);
      final item = b.items.single;
      expect(item.purchasePrice, 12.5);
      expect(item.purchaseCurrency, 'EUR');
      expect(item.purchaseDate, DateTime(2026, 3, 14));
      expect(item.purchaseStore, 'Libreria di prova');
    });

    test('«Duplica» li tiene: i volumi di una collana spesso si comprano insieme', () {
      final copy = duplicateOf(boughtBook());
      expect(copy.purchasePrice, 12.5);
      expect(copy.purchaseCurrency, 'EUR');
      expect(copy.purchaseDate, DateTime(2026, 3, 14));
      expect(copy.purchaseStore, 'Libreria di prova');
    });

    test('il negozio si cerca e si suggerisce, senza doppioni', () async {
      final library = await newLibrary('negozi');
      await library.save(boughtBook());
      await library.save(boughtBook());
      await library.save(Item(title: 'Altro', purchaseStore: 'libreria di prova'));
      await library.save(Item(title: 'Online', purchaseStore: 'Negozio online di prova'));
      expect(library.purchaseStores, ['Libreria di prova', 'Negozio online di prova']);
      expect(boughtBook().searchText, contains('libreria di prova'));
    });

    testWidgets('nel modulo si scrivono prezzo, data e negozio', (tester) async {
      final library = (await tester.runAsync(() async {
        final library = await newLibrary('acquisto-modulo');
        await library.save(Item(title: 'Già comprato', purchaseStore: 'Libreria di prova'));
        return library;
      }))!;
      // Un dispositivo italiano: la valuta proposta è l'euro.
      tester.platformDispatcher.localeTestValue = const Locale('it', 'IT');
      addTearDown(tester.platformDispatcher.clearLocaleTestValue);
      final saved = await openForm(tester, ItemForm(library: library));
      expect(find.text('Acquisto'), findsOneWidget);
      await tester.enterText(find.widgetWithText(TextFormField, 'Titolo *'), 'Nuovo libro');

      // Un prezzo sbagliato non si salva.
      await tester.enterText(find.widgetWithText(TextFormField, 'Prezzo di acquisto'), 'boh');
      await save(tester);
      expect(find.text('Scrivi un importo, per esempio 12,50'), findsOneWidget);
      await tester.enterText(find.widgetWithText(TextFormField, 'Prezzo di acquisto'), '9,90');

      // La data dal calendario.
      await tester.ensureVisible(find.widgetWithText(PurchaseDateField, 'Data di acquisto'));
      await tester.tap(find.widgetWithText(PurchaseDateField, 'Data di acquisto'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      // Il negozio suggerisce quelli già scritti.
      await tester.enterText(find.widgetWithText(TextFormField, 'Negozio'), 'libr');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Libreria di prova').last);
      await tester.pumpAndSettle();

      await save(tester);
      final item = saved()!;
      final today = DateTime.now();
      expect(item.purchasePrice, 9.9);
      expect(item.purchaseCurrency, 'EUR');
      expect(item.purchaseDate, DateTime(today.year, today.month, today.day));
      expect(item.purchaseStore, 'Libreria di prova');
      expect(library.byId(item.id!)!.purchasePrice, 9.9);
    });

    testWidgets('nella scheda si vedono, con la valuta', (tester) async {
      final library = (await tester.runAsync(() async {
        final library = await newLibrary('acquisto-scheda');
        await library.save(boughtBook());
        return library;
      }))!;
      tester.view.physicalSize = const Size(900, 2000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(body: ItemDetail(library: library, itemId: library.items.single.id!)),
      ));
      await tester.pumpAndSettle();
      expect(find.text('Prezzo di acquisto'), findsOneWidget);
      expect(find.text('12,50 €'), findsOneWidget);
      expect(find.text('Negozio'), findsOneWidget);
      expect(find.text('Libreria di prova'), findsOneWidget);
      expect(find.text('Data di acquisto'), findsOneWidget);
    });

    testWidgets('con la modifica in blocco si danno negozio e data a più libri', (tester) async {
      final library = (await tester.runAsync(() async {
        final library = await newLibrary('acquisto-blocco');
        await library.acceptLegalNotes(legalNotesVersion);
        await library.save(boughtBook());
        await library.save(Item(title: 'Secondo', purchasePrice: 5, purchaseCurrency: 'EUR'));
        return library;
      }))!;
      tester.view.physicalSize = const Size(600, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      String? message;
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async => message = await bulkEdit(context, library, library.items),
              child: const Text('modifica'),
            ),
          ),
        ),
      ));
      await tester.tap(find.text('modifica'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dati di acquisto'));
      await tester.pumpAndSettle();
      await tester.enterText(find.widgetWithText(TextFormField, 'Negozio'), 'Fiera del libro di prova');
      await tester.tap(find.text('Applica'));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pumpAndSettle();
      expect(message, 'Fatto: 2 volumi modificati');
      // Il negozio cambia per tutti; prezzi e date restano quelli di prima.
      expect(library.items.map((i) => i.purchaseStore), everyElement('Fiera del libro di prova'));
      expect(library.items.firstWhere((i) => i.title == 'Secondo').purchasePrice, 5);
      expect(library.items.firstWhere((i) => i.title == 'Il libro comprato').purchaseDate, DateTime(2026, 3, 14));

      // «Cancella» li toglie a tutti.
      await tester.tap(find.text('modifica'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dati di acquisto'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancella i dati di acquisto da tutti'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Applica'));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pumpAndSettle();
      for (final i in library.items) {
        expect((i.purchasePrice, i.purchaseDate, i.purchaseStore), (null, null, null));
      }
    });
  });

  group('eliminare la copertina', () {
    test('la biblioteca la toglie davvero, con il suo colore', () async {
      final library = await newLibrary('copertina-via');
      library.coverColorOf = (_) async => 0xFF336699;
      final item = await library.save(Item(title: 'Con copertina'), cover: Uint8List.fromList([1, 2, 3]));
      expect(item.coverColor, 0xFF336699);
      await library.save(item.copy(), removeCover: true);
      final after = library.byId(item.id!)!;
      expect(after.hasCover, isFalse);
      expect(after.coverColor, isNull);
      expect(await library.cover(item.id!), isNull);
      // Neanche nel backup.
      expect(readBackup(await buildBackup(library)).covers, isEmpty);
    });

    testWidgets('nel modulo si elimina, si può rimettere, e si toglie salvando', (tester) async {
      final library = (await tester.runAsync(() async {
        final library = await newLibrary('copertina-modulo');
        await library.save(Item(title: 'Con copertina'), cover: Uint8List.fromList([1, 2, 3]));
        return library;
      }))!;
      final item = library.items.single;
      await openForm(tester, ItemForm(library: library, item: item));
      expect(find.text('Cambia copertina'), findsOneWidget);

      await tester.tap(find.text('Elimina copertina'));
      await tester.pumpAndSettle();
      expect(find.text('Aggiungi copertina'), findsOneWidget);
      expect(find.textContaining('La copertina viene eliminata quando salvi'), findsOneWidget);
      // Ci si può ripensare.
      await tester.tap(find.text('Rimetti la copertina'));
      await tester.pumpAndSettle();
      expect(find.text('Cambia copertina'), findsOneWidget);
      expect(library.byId(item.id!)!.hasCover, isTrue);

      await tester.tap(find.text('Elimina copertina'));
      await tester.pumpAndSettle();
      await save(tester);
      expect(library.byId(item.id!)!.hasCover, isFalse);
      expect(await tester.runAsync(() => library.cover(item.id!)), isNull);
    });

    testWidgets('senza copertina il pulsante non c\'è', (tester) async {
      final library = (await tester.runAsync(() async {
        final library = await newLibrary('copertina-assente');
        await library.save(Item(title: 'Senza copertina'));
        return library;
      }))!;
      await openForm(tester, ItemForm(library: library, item: library.items.single));
      expect(find.text('Aggiungi copertina'), findsOneWidget);
      expect(find.text('Elimina copertina'), findsNothing);
    });
  });

  // Che l'app parta con i campi nuovi anche in inglese.
  testWidgets('in inglese i dati di acquisto hanno i loro nomi', (tester) async {
    final library = (await tester.runAsync(() async {
      final library = await newLibrary('acquisto-inglese');
      await library.acceptLegalNotes(legalNotesVersion);
      await library.save(boughtBook());
      return library;
    }))!;
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.localesTestValue = const [Locale('en', 'GB')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await tester.pumpWidget(KatalogaApp(library: library));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Il libro comprato').last);
    await tester.pumpAndSettle();
    expect(find.text('Purchase price'), findsOneWidget);
    expect(find.text('€12.50'), findsOneWidget);
    expect(find.text('Shop'), findsOneWidget);
  });
}
