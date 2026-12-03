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
import '../models/book_size.dart';
import '../models/item.dart';
import '../models/location.dart';
import 'spine_style.dart';
import 'theme.dart';

/// Una libreria disegnata in scala: il mobile con colonne e ripiani alle
/// misure indicate, e su ogni ripiano i dorsi dei volumi, larghi quanto
/// il loro spessore.
class BookcaseView extends StatefulWidget {
  const BookcaseView({
    super.key,
    required this.library,
    required this.bookcase,
    this.highlightItemId,
    this.highlightShelfId,
    this.highlightShelfKey,
    this.onShelfTap,
    this.onItemTap,
    this.maxHeight = 460,
    this.cornerView = true,
  });

  final Library library;
  final Location bookcase;
  final int? highlightItemId;
  final int? highlightShelfId;

  /// Ripiano da evidenziare per chiave (usato mentre si modificano le misure).
  final int? highlightShelfKey;
  final ValueChanged<Location>? onShelfTap;
  final ValueChanged<Item>? onItemTap;
  final double maxHeight;

  /// Con più lati: se false si mostrano solo affiancati ("aperti"), come
  /// nella schermata delle misure; se true si parte dall'angolo vero.
  final bool cornerView;

  @override
  State<BookcaseView> createState() => _BookcaseViewState();
}

class _BookcaseViewState extends State<BookcaseView> {
  /// Spazio tra due lati di una libreria ad angolo, nel disegno aperto.
  static const _cornerGapCm = 6.0;

  late bool _corner = widget.cornerView;

  /// Rotazione di ogni lato nella vista d'angolo, guardando l'angolo di fronte:
  /// con due lati a 90° ciascuno si vede di sbieco a 45°.
  static List<double> _angles(int n) => n == 2
      ? const [-math.pi / 4, math.pi / 4]
      : [for (var i = 0; i < n; i++) i == 0 ? -math.pi / 3 : (i == n - 1 ? math.pi / 3 : 0.0)];

  Widget _side(BookcaseSide side, double s) => _SideView(
        library: widget.library,
        bookcase: widget.bookcase,
        side: side,
        scale: s,
        highlightItemId: widget.highlightItemId,
        highlightShelfId: widget.highlightShelfId,
        highlightShelfKey: widget.highlightShelfKey,
        onShelfTap: widget.onShelfTap,
        onItemTap: widget.onItemTap,
      );

  @override
  Widget build(BuildContext context) {
    final sides = widget.bookcase.sides ?? const <BookcaseSide>[];
    if (sides.isEmpty) return const SizedBox.shrink();
    final corner = _corner && widget.cornerView && sides.length > 1;
    final angles = _angles(sides.length);
    // Larghezza del disegno: lati affiancati, oppure di sbieco nella vista d'angolo.
    final w = corner
        ? [for (final (i, side) in sides.indexed) side.widthCm * math.cos(angles[i]) * 1.3].reduce((a, b) => a + b)
        : sides.fold(0.0, (a, s) => a + s.widthCm) + (sides.length - 1) * _cornerGapCm;
    final h = sides.map((s) => s.heightCm).reduce((a, b) => a > b ? a : b) * (corner ? 1.2 : 1);
    final count = sides.fold(0, (n, s) => n + s.shelves.length);
    final muted = Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant);
    final t = context.l10n;

    return LayoutBuilder(builder: (context, constraints) {
      final s = [constraints.maxWidth / w, widget.maxHeight / h].reduce((a, b) => a < b ? a : b);
      final children = <Widget>[];
      for (final (i, side) in sides.indexed) {
        if (corner) {
          final angle = angles[i];
          // Il lato ruota attorno allo spigolo che tocca il lato vicino.
          final pivot = i == 0 ? Alignment.centerRight : (i == sides.length - 1 ? Alignment.centerLeft : Alignment.center);
          children.add(SizedBox(
            width: side.widthCm * math.cos(angle) * 1.3 * s,
            height: h * s,
            child: OverflowBox(
              minWidth: 0,
              minHeight: 0,
              maxWidth: side.widthCm * s,
              maxHeight: side.heightCm * s,
              alignment: pivot,
              child: Transform(
                alignment: pivot,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.25 / (side.widthCm * s))
                  ..rotateY(angle),
                child: _side(side, s),
              ),
            ),
          ));
        } else {
          if (i > 0) {
            children.add(SizedBox(
              width: _cornerGapCm * s,
              height: sides.map((s) => s.heightCm).reduce((a, b) => a > b ? a : b) * s,
              child: CustomPaint(painter: _CornerPainter(color: Theme.of(context).colorScheme.outline)),
            ));
          }
          children.add(_side(side, s));
        }
      }
      return Column(crossAxisAlignment: CrossAxisAlignment.center, children: [
        Semantics(
          label: '${widget.bookcase.label}: ${sides.length > 1 ? '${t.cornerSides(sides.length)}, ' : ''}'
              '${t.shelvesCount(count)}',
          child: ClipRect(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: corner ? CrossAxisAlignment.center : CrossAxisAlignment.end,
              children: children,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          [for (final side in sides) '${side.widthCm.round()} × ${side.heightCm.round()} cm'].join(' + ') +
              (sides.length > 1 && !corner ? ' · ${t.sidesOpenNote}' : ''),
          textAlign: TextAlign.center,
          style: muted,
        ),
        if (sides.length > 1 && widget.cornerView)
          TextButton.icon(
            onPressed: () => setState(() => _corner = !_corner),
            icon: Icon(_corner ? Icons.view_week_outlined : Icons.view_in_ar_outlined, size: 18),
            label: Text(_corner ? t.viewSidesOpen : t.viewCorner),
          ),
      ]);
    });
  }
}

