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
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:kataloga/data/library.dart';
import 'package:kataloga/l10n/l10n.dart';
import 'package:kataloga/lookup/book_lookup.dart';
import 'package:kataloga/lookup/isbn.dart';
import 'package:kataloga/lookup/online_lookup.dart';
import 'package:kataloga/models/item.dart';
import 'package:kataloga/ui/item_form.dart';
import 'package:kataloga/ui/theme.dart';
import 'package:material_ui/material_ui.dart';

import 'catalog_mock.dart';
import 'isbn_lookup_test.dart' show italianIsbn, pngCover, sbnBrief, sbnFull;
import 'library_test.dart' show newLibrary;

// Salvare e uscire dal modulo di un volume. La ricerca online è spenta,
// tranne nelle prove con i cataloghi lenti.
void main() {
  tearDown(() {
    onlineLookup.value = false;
    onlineLookupAsked.value = false;
  });

  final isbn = find.widgetWithText(TextFormField, 'ISBN');
  final title = find.widgetWithText(TextFormField, 'Titolo *');

  /// Lascia finire i salvataggi (tempo vero) e le animazioni (tempo finto).
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
      await tester.pumpAndSettle();
    }
  }

  /// Una schermata da telefono con un pulsante che apre il modulo.
  /// Con [lookup] la ricerca online è accesa e usa quei cataloghi.
  Future<Library> open(WidgetTester tester, String name, {Item? existing, Item? draft, BookLookup? lookup}) async {
    tester.view.physicalSize = const Size(620, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final library = (await tester.runAsync(() => newLibrary('modulo-$name')))!;
    await tester.runAsync(() => library.setOnlineLookup(lookup != null));
    if (existing != null) await tester.runAsync(() => library.save(existing));
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('it'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: appLocalizationsDelegates,
      theme: buildTheme(Brightness.light),
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => lookup == null
                ? editItem(context, library, existing, draft: draft)
                : showDialog<Item>(
                    context: context,
                    builder: (_) => Dialog.fullscreen(child: ItemForm(library: library, lookup: lookup)),
                  ),
            child: const Text('Apri'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('Apri'));
    await settle(tester);
    expect(find.byType(ItemForm), findsOneWidget);
    return library;
  }

  testWidgets('lo stesso libro con l\'ISBN a 10 e a 13 cifre: l\'app avvisa, e si possono tenere due copie', (tester) async {
    final library = await open(tester, 'isbn', existing: Item(title: 'Libro di prova', isbn: toIsbn10(italianIsbn)));
    await tester.tap(find.byTooltip('Annulla'));
    await settle(tester);
    expect(find.byType(ItemForm), findsNothing, reason: 'senza modifiche si esce subito');

    final added = editItem(tester.element(find.text('Apri')), library, null);
    await settle(tester);
    await tester.enterText(isbn, italianIsbn);
    await tester.enterText(title, 'Libro di prova');
    await tester.pump();
    expect(find.textContaining('Hai già questo libro'), findsOneWidget);
    await tester.tap(find.text('Salva'));
    await settle(tester);
    expect((await added)!.isbn, italianIsbn);
    expect(library.items.map((i) => i.isbn), unorderedEquals([toIsbn10(italianIsbn), italianIsbn]));
  });

  testWidgets('salvando senza titolo dal fondo del modulo si torna al campo da compilare', (tester) async {
    final library = await open(tester, 'titolo');
    await tester.enterText(isbn, italianIsbn);
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    await tester.drag(find.byType(Form), const Offset(0, -3000));
    await settle(tester);
    expect(tester.getTopLeft(title).dy, lessThan(0), reason: 'il titolo è fuori dallo schermo');

    await tester.tap(find.text('Salva'));
    await settle(tester);
    expect(library.items, isEmpty);
    expect(find.text('Campo obbligatorio').hitTestable(), findsOneWidget);
    expect(tester.getTopLeft(title).dy, greaterThan(0));

    // Il pulsante non resta bloccato.
    await tester.enterText(title, 'Libro di prova');
    await tester.tap(find.text('Salva'));
    await settle(tester);
    expect(find.byType(ItemForm), findsNothing);
    expect(library.items.single.title, 'Libro di prova');
  });

  /// Cataloghi che rispondono solo quando [answer] è completo, con la copertina.
  BookLookup catalogs(Future<void> answer, {bool found = true}) => BookLookup(client: catalogMock((request) async {
        await answer;
        return switch (request.url.path) {
          '/opacmobilegw/search.json' when found =>
            http.Response(jsonEncode({'briefRecords': [sbnBrief(italianIsbn)]}), 200),
          '/opacmobilegw/full.json' => http.Response(jsonEncode(sbnFull), 200),
          '/api/books' when found => http.Response(
              jsonEncode({
                'ISBN:$italianIsbn': {
                  'title': 'Il giardino delle prove',
                  'cover': {'large': 'https://covers.openlibrary.org/b/id/1-L.jpg'},
                },
              }),
              200),
          '/cover' => http.Response.bytes(pngCover(100, 150), 200),
          _ => http.Response('{}', 200),
        };
      }));

  testWidgets('«Salva» durante la ricerca dice di aspettare; quando i dati arrivano si salva', (tester) async {
    final answer = Completer<void>();
    final library = await open(tester, 'attesa', lookup: catalogs(answer.future));
    await tester.enterText(isbn, italianIsbn);
    await tester.pump();
    await tester.tap(find.text('Salva'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('Sto ancora cercando i dati').hitTestable(), findsOneWidget);
    expect(find.text('Campo obbligatorio'), findsNothing);
    expect(library.items, isEmpty);

    answer.complete();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await settle(tester);
    expect(find.text('Il giardino delle prove'), findsOneWidget);
    expect(find.textContaining('Sto ancora cercando'), findsNothing, reason: 'il titolo ora c\'è');
    await tester.tap(find.text('Salva'));
    await settle(tester);
    expect(find.byType(ItemForm), findsNothing);
    expect(library.items.single.title, 'Il giardino delle prove');
  });

  testWidgets('se i dati non si trovano, il titolo resta da scrivere', (tester) async {
    final answer = Completer<void>();
    await open(tester, 'non-trovato', lookup: catalogs(answer.future, found: false));
    await tester.enterText(isbn, italianIsbn);
    await tester.pump();
    await tester.tap(find.text('Salva'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    answer.complete();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await settle(tester);
    expect(find.text('Campo obbligatorio'), findsOneWidget);
  });

  testWidgets('se il colore della copertina non arriva, il volume si salva lo stesso', (tester) async {
    final library = await open(tester, 'colore', lookup: catalogs(Future.value()));
    library.coverColorOf = (_) => Completer<int?>().future;
    await tester.enterText(isbn, italianIsbn);
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await settle(tester);
    await tester.tap(find.text('Salva'));
    await tester.pump(const Duration(seconds: 3));
    await settle(tester);
    expect(find.byType(ItemForm), findsNothing);
    expect(library.items.single.hasCover, isTrue);
    // Il colore si riprova in sottofondo: si lascia scadere anche quell'attesa.
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('uscendo senza salvare si chiede che cosa fare', (tester) async {
    final library = await open(tester, 'uscita');
    await tester.enterText(title, 'Libro di prova');
    // Con il tasto Indietro: si può tornare alla scheda, che resta com'era.
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.text('Se esci adesso, questo volume non entra in biblioteca.'), findsOneWidget);
    await tester.tap(find.text('Torna alla scheda'));
    await settle(tester);
    expect(find.text('Libro di prova'), findsOneWidget);

    // Con la X: da qui si può anche salvare.
    await tester.tap(find.byTooltip('Annulla'));
    await settle(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Salva').last);
    await settle(tester);
    expect(find.byType(ItemForm), findsNothing);
    expect(library.items.single.title, 'Libro di prova');

    // Uscire senza salvare non aggiunge niente.
    await tester.tap(find.text('Apri'));
    await settle(tester);
    await tester.enterText(title, 'Un altro libro');
    await tester.tap(find.byTooltip('Annulla'));
    await settle(tester);
    await tester.tap(find.text('Esci senza salvare'));
    await settle(tester);
    expect(find.byType(ItemForm), findsNothing);
    expect(library.items, hasLength(1));
  });

  testWidgets('se non c\'è niente da perdere si esce subito; un codice appena letto conta', (tester) async {
    await open(tester, 'vuoto');
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.byType(ItemForm), findsNothing);
    expect(find.text('Non hai ancora salvato'), findsNothing);

    await open(tester, 'letto', draft: Item(title: '', isbn: italianIsbn));
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.text('Non hai ancora salvato'), findsOneWidget);
  });

  testWidgets('nella modifica di un volume si avvisa che si perdono le modifiche', (tester) async {
    final library = await open(tester, 'modifica', existing: Item(title: 'Prima'));
    await tester.enterText(title, 'Dopo');
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.text('Se esci adesso, le modifiche vanno perse.'), findsOneWidget);
    await tester.tap(find.text('Esci senza salvare'));
    await settle(tester);
    expect(library.items.single.title, 'Prima');
  });
}
