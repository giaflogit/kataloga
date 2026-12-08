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

/// Nomi pronti da toccare per un luogo al livello [level] (vedi [placeLevel]).
List<String> placeSuggestions(AppLocalizations t, String level) =>
    t.placeSuggestions(level == 'shelf' ? 'other' : level).split('|');

/// [base], oppure «[base] 2», «[base] 3»... se c'è già un luogo con quel nome
/// tra i [taken] (senza badare a maiuscole e minuscole).
String uniquePlaceName(String base, Iterable<String> taken) {
  final used = {for (final n in taken) n.trim().toLowerCase()};
  if (!used.contains(base.toLowerCase())) return base;
  var n = 2;
  while (used.contains('${base.toLowerCase()} $n')) {
    n++;
  }
  return '$base $n';
}

/// I nomi pronti sotto il campo del nome: toccandone uno lo si scrive nel
/// campo (con un numero se c'è già un luogo che si chiama così).
class NameSuggestions extends StatelessWidget {
  const NameSuggestions({super.key, required this.names, required this.onPick});

  final List<String> names;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    if (names.isEmpty) return const SizedBox.shrink();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SizedBox(height: 12),
      Text(context.l10n.placeSuggestionsLabel, style: Theme.of(context).textTheme.bodySmall),
      const SizedBox(height: 6),
      Wrap(spacing: 6, runSpacing: 6, children: [
        for (final n in names)
          ActionChip(label: Text(n), visualDensity: VisualDensity.compact, onPressed: () => onPick(n)),
      ]),
    ]);
  }
}

/// Chiede il nuovo nome di un luogo, con i nomi pronti [suggestions]. Con
/// [autoName] (un ripiano di una libreria disegnata) il campo si può
/// lasciare vuoto e il ripiano riprende il nome automatico: allora
/// restituisce ''. Null se l'utente annulla.
Future<String?> askPlaceName(
  BuildContext context, {
  required String initial,
  List<String> suggestions = const [],
  Iterable<String> taken = const [],
  String? autoName,
}) =>
    showDialog<String>(
      context: context,
      builder: (_) => _RenameDialog(initial: initial, suggestions: suggestions, taken: taken, autoName: autoName),
    );

class _RenameDialog extends StatefulWidget {
  const _RenameDialog({required this.initial, required this.suggestions, required this.taken, this.autoName});

  final String initial;
  final List<String> suggestions;
  final Iterable<String> taken;
  final String? autoName;

  @override
  State<_RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<_RenameDialog> {
  late final _controller = TextEditingController(text: widget.initial)
    ..selection = TextSelection(baseOffset: 0, extentOffset: widget.initial.length);
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) Navigator.pop(context, _controller.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final auto = widget.autoName;
    return AlertDialog(
      title: Text(t.rename),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              TextFormField(
                controller: _controller,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: auto == null ? t.name : t.shelfNameField,
                  hintText: auto,
                  helperText: auto == null ? null : t.shelfNameAutoHelp(auto),
                ),
                validator: (v) => auto == null && (v ?? '').trim().isEmpty ? t.enterName : null,
                onFieldSubmitted: (_) => _submit(),
              ),
              NameSuggestions(
                names: widget.suggestions,
                onPick: (n) {
                  _controller.text = uniquePlaceName(n, widget.taken);
                  _controller.selection = TextSelection.collapsed(offset: _controller.text.length);
                },
              ),
            ]),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(t.cancel)),
        FilledButton(onPressed: _submit, child: Text(t.save)),
      ],
    );
  }
}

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
      suggestions: placeSuggestions(t, placeLevel(depth)),
      taken: [for (final l in library.childrenOf(parentId)) l.label],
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
    this.suggestions = const [],
    this.taken = const [],
  });

  final String title, hint;
  final int? parentId;
  final PlaceKind initialKind;

  /// Nomi pronti da toccare.
  final List<String> suggestions;

  /// I nomi dei luoghi che ci sono già lì: un nome pronto che c'è già
  /// riceve un numero («Libreria 2»).
  final List<String> taken;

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

  /// Il nome scritto dall'app per una libreria o delle mensole: si può
  /// tenere così com'è, oppure si scrive sopra (è tutto selezionato).
  String? _prefilled;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_prefilled == null && _name.text.isEmpty) _prefill();
  }

  void _prefill() {
    final t = context.l10n;
    final name = switch (_kind) {
      PlaceKind.bookcase => uniquePlaceName(t.defaultBookcaseName, widget.taken),
      PlaceKind.wall => uniquePlaceName(t.defaultWallShelvesName, widget.taken),
      PlaceKind.plain => '',
    };
    // Si cambia solo un nome scritto dall'app, mai quello scritto dall'utente.
    if (_name.text.isNotEmpty && _name.text != _prefilled) return;
    _prefilled = name;
    _name
      ..text = name
      ..selection = TextSelection(baseOffset: 0, extentOffset: name.length);
  }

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
              NameSuggestions(
                names: widget.suggestions,
                onPick: (n) => setState(() {
                  _name.text = uniquePlaceName(n, widget.taken);
                  _name.selection = TextSelection.collapsed(offset: _name.text.length);
                  _prefilled = null;
                }),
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
                  onSelectionChanged: (v) => setState(() {
                    _kind = v.first;
                    _prefill();
                  }),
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
