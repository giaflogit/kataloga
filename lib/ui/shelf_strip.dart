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

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../models/book_size.dart';
import '../models/item.dart';
import '../models/location.dart';
import 'bookcase_paint.dart';
import 'drag.dart';
import 'spine_style.dart';
import 'theme.dart';

/// Un ripiano disegnato: i dorsi degli oggetti in ordine da sinistra,
/// con quello selezionato evidenziato.
///
/// Con [onReorder] i dorsi si trascinano per cambiare l'ordine: col mouse
/// si prende un libro e lo si sposta, col dito lo si tiene premuto un attimo
/// e poi lo si porta dove si vuole; gli altri si scostano per fargli posto.
class ShelfStrip extends StatefulWidget {
  const ShelfStrip({
    super.key,
    required this.items,
    this.highlightId,
    this.onTap,
    this.onReorder,
    this.onAccept,
    this.height = 78,
    this.thicknessFactor = 1,
    this.align = ShelfAlign.left,
    this.furniture,
  });

  final List<Item> items;
  final int? highlightId;
  final ValueChanged<Item>? onTap;

  /// Il volume è stato trascinato al posto indicato (da 0, contando da sinistra).
  /// Se c'è, i dorsi si possono prendere e trascinare, anche fuori dal ripiano.
  final void Function(Item item, int index)? onReorder;

  /// Un volume di un altro ripiano è stato lasciato qui, nel punto [slot]
  /// tra quelli presenti (da 0: 0 = prima del primo).
  final void Function(Item item, int slot)? onAccept;

  /// Altezza dello spazio per i dorsi: più alto, i dorsi sono più grandi e
  /// mostrano il titolo.
  final double height;

  /// Correzione degli spessori stimati (vedi [Library.thicknessFactor]).
  final double thicknessFactor;

  /// Dove stanno i libri quando non riempiono il ripiano: come nel disegno
  /// della libreria (vedi [Location.align]).
  final ShelfAlign align;

  /// Il mobile disegnato di cui il ripiano fa parte: se l'utente ne ha scelto
  /// i colori, il ripiano da vicino ha gli stessi.
  final Location? furniture;

  /// Il colore dietro i dorsi e quello della tavola su cui poggiano.
  (Color back, Color plank) get _colors {
    final f = furniture;
    if (f?.colors == null || f!.colors!.isEmpty) return (Palette.woodLight, Palette.wood);
    final paint = BookcasePaint.of(f.colors);
    final wall = f.shape == null && f.sides!.every((s) => !s.framed);
    return wall ? (paint.wall, paint.wallShelves) : (paint.back, paint.shelves);
  }

  @override
  State<ShelfStrip> createState() => _ShelfStripState();
}

class _ShelfStripState extends State<ShelfStrip> {
  /// L'ordine mostrato: cambia appena si lascia un libro, senza aspettare
  /// che il nuovo ordine sia salvato.
  late List<Item> _items = [...widget.items];

  final _scroll = ScrollController();
  final _rowKey = GlobalKey();

  /// Mentre un libro passa sopra il ripiano: il punto dove cadrebbe (da 0)
  /// e l'ultima posizione del puntatore, per lo scorrimento automatico.
  int? _slot;
  Offset? _pointer;
  Timer? _autoScroll;
  double _speed = 0;

  static const _margin = 1.5;
  static const _padding = 6.0;

  @override
  void didUpdateWidget(ShelfStrip old) {
    super.didUpdateWidget(old);
    _items = [...widget.items];
  }

