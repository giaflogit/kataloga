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
import '../models/furniture.dart';
import '../models/item.dart';
import '../models/location.dart';
import 'bookcase_paint.dart';
import 'drag.dart';
import 'furniture_paint.dart';
import 'item_cover.dart';
import 'spine_style.dart';
import 'theme.dart';

/// Un volume lasciato cadere su un ripiano, nel punto [slot] tra quelli che
/// ci sono (da 0, contando da sinistra).
typedef DropItemCallback = void Function(Item item, Location shelf, int slot);

/// Una libreria disegnata in scala: il mobile con colonne e ripiani alle
/// misure indicate, e su ogni ripiano i dorsi dei volumi, larghi quanto
/// il loro spessore. Scrivanie, comodini, armadi e gli altri mobili con la loro
/// forma ([Location.shape]) si disegnano come sono fatti (vedi [FurnitureDrawing]).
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
    this.onDropItem,
    this.scale,
    this.details = true,
    this.empty = false,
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

  /// Se c'è, i dorsi si possono prendere e lasciare su un ripiano: [slot] è
  /// il punto tra i volumi di quel ripiano (da 0, contando da sinistra).
  final DropItemCallback? onDropItem;

  /// Se c'è, la scala del disegno (pixel per centimetro), uguale per tutti i
  /// mobili di una pagina: così si vede quale è più grande. Si rimpicciolisce
  /// solo se il mobile non ci sta in larghezza. Senza, il disegno riempie lo
  /// spazio che ha, fino a [maxHeight].
  final double? scale;

  /// False: solo il disegno, senza le misure sotto e senza il pulsante per
  /// aprire i lati di una libreria ad angolo (per la vista d'insieme).
  final bool details;

  /// True: il mobile da solo, senza lo spazio per i volumi sopra il piano (per
  /// un disegno in piccolo o un'anteprima).
  final bool empty;

  /// Altezza in centimetri del disegno di [bookcase] come lo mostra questa
  /// vista all'inizio: una libreria ad angolo, vista di sbieco, prende un po'
  /// più spazio.
  static double drawnHeightCm(Location bookcase) {
    final sides = bookcase.sides ?? const <BookcaseSide>[];
    if (sides.isEmpty) return 0;
    if (FurnitureDrawing.of(bookcase) case final drawing?) return drawing.heightCm;
    final h = sides.map((s) => s.heightCm).reduce((a, b) => a > b ? a : b);
    return sides.length > 1 ? h * 1.2 : h;
  }

  /// Larghezza in centimetri del disegno di [bookcase] come lo mostra questa
  /// vista all'inizio (una libreria ad angolo, di sbieco).
  static double drawnWidthCm(Location bookcase) {
    final sides = bookcase.sides ?? const <BookcaseSide>[];
    if (sides.isEmpty) return 0;
    if (FurnitureDrawing.of(bookcase) case final drawing?) return drawing.widthCm;
    if (sides.length == 1) return sides.single.widthCm;
    final angles = _BookcaseViewState._angles(sides.length);
    return [for (final (i, side) in sides.indexed) side.widthCm * math.cos(angles[i]) * 1.3].reduce((a, b) => a + b);
  }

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
    onDropItem: widget.onDropItem,
  );

  /// Le misure del ripiano (o della mensola) evidenziato, cioè scelto:
  /// larghezza e altezza libera; per una mensola senza niente sopra solo la
  /// larghezza. Null se non ce n'è uno evidenziato.
  String? _highlightedShelfMeasures(AppLocalizations t) {
    final shelf = widget.library.location(widget.highlightShelfId);
    if (shelf == null || shelf.parentId != widget.bookcase.id) return null;
    final spec = widget.library.shelfSpec(shelf);
    if (spec == null) return null;
    final side = widget.bookcase.sides?.where((s) => s.shelves.contains(spec)).firstOrNull;
    return side != null && side.openAbove(spec)
        ? t.shelfMeasuresWidth(shelf.label, t.cm(spec.widthCm))
        : t.shelfMeasures(shelf.label, t.cm(spec.widthCm), t.cm(spec.heightCm));
  }

  @override
  Widget build(BuildContext context) {
    final sides = widget.bookcase.sides ?? const <BookcaseSide>[];
    if (sides.isEmpty) return const SizedBox.shrink();
    final drawing = FurnitureDrawing.of(widget.bookcase, empty: widget.empty);
    final corner = _corner && widget.cornerView && sides.length > 1;
    final angles = _angles(sides.length);
    // Larghezza del disegno: lati affiancati, oppure di sbieco nella vista d'angolo.
    final w = drawing != null
        ? drawing.widthCm
        : corner
        ? [for (final (i, side) in sides.indexed) side.widthCm * math.cos(angles[i]) * 1.3].reduce((a, b) => a + b)
        : sides.fold(0.0, (a, s) => a + s.widthCm) + (sides.length - 1) * _cornerGapCm;
    final tallest = drawing?.heightCm ?? sides.map((s) => s.heightCm).reduce((a, b) => a > b ? a : b);
    final h = tallest * (corner ? 1.2 : 1);
    final count = sides.fold(0, (n, s) => n + s.shelves.length);
    final muted = Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant);
    final t = context.l10n;

    return LayoutBuilder(
      builder: (context, constraints) {
        final s = [constraints.maxWidth / w, widget.scale ?? widget.maxHeight / h].reduce((a, b) => a < b ? a : b);
        final children = <Widget>[];
        for (final (i, side) in sides.indexed) {
          if (corner) {
            final angle = angles[i];
            // Il lato ruota attorno allo spigolo che tocca il lato vicino.
            final pivotX = i == 0 ? 1.0 : (i == sides.length - 1 ? -1.0 : 0.0);
            // Tutti i lati poggiano sullo stesso pavimento, anche se sono alti in
            // modo diverso, e si guardano dalla stessa altezza (a metà del lato più
            // alto), così le linee del pavimento si incontrano nell'angolo.
            final eyeY = 1 - tallest / side.heightCm;
            children.add(
              SizedBox(
                width: side.widthCm * math.cos(angle) * 1.3 * s,
                height: h * s,
                child: Padding(
                  // Spazio sotto il pavimento per lo spigolo esterno, che in
                  // prospettiva viene avanti e si allunga.
                  padding: EdgeInsets.only(bottom: (h - tallest) / 2 * s),
                  child: OverflowBox(
                    minWidth: 0,
                    minHeight: 0,
                    maxWidth: side.widthCm * s,
                    maxHeight: side.heightCm * s,
                    alignment: Alignment(pivotX, 1),
                    child: Transform(
                      alignment: Alignment(pivotX, eyeY),
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.25 / (side.widthCm * s))
                        ..rotateY(angle),
                      child: _side(side, s),
                    ),
                  ),
                ),
              ),
            );
          } else {
            if (i > 0) {
              children.add(
                SizedBox(
                  width: _cornerGapCm * s,
                  height: sides.map((s) => s.heightCm).reduce((a, b) => a > b ? a : b) * s,
                  child: CustomPaint(painter: _CornerPainter(color: Theme.of(context).colorScheme.outline)),
                ),
              );
            }
            children.add(
              drawing == null
                  ? _side(side, s)
                  : _FurnitureView(
                      library: widget.library,
                      bookcase: widget.bookcase,
                      drawing: drawing,
                      scale: s,
                      highlightItemId: widget.highlightItemId,
                      highlightShelfId: widget.highlightShelfId,
                      highlightShelfKey: widget.highlightShelfKey,
                      onShelfTap: widget.onShelfTap,
                      onItemTap: widget.onItemTap,
                      onDropItem: widget.onDropItem,
                    ),
            );
          }
        }
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Semantics(
              label:
                  '${widget.bookcase.label}: ${sides.length > 1 ? '${t.cornerSides(sides.length)}, ' : ''}'
                  '${drawing == null ? t.shelvesCount(count) : t.partsCount(count)}',
              child: ClipRect(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: corner ? CrossAxisAlignment.center : CrossAxisAlignment.end,
                  children: children,
                ),
              ),
            ),
            if (widget.details) ...[
              const SizedBox(height: 6),
              if (_highlightedShelfMeasures(t) case final measures?)
                Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.straighten, size: 18, color: Theme.of(context).colorScheme.primary),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          measures,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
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
            ],
          ],
        );
      },
    );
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
    this.onDropItem,
  });

  final Library library;
  final Location bookcase;
  final BookcaseSide side;
  final double scale;
  final int? highlightItemId, highlightShelfId, highlightShelfKey;
  final ValueChanged<Location>? onShelfTap;
  final ValueChanged<Item>? onItemTap;
  final DropItemCallback? onDropItem;

  @override
  Widget build(BuildContext context) {
    final s = scale, H = side.heightCm;
    final paint = BookcasePaint.of(bookcase.colors);
    return Container(
      width: side.widthCm * s,
      height: H * s,
      decoration: BoxDecoration(
        // Il mobile, oppure il muro dietro le mensole.
        color: side.framed ? paint.frame : paint.wall,
        borderRadius: BorderRadius.circular(side.framed ? 3 : 0),
        boxShadow: side.framed
            ? const [BoxShadow(color: Color(0x40000000), blurRadius: 10, offset: Offset(0, 4))]
            : null,
      ),
      // Un mobile chiaro (bianco, betulla...) ha un filo più scuro intorno,
      // così non si confonde con lo sfondo della pagina.
      foregroundDecoration: side.framed && paint.frame.computeLuminance() > 0.5
          ? BoxDecoration(
              borderRadius: BorderRadius.circular(3),
              border: Border.all(color: Color.lerp(paint.frame, Colors.black, 0.3)!),
            )
          : null,
      child: ClipRect(
        child: Stack(
          children: [
            for (final spec in side.shelves) ...[
              if (!side.framed)
                // La mensola: una tavola di legno sotto i volumi.
                Positioned(
                  left: spec.xCm * s,
                  top: (H - spec.yCm) * s,
                  width: spec.widthCm * s,
                  height: bookcasePlankCm * s < 3 ? 3 : bookcasePlankCm * s,
                  child: Container(
                    decoration: BoxDecoration(
                      color: paint.wallShelves,
                      boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 3, offset: Offset(0, 2))],
                    ),
                  ),
                )
              else if (spec.yCm > bookcaseFrameCm + 0.5)
                // Il ripiano: la tavola sotto i volumi (quello più in basso
                // poggia sullo zoccolo, che è della struttura).
                Positioned(
                  left: spec.xCm * s,
                  top: (H - spec.yCm) * s,
                  width: spec.widthCm * s,
                  height: bookcasePlankCm * s,
                  child: ColoredBox(color: paint.shelves),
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
                  backPanel: side.framed ? paint.backGradient : null,
                  highlightItemId: highlightItemId,
                  highlightShelfId: highlightShelfId,
                  highlighted: spec.key == highlightShelfKey,
                  onShelfTap: onShelfTap,
                  onItemTap: onItemTap,
                  onDropItem: onDropItem,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Un mobile con la sua forma: dietro la struttura, in mezzo i posti con i
/// volumi, davanti i piani, i vetri e i montanti.
class _FurnitureView extends StatelessWidget {
  const _FurnitureView({
    required this.library,
    required this.bookcase,
    required this.drawing,
    required this.scale,
    this.highlightItemId,
    this.highlightShelfId,
    this.highlightShelfKey,
    this.onShelfTap,
    this.onItemTap,
    this.onDropItem,
  });

  final Library library;
  final Location bookcase;
  final FurnitureDrawing drawing;
  final double scale;
  final int? highlightItemId, highlightShelfId, highlightShelfKey;
  final ValueChanged<Location>? onShelfTap;
  final ValueChanged<Item>? onItemTap;
  final DropItemCallback? onDropItem;

  @override
  Widget build(BuildContext context) {
    final s = scale, h = drawing.heightCm;
    return SizedBox(
      width: drawing.widthCm * s,
      height: h * s,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(child: CustomPaint(painter: drawing.behind(s))),
          for (final spec in drawing.side.shelves)
            if (drawing.boxOf(spec) case final box)
              Positioned(
                left: box.x * s,
                top: (h - box.y - box.height) * s,
                width: box.width * s,
                height: box.height * s,
                child: _Compartment(
                  library: library,
                  shelf: bookcase.id == null ? null : library.shelfByKey(bookcase.id!, spec.key),
                  widthCm: box.width,
                  heightCm: box.height,
                  floorCm: box.floor,
                  scale: s,
                  backPanel: drawing.hasBack(spec) ? drawing.colors.backGradient : null,
                  front: (filled) => drawing.frontOf(spec, s, filled: filled),
                  facing: drawing.partOf(spec) == FurniturePart.pocket,
                  highlightItemId: highlightItemId,
                  highlightShelfId: highlightShelfId,
                  highlighted: spec.key == highlightShelfKey,
                  onShelfTap: onShelfTap,
                  onItemTap: onItemTap,
                  onDropItem: onDropItem,
                ),
              ),
          Positioned.fill(
            child: IgnorePointer(child: CustomPaint(painter: drawing.inFront(s))),
          ),
        ],
      ),
    );
  }
}

class _Compartment extends StatefulWidget {
  const _Compartment({
    required this.library,
    required this.shelf,
    required this.widthCm,
    required this.heightCm,
    required this.scale,
    this.floorCm = 0,
    this.backPanel,
    this.front,
    this.facing = false,
    this.highlighted = false,
    this.highlightItemId,
    this.highlightShelfId,
    this.onShelfTap,
    this.onItemTap,
    this.onDropItem,
  });

  final Library library;
  final Location? shelf;
  final double widthCm, heightCm, scale;

  /// Quanto sopra il fondo del riquadro poggiano i volumi.
  final double floorCm;

  /// I colori del fondo (libreria, dall'alto in basso), oppure null:
  /// trasparente (mensola a parete, si vede il muro).
  final List<Color>? backPanel;

  /// Quello che copre i volumi in basso: il frontale di un cassetto, la cassa
  /// di un baule, il davanti di una tasca. Riceve true se ci sono dei volumi.
  final CustomPainter? Function(bool filled)? front;

  /// True: i volumi si vedono di fronte, con la copertina (portariviste).
  final bool facing;
  final bool highlighted;
  final int? highlightItemId, highlightShelfId;
  final ValueChanged<Location>? onShelfTap;
  final ValueChanged<Item>? onItemTap;
  final DropItemCallback? onDropItem;

  @override
  State<_Compartment> createState() => _CompartmentState();
}

class _CompartmentState extends State<_Compartment> {
  /// Mentre un libro trascinato passa sopra il ripiano: dove cadrebbe (da 0).
  int? _slot;

  Library get library => widget.library;
  Location? get shelf => widget.shelf;
  double get scale => widget.scale;

  /// I dorsi che si vedono, la loro larghezza in punti e da dove parte la fila.
  ({List<Item> fitting, List<double> widths, int hidden, double usedCm, double left}) _layout() {
    final items = shelf == null ? const <Item>[] : library.itemsAt(shelf!.id!);
    if (widget.facing) return _facingLayout(items);
    // Mette i dorsi finché ci stanno; quelli che avanzano diventano "+N".
    // Su un ripiano pieno invece li allarga o li stringe finché lo riempiono.
    final fit = fitShelf(items, widget.widthCm, full: shelf?.full ?? false, factor: library.thicknessFactor);
    // Arrotondate per difetto: sommando i decimali, un ripiano pieno non deve
    // superare la sua larghezza nemmeno di un soffio.
    final widths = [for (final w in fit.widthsCm) (w * scale * 100).floorToDouble() / 100];
    final room = (widget.widthCm - 2 * shelfSideGapCm) * scale;
    final used = widths.fold(0.0, (a, w) => a + w);
    final free = math.max(0.0, room - used);
    final left =
        shelfSideGapCm * scale +
        switch (shelf?.align ?? ShelfAlign.left) {
          ShelfAlign.left => 0.0,
          ShelfAlign.center => free / 2,
          ShelfAlign.right => free,
        };
    return (
      fitting: items.take(widths.length).toList(),
      widths: widths,
      hidden: fit.hidden,
      usedCm: fit.usedCm,
      left: left,
    );
  }

  double _heightCm(Item item) => math.min(spineHeightCm(item), widget.heightCm - widget.floorCm - 0.5);

  /// Larghezza della copertina di un volume visto di fronte.
  double _coverCm(Item item) => math.min(_heightCm(item) * (item.isMagazine ? 0.76 : 0.68), widget.widthCm - 1);

  /// I volumi di un portariviste: di fronte e, se sono tanti, uno sull'altro
  /// come un ventaglio, così ci stanno sempre tutti. [widths] è quanto se ne
  /// vede di ognuno.
  ({List<Item> fitting, List<double> widths, int hidden, double usedCm, double left}) _facingLayout(List<Item> items) {
    if (items.isEmpty) return (fitting: items, widths: const [], hidden: 0, usedCm: 0, left: 0);
    final room = widget.widthCm - 1;
    final covers = [for (final i in items) _coverCm(i)];
    final total = covers.fold(0.0, (a, w) => a + w + 0.6) - 0.6;
    final last = covers.last;
    // Di ogni volume tranne l'ultimo si vede la stessa parte della sua larghezza.
    final before = total - last;
    final k = total <= room || before <= 0 ? 1.0 : math.max(0.0, room - last) / before;
    final widths = [
      for (final (i, w) in covers.indexed) (i == covers.length - 1 ? w : (w + 0.6) * k) * scale,
    ];
    final used = widths.fold(0.0, (a, w) => a + w);
    return (
      fitting: items,
      widths: widths,
      hidden: 0,
      usedCm: used / scale,
      left: math.max(0.5 * scale, (widget.widthCm * scale - used) / 2),
    );
  }

  /// Il punto tra i dorsi più vicino a [global], contando da sinistra.
  int _slotAt(Offset global) {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null) return 0;
    final x = box.globalToLocal(global).dx;
    final l = _layout();
    var left = l.left;
    for (final (i, w) in l.widths.indexed) {
      if (x < left + w / 2) return i;
      left += w;
    }
    return l.widths.length;
  }

  @override
  Widget build(BuildContext context) {
    final items = shelf == null ? const <Item>[] : library.itemsAt(shelf!.id!);
    final shelfHighlighted = widget.highlighted || (shelf != null && shelf!.id == widget.highlightShelfId);
    final dim = widget.highlightItemId != null || (widget.highlightShelfId != null && !shelfHighlighted);
    final l = _layout();
    final fill = (l.usedCm + 2 * shelfSideGapCm) / widget.widthCm;
    final align = shelf?.align ?? ShelfAlign.left;
    final drop = widget.onDropItem;
    final hovered = _slot != null;
    final front = widget.front?.call(items.isNotEmpty);

    Widget volume(int n, Item item) => _Spine(
      item: item,
      width: widget.facing ? _coverCm(item) * scale : l.widths[n],
      height: _heightCm(item) * scale,
      cover: widget.facing ? library : null,
      highlighted: item.id == widget.highlightItemId,
      dimmed: dim && item.id != widget.highlightItemId && !shelfHighlighted,
      onTap: widget.onItemTap,
      draggable: drop != null,
      thicknessFactor: library.thicknessFactor,
    );

    /// Le copertine una sull'altra; quella cercata davanti a tutte.
    Widget fan() {
      var x = 0.0;
      final at = <(int, Item, double)>[];
      for (final (n, item) in l.fitting.indexed) {
        at.add((n, item, x));
        x += l.widths[n];
      }
      final (behind, sought) = (
        at.where((v) => v.$2.id != widget.highlightItemId),
        at.where((v) => v.$2.id == widget.highlightItemId),
      );
      return Stack(
        clipBehavior: Clip.none,
        children: [
          for (final (n, item, dx) in [...behind, ...sought]) Positioned(left: dx, bottom: 0, child: volume(n, item)),
        ],
      );
    }

    Widget compartment = Container(
      decoration: BoxDecoration(
        // Il fondo della libreria, più chiaro del legno della struttura.
        gradient: widget.backPanel == null
            ? null
            : LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: widget.backPanel!),
      ),
      // Il bordo del ripiano evidenziato si disegna sopra i libri, senza
      // togliere loro spazio: un ripiano pieno resta pieno.
      foregroundDecoration: shelfHighlighted || hovered
          ? BoxDecoration(
              border: Border.all(color: Palette.highlight, width: hovered ? 2 : 3),
            )
          : null,
      child: ClipRect(
        clipper: front == null ? null : const _KeepSides(),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            if (widget.facing)
              Positioned(left: l.left, right: 0, top: 0, bottom: widget.floorCm * scale, child: fan())
            else
              Positioned(
                left: l.left,
                bottom: widget.floorCm * scale,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [for (final (n, item) in l.fitting.indexed) volume(n, item)],
                ),
              ),
            if (front != null)
              Positioned.fill(
                child: IgnorePointer(child: CustomPaint(painter: front)),
              ),
            if (l.hidden > 0)
              Positioned(
                right: align == ShelfAlign.right ? null : 2,
                left: align == ShelfAlign.right ? 2 : null,
                top: 2,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                  decoration: BoxDecoration(color: Palette.paperLight, borderRadius: BorderRadius.circular(6)),
                  child: Text('+${l.hidden}', style: const TextStyle(fontSize: 10, color: Palette.ink)),
                ),
              ),
            // Dove cadrebbe il libro che si sta trascinando.
            if (hovered)
              Positioned(
                left: l.left + l.widths.take(_slot!).fold(0.0, (a, w) => a + w) - 1.5,
                top: 0,
                bottom: 0,
                width: 3,
                child: const IgnorePointer(child: ColoredBox(color: Palette.highlight)),
              ),
          ],
        ),
      ),
    );
    if (drop != null && shelf != null) {
      final drawn = compartment;
      compartment = DragTarget<Item>(
        onMove: (details) {
          final slot = _slotAt(details.offset);
          if (slot != _slot) setState(() => _slot = slot);
        },
        onLeave: (_) => setState(() => _slot = null),
        onAcceptWithDetails: (details) {
          final slot = _slotAt(details.offset);
          setState(() => _slot = null);
          drop(details.data, shelf!, slot);
        },
        builder: (context, _, _) => drawn,
      );
    }

    return Semantics(
      label: shelf == null
          ? null
          : '${shelf!.label}: ${context.l10n.volumes(items.length)}'
                '${items.isEmpty || widget.facing ? '' : ', ${context.l10n.shelfFull((fill * 100).round())}'}',
      button: widget.onShelfTap != null && shelf != null,
      child: MouseRegion(
        // Col mouse si vede che il ripiano si può aprire.
        cursor: widget.onShelfTap == null || shelf == null ? MouseCursor.defer : SystemMouseCursors.click,
        child: GestureDetector(
          onTap: widget.onShelfTap == null || shelf == null ? null : () => widget.onShelfTap!(shelf!),
          child: compartment,
        ),
      ),
    );
  }
}

