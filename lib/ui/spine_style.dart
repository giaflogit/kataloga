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
import '../models/book_size.dart';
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

/// La scelta del colore del dorso: automatico (dalla copertina) o uno dei
/// colori proposti.
class SpineColorPicker extends StatelessWidget {
  const SpineColorPicker({super.key, required this.value, this.automatic, required this.onChanged});

  /// Il colore scelto (ARGB), null se automatico.
  final int? value;

  /// Il colore che avrebbe il dorso in automatico (null: più volumi, ognuno il suo).
  final Color? automatic;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    Widget swatch(Color color, bool selected) => Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: selected ? scheme.primary : scheme.outlineVariant, width: selected ? 3 : 1),
      ),
      child: selected ? Icon(Icons.check, size: 18, color: spineInkOn(color)) : null,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(t.spineColorLabel, style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Tooltip(
              message: t.spineColorAutoHint,
              child: ChoiceChip(
                // Senza il segno di spunta resta visibile il colore automatico.
                showCheckmark: false,
                avatar: automatic == null ? const Icon(Icons.auto_awesome) : CircleAvatar(backgroundColor: automatic),
                label: Text(t.spineColorAuto),
                selected: value == null,
                onSelected: (_) => onChanged(null),
              ),
            ),
            for (final (color, name) in spinePalette)
              Semantics(
                label: name(t),
                selected: value == color.toARGB32(),
                button: true,
                child: Tooltip(
                  message: name(t),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => onChanged(color.toARGB32()),
                    child: swatch(color, value == color.toARGB32()),
                  ),
                ),
              ),
            // Un colore scelto prima che non è tra quelli proposti (per esempio
            // arrivato da un altro dispositivo) resta visibile.
            if (value != null && !spinePalette.any((p) => p.$1.toARGB32() == value)) swatch(Color(value!), true),
          ],
        ),
      ],
    );
  }
}

/// Il dorso di un volume preso in mano mentre lo si trascina. Il dito (o il
/// mouse) lo tiene dal fondo, al centro: così si vede dove sta per cadere.
class DraggedSpine extends StatelessWidget {
  const DraggedSpine({super.key, required this.item, this.thicknessFactor = 1});

  final Item item;
  final double thicknessFactor;

  @override
  Widget build(BuildContext context) {
    final width = (14 + spineThicknessCm(item, factor: thicknessFactor) * 6).clamp(16, 52) * 0.75;
    final height = (spineHeightCm(item) * 5).clamp(40, 150) * 0.75;
    final color = spineColorOf(item);
    return Transform.translate(
      offset: Offset(-width / 2, -height - 4),
      child: Material(
        type: MaterialType.transparency,
        child: Container(
          width: width,
          height: height,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: color,
            border: Border.all(color: Palette.highlight, width: 2),
            boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 10, offset: Offset(2, 6))],
          ),
          child: RotatedBox(
            quarterTurns: 3,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                item.displayTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 10, color: spineInkOn(color), height: 1),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
