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

import '../data/library.dart';
import '../l10n/l10n.dart';
import '../models/location.dart';
import 'bookcase_editor.dart';

/// Che cosa c'è di solito a questo livello, per i testi tradotti
/// (`newPlaceLevel`, `addPlaceLevel`, `placeNameHint`).
String placeLevel(int depth) => switch (depth) {
      0 => 'room',
      1 => 'furniture',
      2 => 'shelf',
      _ => 'other',
    };

/// Che cosa si sta aggiungendo dentro una stanza o un mobile.
enum PlaceKind { plain, bookcase, wall }

/// Chiede nome (e, per una libreria o delle mensole, le misure di massima) di
/// un nuovo luogo dentro [parentId], lo salva e lo restituisce; null se
/// l'utente annulla. Per librerie e mensole apre subito la schermata delle
/// misure, dove si rifinisce ogni ripiano.
Future<Location?> addPlace(BuildContext context, Library library, {required int? parentId, required int depth}) async {
  final t = context.l10n;
  final loc = await showDialog<Location>(
    context: context,
    builder: (_) => PlaceDialog(
      title: t.addPlaceLevel(placeLevel(depth)),
      hint: t.placeNameHint(placeLevel(depth)),
      parentId: parentId,
      initialKind: depth == 1 ? PlaceKind.bookcase : PlaceKind.plain,
      allowDrawing: depth >= 1,
    ),
  );
  if (loc == null) return null;
  if (!loc.isBookcase) return library.saveLocation(loc);
  final saved = await library.saveBookcase(loc);
  if (context.mounted) await editBookcase(context, library, saved);
  return saved;
}

/// Nome di un nuovo luogo e, se è una libreria o un gruppo di mensole, le
/// misure di massima da cui partire.
class PlaceDialog extends StatefulWidget {
  const PlaceDialog({
    super.key,
    required this.title,
    required this.hint,
    required this.parentId,
    this.initialKind = PlaceKind.plain,
    this.allowDrawing = true,
  });

  final String title, hint;
  final int? parentId;
  final PlaceKind initialKind;

  /// False per una stanza: niente disegno.
  final bool allowDrawing;

  @override
  State<PlaceDialog> createState() => _PlaceDialogState();
}

class _PlaceDialogState extends State<PlaceDialog> {
  final _formKey = GlobalKey<FormState>();
  late PlaceKind _kind = widget.allowDrawing ? widget.initialKind : PlaceKind.plain;
  final _name = TextEditingController();
  final _cols = TextEditingController(text: '1');
  final _rows = TextEditingController(text: '5');
  final _width = TextEditingController(text: '80');
  final _height = TextEditingController(text: '200');
  final _count = TextEditingController(text: '3');
  final _shelfWidth = TextEditingController(text: '100');

  @override
  void dispose() {
    for (final c in [_name, _cols, _rows, _width, _height, _count, _shelfWidth]) {
      c.dispose();
    }
    super.dispose();
  }

  static double? _parse(String? v) => double.tryParse((v ?? '').trim().replaceAll(',', '.'));

  Widget _num(TextEditingController c, String label, num min, num max, {String? suffix}) => Expanded(
        child: TextFormField(
          controller: c,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: label, suffixText: suffix),
          validator: (v) {
            final n = _parse(v);
            return n == null || n < min || n > max ? context.l10n.rangeError('$min', '$max') : null;
          },
        ),
      );

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    double n(TextEditingController c) => _parse(c.text)!;
    final loc = Location(name: _name.text.trim(), parentId: widget.parentId);
    loc.sides = switch (_kind) {
      PlaceKind.plain => null,
      PlaceKind.bookcase => Location.uniformLayout(
          columns: n(_cols).round(), rows: n(_rows).round(), widthCm: n(_width), heightCm: n(_height)),
      PlaceKind.wall => Location.wallShelves(count: n(_count).round(), widthCm: n(_shelfWidth)),
    };
    Navigator.pop(context, loc);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final small = Theme.of(context).textTheme.bodySmall;
    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              TextFormField(
                controller: _name,
                autofocus: true,
                decoration: InputDecoration(labelText: t.name, hintText: widget.hint),
                validator: (v) => (v ?? '').trim().isEmpty ? t.enterName : null,
              ),
              if (widget.allowDrawing) ...[
                const SizedBox(height: 16),
                SegmentedButton<PlaceKind>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(value: PlaceKind.bookcase, label: Text(t.kindBookcase)),
                    ButtonSegment(value: PlaceKind.wall, label: Text(t.kindWall)),
                    ButtonSegment(value: PlaceKind.plain, label: Text(t.kindOther)),
                  ],
                  selected: {_kind},
                  onSelectionChanged: (v) => setState(() => _kind = v.first),
                ),
                const SizedBox(height: 12),
                switch (_kind) {
                  PlaceKind.bookcase => Column(children: [
                      Row(children: [
                        _num(_cols, t.columns, 1, 12),
                        const SizedBox(width: 12),
                        _num(_rows, t.shelvesCountField, 1, 15),
                      ]),
                      const SizedBox(height: 8),
                      Row(children: [
                        _num(_width, t.width, 20, 800, suffix: 'cm'),
                        const SizedBox(width: 12),
                        _num(_height, t.height, 20, 400, suffix: 'cm'),
                      ]),
                      const SizedBox(height: 8),
                      Text(t.bookcaseRoughHelp, style: small),
                    ]),
                  PlaceKind.wall => Column(children: [
                      Row(children: [
                        _num(_count, t.wallShelvesCountField, 1, 20),
                        const SizedBox(width: 12),
                        _num(_shelfWidth, t.width, 10, 600, suffix: 'cm'),
                      ]),
                      const SizedBox(height: 8),
                      Text(t.wallRoughHelp, style: small),
                    ]),
                  PlaceKind.plain => Text(t.plainPlaceHelp, style: small),
                },
              ],
            ]),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(t.cancel)),
        FilledButton(onPressed: _submit, child: Text(_kind == PlaceKind.plain ? t.save : t.next)),
      ],
    );
  }
}