/// Taglia sopra e sotto ma lascia sporgere un poco ai lati: il frontale di un
/// cassetto aperto è appena più largo del cassetto.
class _KeepSides extends CustomClipper<Rect> {
  const _KeepSides();

  @override
  Rect getClip(Size size) => Rect.fromLTRB(-size.width, 0, size.width * 2, size.height * 1.5);

  @override
  bool shouldReclip(_KeepSides old) => false;
}

class _Spine extends StatelessWidget {
  const _Spine({
    required this.item,
    required this.width,
    required this.height,
    required this.highlighted,
    required this.dimmed,
    this.cover,
    this.onTap,
    this.draggable = false,
    this.thicknessFactor = 1,
  });

  final Item item;
  final double width, height;
  final bool highlighted, dimmed;

  /// Se c'è, il volume si vede di fronte, con la copertina presa da qui.
  final Library? cover;
  final ValueChanged<Item>? onTap;

  /// Se si può prendere e portare su un altro ripiano.
  final bool draggable;
  final double thicknessFactor;

  /// La copertina, con un filo scuro intorno che la stacca da quelle accanto.
  Widget _facing(Library library) => Container(
    width: width,
    height: height,
    foregroundDecoration: BoxDecoration(
      borderRadius: BorderRadius.circular(width < 40 ? 1 : 3),
      border: highlighted
          ? Border.all(color: Palette.highlight, width: 2.5)
          : Border.all(color: Colors.black.withValues(alpha: 0.35), width: 0.6),
    ),
    child: ItemCover(library: library, item: item, width: width, height: height, titleOnTop: true),
  );

  @override
  Widget build(BuildContext context) {
    final color = spineColorOf(item);
    Widget spine = cover != null ? _facing(cover!) : Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        border: Border(right: BorderSide(color: Colors.black.withValues(alpha: 0.25), width: 0.5)),
        boxShadow: highlighted ? const [BoxShadow(color: Palette.highlight, blurRadius: 8)] : null,
      ),
      // Sopra il dorso, senza allargarlo: il ripiano non cambia.
      foregroundDecoration: highlighted
          ? BoxDecoration(border: Border.all(color: Palette.highlight, width: 2.5))
          : null,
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
    spine = Opacity(opacity: dimmed ? 0.55 : 1, child: spine);
    if (draggable) {
      spine = HybridDraggable<Item>(
        data: item,
        feedback: DraggedSpine(item: item, thicknessFactor: thicknessFactor),
        childWhenDragging: Opacity(opacity: 0.25, child: spine),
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
          // Col dito la pressione lunga serve per prendere il libro, non per il titolo.
          triggerMode: draggable ? TooltipTriggerMode.manual : null,
          child: spine,
        ),
      ),
    );
  }
}
