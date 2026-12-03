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
import 'dart:ui' as ui;

/// Ricava da una copertina il colore da dare al dorso (ARGB), o null se
/// l'immagine non si legge. La copertina si rimpicciolisce prima: per un
/// colore bastano poche centinaia di punti.
Future<int?> extractCoverColor(Uint8List bytes) async {
  final codec = await ui.instantiateImageCodec(bytes, targetWidth: 24, targetHeight: 36);
  try {
    final frame = await codec.getNextFrame();
    final image = frame.image;
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      return data == null ? null : dominantColor(data.buffer.asUint8List(), image.width);
    } finally {
      image.dispose();
    }
  } finally {
    codec.dispose();
  }
}

/// Il colore che occupa più spazio in un'immagine (punti RGBA, [width] per
/// riga): i colori simili si contano insieme e del gruppo più grande si
/// prende la media. La striscia di sinistra, vicina al dorso, conta il doppio.
/// Il risultato è arrotondato, così è uguale su tutti i dispositivi anche se
/// leggono l'immagine in modo appena diverso.
int? dominantColor(Uint8List rgba, int width) {
  final counts = <int, double>{};
  final sums = <int, List<double>>{};
  for (var p = 0; p + 3 < rgba.length; p += 4) {
    if (rgba[p + 3] < 128) continue;
    final r = rgba[p], g = rgba[p + 1], b = rgba[p + 2];
    final key = (r >> 5) << 6 | (g >> 5) << 3 | (b >> 5);
    final x = width > 0 ? (p ~/ 4) % width : 0;
    final weight = x < width / 3 ? 2.0 : 1.0;
    counts[key] = (counts[key] ?? 0) + weight;
    final s = sums.putIfAbsent(key, () => [0, 0, 0]);
    s[0] += r * weight;
    s[1] += g * weight;
    s[2] += b * weight;
  }
  if (counts.isEmpty) return null;
  final best = counts.entries.reduce((a, b) => b.value > a.value ? b : a).key;
  final n = counts[best]!, s = sums[best]!;
  int channel(double v) => ((v / n / 8).round() * 8).clamp(0, 255);
  return 0xFF000000 | channel(s[0]) << 16 | channel(s[1]) << 8 | channel(s[2]);
}
