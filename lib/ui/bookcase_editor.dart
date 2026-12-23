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
import '../models/furniture.dart';
import '../models/location.dart';
import 'bookcase_view.dart';

/// Se [sides], i nuovi lati di [bookcase], tolgono dei ripiani con dei volumi,
/// chiede se continuare; false se l'utente rinuncia.
Future<bool> confirmRemovedShelves(
    BuildContext context, Library library, Location bookcase, List<BookcaseSide> sides) async {
  final moving = library.volumesOnRemovedShelves(bookcase, sides);
  if (moving == 0) return true;
  final t = context.l10n;
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(t.removeShelvesTitle),
      content: Text(t.removeShelvesText(t.volumes(moving))),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t.cancel)),
        FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(t.continueAction)),
      ],
    ),
  );
  return ok == true;
}

/// Apre la schermata delle misure di una libreria o di un gruppo di mensole:
/// per ogni ripiano posizione e misure, con il disegno che si aggiorna.
Future<void> editBookcase(BuildContext context, Library library, Location bookcase) {
  final wide = MediaQuery.sizeOf(context).width >= 700;
  final editor = _BookcaseEditor(library: library, bookcase: bookcase);
  return showDialog<void>(
    context: context,
    builder: (_) => wide
        ? Dialog(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 680, maxHeight: 860), child: editor))
        : Dialog.fullscreen(child: editor),
  );
}

class _BookcaseEditor extends StatefulWidget {
  const _BookcaseEditor({required this.library, required this.bookcase});

  final Library library;
  final Location bookcase;

  @override
  State<_BookcaseEditor> createState() => _BookcaseEditorState();
}

class _BookcaseEditorState extends State<_BookcaseEditor> {
  /// Copia di lavoro: si salva solo con "Salva".
  late final Location _draft = Location(
    name: widget.bookcase.name,
    colors: widget.bookcase.colors,
    furniture: widget.bookcase.furniture,
    sides: [
      // Ripiani in ordine di lettura; l'ordine resta fisso mentre si scrive,
      // così una scheda non si sposta sotto il dito cambiando una misura.
      for (final s in widget.bookcase.sides ?? Location.uniformLayout(columns: 1, rows: 5, widthCm: 80, heightCm: 200))
        BookcaseSide(
            widthCm: s.widthCm, heightCm: s.heightCm, framed: s.framed, shelves: [for (final x in s.ordered) x.copy()]),
    ],
  );

  /// Il nome di ogni ripiano (per chiave): vuoto se ha quello automatico.
  final _names = <int, TextEditingController>{};

  TextEditingController _nameOf(int key) => _names.putIfAbsent(key, () {
        final shelf = widget.bookcase.id == null ? null : widget.library.shelfByKey(widget.bookcase.id!, key);
        return TextEditingController(
            text: shelf == null || Library.isAutoShelfName(shelf.name, widget.bookcase) ? '' : shelf.name);
      });

  /// Il nome automatico di un ripiano (o di un'altra parte), nella lingua dell'app.
  String _autoLabel(ShelfSpec spec) =>
      Location(name: Library.autoShelfNames(_draft)[spec.key] ?? '', shelfKey: spec.key).label;

  /// Un mobile con la sua forma: le parti si aggiungono e si tolgono con
  /// «Tipo di mobile», qui si cambiano solo misure e nomi.
  bool get _shaped => _draft.shape != null;

  /// Cambiando le misure di un mobile con la sua forma le sue parti si
  /// adattano, in proporzione.
  void _resize(BookcaseSide side, {double? width, double? height}) {
    if (_shaped) {
      final kx = (width ?? side.widthCm) / side.widthCm, ky = (height ?? side.heightCm) / side.heightCm;
      for (final s in side.shelves) {
        // Sopra il piano lo spazio per i volumi non cambia.
        if (!side.onTop(s)) s.heightCm *= ky;
        s
          ..xCm *= kx
          ..widthCm *= kx
          ..yCm *= ky;
        for (final id in ['w', 'x', 'y', 'h']) {
          _refresh('$id${s.key}');
        }
      }
    }
    side
      ..widthCm = width ?? side.widthCm
      ..heightCm = height ?? side.heightCm;
    for (final s in side.shelves) {
      _refresh('r${s.key}');
    }
  }

