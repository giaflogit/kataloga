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
import '../models/location.dart';
import 'theme.dart';

/// I colori con cui si disegna una libreria: quelli scelti dall'utente
/// ([Location.colors]) e, per le parti senza un colore scelto, quelli di sempre.
class BookcasePaint {
  BookcasePaint._(this.frame, this.shelves, this.back, this.wallShelves, this.wall);

  factory BookcasePaint.of(BookcaseColors? colors) {
    Color? chosen(BookcasePart part) => switch (colors?[part]) {
          final v? => Color(0xFF000000 | v),
          null => null,
        };
    Color pick(BookcasePart part) => chosen(part) ?? defaultColor(part);
    final frame = pick(BookcasePart.frame);
    return BookcasePaint._(
      frame,
      chosen(BookcasePart.shelves) ?? frame,
      pick(BookcasePart.back),
      pick(BookcasePart.wallShelves),
      pick(BookcasePart.wall),
    );
  }

  final Color frame, shelves, back, wallShelves, wall;

  /// Il fondo del mobile sfuma dall'alto (più scuro, in ombra) al basso.
  List<Color> get backGradient =>
      back == defaultBack ? const [Color(0xFFB08A60), defaultBack] : [Color.lerp(back, Colors.black, 0.14)!, back];

  static const defaultBack = Color(0xFFCBA77B);
  static const defaultWall = Color(0xFFE9DFCF);

  /// Il colore di sempre di una parte (per i ripiani: quello della struttura).
  static Color defaultColor(BookcasePart part) => switch (part) {
        BookcasePart.frame || BookcasePart.shelves || BookcasePart.wallShelves => Palette.wood,
        BookcasePart.back => defaultBack,
        BookcasePart.wall => defaultWall,
      };
}

/// Un colore proposto, con il suo nome nella lingua dell'app.
typedef NamedColor = (Color, String Function(AppLocalizations));

/// Legni e laccati, per struttura, ripiani, fondo e mensole.
final List<NamedColor> woodPalette = [
  (Palette.wood, (t) => t.colorWalnut),
  (const Color(0xFF3B2A20), (t) => t.colorWenge),
  (const Color(0xFF8E4A2F), (t) => t.colorCherry),
  (const Color(0xFFA47148), (t) => t.colorOak),
  (const Color(0xFFC8A27A), (t) => t.colorLightOak),
  (const Color(0xFFE3CBA0), (t) => t.colorBirch),
  (const Color(0xFFF3EFE6), (t) => t.colorWhite),
  (const Color(0xFFC9C6C0), (t) => t.colorLightGrey),
  (const Color(0xFF8C8B88), (t) => t.colorGrey),
  (const Color(0xFF3A3A3D), (t) => t.colorCharcoal),
  (const Color(0xFF161616), (t) => t.colorBlack),
  (const Color(0xFF1E2D54), (t) => t.colorNavy),
  (const Color(0xFF8FA58C), (t) => t.colorSage),
  (const Color(0xFF23402E), (t) => t.colorDarkGreen),
  (const Color(0xFF6C1E2A), (t) => t.colorBurgundy),
  (const Color(0xFFE2B33A), (t) => t.colorYellow),
];

/// Tinte da muro.
final List<NamedColor> wallPalette = [
  (BookcasePaint.defaultWall, (t) => t.colorIvory),
  (const Color(0xFFF6F3EE), (t) => t.colorWhite),
  (const Color(0xFFD9D6D0), (t) => t.colorPearlGrey),
  (const Color(0xFFC2B5A3), (t) => t.colorDove),
  (const Color(0xFFDCC7A4), (t) => t.colorSand),
  (const Color(0xFFF0E2B0), (t) => t.colorPaleYellow),
  (const Color(0xFFE3C4BC), (t) => t.colorOldRose),
  (const Color(0xFFC9805E), (t) => t.colorTerracotta),
  (const Color(0xFFC9DCE6), (t) => t.colorLightBlue),
  (const Color(0xFFC9D6C3), (t) => t.colorSage),
  (const Color(0xFF3F5A4C), (t) => t.colorDarkGreen),
  (const Color(0xFF2F3E55), (t) => t.colorNightBlue),
  (const Color(0xFF4A4A4A), (t) => t.colorCharcoal),
];
