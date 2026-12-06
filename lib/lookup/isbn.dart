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

/// Codici stampati sotto il codice a barre di libri e riviste: ISBN per i
/// libri (EAN-13 che comincia con 978 o 979, o il vecchio ISBN a 10 cifre)
/// e ISSN per le riviste (EAN-13 che comincia con 977).
library;

/// Solo le cifre (e la X finale di un ISBN-10), senza trattini e spazi.
String cleanCode(String s) => s.toUpperCase().replaceAll(RegExp(r'[^0-9X]'), '');

/// Cifra di controllo di un EAN-13 a partire dalle prime 12 cifre.
String ean13CheckDigit(String first12) {
  var sum = 0;
  for (var i = 0; i < 12; i++) {
    sum += int.parse(first12[i]) * (i.isEven ? 1 : 3);
  }
  return '${(10 - sum % 10) % 10}';
}

bool isValidEan13(String d) =>
    RegExp(r'^\d{13}$').hasMatch(d) && ean13CheckDigit(d.substring(0, 12)) == d[12];

bool isValidIsbn10(String d) {
  if (!RegExp(r'^\d{9}[\dX]$').hasMatch(d)) return false;
  var sum = 0;
  for (var i = 0; i < 10; i++) {
    sum += (d[i] == 'X' ? 10 : int.parse(d[i])) * (10 - i);
  }
  return sum % 11 == 0;
}

/// L'ISBN a 13 cifre corrispondente a [input] (ISBN-10 o ISBN-13, con o senza
/// trattini), oppure null se non è un ISBN valido.
String? toIsbn13(String? input) {
  if (input == null) return null;
  final d = cleanCode(input);
  if (d.length == 13 && (d.startsWith('978') || d.startsWith('979')) && isValidEan13(d)) return d;
  if (d.length == 10 && isValidIsbn10(d)) {
    final first12 = '978${d.substring(0, 9)}';
    return first12 + ean13CheckDigit(first12);
  }
  return null;
}

/// Il vecchio ISBN a 10 cifre di un ISBN-13 che comincia con 978 (quelli
/// con 979 non ne hanno uno).
String? toIsbn10(String isbn13) {
  if (!isbn13.startsWith('978') || !isValidEan13(isbn13)) return null;
  final core = isbn13.substring(3, 12);
  var sum = 0;
  for (var i = 0; i < 9; i++) {
    sum += int.parse(core[i]) * (10 - i);
  }
  final check = (11 - sum % 11) % 11;
  return core + (check == 10 ? 'X' : '$check');
}

/// Libri pubblicati in Italia: per questi il catalogo SBN è la fonte migliore.
bool isItalianIsbn(String isbn13) => isbn13.startsWith('97888') || isbn13.startsWith('97912');

/// Vero se due ISBN (scritti in qualsiasi forma) indicano lo stesso libro.
bool sameIsbn(String? a, String? b) {
  final x = toIsbn13(a), y = toIsbn13(b);
  return x != null && x == y;
}

/// L'ISSN di una rivista dal suo codice a barre EAN-13 (977 + le prime 7
/// cifre dell'ISSN + 2 cifre libere + controllo), es. "1234-5679".
String? issnFromEan(String code) {
  final d = cleanCode(code);
  if (d.length != 13 || !d.startsWith('977') || !isValidEan13(d)) return null;
  final core = d.substring(3, 10);
  var sum = 0;
  for (var i = 0; i < 7; i++) {
    sum += int.parse(core[i]) * (8 - i);
  }
  final check = (11 - sum % 11) % 11;
  return '${core.substring(0, 4)}-${core.substring(4)}${check == 10 ? 'X' : '$check'}';
}

/// Un codice letto dalla fotocamera o scritto a mano.
sealed class BookCode {
  const BookCode();

  /// Riconosce un ISBN o il codice a barre di una rivista; null per gli altri codici.
  static BookCode? parse(String text) {
    final isbn = toIsbn13(text);
    if (isbn != null) return IsbnCode(isbn);
    final issn = issnFromEan(text);
    if (issn != null) return IssnCode(issn);
    return null;
  }
}

/// Un libro: il suo ISBN a 13 cifre.
class IsbnCode extends BookCode {
  const IsbnCode(this.isbn);
  final String isbn;
}

/// Una rivista: l'ISSN della testata.
class IssnCode extends BookCode {
  const IssnCode(this.issn);
  final String issn;
}
