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

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../data/library.dart';
import '../l10n/l10n.dart';
import '../models/furniture.dart';
import '../models/location.dart';
import 'bookcase_editor.dart';
import 'bookcase_view.dart';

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

/// Che cosa si sta aggiungendo dentro una stanza o un mobile. L'ordine è
/// quello in cui si mostrano.
enum PlaceKind {
  bookcase,
  wall,
  shelving(FurnitureType.shelving),
  desk(FurnitureType.desk),
  nightstand(FurnitureType.nightstand),
  wardrobe(FurnitureType.wardrobe),
  sideboard(FurnitureType.sideboard),
  cabinet(FurnitureType.cabinet),
  drawers(FurnitureType.drawers),
  chest(FurnitureType.chest),
  magazineRack(FurnitureType.magazineRack),

  /// Un luogo senza disegno.
  plain;

  const PlaceKind([this.furniture]);

  /// Il mobile con la sua forma; null per librerie, mensole e altri luoghi.
  final FurnitureType? furniture;

  /// Che cos'è [loc].
  static PlaceKind of(Location loc) {
    if (loc.shape case final shape?) return values.firstWhere((k) => k.furniture == shape.type);
    if (!loc.isBookcase) return plain;
    return loc.sides!.any((s) => s.framed) ? bookcase : wall;
  }

  /// Il mobile che il nome di un luogo fa pensare («Scrivania di Anna»),
  /// null se il nome non lo dice.
  static PlaceKind? fromPlaceName(AppLocalizations t, String name) => values
      .where((k) => k.furniture != null && name.toLowerCase().contains(k.label(t).toLowerCase()))
      .firstOrNull;

  String label(AppLocalizations t) => t.furnitureName(name);
}

/// Chiede nome (e, per un mobile disegnato, che mobile è e le misure di
/// massima) di un nuovo luogo dentro [parentId], lo salva e lo restituisce;
/// null se l'utente annulla. Per librerie e mensole apre subito la schermata
/// delle misure, dove si rifinisce ogni ripiano.
Future<Location?> addPlace(BuildContext context, Library library, {required int? parentId, required int depth}) async {
  final t = context.l10n;
  final loc = await showDialog<Location>(
    context: context,
    builder: (_) => PlaceDialog(
      library: library,
      title: t.addPlaceLevel(placeLevel(depth)),
      hint: t.placeNameHint(placeLevel(depth)),
      parentId: parentId,
      initialKind: depth == 1 ? PlaceKind.bookcase : PlaceKind.plain,
      allowDrawing: depth >= 1,
      // Per un mobile si sceglie prima che cos'è, e il nome viene da lì.
      suggestions: depth == 1 ? const [] : placeSuggestions(t, placeLevel(depth)),
      taken: [for (final l in library.childrenOf(parentId)) l.label],
    ),
  );
  if (loc == null) return null;
  if (!loc.isBookcase) return library.saveLocation(loc);
  final saved = await library.saveBookcase(loc);
  if (saved.shape == null && context.mounted) await editBookcase(context, library, saved);
  return saved;
}

/// Fa scegliere che mobile è [loc] (o quanti cassetti, ripiani o tasche ha) e
/// lo ridisegna. I volumi restano: vedi [Library.reshaped].
Future<void> changeFurniture(BuildContext context, Library library, Location loc) async {
  final t = context.l10n;
  final chosen = await showDialog<Location>(
    context: context,
    builder: (_) => PlaceDialog(
      library: library,
      title: loc.label,
      hint: '',
      parentId: loc.parentId,
      reshaping: loc,
      // Un mobile disegnato come una libreria ma che si chiama «Comodino»:
      // si propone già il comodino.
      initialKind: loc.shape != null
          ? PlaceKind.of(loc)
          : PlaceKind.fromPlaceName(t, loc.name) ?? (loc.isBookcase ? PlaceKind.of(loc) : PlaceKind.bookcase),
    ),
  );
  if (chosen == null || !context.mounted) return;
  final shape = chosen.shape;
  // Da mensole a libreria, o viceversa, cambia solo il disegno.
  if (_keepsShelves(loc, PlaceKind.of(chosen))) {
    await library.saveBookcase(Library.withFrame(loc, framed: PlaceKind.of(chosen) == PlaceKind.bookcase));
    return;
  }
  final (:bookcase, :names) = library.reshaped(
    loc,
    plan: shape == null ? null : FurniturePlan.of(chosen),
    sides: chosen.sides,
  );
  if (!await confirmRemovedShelves(context, library, loc, bookcase.sides!)) return;
  final saved = await library.saveBookcase(bookcase, names: names, collectLoose: true);
  if (shape == null && context.mounted) await editBookcase(context, library, saved);
}

