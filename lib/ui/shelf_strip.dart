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
    this.height = 78,
    this.thicknessFactor = 1,
  });

  final List<Item> items;
  final int? highlightId;
  final ValueChanged<Item>? onTap;

  /// Il volume è stato trascinato al posto indicato (da 0, contando da sinistra).
  final void Function(Item item, int index)? onReorder;

  /// Altezza dello spazio per i dorsi: più alto, i dorsi sono più grandi e
  /// mostrano il titolo.
  final double height;

  /// Correzione degli spessori stimati (vedi [Library.thicknessFactor]).
  final double thicknessFactor;

  @override
  State<ShelfStrip> createState() => _ShelfStripState();
}

class _ShelfStripState extends State<ShelfStrip> {
  /// L'ordine mostrato: cambia appena si lascia un libro, senza aspettare
  /// che il nuovo ordine sia salvato.
  late List<Item> _items = [...widget.items];

  @override
  void didUpdateWidget(ShelfStrip old) {
    super.didUpdateWidget(old);
    _items = [...widget.items];
  }

  /// Quanto ingrandire i dorsi rispetto al ripiano visto da vicino (alto 150).
  double get _k => widget.height / 150;

  Widget _spine(Item item, {bool lifted = false}) => _Spine(
    item: item,
    width: ((14 + spineThicknessCm(item, factor: widget.thicknessFactor) * 6).clamp(16, 52) * _k).toDouble(),
    height: (spineHeightCm(item) * 5 * _k).clamp(0, widget.height).toDouble(),
    highlighted: item.id == widget.highlightId,
    lifted: lifted,
    draggable: widget.onReorder != null,
    onTap: widget.onTap,
  );

  @override
  Widget build(BuildContext context) {
    final reorder = widget.onReorder;
    const padding = EdgeInsets.symmetric(horizontal: 6);
    final Widget shelf;
    if (_items.isEmpty) {
      shelf = Center(
        child: Text(context.l10n.emptyShelf, style: const TextStyle(color: Palette.paperLight)),
      );
    } else if (reorder == null) {
      shelf = SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: padding,
        child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [for (final item in _items) _spine(item)]),
      );
    } else {
      shelf = ReorderableListView.builder(
        scrollDirection: Axis.horizontal,
        buildDefaultDragHandles: false,
        padding: padding,
        itemCount: _items.length,
        itemBuilder: (context, i) => ReorderGrip(
          key: ValueKey(_items[i].id),
          index: i,
          child: Align(alignment: Alignment.bottomCenter, child: _spine(_items[i])),
        ),
        // Il libro preso si alza un poco dal ripiano e fa ombra.
        proxyDecorator: (child, i, animation) => AnimatedBuilder(
          animation: animation,
          builder: (context, _) {
            final t = Curves.easeOut.transform(animation.value);
            return Align(
              alignment: Alignment.bottomCenter,
              child: Transform.translate(
                offset: Offset(0, -10 * t),
                child: Material(type: MaterialType.transparency, child: _spine(_items[i], lifted: true)),
              ),
            );
          },
        ),
        onReorderItem: (from, to) {
          if (from == to) return;
          final item = _items[from];
          setState(() => _items.insert(to, _items.removeAt(from)));
          reorder(item, to);
        },
      );
    }
    return Container(
      decoration: BoxDecoration(color: Palette.woodLight, borderRadius: BorderRadius.circular(6)),
      padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
      child: Column(
        children: [
          SizedBox(height: widget.height, child: shelf),
          Container(height: 8, color: Palette.wood),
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
    required this.lifted,
    required this.draggable,
    this.onTap,
  });

  final Item item;
  final double width, height;
  final bool highlighted, lifted, draggable;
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
        boxShadow: lifted ? const [BoxShadow(color: Color(0x66000000), blurRadius: 10, offset: Offset(2, 6))] : null,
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
