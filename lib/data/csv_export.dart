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

import '../import/book_list.dart';
import '../l10n/l10n.dart';
import '../lookup/isbn.dart';
import '../models/item.dart';
import '../models/purchase.dart';
import 'library.dart';

/// Le colonne dell'elenco CSV, nell'ordine in cui si scrivono. Sono le stesse
/// che [readBookList] sa rileggere: se cambia qualcosa qui, va cambiato anche
/// lì (test/csv_export_test.dart controlla che un elenco si rilegga uguale).
const _columns = [
  BookColumn.kind, BookColumn.title, BookColumn.subtitle, BookColumn.authors, //
  BookColumn.publisher, BookColumn.published, BookColumn.isbn, BookColumn.issue, BookColumn.issn,
  BookColumn.series, BookColumn.genre, BookColumn.tags, BookColumn.language, BookColumn.pages, BookColumn.format,
  BookColumn.place, BookColumn.position, BookColumn.status, BookColumn.read, BookColumn.readDate, BookColumn.rating,
  BookColumn.readBy, BookColumn.owners, BookColumn.lentTo, BookColumn.loanDue, BookColumn.borrowedFrom,
  BookColumn.goneHow, BookColumn.goneOn, BookColumn.goneTo, BookColumn.price, BookColumn.currency,
  BookColumn.purchaseDate, BookColumn.store, BookColumn.height, BookColumn.thickness, BookColumn.notes,
  BookColumn.description, BookColumn.addedOn,
];

/// L'elenco dei volumi in un file CSV, da aprire con Excel, LibreOffice o
/// Fogli Google. Ha tutti i dati scritti di un volume, ma non le copertine, i
/// colori e il disegno dei mobili: per quelli c'è il backup.
///
/// È fatto perché Excel lo apra bene con un doppio clic: UTF-8 con il segno
/// iniziale (BOM) e, in italiano, il punto e virgola come separatore.
Uint8List buildCsv(Library library) {
  final english = tr.isEnglish;
  final separator = english ? ',' : ';';
  String row(Iterable<String> cells) => cells.map((c) => _quoted(c, separator)).join(separator);
  final lines = [
    row([for (final c in _columns) c.header]),
    for (final item in library.items) row([for (final c in _columns) _safe(_value(library, item, c))]),
  ];
  return Uint8List.fromList(utf8.encode('\uFEFF${lines.join('\r\n')}\r\n'));
}

String csvFileName(DateTime now) => 'kataloga-${tr.csvFileWord}-${isoDate(now)}.csv';

String _value(Library library, Item i, BookColumn column) {
  final decimal = tr.isEnglish ? '.' : ',';
  String number(double? v) => v == null ? '' : '${v == v.roundToDouble() ? v.toStringAsFixed(0) : v}'.replaceAll('.', decimal);
  String date(DateTime? d) => d == null ? '' : isoDate(d.toLocal());
  String list(Iterable<String> values) => values.map((v) => v.replaceAll(';', ',')).join('; ');
  String yes(bool v) => v ? tr.csvYes : tr.csvNo;
  return switch (column) {
    BookColumn.kind => i.kind.label,
    BookColumn.title => i.title,
    BookColumn.subtitle => i.subtitle,
    BookColumn.authors => list(i.authors),
    BookColumn.publisher => i.publisher,
    BookColumn.published => i.published,
    BookColumn.isbn => _isbn(i.isbn),
    BookColumn.issue => i.issueNumber,
    BookColumn.issn => i.issn,
    BookColumn.series => i.series,
    BookColumn.genre => i.genre,
    BookColumn.tags => list(i.tags),
    BookColumn.language => i.language,
    BookColumn.pages => i.pages?.toString(),
    BookColumn.format => i.format,
    BookColumn.place => library.pathLabel(i.locationId),
    BookColumn.position => i.shelfPosition?.toString(),
    BookColumn.status => i.status.label,
    BookColumn.read => yes(i.read),
    BookColumn.readDate => date(i.readDate),
    BookColumn.rating => i.rating?.toString(),
    BookColumn.readBy => list([
        for (final name in i.readBy) i.readOn[name] == null ? name : '$name (${date(i.readOn[name])})',
      ]),
    BookColumn.owners => list(i.owners),
    BookColumn.lentTo => i.loanedTo,
    BookColumn.loanDue => date(i.loanDueDay),
    BookColumn.borrowedFrom => i.borrowedFrom,
    BookColumn.goneHow => i.goneHow?.label,
    BookColumn.goneOn => date(i.goneOn),
    BookColumn.goneTo => i.goneTo,
    BookColumn.price => number(i.purchasePrice),
    BookColumn.currency => i.purchasePrice == null ? null : i.purchaseCurrency,
    BookColumn.purchaseDate => date(i.purchaseDate),
    BookColumn.store => i.purchaseStore,
    BookColumn.height => number(i.heightCm),
    BookColumn.thickness => number(i.thicknessCm),
    BookColumn.notes => i.notes,
    BookColumn.description => i.description,
    BookColumn.addedOn => date(i.addedOn),
    _ => null,
  } ?? '';
}

/// Con un trattino dopo le prime tre cifre («978-8804567890») un ISBN resta
/// un testo: senza, Excel lo mostrerebbe come «9,7888E+12».
String? _isbn(String? isbn) {
  final code = isbn == null ? null : cleanCode(isbn);
  return code != null && code.length == 13 && toIsbn13(code) != null ? '${code.substring(0, 3)}-${code.substring(3)}' : isbn;
}

/// Un testo che comincia con «=», «+», «-» o «@» per Excel sarebbe una formula
/// da eseguire: un apostrofo davanti lo lascia un testo.
String _safe(String s) => RegExp(r'^[=+\-@\t]').hasMatch(s) ? "'$s" : s;

String _quoted(String s, String separator) =>
    s.contains(separator) || s.contains('"') || s.contains('\n') || s.contains('\r') || s != s.trim()
    ? '"${s.replaceAll('"', '""')}"'
    : s;
