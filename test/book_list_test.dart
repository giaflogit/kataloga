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

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kataloga/import/book_list.dart';
import 'package:kataloga/import/old_app_importer.dart';
import 'package:kataloga/import/table_file.dart';
import 'package:kataloga/models/item.dart';

/// Tutti i libri di queste prove sono inventati.
Uint8List bytes(String s) => Uint8List.fromList(utf8.encode(s));

BookList read(String csv) => readBookList(readTables(bytes(csv)));

const _goodreads =
    'Book Id,Title,Author,Author l-f,Additional Authors,ISBN,ISBN13,My Rating,Average Rating,Publisher,Binding,'
    'Number of Pages,Year Published,Original Publication Year,Date Read,Date Added,Bookshelves,Bookshelves with positions,'
    'Exclusive Shelf,My Review,Spoiler,Private Notes,Read Count,Owned Copies\r\n'
    '1,"The Lamp Keeper (Harbour Tales, #2)",Ada  Marsh,"Marsh, Ada",Tom Reed,"=""8804567899""","=""9788804567899""",4,3.9,'
    'Blue Door,Paperback,320,2011,2009,2020/05/14,2019/01/02,"sea, favourites","sea (#1), favourites (#2)",read,'
    '"Lovely.<br/><br/>Read it twice &amp; again.",,Gift from Lia,1,0\r\n'
    '2,Quiet Rooms,Ada Marsh,"Marsh, Ada",,"=""""","=""""",0,4.1,,,,,1999,,2021/03/04,to-read,to-read (#1),to-read,,,,0,0\r\n'
    '3,Salt and Bread,Ben Holt,"Holt, Ben",,"=""""","=""""",0,4.1,,,,2001,,,2021/03/04,"to-read, food","",to-read,,,,0,1\r\n'
    '4,Night Trains,Ben Holt,"Holt, Ben",,"=""""","=""""",0,4.1,,,,2001,,,2021/03/04,currently-reading,"",currently-reading,,,,0,0\r\n';