/// Se dando a [loc] la forma [kind] i suoi ripiani restano come sono: succede
/// tra una libreria e un gruppo di mensole, che si disegnano allo stesso modo.
bool _keepsShelves(Location loc, PlaceKind kind) =>
    loc.isBookcase && loc.shape == null && kind.furniture == null && kind != PlaceKind.plain;

/// Nome di un nuovo luogo e, se si disegna, che mobile è e le misure di
/// massima da cui partire. Con [reshaping] cambia la forma di quel mobile: il
/// nome non si chiede.
class PlaceDialog extends StatefulWidget {
  const PlaceDialog({
    super.key,
    required this.library,
    required this.title,
    required this.hint,
    required this.parentId,
    this.initialKind = PlaceKind.plain,
    this.allowDrawing = true,
    this.suggestions = const [],
    this.taken = const [],
    this.reshaping,
  });

  final Library library;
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

  /// Il mobile che si sta ridisegnando; null se se ne aggiunge uno.
  final Location? reshaping;

  @override
  State<PlaceDialog> createState() => _PlaceDialogState();
}

class _PlaceDialogState extends State<PlaceDialog> {
  final _formKey = GlobalKey<FormState>();
  late PlaceKind _kind = widget.allowDrawing ? widget.initialKind : PlaceKind.plain;
  final _name = TextEditingController();
  final _cols = TextEditingController();
  final _rows = TextEditingController();
  final _drawers = TextEditingController();
  final _pockets = TextEditingController();
  final _width = TextEditingController();
  final _height = TextEditingController();
  final _count = TextEditingController(text: '3');
  final _shelfWidth = TextEditingController(text: '100');
  DeskDrawers _deskDrawers = DeskDrawers.right;

  /// Il nome scritto dall'app per un mobile disegnato: si può tenere così
  /// com'è, oppure si scrive sopra (è tutto selezionato).
  String? _prefilled;

  /// L'ultimo disegno con misure valide: resta mentre si riscrive un numero.
  Location? _drawing;

  Location? get _reshaping => widget.reshaping;

  @override
  void initState() {
    super.initState();
    _setMeasures();
    // Un mobile che c'è già tiene le sue misure, se qualcuno le ha scelte
    // (80 × 200 sono quelle proposte per una libreria).
    final old = _reshaping?.shape == null && (_reshaping?.isBookcase ?? false) ? _reshaping!.sides!.first : null;
    if (old != null && old.framed && _kind.furniture != null && !(old.widthCm == 80 && old.heightCm == 200)) {
      _width.text = _fmt(old.widthCm);
      _height.text = _fmt(old.heightCm);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_prefilled == null && _name.text.isEmpty) _prefill();
  }

  void _prefill() {
    final name = _kind == PlaceKind.plain ? '' : uniquePlaceName(_kind.label(context.l10n), widget.taken);
    // Si cambia solo un nome scritto dall'app, mai quello scritto dall'utente.
    if (_name.text.isNotEmpty && _name.text != _prefilled) return;
    _prefilled = name;
    _name
      ..text = name
      ..selection = TextSelection(baseOffset: 0, extentOffset: name.length);
  }

  static String _fmt(double v) => v == v.roundToDouble() ? v.round().toString() : v.toStringAsFixed(1);

  /// Le misure di massima del mobile scelto: quelle che ha già, o quelle di
  /// un mobile come se ne vedono di solito.
  void _setMeasures() {
    final type = _kind.furniture;
    if (type == null) {
      _cols.text = '1';
      _rows.text = '5';
      _width.text = '80';
      _height.text = '200';
      return;
    }
    final now = _reshaping == null ? null : FurniturePlan.of(_reshaping!);
    final plan = now?.type == type ? now! : FurniturePlan.standard(type);
    _cols.text = '${plan.columns}';
    _rows.text = '${plan.shelves}';
    _drawers.text = '${plan.drawers}';
    _pockets.text = '${plan.pockets}';
    _width.text = _fmt(plan.widthCm);
    _height.text = _fmt(plan.heightCm);
    _deskDrawers = plan.deskDrawers;
  }

