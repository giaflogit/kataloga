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

import 'dart:math';

const _accented = 'àáâãäåèéêëìíîïòóôõöùúûüçñ';
const _plain = 'aaaaaaeeeeiiiiooooouuuucn';

/// Minuscole e senza accenti: «Perché» e «perche» sono la stessa parola.
String foldLetters(String s) {
  final out = StringBuffer();
  for (final c in s.toLowerCase().split('')) {
    final i = _accented.indexOf(c);
    out.write(i < 0 ? c : _plain[i]);
  }
  return out.toString();
}

/// Quante lettere sbagliate, mancanti, in più o scambiate ci sono tra [a] e
/// [b]; oltre [limit] il numero esatto non conta. Una lettera al posto di
/// un'altra vale [wrong].
int editDistance(String a, String b, int limit, {int wrong = 1}) {
  if ((a.length - b.length).abs() > limit) return limit + 1;
  var beforeLast = <int>[];
  var last = [for (var j = 0; j <= b.length; j++) j];
  for (var i = 1; i <= a.length; i++) {
    final row = List.filled(b.length + 1, i);
    for (var j = 1; j <= b.length; j++) {
      final same = a[i - 1] == b[j - 1];
      row[j] = min(min(last[j], row[j - 1]) + 1, last[j - 1] + (same ? 0 : wrong));
      if (i > 1 && j > 1 && a[i - 1] == b[j - 2] && a[i - 2] == b[j - 1]) {
        row[j] = min(row[j], beforeLast[j - 2] + 1);
      }
    }
    if (row.reduce(min) > limit) return limit + 1;
    beforeLast = last;
    last = row;
  }
  return last[b.length];
}

/// Solo parole e numeri, in minuscolo, senza accenti né punteggiatura e con
/// uno spazio tra l'uno e l'altro: «L'isola di Arturo!» → «l isola di arturo».
String plainWords(String? s) => foldLetters(s ?? '').replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), ' ').trim();