/// La linea tratteggiata che segna lo spigolo tra due lati.
class _CornerPainter extends CustomPainter {
  _CornerPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5;
    final x = size.width / 2;
    for (var y = 0.0; y < size.height; y += 8) {
      canvas.drawLine(Offset(x, y), Offset(x, (y + 4).clamp(0, size.height)), paint);
    }
  }

  @override
  bool shouldRepaint(_CornerPainter old) => old.color != color;
}

class _SideView extends StatelessWidget {
  const _SideView({
    required this.library,
    required this.bookcase,
    required this.side,
    required this.scale,
    this.highlightItemId,
    this.highlightShelfId,
    this.highlightShelfKey,
    this.onShelfTap,
    this.onItemTap,
  });

  final Library library;
  final Location bookcase;
  final BookcaseSide side;
  final double scale;
  final int? highlightItemId, highlightShelfId, highlightShelfKey;
  final ValueChanged<Location>? onShelfTap;
  final ValueChanged<Item>? onItemTap;

  @override
  Widget build(BuildContext context) {
    final s = scale, H = side.heightCm;
    return Container(
      width: side.widthCm * s,
      height: H * s,
      decoration: BoxDecoration(
        color: side.framed ? Palette.wood : const Color(0xFFE9DFCF),
        borderRadius: BorderRadius.circular(side.framed ? 3 : 0),
        boxShadow: side.framed ? const [BoxShadow(color: Color(0x40000000), blurRadius: 10, offset: Offset(0, 4))] : null,
      ),
      child: ClipRect(
        child: Stack(children: [
          for (final spec in side.shelves) ...[
            if (!side.framed)
              // La mensola: una tavola di legno sotto i volumi.
              Positioned(
                left: spec.xCm * s,
                top: (H - spec.yCm) * s,
                width: spec.widthCm * s,
                height: bookcasePlankCm * s < 3 ? 3 : bookcasePlankCm * s,
                child: Container(
                  decoration: const BoxDecoration(
                    color: Palette.wood,
                    boxShadow: [BoxShadow(color: Color(0x33000000), blurRadius: 3, offset: Offset(0, 2))],
                  ),
                ),
              ),
            Positioned(
              left: spec.xCm * s,
              top: (H - spec.yCm - spec.heightCm) * s,
              width: spec.widthCm * s,
              height: spec.heightCm * s,
              child: _Compartment(
                library: library,
                shelf: bookcase.id == null ? null : library.shelfByKey(bookcase.id!, spec.key),
                widthCm: spec.widthCm,
                heightCm: spec.heightCm,
                scale: s,
                backPanel: side.framed,
                highlightItemId: highlightItemId,
                highlightShelfId: highlightShelfId,
                highlighted: spec.key == highlightShelfKey,
                onShelfTap: onShelfTap,
                onItemTap: onItemTap,
              ),
            ),
          ],
        ]),
      ),
    );
  }
}

class _Compartment extends StatelessWidget {
  const _Compartment({
    required this.library,
    required this.shelf,
    required this.widthCm,
    required this.heightCm,
    required this.scale,
    this.backPanel = true,
    this.highlighted = false,
    this.highlightItemId,
    this.highlightShelfId,
    this.onShelfTap,
    this.onItemTap,
  });

  final Library library;
  final Location? shelf;
  final double widthCm, heightCm, scale;

  /// Fondo di legno chiaro (libreria) o trasparente (mensola a parete).
  final bool backPanel;
  final bool highlighted;
  final int? highlightItemId, highlightShelfId;
  final ValueChanged<Location>? onShelfTap;
  final ValueChanged<Item>? onItemTap;

