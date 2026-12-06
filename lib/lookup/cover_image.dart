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

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

/// Altezza massima delle copertine salvate, in pixel: abbastanza per la
/// scheda, ma ogni copertina resta sulle decine di kB anche con migliaia
/// di libri.
const coverMaxHeight = 600;

/// Prepara un'immagine di copertina da salvare: la rimpicciolisce se è più
/// grande del necessario e la ricodifica in JPEG. Restituisce null se i
/// byte non sono un'immagine o se l'immagine è un segnaposto minuscolo.
Future<Uint8List?> prepareCover(Uint8List bytes) => compute(_prepare, bytes);

Uint8List? _prepare(Uint8List bytes) {
  final img.Image? decoded;
  try {
    decoded = img.decodeImage(bytes);
  } catch (_) {
    return null;
  }
  if (decoded == null || decoded.width < 16 || decoded.height < 16) return null;
  final isJpeg = bytes.length > 2 && bytes[0] == 0xFF && bytes[1] == 0xD8;
  if (decoded.height <= coverMaxHeight && isJpeg && bytes.length <= 150 * 1024) return bytes;
  var image = decoded.height > coverMaxHeight ? img.copyResize(decoded, height: coverMaxHeight, interpolation: img.Interpolation.average) : decoded;
  // Le trasparenze (PNG) diventano bianche invece che nere.
  if (image.hasAlpha) {
    final bg = img.Image(width: image.width, height: image.height)..clear(img.ColorRgb8(255, 255, 255));
    image = img.compositeImage(bg, image);
  }
  return img.encodeJpg(image, quality: 82);
}