  @override
  void dispose() {
    for (final c in _names.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    // Le misure salvate prima che l'altezza fosse facoltativa: se coincide
    // con quella calcolata, il campo si mostra vuoto (automatico).
    for (final side in _sides) {
      for (final s in side.shelves.where((s) => !s.autoHeight)) {
        final probe = s.copy()..autoHeight = true;
        final test = BookcaseSide(widthCm: side.widthCm, heightCm: side.heightCm, framed: side.framed, shelves: [
          for (final o in side.shelves) identical(o, s) ? probe : o,
        ])
          ..resolveHeights();
        if ((test.shelves.firstWhere((o) => identical(o, probe)).heightCm - s.heightCm).abs() <= 1) s.autoHeight = true;
      }
      side.resolveHeights();
    }
  }

  /// Chiave dei campi: cambia quando un valore viene ricalcolato dall'app,
  /// così i campi mostrano il nuovo valore.
  int _generation = 0;

  /// Come [_generation], ma per un singolo campo ricalcolato da un altro.
  final _fieldGen = <String, int>{};
  void _refresh(String id) => _fieldGen[id] = (_fieldGen[id] ?? 0) + 1;
  final _formKey = GlobalKey<FormState>();
  int? _selectedKey;
  bool _saving = false;

  List<BookcaseSide> get _sides => _draft.sides!;

  static String _fmt(double v) => v == v.roundToDouble() ? v.round().toString() : v.toStringAsFixed(1);

  static double? _parse(String? v) => double.tryParse((v ?? '').trim().replaceAll(',', '.'));

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final library = widget.library;
    if (!await confirmRemovedShelves(context, library, widget.bookcase, _sides) || !mounted) return;
    setState(() => _saving = true);
    widget.bookcase.sides = _sides;
    await library.saveBookcase(widget.bookcase, names: {for (final e in _names.entries) e.key: e.value.text});
    if (mounted) Navigator.pop(context);
  }

  void _addShelf(BookcaseSide side) {
    final last = side.shelves.isEmpty ? null : side.ordered.first;
    final top = side.shelves.fold(side.framed ? bookcaseFrameCm : 30.0, (m, s) {
      final t = s.yCm + s.heightCm + bookcasePlankCm;
      return t > m ? t : m;
    });
    final spec = ShelfSpec(
      key: _draft.nextShelfKey,
      xCm: last?.xCm ?? (side.framed ? bookcaseFrameCm : 10),
      yCm: top,
      widthCm: last?.widthCm ?? (side.widthCm - 2 * bookcaseFrameCm),
      heightCm: last?.heightCm ?? 30,
      autoHeight: true,
    );
    setState(() {
      side.shelves.add(spec);
      final needed = spec.yCm + spec.heightCm + (side.framed ? bookcaseFrameCm : 10);
      if (needed > side.heightCm) {
        side.heightCm = needed.ceilToDouble();
        _generation++;
      }
      _selectedKey = spec.key;
      side.resolveHeights();
    });
  }

  void _addSide() {
    final model = _sides.last;
    var key = _draft.nextShelfKey;
    setState(() {
      _sides.add(BookcaseSide(
        widthCm: model.widthCm,
        heightCm: model.heightCm,
        framed: model.framed,
        shelves: [
          for (final s in model.shelves)
            ShelfSpec(
                key: key++,
                xCm: s.xCm,
                yCm: s.yCm,
                widthCm: s.widthCm,
                heightCm: s.heightCm,
                autoHeight: s.autoHeight),
        ],
      ));
    });
  }