  @override
  void dispose() {
    _autoScroll?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  /// Quanto ingrandire i dorsi rispetto al ripiano visto da vicino (alto 150).
  double get _k => widget.height / 150;

  double _width(Item item) =>
      ((14 + spineThicknessCm(item, factor: widget.thicknessFactor) * 6).clamp(16, 52) * _k).toDouble();

  Widget _spine(Item item) => _Spine(
    item: item,
    width: _width(item),
    height: (spineHeightCm(item) * 5 * _k).clamp(0, widget.height).toDouble(),
    highlighted: item.id == widget.highlightId,
    draggable: widget.onReorder != null,
    onTap: widget.onTap,
  );

  bool get _accepts => widget.onReorder != null || widget.onAccept != null;

  /// Il punto tra i dorsi più vicino al puntatore, contando da sinistra.
  int _slotAt(Offset global) {
    final box = _rowKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return _items.length;
    final x = box.globalToLocal(global).dx;
    var left = 0.0;
    for (final (i, item) in _items.indexed) {
      final w = _width(item) + 2 * _margin;
      if (x < left + w / 2) return i;
      left += w;
    }
    return _items.length;
  }

  /// La distanza da sinistra, nella fila dei dorsi, del punto [slot].
  double _slotX(int slot) => _items.take(slot).fold(0.0, (a, i) => a + _width(i) + 2 * _margin);

  /// Lo spazio a sinistra della fila dei dorsi, in uno spazio largo [width]:
  /// la fila sta a sinistra, al centro o a destra come scelto per il ripiano.
  double _rowLeft(double width) {
    final free = (width - _slotX(_items.length)).clamp(0.0, double.infinity);
    return switch (widget.align) {
      ShelfAlign.left => 0.0,
      ShelfAlign.center => free / 2,
      ShelfAlign.right => free,
    };
  }

  void _hover(Offset pointer) {
    _pointer = pointer;
    // Vicino ai bordi la fila scorre da sola, per portare il libro più in là.
    final box = context.findRenderObject() as RenderBox?;
    if (box != null) {
      final x = box.globalToLocal(pointer).dx;
      const edge = 48.0;
      _speed = x < edge ? -(edge - x) / 3 : (x > box.size.width - edge ? (x - box.size.width + edge) / 3 : 0);
      if (_speed != 0) {
        _autoScroll ??= Timer.periodic(const Duration(milliseconds: 16), (_) => _scrollStep());
      } else {
        _stopScroll();
      }
    }
    final slot = _slotAt(pointer);
    if (slot != _slot) setState(() => _slot = slot);
  }

  void _scrollStep() {
    if (!_scroll.hasClients || _speed == 0) return;
    final p = _scroll.position;
    final to = (p.pixels + _speed).clamp(p.minScrollExtent, p.maxScrollExtent);
    if (to == p.pixels) return;
    _scroll.jumpTo(to);
    if (_pointer != null) {
      final slot = _slotAt(_pointer!);
      if (slot != _slot) setState(() => _slot = slot);
    }
  }

  void _stopScroll() {
    _autoScroll?.cancel();
    _autoScroll = null;
    _speed = 0;
  }

  void _leave() {
    _stopScroll();
    _pointer = null;
    if (_slot != null) setState(() => _slot = null);
  }

  void _drop(Item item, Offset pointer) {
    final slot = _slotAt(pointer);
    _leave();
    final from = _items.indexWhere((i) => i.id == item.id);
    if (from < 0) {
      widget.onAccept?.call(item, slot);
      return;
    }
    final to = slot > from ? slot - 1 : slot;
    if (to == from || widget.onReorder == null) return;
    setState(() => _items.insert(to, _items.removeAt(from)));
    widget.onReorder!(item, to);
  }

  @override
  Widget build(BuildContext context) {
    final reorder = widget.onReorder;
    final (back, plank) = widget._colors;
    final Widget row;
    if (_items.isEmpty) {
      row = SizedBox(
        width: double.infinity,
        child: Center(
          child: Text(
            context.l10n.emptyShelf,
            style: TextStyle(color: back.computeLuminance() > 0.4 ? Palette.ink : Palette.paperLight),
          ),
        ),
      );
    } else {
      row = LayoutBuilder(
        builder: (context, constraints) {
          // Lo spazio dei dorsi è largo quanto il ripiano, così i libri stanno
          // a sinistra, al centro o a destra; se non ci stanno, si scorre.
          final width = constraints.hasBoundedWidth ? constraints.maxWidth - 2 * _padding : 0.0;
          final left = _rowLeft(width);
          return SingleChildScrollView(
            controller: _scroll,
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: _padding),
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: width.clamp(0.0, double.infinity)),
              child: Stack(
                // I dorsi stanno in basso, appoggiati sul ripiano: senza questo la
                // fila (alta quanto il libro più alto) resterebbe in cima e i libri
                // sembrerebbero sospesi nell'aria.
                alignment: AlignmentDirectional.bottomStart,
                clipBehavior: Clip.none,
                children: [
                  Padding(
                    padding: EdgeInsets.only(left: left),
                    child: Row(
                      key: _rowKey,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (final item in _items)
                          if (reorder == null)
                            _spine(item)
                          else
                            HybridDraggable<Item>(
                              key: ValueKey(item.id),
                              data: item,
                              feedback: DraggedSpine(item: item, thicknessFactor: widget.thicknessFactor),
                              childWhenDragging: Opacity(opacity: 0.3, child: _spine(item)),
                              child: _spine(item),
                            ),
                      ],
                    ),
                  ),
                  // Dove cadrebbe il libro che si sta trascinando.
                  if (_slot != null)
                    Positioned(
                      left: left + _slotX(_slot!) - 2,
                      top: 0,
                      bottom: 0,
                      width: 4,
                      child: const IgnorePointer(child: ColoredBox(color: Palette.highlight)),
                    ),
                ],
              ),
            ),
          );
        },
      );
    }
    final shelf = !_accepts
        ? row
        : DragTarget<Item>(
            onMove: (details) => _hover(details.offset),
            onLeave: (_) => _leave(),
            onAcceptWithDetails: (details) => _drop(details.data, details.offset),
            builder: (context, candidates, _) => row,
          );
    return Container(
      decoration: BoxDecoration(
        color: back,
        borderRadius: BorderRadius.circular(6),
        // Un ripiano chiaro ha un filo intorno, per staccarsi dalla pagina.
        border: back.computeLuminance() > 0.7 ? Border.all(color: Color.lerp(back, Colors.black, 0.2)!) : null,
      ),
      padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
      child: Column(
        children: [
          SizedBox(height: widget.height, child: shelf),
          Container(height: 8, color: plank),
        ],
      ),
    );
  }
}

