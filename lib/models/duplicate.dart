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

import 'item.dart';

/// La copia di un volume, per aggiungere in fretta gli altri volumi di una
/// collana o di un'opera in più volumi: tiene i dati in comune e lascia
/// vuoti quelli propri di ogni volume. Non è ancora salvata.
///
/// Si tengono tipo, titolo, autori, editore, anno, lingua,
/// formato, collana, genere, tag, luogo, misure, lo stato («desiderati»,
/// «Letto in prestito» con «Preso da», «Ceduto» con i suoi dati) e i dati di
/// acquisto (i volumi di una collana spesso si comprano insieme); il dorso
/// prende [spineColor] (il colore che l'originale ha sullo scaffale) e il
/// posto sul ripiano è [shelfPosition] (di solito subito a destra).
/// Un numero di volume scritto nel titolo o nella collana («Vol. 3»,
/// «n. 12», «I Meridiani, 12») passa al successivo, e così il numero di una
/// rivista.
///
/// Restano vuoti ISBN, sottotitolo (di solito è il tema del singolo volume),
/// copertina, pagine, descrizione, note, lettura, voto, prestito e, per una
/// rivista, la data di uscita.
Item duplicateOf(Item original, {int? shelfPosition, int? spineColor}) {
  final magazine = original.isMagazine;
  return Item(
    kind: original.kind,
    title: nextVolume(original.title),
    authors: [...original.authors],
    publisher: original.publisher,
    published: magazine ? null : original.published,
    language: original.language,
    format: original.format,
    issueNumber: _next(original.issueNumber, nextIssue),
    issn: original.issn,
    wishlist: original.wishlist,
    series: _next(original.series, nextInSeries),
    genre: original.genre,
    tags: [...original.tags],
    locationId: original.locationId,
    shelfPosition: original.locationId == null ? null : shelfPosition,
    heightCm: original.heightCm,
    thicknessCm: original.thicknessCm,
    spineColor: spineColor ?? original.spineColor,
    purchasePrice: original.purchasePrice,
    purchaseCurrency: original.purchaseCurrency,
    purchaseDate: original.purchaseDate,
    purchaseStore: original.purchaseStore,
    owners: [...original.owners],
    ownership: original.ownership,
    borrowedFrom: original.borrowedFrom,
    goneHow: original.goneHow,
    goneOn: original.goneOn,
    goneTo: original.goneTo,
  );
}

String? _next(String? text, String Function(String) next) => text == null ? null : next(text);

/// Un numero di volume preceduto da una parola che lo annuncia: «vol. 3»,
/// «Volume II», «tomo 2», «parte 1», «n. 12», «n° 7», «#4», «Book 3»…
final _volumeMark = RegExp(
  r'(?<![\p{L}\p{N}])'
  r'(vol(?:ume)?\.?|tomo|t\.|parte|part|libro|book|fasc(?:icolo)?\.?|n\.|n°|nº|nr\.?|no\.|num(?:ero)?\.?|#)'
  r'(\s*)(\d+|[ivxl]+)(?![\p{L}\p{N}])',
  caseSensitive: false,
  unicode: true,
);

/// [text] con l'ultimo numero di volume portato al successivo («Storia
/// d'Italia, vol. 3» → «Storia d'Italia, vol. 4»; «Volume II» → «Volume III»).
/// Senza un numero annunciato da «vol.», «n.» e simili il testo resta com'è:
/// in «Fahrenheit 451» il numero fa parte del titolo.
String nextVolume(String text) {
  final match = _volumeMark.allMatches(text).where((m) => _bump(m[3]!) != null).lastOrNull;
  if (match == null) return text;
  return text.replaceRange(match.start, match.end, '${match[1]}${match[2]}${_bump(match[3]!)}');
}

/// Come [nextVolume], ma per una collana conta anche il numero in fondo
/// dopo una virgola o un punto e virgola, come lo scrivono i cataloghi
/// («I Meridiani, 12» → «I Meridiani, 13»).
String nextInSeries(String text) {
  final bumped = nextVolume(text);
  if (bumped != text) return bumped;
  final m = RegExp(r'([,;]\s*)(\d+)(\s*)$').firstMatch(text);
  if (m == null) return text;
  return text.replaceRange(m.start, m.end, '${m[1]}${_bump(m[2]!)}${m[3]}');
}

/// Il numero della rivista che esce dopo: l'ultimo numero scritto più uno
/// («42» → «43», «2024/5» → «2024/6»); dopo un numero doppio («12-13») il
/// successivo è «14».
String nextIssue(String text) {
  final pair = RegExp(r'(\d+)\s*[-/]\s*(\d+)(\s*)$').firstMatch(text);
  if (pair != null && int.parse(pair[2]!) == int.parse(pair[1]!) + 1) {
    return text.replaceRange(pair.start, pair.end, '${_bump(pair[2]!)}${pair[3]}');
  }
  final last = RegExp(r'\d+').allMatches(text).lastOrNull;
  if (last == null) return text;
  return text.replaceRange(last.start, last.end, _bump(last[0]!)!);
}

/// Il numero dopo [n], scritto nello stesso modo: cifre con gli stessi zeri
/// davanti («007» → «008») o numeri romani maiuscoli («IV» → «V»). Null se
/// [n] non è un numero (per esempio «il» o un romano scritto male).
String? _bump(String n) {
  final arabic = int.tryParse(n);
  if (arabic != null) return '${arabic + 1}'.padLeft(n.length, '0');
  if (n != n.toUpperCase()) return null;
  final value = _fromRoman(n);
  return value == null ? null : _toRoman(value + 1);
}

const _romans = [(50, 'L'), (40, 'XL'), (10, 'X'), (9, 'IX'), (5, 'V'), (4, 'IV'), (1, 'I')];

String _toRoman(int n) {
  final out = StringBuffer();
  for (final (value, letters) in _romans) {
    while (n >= value) {
      out.write(letters);
      n -= value;
    }
  }
  return out.toString();
}

/// Il valore di un numero romano fino a LXXXIX, o null se non è scritto bene.
int? _fromRoman(String s) {
  for (var n = 1; n < 90; n++) {
    if (_toRoman(n) == s) return n;
  }
  return null;
}