  @override
  Widget build(BuildContext context) {
    final items = shelf == null ? const <Item>[] : library.itemsAt(shelf!.id!);
    final shelfHighlighted = highlighted || (shelf != null && shelf!.id == highlightShelfId);
    final dim = highlightItemId != null || (highlightShelfId != null && !shelfHighlighted);

    // Mette i dorsi finché ci stanno; quelli che avanzano diventano "+N".
    // Su un ripiano pieno invece li allarga o li stringe finché lo riempiono.
    final fit = fitShelf(items, widthCm, full: shelf?.full ?? false, factor: library.thicknessFactor);
    final fitting = items.take(fit.widthsCm.length).toList();
    final hidden = fit.hidden;
    final fill = (fit.usedCm + 2 * shelfSideGapCm) / widthCm;
    final align = shelf?.align ?? ShelfAlign.left;

    return Semantics(
      label: shelf == null
          ? null
          : '${shelf!.label}: ${context.l10n.volumes(items.length)}'
                '${items.isEmpty ? '' : ', ${context.l10n.shelfFull((fill * 100).round())}'}',
      button: onShelfTap != null && shelf != null,
      child: GestureDetector(
        onTap: onShelfTap == null || shelf == null ? null : () => onShelfTap!(shelf!),
        child: Container(
          decoration: BoxDecoration(
            // Il fondo della libreria, più chiaro del legno della struttura.
            gradient: !backPanel
                ? null
                : const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFB08A60), Color(0xFFCBA77B)],
            ),
          ),
          // Il bordo del ripiano evidenziato si disegna sopra i libri, senza
          // togliere loro spazio: un ripiano pieno resta pieno.
          foregroundDecoration: shelfHighlighted
              ? BoxDecoration(border: Border.all(color: Palette.highlight, width: 3))
              : null,
          child: ClipRect(
            child: Stack(
              children: [
                Align(
                  alignment: switch (align) {
                    ShelfAlign.left => Alignment.bottomLeft,
                    ShelfAlign.center => Alignment.bottomCenter,
                    ShelfAlign.right => Alignment.bottomRight,
                  },
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: shelfSideGapCm * scale),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final (n, item) in fitting.indexed)
                          _Spine(
                            item: item,
                            // Arrotondata per difetto: sommando i decimali, un ripiano
                            // pieno non deve superare la sua larghezza nemmeno di un soffio.
                            width: (fit.widthsCm[n] * scale * 100).floorToDouble() / 100,
                            height: math.min(spineHeightCm(item), heightCm - 0.5) * scale,
                            highlighted: item.id == highlightItemId,
                            dimmed: dim && item.id != highlightItemId && !shelfHighlighted,
                            onTap: onItemTap,
                          ),
                      ],
                    ),
                  ),
                ),
                if (hidden > 0)
                  Positioned(
                    right: align == ShelfAlign.right ? null : 2,
                    left: align == ShelfAlign.right ? 2 : null,
                    top: 2,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                      decoration: BoxDecoration(color: Palette.paperLight, borderRadius: BorderRadius.circular(6)),
                      child: Text('+$hidden', style: const TextStyle(fontSize: 10, color: Palette.ink)),
                    ),
                  ),
              ],
            ),
          ),
        ),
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
    required this.dimmed,
    this.onTap,
  });

  final Item item;
  final double width, height;
  final bool highlighted, dimmed;
  final ValueChanged<Item>? onTap;

  @override
  Widget build(BuildContext context) {
    final color = spineColorOf(item);
    Widget spine = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        border: Border(right: BorderSide(color: Colors.black.withValues(alpha: 0.25), width: 0.5)),
      ),
      alignment: Alignment.center,
      child: width >= 11 && height >= 40
          ? RotatedBox(
              quarterTurns: 3,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Text(
                  item.displayTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: (width * 0.55).clamp(6, 11), color: spineInkOn(color), height: 1),
                ),
              ),
            )
          : null,
    );
    if (highlighted) {
      spine = Container(
        decoration: BoxDecoration(
          border: Border.all(color: Palette.highlight, width: 2.5),
          boxShadow: const [BoxShadow(color: Palette.highlight, blurRadius: 8)],
        ),
        child: spine,
      );
    }
    return Semantics(
      label: item.shelfPosition != null
          ? context.l10n.positionTitle(context.l10n.ordinal(item.shelfPosition!), item.displayTitle)
          : item.displayTitle,
      button: onTap != null,
      child: GestureDetector(
        onTap: onTap == null ? null : () => onTap!(item),
        child: Tooltip(
          message: item.displayTitle,
          child: Opacity(opacity: dimmed ? 0.55 : 1, child: spine),
        ),
      ),
    );
  }
}
