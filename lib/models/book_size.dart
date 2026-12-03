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

/// Altezza usata per un libro di cui non si conosce l'altezza vera: uguale
/// per tutti, così un ripiano di libri senza misure appare ordinato.
const defaultBookHeightCm = 21.0;

/// Altezza usata per una rivista di cui non si conosce l'altezza vera.
const defaultMagazineHeightCm = 28.0;

/// Spazio lasciato libero a ciascun lato di un ripiano, in centimetri.
const shelfSideGapCm = 0.2;

/// Una misura in centimetri scritta dall'utente, con la virgola o col punto
/// ("21", "2,5"); null se vuota o non plausibile.
double? parseCm(String? text) {
  final v = double.tryParse((text ?? '').trim().replaceAll(',', '.'));
  return v == null || v <= 0 || v > 200 ? null : v;
}

/// Spessore stimato del volume in centimetri, dalle pagine se sono note:
/// circa 0,06 mm per pagina più la copertina.
double estimatedThicknessCm(Item item) {
  final pages = item.pages;
  if (pages == null || pages <= 0) return item.isMagazine ? 0.6 : 2.2;
  return (pages * 0.006 + 0.3).clamp(0.3, 8.0);
}

/// Altezza del volume in centimetri: quella vera se nota, altrimenti la stima.
double spineHeightCm(Item item) => item.heightCm ?? (item.isMagazine ? defaultMagazineHeightCm : defaultBookHeightCm);

/// Spessore del volume in centimetri: quello vero se noto, altrimenti la
/// stima corretta da [factor] (vedi [thicknessCalibration]).
double spineThicknessCm(Item item, {double factor = 1}) =>
    item.thicknessCm ?? (estimatedThicknessCm(item) * factor).clamp(0.2, 12.0);

/// Un ripiano segnato come pieno, con la sua larghezza utile e i volumi che ci stanno.
typedef FullShelf = ({double widthCm, List<Item> items});

/// Quanto correggere gli spessori stimati, imparato dai ripiani pieni: se su
/// quei ripiani i libri risultano in media il 15% più spessi della stima,
/// restituisce 1,15. Senza ripiani pieni restituisce 1.
///
/// Un ripiano che chiederebbe una correzione esagerata (meno della metà o
/// più del doppio della stima) non conta: probabilmente non tutti i suoi
/// libri sono registrati, oppure è stato segnato pieno per sbaglio.
double thicknessCalibration(Iterable<FullShelf> shelves) {
  var room = 0.0, estimated = 0.0;
  for (final shelf in shelves) {
    final m = _measure(shelf);
    if (m == null || !_plausible(m.free / m.guess)) continue;
    room += m.free;
    estimated += m.guess;
  }
  return estimated == 0 ? 1 : room / estimated;
}

/// Vero se un ripiano pieno serve alla taratura (vedi [thicknessCalibration]).
bool countsForCalibration(FullShelf shelf) {
  final m = _measure(shelf);
  return m != null && _plausible(m.free / m.guess);
}

bool _plausible(double ratio) => ratio >= minCalibration && ratio <= maxCalibration;

/// Lo spazio lasciato dai volumi di spessore noto e la somma degli spessori stimati.
({double free, double guess})? _measure(FullShelf shelf) {
  var known = 0.0, guess = 0.0;
  for (final item in shelf.items) {
    if (item.thicknessCm != null) {
      known += item.thicknessCm!;
    } else {
      guess += estimatedThicknessCm(item);
    }
  }
  final free = shelf.widthCm - 2 * shelfSideGapCm - known;
  return guess <= 0 || free <= 0 ? null : (free: free, guess: guess);
}

/// Limiti della correzione di [thicknessCalibration].
const minCalibration = 0.5, maxCalibration = 2.0;

/// Come stanno i volumi su un ripiano disegnato.
class ShelfFit {
  ShelfFit(this.widthsCm, this.hidden);

  /// La larghezza di ciascun volume che ci sta, da sinistra, in centimetri.
  final List<double> widthsCm;

  /// Quanti volumi non ci stanno (si mostrano come "+N").
  final int hidden;

  double get usedCm => widthsCm.fold(0.0, (a, w) => a + w);
}

/// Dispone [items] su un ripiano largo [widthCm].
///
/// Normalmente ogni volume ha il suo spessore (vero, o stimato e corretto
/// da [factor]) e quelli che non ci stanno restano fuori. Se il ripiano è
/// [full], i volumi lo riempiono esattamente: gli spessori stimati si
/// allargano o si stringono tutti nella stessa proporzione, quelli veri
/// restano come sono (a meno che da soli non siano già troppi).
ShelfFit fitShelf(List<Item> items, double widthCm, {bool full = false, double factor = 1}) {
  final room = widthCm - 2 * shelfSideGapCm;
  final widths = [for (final i in items) spineThicknessCm(i, factor: factor)];
  if (full && items.isNotEmpty && room > 0) {
    var known = 0.0, guess = 0.0;
    for (final (n, item) in items.indexed) {
      if (item.thicknessCm != null) {
        known += widths[n];
      } else {
        guess += widths[n];
      }
    }
    if (guess > 0 && room > known) {
      final k = (room - known) / guess;
      for (final (n, item) in items.indexed) {
        if (item.thicknessCm == null) widths[n] *= k;
      }
    } else {
      final k = room / (known + guess);
      for (var n = 0; n < widths.length; n++) {
        widths[n] *= k;
      }
    }
    return ShelfFit(widths, 0);
  }
  var used = 0.0, count = 0;
  for (final w in widths) {
    if (used + w > room + 0.001) break;
    used += w;
    count++;
  }
  return ShelfFit(widths.sublist(0, count), items.length - count);
}
