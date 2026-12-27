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

/// Stile "Biblioteca": carta, legno e un verde da rilegatura.
/// Titoli in Literata, testo in Source Sans 3 (entrambi SIL OFL, inclusi nell'app).
abstract final class Palette {
  static const paper = Color(0xFFF6EFE4);
  static const paperLight = Color(0xFFFFFBF4);
  static const paperDeep = Color(0xFFEFE3D0);
  static const line = Color(0xFFD9C9B0);
  static const wood = Color(0xFF6B4423);
  static const woodLight = Color(0xFF8B5E3C);
  static const ink = Color(0xFF2B2118);
  static const inkSoft = Color(0xFF5A4A3A);
  static const green = Color(0xFF2F5D50);
  static const greenSoft = Color(0xFFDCE8E2);
  static const highlight = Color(0xFFF2C14E);

  // Variante scura: legno scuro e testo color carta.
  static const night = Color(0xFF1E1712);
  static const nightRaised = Color(0xFF2A211A);
  static const nightLine = Color(0xFF4A3B2E);
  static const nightInk = Color(0xFFF0E4D2);
  static const nightGreen = Color(0xFF8CC7B4);
}

const _display = 'Literata';
const _body = 'SourceSans3';

ThemeData buildTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final scheme = ColorScheme(
    brightness: brightness,
    primary: dark ? Palette.nightGreen : Palette.green,
    onPrimary: dark ? Palette.night : Palette.paperLight,
    primaryContainer: dark ? const Color(0xFF1F4038) : Palette.greenSoft,
    onPrimaryContainer: dark ? Palette.nightInk : const Color(0xFF1F4038),
    secondary: dark ? const Color(0xFFD9B48F) : Palette.wood,
    onSecondary: dark ? Palette.night : Palette.paperLight,
    secondaryContainer: dark ? Palette.nightRaised : Palette.paperDeep,
    onSecondaryContainer: dark ? Palette.nightInk : Palette.ink,
    tertiary: Palette.highlight,
    onTertiary: Palette.ink,
    error: const Color(0xFFB3261E),
    onError: Colors.white,
    errorContainer: dark ? const Color(0xFF5B221D) : const Color(0xFFF6DCD6),
    onErrorContainer: dark ? const Color(0xFFF6DCD6) : const Color(0xFF7A1B14),
    surface: dark ? Palette.night : Palette.paper,
    onSurface: dark ? Palette.nightInk : Palette.ink,
    onSurfaceVariant: dark ? const Color(0xFFC9B8A3) : Palette.inkSoft,
    surfaceContainerLowest: dark ? Palette.night : Palette.paperLight,
    surfaceContainerLow: dark ? Palette.nightRaised : Palette.paperLight,
    surfaceContainer: dark ? Palette.nightRaised : Palette.paperDeep,
    surfaceContainerHigh: dark ? Palette.nightRaised : Palette.paperDeep,
    surfaceContainerHighest: dark ? Palette.nightLine : Palette.line,
    outline: dark ? const Color(0xFF8A7663) : const Color(0xFFA8957C),
    outlineVariant: dark ? Palette.nightLine : Palette.line,
  );
  final base = ThemeData(colorScheme: scheme, fontFamily: _body, useMaterial3: true);
  TextStyle? serif(TextStyle? s, {FontWeight weight = FontWeight.w600}) =>
      s?.copyWith(fontFamily: _display, fontWeight: weight);
  final t = base.textTheme;
  return base.copyWith(
    scaffoldBackgroundColor: scheme.surface,
    textTheme: t.copyWith(
      displaySmall: serif(t.displaySmall),
      headlineLarge: serif(t.headlineLarge),
      headlineMedium: serif(t.headlineMedium),
      headlineSmall: serif(t.headlineSmall),
      titleLarge: serif(t.titleLarge),
      titleMedium: serif(t.titleMedium),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      scrolledUnderElevation: 0,
      titleTextStyle: serif(t.headlineSmall)?.copyWith(color: scheme.onSurface),
    ),
    dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1),
    chipTheme: ChipThemeData(
      shape: const StadiumBorder(),
      side: BorderSide(color: scheme.outline),
      selectedColor: dark ? const Color(0xFFD9B48F) : Palette.wood,
      secondaryLabelStyle: TextStyle(color: dark ? Palette.night : Palette.paperLight, fontWeight: FontWeight.w600),
      checkmarkColor: dark ? Palette.night : Palette.paperLight,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: scheme.surfaceContainer,
      indicatorColor: scheme.primaryContainer,
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: scheme.surfaceContainer,
      indicatorColor: scheme.primaryContainer,
    ),
    cardTheme: CardThemeData(
      color: scheme.surfaceContainerLowest,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: BorderSide(color: scheme.outlineVariant)),
      margin: EdgeInsets.zero,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerLowest,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}

/// Colore di dorso stabile per un titolo, usato quando manca la copertina.
Color spineColor(String seed) {
  const colors = [
    Color(0xFF7A2E2A), Color(0xFF2F5D50), Color(0xFF4B5A7A), Color(0xFF3D3A35),
    Color(0xFF8A6D2F), Color(0xFFB5651D), Color(0xFF5C3B5E), Color(0xFF3E6B8A),
  ];
  var h = 0;
  for (final c in seed.codeUnits) {
    h = (h * 31 + c) & 0x7fffffff;
  }
  return colors[h % colors.length];
}