  Widget _number({
    required String id,
    required String label,
    required double value,
    required double min,
    required double max,
    required ValueChanged<double> onChanged,
    int? shelfKey,
  }) {
    return Focus(
      onFocusChange: (f) {
        if (f && shelfKey != _selectedKey) setState(() => _selectedKey = shelfKey);
      },
      child: TextFormField(
        key: ValueKey('$id-$_generation-${_fieldGen[id] ?? 0}'),
        initialValue: _fmt(value),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(labelText: label, suffixText: 'cm', isDense: true),
        validator: (v) {
          final n = _parse(v);
          return n == null || n < min || n > max ? context.l10n.rangeError(_fmt(min), _fmt(max)) : null;
        },
        onChanged: (v) {
          final n = _parse(v);
          if (n != null && n >= min && n <= max) {
            setState(() {
              onChanged(n);
              _resolveHeights();
            });
          }
        },
      ),
    );
  }

  void _resolveHeights() {
    for (final side in _sides) {
      side.resolveHeights();
    }
  }

  /// Altezza libera: facoltativa. Se resta vuota si calcola da sola fino al
  /// ripiano di sopra (o al cappello), e il valore calcolato si vede sotto.
  Widget _heightField(ShelfSpec spec) {
    final t = context.l10n;
    return Focus(
      onFocusChange: (f) {
        if (f && spec.key != _selectedKey) setState(() => _selectedKey = spec.key);
      },
      child: TextFormField(
        key: ValueKey('h${spec.key}-$_generation-${_fieldGen['h${spec.key}'] ?? 0}'),
        initialValue: spec.autoHeight ? '' : _fmt(spec.heightCm),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: t.freeHeight,
          suffixText: 'cm',
          isDense: true,
          helperText: spec.autoHeight ? t.freeHeightAuto(_fmt(spec.heightCm)) : t.freeHeightHelp,
          helperMaxLines: 2,
        ),
        validator: (v) {
          if ((v ?? '').trim().isEmpty) return null;
          final n = _parse(v);
          return n == null || n < 5 || n > 300 ? t.freeHeightError : null;
        },
        onChanged: (v) {
          final empty = v.trim().isEmpty;
          final n = _parse(v);
          if (!empty && (n == null || n < 5 || n > 300)) return;
          setState(() {
            spec.autoHeight = empty;
            if (n != null) spec.heightCm = n;
            _resolveHeights();
          });
        },
      ),
    );
  }

  /// Distanza del ripiano dal bordo destro del suo lato.
  static double _fromRight(BookcaseSide side, ShelfSpec spec) => side.widthCm - spec.xCm - spec.widthCm;

  Widget _pair(Widget a, Widget b) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(child: a),
        const SizedBox(width: 8),
        Expanded(child: b),
      ]);

  Widget _shelfCard(BookcaseSide side, ShelfSpec spec, int index) {
    final t = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final selected = spec.key == _selectedKey;
    return Container(
      key: ValueKey('shelf-${spec.key}'),
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(12, 4, 4, 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: selected ? scheme.primary : scheme.outlineVariant, width: selected ? 2 : 1),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: _shaped ? 8 : 0),
              child: Text(
                  _shaped ? _autoLabel(spec) : (side.framed ? t.shelfName('$index') : t.wallShelfName('$index')),
                  style: Theme.of(context).textTheme.titleSmall),
            ),
          ),
          if (!_shaped)
            IconButton(
              tooltip: side.framed ? t.removeShelf('$index') : t.removeWallShelf('$index'),
              icon: const Icon(Icons.delete_outline),
              onPressed: () => setState(() {
                side.shelves.remove(spec);
                side.resolveHeights();
              }),
            ),
        ]),
        Focus(
          onFocusChange: (f) {
            if (f && spec.key != _selectedKey) setState(() => _selectedKey = spec.key);
          },
          child: TextFormField(
            controller: _nameOf(spec.key),
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: t.shelfNameField,
              hintText: _autoLabel(spec),
              isDense: true,
            ),
          ),
        ),
        const SizedBox(height: 8),
        _pair(
          _number(
            id: 'w${spec.key}',
            shelfKey: spec.key,
            label: t.width,
            value: spec.widthCm,
            min: 5,
            max: 600,
            onChanged: (v) {
              spec.widthCm = v;
              _refresh('r${spec.key}');
            },
          ),
          _heightField(spec),
        ),
        const SizedBox(height: 8),
        _pair(
          _number(
            id: 'x${spec.key}',
            shelfKey: spec.key,
            label: t.fromLeftField,
            value: spec.xCm,
            min: 0,
            max: 600,
            onChanged: (v) {
              spec.xCm = v;
              _refresh('r${spec.key}');
            },
          ),
          _number(
            id: 'r${spec.key}',
            shelfKey: spec.key,
            label: t.fromRightField,
            value: _fromRight(side, spec),
            min: -600,
            max: 600,
            onChanged: (v) {
              spec.xCm = side.widthCm - spec.widthCm - v;
              _refresh('x${spec.key}');
            },
          ),
        ),
        const SizedBox(height: 8),
        _pair(
          _number(
            id: 'y${spec.key}',
            shelfKey: spec.key,
            label: t.fromFloorField,
            value: spec.yCm,
            min: 0,
            max: 400,
            onChanged: (v) => spec.yCm = v,
          ),
          const SizedBox.shrink(),
        ),
      ]),
    );
  }

  Widget _sideCard(int si, BookcaseSide side) {
    final t = context.l10n;
    final text = Theme.of(context).textTheme;
    final many = _sides.length > 1;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(many ? t.sideName('${si + 1}') : t.overallMeasures, style: text.titleMedium)),
            if (many)
              IconButton(
                tooltip: t.removeSide('${si + 1}'),
                icon: const Icon(Icons.delete_outline),
                onPressed: () => setState(() => _sides.removeAt(si)),
              ),
          ]),
          if (_shaped)
            const SizedBox(height: 10)
          else ...[
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: SegmentedButton<bool>(
                segments: [
                  ButtonSegment(value: true, label: Text(t.kindBookcase), icon: const Icon(Icons.shelves)),
                  ButtonSegment(value: false, label: Text(t.kindWallLong), icon: const Icon(Icons.horizontal_rule)),
                ],
                selected: {side.framed},
                onSelectionChanged: (v) => setState(() {
                  side.framed = v.first;
                  side.resolveHeights();
                }),
              ),
            ),
            const SizedBox(height: 12),
          ],
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: _pair(
              _number(
                id: 'sw$si',
                label: side.framed ? t.bookcaseWidth : t.wallWidth,
                value: side.widthCm,
                min: 10,
                max: 800,
                onChanged: (v) => _resize(side, width: v),
              ),
              _number(
                id: 'sh$si',
                label: side.framed ? t.bookcaseHeight : t.wallHeight,
                value: side.heightCm,
                min: 10,
                max: 400,
                onChanged: (v) => _resize(side, height: v),
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Di un baule contano solo le misure esterne.
          if (_draft.shape?.type != FurnitureType.chest)
            for (final (i, spec) in side.shelves.indexed)
              Padding(padding: const EdgeInsets.only(right: 8), child: _shelfCard(side, spec, i + 1)),
          if (!_shaped)
            TextButton.icon(
              onPressed: () => _addShelf(side),
              icon: const Icon(Icons.add),
              label: Text(side.framed ? t.addShelf : t.addWallShelf),
            ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.close), tooltip: t.cancel, onPressed: () => Navigator.pop(context)),
        title: Text(t.measuresOf(widget.bookcase.label)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilledButton(onPressed: _saving ? null : _save, child: Text(t.save)),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: Column(children: [
          // Il disegno resta in alto mentre si scorrono i campi.
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: BookcaseView(
              library: widget.library,
              bookcase: _draft,
              highlightShelfKey: _selectedKey,
              maxHeight: 200,
              cornerView: false,
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView(padding: const EdgeInsets.all(16), children: [
              Text(_shaped ? t.furnitureEditorHelp : t.bookcaseEditorHelp, style: text.bodyMedium),
              const SizedBox(height: 12),
              for (final (si, side) in _sides.indexed) _sideCard(si, side),
              if (!_shaped) ...[
                OutlinedButton.icon(
                  onPressed: _sides.length >= 4 ? null : _addSide,
                  icon: const Icon(Icons.turn_right),
                  label: Text(t.addCornerSide),
                ),
                const SizedBox(height: 4),
                Text(t.cornerHelp, style: text.bodySmall),
              ],
            ]),
          ),
        ]),
      ),
    );
  }
}
