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

import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../models/item.dart';
import 'theme.dart';

/// Il colore del dorso di un volume: quello scelto dall'utente, altrimenti
/// quello ricavato dalla copertina, altrimenti uno dei colori di riserva
/// (sempre lo stesso per lo stesso titolo).
Color spineColorOf(Item item) {
  final argb = item.spineColor ?? (item.hasCover ? item.coverColor : null);
  return argb != null ? Color(argb) : spineColor(item.title);
}

/// Il colore del titolo scritto su un dorso: scuro sui dorsi chiari,
/// chiaro su quelli scuri, così si legge sempre.
Color spineInkOn(Color background) => background.computeLuminance() > 0.42 ? Palette.ink : Colors.white;

/// I colori tra cui scegliere quello del dorso, con il loro nome.
final List<(Color, String Function(AppLocalizations))> spinePalette = [
  (const Color(0xFFF3EFE6), (t) => t.colorWhite),
  (const Color(0xFFE6D8B8), (t) => t.colorCream),
  (const Color(0xFFC4A57A), (t) => t.colorSand),
  (const Color(0xFFE2B33A), (t) => t.colorYellow),
  (const Color(0xFFD5752C), (t) => t.colorOrange),
  (const Color(0xFFB2312C), (t) => t.colorRed),
  (const Color(0xFF6C1E2A), (t) => t.colorBurgundy),
  (const Color(0xFFD892A2), (t) => t.colorPink),
  (const Color(0xFF5B3A6D), (t) => t.colorPurple),
  (const Color(0xFF1E2D54), (t) => t.colorNavy),
  (const Color(0xFF2E5E9E), (t) => t.colorBlue),
  (const Color(0xFF7DB0D4), (t) => t.colorLightBlue),
  (const Color(0xFF2B8A80), (t) => t.colorTeal),
  (const Color(0xFF3E7A3A), (t) => t.colorGreen),
  (const Color(0xFF23402E), (t) => t.colorDarkGreen),
  (const Color(0xFF7B7838), (t) => t.colorOlive),
  (const Color(0xFF6A4229), (t) => t.colorBrown),
  (const Color(0xFF8C8B88), (t) => t.colorGrey),
  (const Color(0xFF3A3A3D), (t) => t.colorCharcoal),
  (const Color(0xFF161616), (t) => t.colorBlack),
];