  void _choose(PlaceKind kind) => setState(() {
        if (kind == _kind) return;
        _kind = kind;
        _setMeasures();
        _prefill();
      });

  @override
  void dispose() {
    for (final c in [_name, _cols, _rows, _drawers, _pockets, _width, _height, _count, _shelfWidth]) {
      c.dispose();
    }
    super.dispose();
  }

  static double? _parse(String? v) => double.tryParse((v ?? '').trim().replaceAll(',', '.'));

  static bool _inRange(String? v, num min, num max) {
    final n = _parse(v);
    return n != null && n >= min && n <= max;
  }

  Widget _num(_Measure m) => Expanded(
        child: TextFormField(
          controller: m.field,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: m.label, suffixText: m.cm ? 'cm' : null),
          validator: (v) => _inRange(v, m.min, m.max) ? null : context.l10n.rangeError('${m.min}', '${m.max}'),
          onChanged: (_) => setState(() {
            // Un portariviste cresce con le tasche, finché l'altezza è quella proposta.
            if (m.field == _pockets && _inRange(m.field.text, m.min, m.max)) {
              final h = _parse(_height.text);
              if (h != null && [for (var n = 1; n <= 6; n++) FurniturePlan.magazineRackHeightCm(n)].contains(h)) {
                _height.text = _fmt(FurniturePlan.magazineRackHeightCm(_parse(m.field.text)!.round()));
              }
            }
          }),
        ),
      );

  /// Una riga con uno o due numeri.
  List<Widget> _row(List<_Measure> measures) => [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _num(measures.first),
          const SizedBox(width: 12),
          if (measures.length > 1) _num(measures[1]) else const Spacer(),
        ]),
        const SizedBox(height: 8),
      ];

  /// Quello che si chiede del mobile scelto.
  List<_Measure> _measures(AppLocalizations t) {
    final type = _kind.furniture;
    return switch (_kind) {
      PlaceKind.plain => const [],
      PlaceKind.wall => [
          _Measure(_count, t.wallShelvesCountField, 1, 20),
          _Measure(_shelfWidth, t.width, 10, 600, cm: true),
        ],
      _ => [
          if (type == null || type.choosesColumns) _Measure(_cols, t.columns, 1, 12),
          if (type == null || type.choosesShelves)
            _Measure(
              _rows,
              type != null && type.hasTop ? t.compartmentsField : t.shelvesCountField,
              type != null && type.hasTop ? 0 : 1,
              15,
            ),
          if (type != null && type.choosesDrawers)
            _Measure(_drawers, t.drawersField, type == FurnitureType.drawers ? 1 : 0, 10),
          if (type == FurnitureType.magazineRack) _Measure(_pockets, t.pocketsField, 1, 6),
          _Measure(_width, t.width, 20, 800, cm: true),
          _Measure(_height, t.height, 20, 400, cm: true),
        ],
    };
  }

  /// Il mobile disegnato con le misure scritte; null per un luogo senza
  /// disegno o se una misura non va bene.
  Location? _build(PlaceKind kind) {
    if (_measures(context.l10n).any((m) => !_inRange(m.field.text, m.min, m.max))) return null;
    double n(TextEditingController c) => _parse(c.text) ?? 0;
    final loc = Location(name: _name.text.trim(), parentId: widget.parentId);
    switch (kind) {
      case PlaceKind.plain:
        return null;
      case PlaceKind.bookcase:
        loc.sides = Location.uniformLayout(
            columns: n(_cols).round(), rows: n(_rows).round(), widthCm: n(_width), heightCm: n(_height));
      case PlaceKind.wall:
        loc.sides = Location.wallShelves(count: n(_count).round(), widthCm: n(_shelfWidth));
      default:
        final type = kind.furniture!;
        final built = (FurniturePlan.standard(type)
              ..widthCm = n(_width)
              ..heightCm = n(_height)
              ..columns = type.choosesColumns ? n(_cols).round() : 1
              ..shelves = type.choosesShelves ? n(_rows).round() : 0
              ..drawers = type.choosesDrawers ? n(_drawers).round() : 0
              ..pockets = n(_pockets).round()
              ..deskDrawers = _deskDrawers)
            .build();
        loc
          ..sides = built.sides
          ..furniture = built.furniture;
    }
    return loc;
  }

  /// Una libreria o delle mensole restano come sono se si sceglie la stessa cosa.
  bool get _unchanged => _reshaping != null && _kind.furniture == null && PlaceKind.of(_reshaping!) == _kind;

  /// Da mensole a libreria o viceversa: i ripiani restano, e non c'è da
  /// scrivere quanti sono.
  bool get _sameShelves => _reshaping != null && !_unchanged && _keepsShelves(_reshaping!, _kind);

  void _submit() {
    if (_sameShelves) {
      Navigator.pop(context, Library.withFrame(_reshaping!, framed: _kind == PlaceKind.bookcase));
      return;
    }
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, _build(_kind) ?? Location(name: _name.text.trim(), parentId: widget.parentId));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final small = Theme.of(context).textTheme.bodySmall;
    final measures = _measures(t);
    final counts = measures.where((m) => !m.cm).toList(), sizes = measures.where((m) => m.cm).toList();
    final rows = [
      // Mensole: quante e quanto larghe, su una riga sola.
      if (counts.length == 1 && sizes.length == 1)
        measures
      else ...[
        for (var i = 0; i < counts.length; i += 2) counts.sublist(i, math.min(i + 2, counts.length)),
        if (sizes.isNotEmpty) sizes,
      ],
    ];
    _drawing = _kind == PlaceKind.plain
        ? null
        : _sameShelves
        ? Library.withFrame(_reshaping!, framed: _kind == PlaceKind.bookcase)
        : _build(_kind) ?? _drawing;
    // Per un mobile prima si sceglie che cos'è, poi il nome.
    final kindFirst = widget.allowDrawing && widget.suggestions.isEmpty;
    final kinds = [
      if (_reshaping == null && !kindFirst) PlaceKind.plain,
      for (final k in PlaceKind.values)
        if (k != PlaceKind.plain) k,
      if (_reshaping == null && kindFirst) PlaceKind.plain,
    ];
    final choice = [
      Text(t.chooseFurniture, style: Theme.of(context).textTheme.titleSmall),
      const SizedBox(height: 8),
      _KindGrid(library: widget.library, kinds: kinds, selected: _kind, onSelected: _choose),
    ];
    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: 440,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (kindFirst) ...[...choice, const SizedBox(height: 12)],
              if (_reshaping == null)
                TextFormField(
                  controller: _name,
                  // Prima si sceglie il mobile: la tastiera coprirebbe i disegni.
                  autofocus: !kindFirst,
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
                if (!kindFirst) ...[const SizedBox(height: 16), ...choice],
                const SizedBox(height: 12),
                if (_unchanged)
                  Text(t.furnitureAlready, style: small)
                else ...[
                  // Prima quante parti, due per riga, poi larghezza e altezza.
                  if (!_sameShelves)
                    for (final row in rows) ..._row(row),
                  if (_kind == PlaceKind.desk && (_parse(_drawers.text) ?? 0) > 0) ...[
                    Text(t.deskDrawersLabel, style: small),
                    const SizedBox(height: 6),
                    SegmentedButton<DeskDrawers>(
                      segments: [
                        ButtonSegment(value: DeskDrawers.left, label: Text(t.deskDrawersLeft)),
                        ButtonSegment(value: DeskDrawers.right, label: Text(t.deskDrawersRight)),
                        ButtonSegment(value: DeskDrawers.both, label: Text(t.deskDrawersBoth)),
                      ],
                      selected: {_deskDrawers},
                      onSelectionChanged: (v) => setState(() => _deskDrawers = v.first),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (_drawing case final drawing?) ...[
                    const SizedBox(height: 4),
                    ExcludeSemantics(
                      child: Center(
                        child: BookcaseView(
                          library: widget.library,
                          bookcase: drawing,
                          maxHeight: 120,
                          details: false,
                          empty: true,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  if (_kind.furniture != null && (_parse(_cols.text) ?? 1) > 1 && _kind.furniture!.choosesColumns)
                    Padding(padding: const EdgeInsets.only(bottom: 4), child: Text(t.perColumnHelp, style: small)),
                  Text(
                    switch (_kind) {
                      _ when _sameShelves => t.furnitureKeepsShelves,
                      _ when _reshaping != null => t.furnitureTypeHelp,
                      PlaceKind.plain => t.plainPlaceHelp,
                      PlaceKind.bookcase => t.bookcaseRoughHelp,
                      PlaceKind.wall => t.wallRoughHelp,
                      _ => t.furnitureRoughHelp,
                    },
                    style: small,
                  ),
                ],
              ],
            ]),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(t.cancel)),
        FilledButton(
          onPressed: _unchanged ? null : _submit,
          child: Text(_reshaping != null
              ? t.drawLikeThis
              : _kind == PlaceKind.bookcase || _kind == PlaceKind.wall
                  ? t.next
                  : t.save),
        ),
      ],
    );
  }
}

