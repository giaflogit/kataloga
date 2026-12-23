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

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/library.dart';
import '../l10n/l10n.dart';
import '../models/furniture.dart';
import '../models/location.dart';
import 'bookcase_paint.dart';
import 'bookcase_view.dart';
import 'spine_style.dart';

/// Apre la pagina dei colori di una libreria o di un gruppo di mensole:
/// struttura, ripiani, fondo, mensole e muro, con il disegno che cambia
/// mentre si sceglie. Si salva solo con «Salva».
Future<void> editBookcaseColors(BuildContext context, Library library, Location bookcase) {
  final wide = MediaQuery.sizeOf(context).width >= 700;
  final editor = _ColorsEditor(library: library, bookcase: bookcase);
  return showDialog<void>(
    context: context,
    builder: (_) => wide
        ? Dialog(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 680, maxHeight: 860), child: editor))
        : Dialog.fullscreen(child: editor),
  );
}

class _ColorsEditor extends StatefulWidget {
  const _ColorsEditor({required this.library, required this.bookcase});

  final Library library;
  final Location bookcase;

  @override
  State<_ColorsEditor> createState() => _ColorsEditorState();
}

class _ColorsEditorState extends State<_ColorsEditor> {
  /// Copia di lavoro per il disegno: si salva solo con «Salva».
  late final Location _draft = widget.bookcase.copy()..colors = widget.bookcase.colors?.copy() ?? BookcaseColors();
  bool _saving = false;

  BookcaseColors get _colors => _draft.colors!;

  void _set(BookcasePart part, int? argb) => setState(() {
        if (argb == null) {
          _colors.values.remove(part);
        } else {
          _colors.values[part] = argb & 0xFFFFFF;
        }
      });

  Future<void> _save() async {
    setState(() => _saving = true);
    widget.bookcase.colors = _colors.isEmpty ? null : _colors.copy();
    await widget.library.saveLocation(widget.bookcase);
    if (mounted) Navigator.pop(context);
  }

  Widget _section(BookcasePart part, {required String title, String? help, required List<NamedColor> palette}) {
    final t = context.l10n;
    final text = Theme.of(context).textTheme;
    final shelves = part == BookcasePart.shelves;
    return Card(
      key: ValueKey('colors-${part.name}'),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: text.titleMedium),
          if (help != null) Text(help, style: text.bodySmall),
          const SizedBox(height: 10),
          ColorChoice(
            value: _colors[part],
            // I ripiani senza un colore loro sono come la struttura.
            noneLabel: shelves ? t.colorSameAsFrame : t.colorOriginal,
            noneColor: shelves ? BookcasePaint.of(_colors).frame : BookcasePaint.defaultColor(part),
            palette: palette,
            onChanged: (v) => _set(part, v),
          ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final text = Theme.of(context).textTheme;
    final sides = _draft.sides ?? const <BookcaseSide>[];
    final framed = sides.any((s) => s.framed), wall = sides.any((s) => !s.framed);
    // Di un mobile con la sua forma si colorano solo le parti che si vedono.
    final shape = _draft.shape;
    final parts = {
      if (shape != null)
        for (final spec in sides.single.shelves) shape.partOf(sides.single, spec),
    };
    final open = parts.contains(FurniturePart.shelf);
    final shelves = shape == null || open;
    final back = shape == null ||
        (open && shape.type != FurnitureType.shelving) ||
        parts.contains(FurniturePart.inside) ||
        parts.contains(FurniturePart.pocket);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.close), tooltip: t.cancel, onPressed: () => Navigator.pop(context)),
        title: Text(t.colorsOf(widget.bookcase.label)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilledButton(onPressed: _saving ? null : _save, child: Text(t.save)),
          ),
        ],
      ),
      body: Column(children: [
        // Il disegno resta in alto mentre si scorrono i colori.
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: BookcaseView(library: widget.library, bookcase: _draft, maxHeight: 220, cornerView: false),
        ),
        const Divider(height: 1),
        Expanded(
          child: ListView(padding: const EdgeInsets.all(16), children: [
            Text(t.colorsHelp, style: text.bodyMedium),
            const SizedBox(height: 12),
            if (framed) ...[
              _section(BookcasePart.frame, title: t.colorPartFrame, help: shape == null ? t.colorPartFrameHelp : t.colorPartFurnitureHelp, palette: woodPalette),
              if (shelves) _section(BookcasePart.shelves, title: t.colorPartShelves, palette: woodPalette),
              if (back) _section(BookcasePart.back, title: t.colorPartBack, palette: woodPalette),
            ],
            if (wall) ...[
              _section(BookcasePart.wallShelves, title: t.colorPartWallShelves, palette: woodPalette),
              _section(BookcasePart.wall, title: t.colorPartWall, help: t.colorPartWallHelp, palette: wallPalette),
            ],
            Center(
              child: TextButton.icon(
                onPressed: _colors.isEmpty ? null : () => setState(_colors.values.clear),
                icon: const Icon(Icons.restart_alt),
                label: Text(t.colorsReset),
              ),
            ),
          ]),
        ),
      ]),
    );
  }
}

