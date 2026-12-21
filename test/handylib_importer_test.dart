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
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:kataloga/data/library.dart';
import 'package:kataloga/import/handylib_importer.dart';
import 'package:kataloga/import/old_app_importer.dart';
import 'package:kataloga/models/item.dart';
import 'package:sembast/sembast_memory.dart';

/// Le colonne dell'esportazione CSV di HandyLib, nell'ordine in cui le scrive.
const _header =
    '"Title","Author","Publisher","Published Date","Format","Pages","Series","Volume","Language","ISBN",'
    '"Page Read","Item Url","Icon Path","Photo Path","Image Url","Summary","Location","Price","Genres","Rating",'
    '"Added Date","Copy Index","Read","Started Reading Date","Finished Reading Date","Favorite","Comments","Tags",'
    '"BookShelf","Subtitle","Contributors","Edition","DDC","Internal Barcode","Currency","ISBN10",'
    '"Transaction Type","Person","Start Date","Due Date","Settings"';

/// Una riga con i valori indicati e le altre colonne vuote.
String _row(Map<String, String> values) {
  final cols = [for (final c in _header.split(',')) c.replaceAll('"', '')];
  return cols.map((c) => '"${(values[c] ?? '').replaceAll('"', '""')}"').join(',');
}

/// Libri inventati, scritti come li esporta HandyLib: date MM/GG/AAAA,
/// autori «Cognome, Nome; …», trama su più righe, l'ultima colonna
/// («Settings») solo nella prima riga.
String _fixture() => [
  _header,
  _row({
    'Title': 'Il giardino delle prove',
    'Author': 'Rossi, Anna; Bianchi, Marco',
    'Publisher': 'Edizioni Esempio',
    'Published Date': '2019-05-02',
    'Format': 'Copertina flessibile',
    'Pages': '256',
    'Language': 'Italiano',
    'ISBN': '9780000000002',
    'Page Read': '120',
    'Item Url': 'https://example.com/libro',
    'Image Url': 'https://example.com/copertina.jpg',
    'Summary': 'Prima riga della trama, con "virgolette".\nSeconda riga, con una virgola.',
    'Genres': 'Saggi',
    'Rating': '4.1',
    'Added Date': '06/15/2026',
    'Started Reading Date': '06/05/2026',
    'Comments': 'Regalo di un amico',
    'Tags': '#saggistica #giardini',
    'Location': 'Studio',
    'BookShelf': 'Ripiano A',
    'Price': '18.50',
    'Currency': 'EUR',
    'Settings': '3.3.9;2;MM/DD/YYYY;YYYY-MM-DD;12/06/2026',
  }),
  _row({
    'Title': 'Racconti di nebbia',
    'Author': 'VERDI, Lucia',
    'Publisher': 'Editore Immaginario',
    'Published Date': '1967',
    'Format': 'Copertina rigida',
    'Pages': '648',
    'Series': 'Collana Inventata',
    'Volume': '44',
    'Language': 'Italian',
    'Rating': '4.9',
    'Added Date': '05/11/2026',
    'Read': 'Yes',
    'Finished Reading Date': '05/20/2026',
    'Tags': '#letteratura',
    'BookShelf': 'Ripiano A',
    'Transaction Type': 'Lent',
    'Person': 'Paolo',
    'Due Date': '07/01/2026',
  }).replaceFirst(RegExp(r',""$'), ''),
].join('\n');

void main() {
  setUpAll(() => initializeDateFormatting('it'));

  test('legge un CSV con campi su più righe, virgolette e righe più corte', () {
    final rows = parseCsv('a,b,c\n"1","due\nrighe","con ""virgolette"""\r\n"x","y"\n\n');
    expect(rows, [
      ['a', 'b', 'c'],
      ['1', 'due\nrighe', 'con "virgolette"'],
      ['x', 'y'],
    ]);
    expect(parseCsv('a;b\n1;2'), [
      ['a', 'b'],
      ['1', '2'],
    ]);
  });

  test('riconosce il CSV di HandyLib e rifiuta gli altri', () {
    expect(isHandyLibHeader(parseCsv(_header).first), isTrue);
    expect(() => importHandyLibCsv('Title,Author\nUno,Due'), throwsA(isA<ImportException>()));
    expect(() => importHandyLibCsv(_header), throwsA(isA<ImportException>()));
  });

  test('importa i libri di HandyLib nei campi di Katáloga', () {
    final books = importHandyLibCsv(_fixture());
    expect(books, hasLength(2));

    final (giardino, cover) = books[0];
    expect(cover, isNull);
    expect(giardino.title, 'Il giardino delle prove');
    expect(giardino.authors, ['Anna Rossi', 'Marco Bianchi']);
    expect(giardino.publisher, 'Edizioni Esempio');
    expect(giardino.published, '2019-05-02');
    expect(giardino.format, 'Copertina flessibile');
    expect(giardino.pages, 256);
    expect(giardino.language, 'Italiano');
    expect(giardino.isbn, '9780000000002');
    expect(giardino.description, 'Prima riga della trama, con "virgolette".\nSeconda riga, con una virgola.');
    expect(giardino.genre, 'Saggi');
    expect(giardino.rating, 4);
    expect(giardino.tags, ['saggistica', 'giardini']);
    expect(giardino.addedOn, DateTime(2026, 6, 15));
    expect(giardino.read, isFalse);
    expect(giardino.legacyPlacement, 'Studio › Ripiano A');
    expect(
      giardino.notes,
      'Regalo di un amico\nLetto fino a pagina 120\nIniziato a leggere il 05/06/2026\nPrezzo: 18.50 EUR',
    );
    expect(giardino.hasCover, isFalse);

    final (nebbia, _) = books[1];
    expect(nebbia.authors, ['Lucia VERDI']);
    expect(nebbia.published, '1967');
    expect(nebbia.series, 'Collana Inventata, 44');
    expect(nebbia.language, 'Italiano');
    expect(nebbia.rating, 5);
    expect(nebbia.read, isTrue);
    expect(nebbia.readDate, DateTime(2026, 5, 20));
    expect(nebbia.loanedTo, 'Paolo');
    expect(nebbia.loanDue, DateTime(2026, 7, 1));
    expect(nebbia.legacyPlacement, 'Ripiano A');
    expect(nebbia.notes, isNull);
  });

  test('date giorno/mese ricavate dai dati se manca «Settings»', () {
    final csv = [
      _header,
      _row({'Title': 'Uno', 'Added Date': '25/03/2026'}),
    ].join('\n');
    expect(importHandyLibCsv(csv).single.$1.addedOn, DateTime(2026, 3, 25));
  });

  test('libro preso in prestito: «Letto in prestito», non tra i prestati', () {
    final csv = [
      _header,
      _row({'Title': 'Uno', 'Transaction Type': 'Borrowed', 'Person': 'Elena', 'Due Date': '09/30/2026'}),
    ].join('\n');
    final book = importHandyLibCsv(csv).single.$1;
    expect(book.loanedTo, isNull);
    expect(book.status, ItemStatus.notMine);
    expect(book.borrowedFrom, 'Elena');
    expect(book.notes, 'Da restituire entro il 30/09/2026');
  });

  test('legge anche un file Latin-1 o con BOM', () {
    final utf8Bom = Uint8List.fromList([0xEF, 0xBB, 0xBF, ...utf8.encode('Title,è')]);
    expect(decodeCsvBytes(utf8Bom), 'Title,è');
    expect(decodeCsvBytes(Uint8List.fromList(latin1.encode('Title,è'))), 'Title,è');
  });

  test('la posizione crea i luoghi uno dentro l\'altro, senza doppioni', () async {
    final library = Library(await newDatabaseFactoryMemory().openDatabase('handylib.db'));
    await library.load();
    final added = await library.addAll(importHandyLibCsv(_fixture()));
    expect(added, 2);
    final giardino = library.items.firstWhere((b) => b.title.startsWith('Il giardino'));
    final nebbia = library.items.firstWhere((b) => b.title.startsWith('Racconti'));
    expect(library.pathLabel(giardino.locationId), 'Studio › Ripiano A');
    expect(library.pathLabel(nebbia.locationId), 'Ripiano A');
    expect(library.childrenOf(null).map((l) => l.name), containsAll(['Studio', 'Ripiano A']));

    // Importando di nuovo lo stesso file non si aggiunge niente.
    expect(await library.addAll(importHandyLibCsv(_fixture())), 0);
    expect(library.childrenOf(null).where((l) => l.name == 'Studio'), hasLength(1));
  });
}