void main() {
  test('legge l\'esportazione di Goodreads', () {
    final list = read(_goodreads);
    expect(list.source, BookListSource.goodreads);
    expect(list.books, hasLength(4));
    expect(list.unknownColumns, isEmpty);
    expect(list.wrongIsbns, 0);
    final a = list.books[0].item;
    expect(a.title, 'The Lamp Keeper');
    expect(a.series, 'Harbour Tales, 2');
    expect(a.authors, ['Ada Marsh', 'Tom Reed']);
    expect(a.isbn, '9788804567899');
    expect((a.publisher, a.format, a.pages, a.published), ('Blue Door', 'Paperback', 320, '2011'));
    expect((a.read, a.readDate, a.rating), (true, DateTime(2020, 5, 14), 4));
    expect(a.tags, ['sea', 'favourites']);
    expect(a.notes, 'Lovely.\n\nRead it twice & again.\n\nGift from Lia');
    expect(a.addedOn, DateTime(2019, 1, 2));
    // «to-read» senza una copia propria: di solito è un desiderio.
    expect([for (final b in list.books) b.wanted], [false, true, false, false]);
    expect(list.books[1].item.published, '1999');
    expect(list.books[1].item.isbn, isNull);
    expect(list.books[1].item.rating, isNull);
    expect(list.books[2].item.tags, ['food']);
    expect(list.books[3].item.tags, ['in lettura']);
  });

  test('legge l\'esportazione di LibraryThing, anche in UTF-16', () {
    const tsv =
        'Book Id\tTitle\tSort Character\tPrimary Author\tPrimary Author Role\tSecondary Author\tPublication\tDate\t'
        'Review\tRating\tComment\tPrivate Comment\tSummary\tMedia\tHeight\tThickness\tPage Count\tAcquired\tDate Read\t'
        'Tags\tCollections\tLanguages\tISBN\tISBNs\tEntry Date\tFrom Where\tLending Patron\tLending End\tPurchase Price\n'
        '11\tIl faro di carta\t4\tMarin, Giulia\t\tVolpi, Dario|Serra, Nino\tEdizioni Molo (2005), Brossura, 210 pagine\t2005\t'
        '\t4.5\tBello\t\tIl faro di carta by Giulia Marin (2005)\tPaperback\t8.5 inches\t0.7 inches\t210 \t[2008-09-13]\t[2010-01-02]\t'
        'mare, isole\tYour library, To read\tItalian\t[8804567899]\t8804567899, 9788804567899\t[2009-02-03]\tLibreria del porto\tPaolo\t[2024-01-31]\t€12,50\n'
        '12\tVento di terra\t1\tMarin, Giulia\t\t\t\t1999\t\t\t\t\t\t\t\t\t\t\t\t\tWishlist\tItalian\t[]\t\t[2009-02-03]\t\t\t\t\n'
        '13\tOnde\t1\tMarin, Giulia\t\t\t\t1999\t\t\t\t\t\t\t\t\t\t\t\t\tRead but unowned\tItalian\t[]\t\t[2009-02-03]\t\t\t\t\n';
    final utf16 = <int>[0xFF, 0xFE];
    for (final c in tsv.codeUnits) {
      utf16.addAll([c & 0xFF, c >> 8]);
    }
    for (final file in [bytes(tsv), Uint8List.fromList(utf16)]) {
      final list = readBookList(readTables(file));
      expect(list.source, BookListSource.libraryThing);
      final a = list.books[0].item;
      expect(a.title, 'Il faro di carta');
      expect(a.authors, ['Giulia Marin', 'Dario Volpi', 'Nino Serra']);
      expect((a.publisher, a.published, a.pages, a.format), ('Edizioni Molo', '2005', 210, 'Paperback'));
      expect(a.isbn, '9788804567899');
      expect((a.heightCm, a.thicknessCm), (21.6, 1.8));
      expect((a.read, a.readDate, a.rating), (true, DateTime(2010, 1, 2), 5));
      expect((a.purchaseDate, a.purchaseStore, a.purchasePrice, a.purchaseCurrency),
          (DateTime(2008, 9, 13), 'Libreria del porto', 12.5, 'EUR'));
      expect((a.loanedTo, a.loanDue), ('Paolo', DateTime(2024, 1, 31)));
      expect(a.tags, ['mare', 'isole']);
      expect(a.language, 'Italiano');
      expect([for (final b in list.books) b.item.status], [ItemStatus.have, ItemStatus.wishlist, ItemStatus.notMine]);
      expect(list.books[2].item.read, isTrue);
    }
  });

  test('un elenco qualsiasi: colonne dal nome, autori in ordine, ISBN controllati', () {
    final list = read(
      'I miei libri;;;;;\n'
      'N.;Autore;Titolo;Casa editrice;ISBN-13;Affidabilità ISBN;Colore\n'
      '1;Marin, Giulia;Il faro di carta;Molo;978-88-04-56789-9;Alta;blu\n'
      '2;Volpi, Dario; Vento di terra ;Molo;9788804567820;Da verificare;rosso\n'
      '3;Serra, Nino;Onde;;9788804567890;Alta;\n'
      '4;Serra, Nino;;;;;\n'
      '5;AA.VV.;Isole;;9,78880E+12;Alta;\n',
    );
    expect(list.source, BookListSource.other);
    expect(list.hasShelves, isFalse);
    expect([for (final b in list.books) b.item.title], ['Il faro di carta', 'Vento di terra', 'Onde', 'Isole']);
    expect([for (final b in list.books) b.item.authors.single], ['Giulia Marin', 'Dario Volpi', 'Nino Serra', 'AA.VV.']);
    expect([for (final b in list.books) b.item.isbn], ['9788804567899', null, null, null]);
    expect(list.books[1].isbnToCheck, '9788804567820');
    expect(list.wrongIsbns, 2);
    expect(list.untitled, 1);
    expect(list.unknownColumns, ['Colore']);
  });

  test('due autori separati da una virgola non diventano cognome e nome', () {
    final list = read('title,authors,year\nOnde,"Giulia Marin, Dario Volpi",2001\nIsole,"Nino Serra; Lia Conti",2002\n');
    expect(list.books[0].item.authors, ['Giulia Marin', 'Dario Volpi']);
    expect(list.books[1].item.authors, ['Nino Serra', 'Lia Conti']);
    expect(list.books[0].item.published, '2001');
  });

  test('l\'elenco di una foto dice ripiano e posto; «posizione» può anche essere un luogo', () {
    final photo = read('ripiano,posizione,titolo,autore\n1,1,Onde,Nino Serra\n1,2,Isole,\n2,1,Vento di terra,Dario Volpi\n');
    expect(photo.hasShelves, isTrue);
    expect([for (final b in photo.books) (b.shelf, b.position)], [('1', 1), ('1', 2), ('2', 1)]);
    final places = read('titolo,posizione\nOnde,Studio > Libreria nera\nIsole,Salotto\n');
    expect(places.hasShelves, isFalse);
    expect(places.books[0].item.legacyPlacement, 'Studio › Libreria nera');
  });

  test('il testo incollato dalla risposta di un assistente', () {
    const table = 'ripiano,posizione,titolo,autore\n1,1,"Onde, isole",Nino Serra\n1,2,Vento di terra,Dario Volpi\n';
    for (final text in [
      table,
      'Ecco l\'elenco dei libri che vedo:\n\n```csv\n$table```\n\nDue dorsi non si leggono.',
      'Ecco l\'elenco:\n\n$table',
      '| ripiano | posizione | titolo | autore |\n|---|:---:|---|---|\n| 1 | 1 | Onde, isole | Nino Serra |\n| 1 | 2 | Vento di terra | Dario Volpi |',
      'ripiano\tposizione\ttitolo\tautore\n1\t1\tOnde, isole\tNino Serra\n1\t2\tVento di terra\tDario Volpi',
    ]) {
      final list = readBookList([parsePastedTable(text)]);
      expect([for (final b in list.books) b.item.title], ['Onde, isole', 'Vento di terra'], reason: text);
      expect(list.books[1].position, 2);
      expect(list.books[1].item.authors, ['Dario Volpi']);
    }
    expect(() => readBookList([parsePastedTable('Non riesco a leggere la foto.')]), throwsA(isA<ImportException>()));
    expect(() => readBookList([parsePastedTable('')]), throwsA(isA<ImportException>()));
  });

  test('legge un file Excel: testi, numeri lunghi e date', () {
    final archive = Archive();
    void add(String name, String xml) => archive.addFile(ArchiveFile.string(name, '<?xml version="1.0" encoding="UTF-8"?>$xml'));
    const main = 'xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"';
    add('xl/workbook.xml',
        '<workbook $main xmlns:r="r"><sheets><sheet name="Legenda" sheetId="1" r:id="rId1"/><sheet name="Libri" sheetId="2" r:id="rId2"/></sheets></workbook>');
    add('xl/_rels/workbook.xml.rels',
        '<Relationships><Relationship Id="rId2" Target="worksheets/sheet2.xml"/><Relationship Id="rId1" Target="/xl/worksheets/sheet1.xml"/></Relationships>');
    add('xl/sharedStrings.xml',
        '<sst $main><si><t>Titolo</t></si><si><r><t>Il faro </t></r><r><t xml:space="preserve">di carta</t></r><rPh sb="0" eb="1"><t>xx</t></rPh></si><si><t>Letto il</t></si><si><t>Vento &amp; terra</t></si></sst>');
    add('xl/styles.xml',
        '<styleSheet $main><numFmts count="1"><numFmt numFmtId="165" formatCode="dd/mm/yyyy"/></numFmts><cellStyleXfs><xf numFmtId="14"/></cellStyleXfs><cellXfs><xf numFmtId="0"/><xf numFmtId="165"/></cellXfs></styleSheet>');
    add('xl/worksheets/sheet1.xml',
        '<worksheet $main><sheetData><row r="1"><c r="A1" t="inlineStr"><is><t>Istruzioni</t></is></c></row></sheetData></worksheet>');
    add('xl/worksheets/sheet2.xml',
        '<worksheet $main><sheetData>'
        '<row r="1"><c r="A1" t="s"><v>0</v></c><c r="C1" t="inlineStr"><is><t>ISBN</t></is></c><c r="D1" t="s"><v>2</v></c><c r="E1" t="str"><v>Voto</v></c></row>'
        '<row r="2"><c r="A2" t="s"><v>1</v></c><c r="C2"><v>9.788804567899E12</v></c><c r="D2" s="1"><v>45414</v></c><c r="E2"><v>4</v></c></row>'
        '<row r="4"><c r="A4" t="s"><v>3</v></c><c r="C4"/><c r="D4"/></row>'
        '</sheetData></worksheet>');
    final list = readBookList(readTables(Uint8List.fromList(ZipEncoder().encode(archive))));
    expect([for (final b in list.books) b.item.title], ['Il faro di carta', 'Vento & terra']);
    final a = list.books.first.item;
    expect((a.isbn, a.readDate, a.rating), ('9788804567899', DateTime(2024, 5, 2), 4));
  });

  test('i file che non sa leggere hanno un messaggio chiaro', () {
    String error(Uint8List file) {
      try {
        readBookList(readTables(file));
      } on ImportException catch (e) {
        return e.message;
      }
      return '';
    }

    expect(error(Uint8List.fromList([0xD0, 0xCF, 0x11, 0xE0, 0xA1])), contains('.xls'));
    expect(error(bytes('nome,cognome\nLia,Conti\n')), contains('«Titolo»'));
    expect(error(bytes('')), contains('non ci sono libri'));
    expect(error(bytes('titolo,autore\n')), contains('non ci sono libri'));
    expect(error(Uint8List.fromList(ZipEncoder().encode(Archive()..addFile(ArchiveFile.string('a.txt', 'x'))))), contains('non è un elenco'));
  });
}