/// La scelta di un colore: quello di sempre ([noneLabel], valore null), uno
/// dei colori proposti o «Altro colore…» per sceglierne uno qualsiasi.
class ColorChoice extends StatelessWidget {
  const ColorChoice({
    super.key,
    required this.value,
    required this.noneLabel,
    required this.noneColor,
    required this.palette,
    required this.onChanged,
  });

  /// Il colore scelto (0xRRGGBB), null per quello di sempre.
  final int? value;
  final String noneLabel;
  final Color noneColor;
  final List<NamedColor> palette;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    int rgb(Color c) => c.toARGB32() & 0xFFFFFF;
    Widget swatch(Color color, bool selected) => Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: selected ? scheme.primary : scheme.outlineVariant, width: selected ? 3 : 1),
          ),
          child: selected ? Icon(Icons.check, size: 18, color: spineInkOn(color)) : null,
        );
    final custom = value != null && !palette.any((p) => rgb(p.$1) == value);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ChoiceChip(
          showCheckmark: false,
          avatar: CircleAvatar(backgroundColor: noneColor),
          label: Text(noneLabel),
          selected: value == null,
          onSelected: (_) => onChanged(null),
        ),
        for (final (color, name) in palette)
          Semantics(
            label: name(t),
            selected: value == rgb(color),
            button: true,
            child: Tooltip(
              message: name(t),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => onChanged(rgb(color)),
                child: swatch(color, value == rgb(color)),
              ),
            ),
          ),
        // Un colore scelto con «Altro colore…» (o arrivato da un altro
        // dispositivo) resta visibile.
        if (custom) swatch(Color(0xFF000000 | value!), true),
        ActionChip(
          avatar: const Icon(Icons.colorize_outlined),
          label: Text(t.colorOther),
          onPressed: () async {
            final picked = await pickColor(context, Color(0xFF000000 | (value ?? rgb(noneColor))));
            if (picked != null) onChanged(rgb(picked));
          },
        ),
      ],
    );
  }
}

/// Fa scegliere un colore qualsiasi: tinta, intensità e luminosità, oppure
/// il codice (#RRGGBB). Null se si annulla.
Future<Color?> pickColor(BuildContext context, Color initial) =>
    showDialog<Color>(context: context, builder: (_) => _ColorPickerDialog(initial: initial));

class _ColorPickerDialog extends StatefulWidget {
  const _ColorPickerDialog({required this.initial});

  final Color initial;

  @override
  State<_ColorPickerDialog> createState() => _ColorPickerDialogState();
}

class _ColorPickerDialogState extends State<_ColorPickerDialog> {
  late HSVColor _hsv = HSVColor.fromColor(widget.initial);
  late final _code = TextEditingController(text: _hex(widget.initial));
  String? _codeError;

  static String _hex(Color c) =>
      '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _setHsv(HSVColor hsv) => setState(() {
        _hsv = hsv;
        _code.text = _hex(hsv.toColor());
        _codeError = null;
      });

  Widget _slider(String label, double value, double max, List<Color> track, ValueChanged<double> onChanged) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: Theme.of(context).textTheme.bodyMedium),
      Container(
        height: 10,
        margin: const EdgeInsets.symmetric(horizontal: 24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(5),
          gradient: LinearGradient(colors: track),
        ),
      ),
      Slider(value: value, max: max, label: label, onChanged: onChanged),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final color = _hsv.toColor();
    return AlertDialog(
      title: Text(t.colorPickerTitle),
      content: SizedBox(
        width: 380,
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Container(
              height: 56,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
              ),
            ),
            const SizedBox(height: 12),
            _slider(
              t.colorHue,
              _hsv.hue,
              360,
              [for (var h = 0; h <= 360; h += 60) HSVColor.fromAHSV(1, h.toDouble(), 1, 1).toColor()],
              (v) => _setHsv(_hsv.withHue(v)),
            ),
            _slider(
              t.colorSaturation,
              _hsv.saturation,
              1,
              [_hsv.withSaturation(0).toColor(), _hsv.withSaturation(1).toColor()],
              (v) => _setHsv(_hsv.withSaturation(v)),
            ),
            _slider(
              t.colorBrightness,
              _hsv.value,
              1,
              [Colors.black, _hsv.withValue(1).toColor()],
              (v) => _setHsv(_hsv.withValue(v)),
            ),
            TextField(
              controller: _code,
              decoration: InputDecoration(labelText: t.colorCode, errorText: _codeError),
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[#0-9a-fA-F]')), LengthLimitingTextInputFormatter(7)],
              onChanged: (v) {
                final rgb = parseHexColor(v);
                setState(() {
                  _codeError = rgb == null ? t.colorCodeError : null;
                  if (rgb != null) _hsv = HSVColor.fromColor(Color(0xFF000000 | rgb));
                });
              },
            ),
          ]),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(t.cancel)),
        FilledButton(
          onPressed: _codeError != null ? null : () => Navigator.pop(context, color),
          child: Text(t.choose),
        ),
      ],
    );
  }
}