class _Spine extends StatelessWidget {
  const _Spine({
    required this.item,
    required this.width,
    required this.height,
    required this.highlighted,
    required this.draggable,
    this.onTap,
  });

  final Item item;
  final double width, height;
  final bool highlighted, draggable;
  final ValueChanged<Item>? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final showTitle = width >= 16 && height >= 60;
    final color = spineColorOf(item);
    final spine = Container(
      width: width,
      height: height,
      margin: const EdgeInsets.symmetric(horizontal: 1.5),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        border: highlighted
            ? Border.all(color: Palette.highlight, width: 3)
            : Border(right: BorderSide(color: Colors.black.withValues(alpha: 0.25), width: 0.5)),
      ),
      child: showTitle
          ? RotatedBox(
              quarterTurns: 3,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  item.displayTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: (width * 0.5).clamp(9, 12), color: spineInkOn(color), height: 1),
                ),
              ),
            )
          : null,
    );
    return Semantics(
      label: item.shelfPosition != null
          ? t.positionTitle(t.ordinal(item.shelfPosition!), item.displayTitle)
          : item.displayTitle,
      hint: draggable ? t.dragSpineHint : null,
      button: onTap != null,
      child: GestureDetector(
        onTap: onTap == null ? null : () => onTap!(item),
        child: Tooltip(
          message: item.displayTitle,
          // Col dito la pressione lunga serve per prendere il libro, non per il titolo.
          triggerMode: draggable ? TooltipTriggerMode.manual : null,
          child: spine,
        ),
      ),
    );
  }
}