/// Un numero da scrivere nella finestra: una misura o quante parti ci sono.
class _Measure {
  const _Measure(this.field, this.label, this.min, this.max, {this.cm = false});

  final TextEditingController field;
  final String label;
  final int min, max;
  final bool cm;
}

/// I mobili tra cui scegliere, ognuno con il suo disegno.
class _KindGrid extends StatelessWidget {
  const _KindGrid({required this.library, required this.kinds, required this.selected, required this.onSelected});

  final Library library;
  final List<PlaceKind> kinds;
  final PlaceKind selected;
  final ValueChanged<PlaceKind> onSelected;

  static Location? _sample(PlaceKind kind) {
    if (kind == PlaceKind.plain) return null;
    final type = kind.furniture;
    if (type == null) {
      return Location(
        name: '',
        sides: kind == PlaceKind.wall
            ? Location.wallShelves(count: 3, widthCm: 90)
            : Location.uniformLayout(columns: 2, rows: 5, widthCm: 120, heightCm: 200),
      );
    }
    final built = FurniturePlan.standard(type).build();
    return Location(name: '', sides: built.sides, furniture: built.furniture);
  }

  static final _samples = {for (final k in PlaceKind.values) k: _sample(k)};

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return LayoutBuilder(builder: (context, constraints) {
      const gap = 8.0;
      final columns = (constraints.maxWidth / 100).floor().clamp(3, 4);
      // Un soffio in meno: sommando i decimali l'ultima casella non va a capo.
      final width = (constraints.maxWidth - (columns - 1) * gap) / columns - 0.01;
      return Wrap(spacing: gap, runSpacing: gap, children: [
        for (final kind in kinds)
          Semantics(
            button: true,
            selected: kind == selected,
            label: kind.label(t),
            excludeSemantics: true,
            onTap: () => onSelected(kind),
            child: Material(
              color: kind == selected ? scheme.primaryContainer : scheme.surfaceContainerLow,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: BorderSide(
                  color: kind == selected ? scheme.primary : scheme.outlineVariant,
                  width: kind == selected ? 2 : 1,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => onSelected(kind),
                child: SizedBox(
                  width: width,
                  height: 88,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(4, 8, 4, 4),
                    child: Column(children: [
                      SizedBox(
                        height: 52,
                        child: PlaceThumb(library: library, place: _samples[kind], size: 52, width: width - 16),
                      ),
                      Expanded(
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(kind.label(t), style: text.labelMedium),
                          ),
                        ),
                      ),
                    ]),
                  ),
                ),
              ),
            ),
          ),
      ]);
    });
  }
}

/// Il disegno in piccolo di un mobile, vuoto e con i suoi colori; un'icona per
/// un luogo che non si disegna ([place] null o senza disegno).
class PlaceThumb extends StatelessWidget {
  const PlaceThumb({super.key, required this.library, required this.place, this.size = 44, this.width});

  final Library library;
  final Location? place;
  final double size;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final loc = place;
    return SizedBox(
      width: width ?? size,
      height: size,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: loc == null || !loc.isBookcase
            ? Center(
                child: Icon(Icons.inventory_2_outlined, size: size * 0.6, color: Theme.of(context).colorScheme.primary),
              )
            : ExcludeSemantics(
                child: IgnorePointer(
                  child: BookcaseView(
                    library: library,
                    // Senza id: si disegna vuoto.
                    bookcase: Location(name: '', sides: loc.sides, colors: loc.colors, furniture: loc.furniture),
                    maxHeight: size,
                    details: false,
                    empty: true,
                  ),
                ),
              ),
      ),
    );
  }
}
