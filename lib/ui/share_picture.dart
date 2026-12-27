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
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../models/book_size.dart';
import '../models/item.dart';
import 'brand.dart';
import 'spine_style.dart';
import 'theme.dart';

/// Che cosa si vede nell'immagine: i dorsi su uno scaffale o le copertine.
enum PictureStyle { shelves, covers }

/// Le forme dell'immagine, in pixel.
enum PictureShape {
  /// Per messaggi e post.
  portrait(1080, 1350),

  /// A tutto schermo, per lo stato e le storie.
  story(1080, 1920),

  /// La prima pagina del catalogo (un foglio A4).
  sheet(1240, 1754);

  const PictureShape(this.width, this.height);
  final int width, height;

  Size get size => Size(width.toDouble(), height.toDouble());
}

/// Quanto si allargano i dorsi rispetto al vero, perché i titoli si leggano.
const _stretch = 1.6;

/// Lo spessore di un'asse e lo spazio libero sopra il libro più alto, su un
/// ripiano alto [shelf].
double _board(double shelf) => math.min(16, shelf * 0.09);
double _head(double shelf) => math.min(14, shelf * 0.08);

/// Come stanno i dorsi sui ripiani dell'immagine.
class ShelvesLayout {
  ShelvesLayout(this.rows, this.cm, this.shelfHeight, this.hidden);

  /// I libri di ogni ripiano, dall'alto, con la larghezza del dorso.
  final List<List<(Item, double)>> rows;

  /// Quanti pixel vale un centimetro di altezza.
  final double cm;
  final double shelfHeight;

  /// I libri che non ci stanno.
  final int hidden;
}

/// Dispone [items] su ripiani larghi [width], in tutto alti [height]: il
/// minor numero di ripiani che li contiene tutti, così i dorsi restano grandi.
/// Pochi libri si dividono in parti uguali; se sono troppi, gli ultimi restano
/// fuori.
ShelvesLayout layoutShelves(List<Item> items, double width, double height) {
  // Un volume fuori misura non deve rimpicciolire tutti gli altri.
  final tallest = items.map(spineHeightCm).fold(24.0, math.max).clamp(24.0, 32.0);
  final fewest = math.max(1, (height / 520).round()), most = math.max(fewest, (height / 112).floor());
  for (var count = fewest; ; count++) {
    final shelf = height / count;
    final cm = (shelf - _board(shelf) - _head(shelf)) / tallest;
    final widths = [for (final i in items) (spineThicknessCm(i) * cm * _stretch).clamp(12.0, width / 6)];
    final total = widths.fold(0.0, (a, w) => a + w);
    // Divisi in parti uguali, con un po' di margine perché l'ultimo di ogni
    // ripiano può sporgere.
    final share = total / count + widths.fold(0.0, math.max) / 2;
    final limit = count == most ? width : math.min(width, share);
    final rows = <List<(Item, double)>>[[]];
    var used = 0.0, placed = 0;
    for (final (n, item) in items.indexed) {
      if (used + widths[n] > limit && rows.last.isNotEmpty) {
        if (rows.length == count) break;
        rows.add([]);
        used = 0;
      }
      rows.last.add((item, widths[n]));
      used += widths[n];
      placed++;
    }
    if (placed == items.length || count == most) {
      while (rows.length < count) {
        rows.add([]);
      }
      return ShelvesLayout(rows, cm, shelf, items.length - placed);
    }
  }
}

/// Le copertine in griglia: quante per riga, quanto larghe, quante righe.
typedef CoversLayout = ({int columns, int rows, double width, int shown});

const _coverRatio = 1.5, _coverGap = 0.09;

/// La griglia con le copertine più grandi possibili che contiene [count]
/// libri, o quanti ce ne stanno senza farle troppo piccole.
CoversLayout layoutCovers(int count, double width, double height) {
  const least = 74.0;
  CoversLayout? best;
  final most = math.max(1, ((width / least + _coverGap) / (1 + _coverGap)).floor());
  for (var columns = 1; columns <= most; columns++) {
    final rows = math.max(1, (count / columns).ceil());
    final w = math.min(
      width / (columns + (columns - 1) * _coverGap),
      height / (rows * _coverRatio + (rows - 1) * _coverGap),
    );
    if (w >= least && (best == null || w > best.width)) best = (columns: columns, rows: rows, width: w, shown: count);
  }
  if (best != null) return best;
  final w = width / (most + (most - 1) * _coverGap);
  final rows = math.max(1, ((height + w * _coverGap) / (w * (_coverRatio + _coverGap))).floor());
  return (columns: most, rows: rows, width: w, shown: math.min(count, rows * most));
}

/// Un'immagine da condividere: i libri scelti, il titolo e il marchio.
class SharePicture {
  const SharePicture({
    required this.items,
    required this.style,
    required this.shape,
    required this.title,
    required this.subtitle,
    this.covers = const {},
    this.mark,
  });

  final List<Item> items;
  final PictureStyle style;
  final PictureShape shape;
  final String title, subtitle;

  /// Le copertine già lette, per id del volume.
  final Map<int, ui.Image> covers;

  /// Il marchio di Katáloga.
  final ui.Image? mark;

  double get _k => shape.width / 1080;
  double get _margin => 60 * _k;

  /// Dove stanno i libri, sotto il titolo e sopra il marchio.
  Rect get _area => Rect.fromLTRB(
    _margin,
    (shape == PictureShape.story ? 290 : 218) * _k,
    shape.width - _margin,
    shape.height - (shape == PictureShape.story ? 210 : 122) * _k,
  );

  Rect get _inside {
    final frame = 24 * _k;
    return Rect.fromLTRB(_area.left + frame, _area.top + frame, _area.right - frame, _area.bottom - 20 * _k);
  }

  /// Quanti libri non ci stanno.
  int get hidden => switch (style) {
    PictureStyle.shelves => layoutShelves(items, _inside.width - 16 * _k, _inside.height).hidden,
    PictureStyle.covers => items.length - layoutCovers(items.length, _area.width, _area.height).shown,
  };

  /// L'altezza a cui servono le copertine, in pixel.
  int get coverHeight =>
      (layoutCovers(math.max(1, items.length), _area.width, _area.height).width * _coverRatio).ceil();

  /// I libri che si vedono con la copertina.
  Iterable<Item> get shownCovers =>
      items.take(layoutCovers(items.length, _area.width, _area.height).shown).where((i) => i.hasCover);

  Future<ui.Image> render() async {
    final recorder = ui.PictureRecorder();
    paint(Canvas(recorder));
    final picture = recorder.endRecording();
    try {
      return await picture.toImage(shape.width, shape.height);
    } finally {
      picture.dispose();
    }
  }

  void paint(Canvas canvas) {
    final dark = style == PictureStyle.covers;
    final full = Offset.zero & shape.size;
    canvas.drawRect(
      full,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(0, full.height),
          dark
              ? const [Color(0xFF33655A), Color(0xFF1F4038)]
              : const [Palette.paperLight, Palette.paperDeep],
        ),
    );
    _titles(canvas, dark);
    if (dark) {
      _covers(canvas);
    } else {
      _bookcase(canvas);
    }
    _logo(canvas, dark);
  }

  void _titles(Canvas canvas, bool dark) {
    final width = _area.width;
    final ink = dark ? Palette.paperLight : Palette.ink;
    var size = 68.0 * _k;
    TextPainter heading() => _text(title, size, ink, family: 'Literata', weight: FontWeight.w600, width: width);
    var head = heading();
    // Un titolo lungo si rimpicciolisce finché sta su una riga.
    while (head.didExceedMaxLines && size > 34 * _k) {
      head.dispose();
      size -= 4 * _k;
      head = heading();
    }
    final sub = subtitle.isEmpty
        ? null
        : _text(subtitle, 32 * _k, dark ? const Color(0xFFCFE0D9) : Palette.inkSoft, width: width);
    final tall = head.height + (sub == null ? 0 : sub.height + 6 * _k);
    final room = _area.top - (shape == PictureShape.story ? 90 * _k : 0);
    var y = (shape == PictureShape.story ? 90 * _k : 0) + (room - tall) / 2;
    head.paint(canvas, Offset((shape.width - head.width) / 2, y));
    y += head.height + 6 * _k;
    sub?.paint(canvas, Offset((shape.width - sub.width) / 2, y));
    head.dispose();
    sub?.dispose();
  }

  void _logo(Canvas canvas, bool dark) {
    final size = 46 * _k;
    TextPainter part(String s, Color c) => _text(s, size * 0.9, c, weight: FontWeight.w700);
    final first = part('Katá', dark ? Palette.nightGreen : Palette.green);
    final second = part('loga', dark ? const Color(0xFFE0B563) : brandGold);
    final markWidth = mark == null ? 0.0 : size * mark!.width / mark!.height;
    final gap = mark == null ? 0.0 : size * 0.32;
    final width = markWidth + gap + first.width + second.width;
    final bottom = shape == PictureShape.story ? shape.height - 210 * _k + 90 * _k : shape.height.toDouble();
    final middle = (_area.bottom + bottom) / 2 + 2 * _k;
    var x = (shape.width - width) / 2;
    if (mark case final mark?) {
      final box = Rect.fromLTWH(x, middle - size / 2, markWidth, size);
      if (dark) {
        // Sul verde il marchio si perde: sta su un tassello di carta.
        canvas.drawRRect(
          RRect.fromRectAndRadius(box.inflate(size * 0.14), Radius.circular(size * 0.25)),
          Paint()..color = Palette.paper,
        );
      }
      canvas.drawImageRect(
        mark,
        Rect.fromLTWH(0, 0, mark.width.toDouble(), mark.height.toDouble()),
        box,
        Paint()..filterQuality = FilterQuality.medium,
      );
      x += markWidth + gap;
    }
    first.paint(canvas, Offset(x, middle - first.height / 2));
    second.paint(canvas, Offset(x + first.width, middle - second.height / 2));
    first.dispose();
    second.dispose();
  }

  // ------------------------------------------------------------ Copertine

  void _covers(Canvas canvas) {
    final area = _area;
    final grid = layoutCovers(items.length, area.width, area.height);
    final w = grid.width, h = w * _coverRatio, gap = w * _coverGap;
    final tall = grid.rows * (h + gap) - gap;
    final top = area.top + (area.height - tall) / 2;
    final radius = Radius.circular(math.max(2, w * 0.025));
    for (var n = 0; n < grid.shown; n++) {
      final row = n ~/ grid.columns, column = n % grid.columns;
      // L'ultima riga, se non è piena, sta al centro.
      final inRow = math.min(grid.columns, grid.shown - row * grid.columns);
      final left = area.left + (area.width - inRow * (w + gap) + gap) / 2;
      final box = Rect.fromLTWH(left + column * (w + gap), top + row * (h + gap), w, h);
      final shape = RRect.fromRectAndRadius(box, radius);
      canvas.drawRRect(
        shape.shift(Offset(w * 0.02, w * 0.035)),
        Paint()
          ..color = const Color(0x66000000)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, w * 0.03),
      );
      canvas.save();
      canvas.clipRRect(shape);
      final item = items[n];
      if (covers[item.id] case final image?) {
        canvas.drawImageRect(image, _middle(image, box), box, Paint()..filterQuality = FilterQuality.medium);
      } else {
        _drawnCover(canvas, item, box);
      }
      canvas.restore();
    }
  }

  /// La parte centrale di [image] con le proporzioni di [box].
  static Rect _middle(ui.Image image, Rect box) {
    final size = applyBoxFit(BoxFit.cover, Size(image.width.toDouble(), image.height.toDouble()), box.size).source;
    return Rect.fromLTWH((image.width - size.width) / 2, (image.height - size.height) / 2, size.width, size.height);
  }

  /// Un libro senza copertina: il suo colore, il titolo e l'autore.
  void _drawnCover(Canvas canvas, Item item, Rect box) {
    final color = spineColorOf(item), ink = spineInkOn(color);
    canvas.drawRect(box, Paint()..color = color);
    canvas.drawRect(Rect.fromLTWH(box.left, box.top, box.width * 0.05, box.height), Paint()..color = const Color(0x26000000));
    final pad = box.width * 0.12;
    final inner = Rect.fromLTRB(box.left + pad, box.top + pad, box.right - pad * 0.8, box.bottom - pad);
    final author = item.authorsLabel.isEmpty
        ? null
        : _text(item.authorsLabel, box.width * 0.075, ink.withValues(alpha: 0.85), width: inner.width, lines: 2);
    final heading = _text(
      item.displayTitle,
      box.width * 0.125,
      ink,
      family: 'Literata',
      weight: FontWeight.w600,
      width: inner.width,
      lines: 6,
      height: 1.15,
    );
    heading.paint(canvas, inner.topLeft);
    author?.paint(canvas, Offset(inner.left, inner.bottom - author.height));
    heading.dispose();
    author?.dispose();
  }

  // ------------------------------------------------------------ Scaffale

  void _bookcase(Canvas canvas) {
    final k = _k, area = _area, inside = _inside;
    const wood = Color(0xFF7A4F2A), woodLight = Color(0xFF9A6A3E), woodDark = Color(0xFF55351A);
    final outer = RRect.fromRectAndRadius(area, Radius.circular(6 * k));
    canvas.drawRRect(
      outer.shift(Offset(0, 10 * k)),
      Paint()
        ..color = const Color(0x553C2814)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 14 * k),
    );
    canvas.drawRRect(
      outer,
      Paint()
        ..shader = ui.Gradient.linear(area.topLeft, area.bottomRight, const [woodLight, wood, woodDark], const [0, 0.5, 1]),
    );
    canvas.drawRect(
      inside,
      Paint()
        ..shader = ui.Gradient.linear(inside.topCenter, inside.bottomCenter, const [Color(0xFF6A4323), Color(0xFF5A3719)]),
    );
    final layout = layoutShelves(items, inside.width - 16 * k, inside.height);
    final thick = _board(layout.shelfHeight);
    for (final (n, row) in layout.rows.indexed) {
      final top = inside.top + n * layout.shelfHeight;
      final floor = top + layout.shelfHeight - thick * (n == layout.rows.length - 1 ? 0.25 : 1);
      // L'ombra dell'asse di sopra sul fondo.
      canvas.drawRect(
        Rect.fromLTWH(inside.left, top, inside.width, 26 * k),
        Paint()
          ..shader = ui.Gradient.linear(
            Offset(0, top),
            Offset(0, top + 26 * k),
            const [Color(0x66000000), Color(0x00000000)],
          ),
      );
      _row(canvas, row, layout, Rect.fromLTRB(inside.left + 8 * k, top, inside.right - 8 * k, floor), n);
      if (n < layout.rows.length - 1) {
        final board = Rect.fromLTRB(inside.left, floor, inside.right, floor + thick);
        canvas.drawRect(
          board,
          Paint()
            ..shader = ui.Gradient.linear(board.topCenter, board.bottomCenter, const [Color(0xFFB07C4B), wood]),
        );
      }
    }
  }

  void _row(Canvas canvas, List<(Item, double)> row, ShelvesLayout layout, Rect shelf, int n) {
    final used = row.fold(0.0, (a, b) => a + b.$2);
    final free = shelf.width - used;
    final tall = layout.shelfHeight - _board(layout.shelfHeight) - _head(layout.shelfHeight);
    // I ripiani dispari cominciano da destra, così lo scaffale ha più ritmo.
    final right = n.isOdd && free > tall * 0.5;
    var x = right ? shelf.right - used : shelf.left;
    for (final (item, width) in row) {
      final height = math.min(spineHeightCm(item) * layout.cm, tall);
      _spine(canvas, item, Rect.fromLTWH(x, shelf.bottom - height, width, height));
      x += width;
    }
    final gap = Rect.fromLTRB(
      right ? shelf.left : shelf.left + used,
      shelf.top,
      right ? shelf.right - used : shelf.right,
      shelf.bottom,
    );
    if (gap.width > tall * 0.55) _ornament(canvas, gap, tall, n, right);
  }

  void _spine(Canvas canvas, Item item, Rect box) {
    final color = spineColorOf(item), ink = spineInkOn(color);
    final gapped = Rect.fromLTRB(box.left + 0.6, box.top, box.right - 0.6, box.bottom);
    final top = Radius.circular(math.min(4 * _k, box.width * 0.18));
    final shape = RRect.fromRectAndCorners(gapped, topLeft: top, topRight: top);
    canvas.drawRRect(shape, Paint()..color = color);
    // Il dorso è un po' tondo: chiaro al centro, scuro ai lati.
    canvas.drawRRect(
      shape,
      Paint()
        ..shader = ui.Gradient.linear(
          gapped.topLeft,
          gapped.topRight,
          const [Color(0x40000000), Color(0x22FFFFFF), Color(0x00000000), Color(0x4D000000)],
          const [0, 0.3, 0.65, 1],
        ),
    );
    // Due filetti, su circa metà dei libri: sempre gli stessi.
    final style = item.displayTitle.codeUnits.fold(7, (a, c) => (a * 31 + c) & 0xFFFF) % 4;
    final inset = box.height * 0.055;
    if (style < 2 && box.width >= 16) {
      final line = Paint()
        ..color = ink.withValues(alpha: 0.55)
        ..strokeWidth = math.max(1, box.width * 0.045);
      for (final y in [box.top + inset, box.bottom - inset]) {
        canvas.drawLine(Offset(gapped.left, y), Offset(gapped.right, y), line);
        if (style == 0) {
          final second = y + (y < box.center.dy ? 1 : -1) * box.width * 0.16;
          canvas.drawLine(Offset(gapped.left, second), Offset(gapped.right, second), line);
        }
      }
    }
    final room = box.height - 2 * (inset + box.width * 0.34);
    final size = (box.width * 0.52).clamp(8.5, 30 * _k);
    final serif = style.isOdd;
    TextPainter title(double size) => _text(
      item.displayTitle,
      size,
      ink,
      family: serif ? 'Literata' : 'SourceSans3',
      weight: FontWeight.w600,
      width: room,
    );
    // Un titolo lungo si scrive più piccolo, prima di tagliarlo.
    var heading = title(size);
    for (var small = size * 0.88; heading.didExceedMaxLines && small > size * 0.55; small *= 0.88) {
      heading.dispose();
      heading = title(small);
    }
    final author = item.authors.isEmpty
        ? null
        : _text(item.authors.first, size * 0.74, ink.withValues(alpha: 0.85), width: room);
    canvas.save();
    // Dal basso verso l'alto, come sui dorsi italiani e nell'app.
    canvas.translate(box.center.dx, box.bottom - (box.height - room) / 2);
    canvas.rotate(-math.pi / 2);
    final both = author != null && heading.width + author.width + size * 1.4 <= room;
    heading.paint(canvas, Offset(both ? 0 : (room - heading.width) / 2, -heading.height / 2));
    if (both) author.paint(canvas, Offset(room - author.width, -author.height / 2));
    canvas.restore();
    heading.dispose();
    author?.dispose();
  }

  // ------------------------------------------------- Oggetti sui ripiani

  /// Riempie lo spazio libero di un ripiano con un oggetto disegnato.
  void _ornament(Canvas canvas, Rect gap, double tall, int n, bool right) {
    final size = math.min(tall * 0.72, 250 * _k);
    // Verso il centro dello spazio libero, ma vicino ai libri.
    final center = gap.width > size * 3
        ? (right ? gap.right - size * 1.2 : gap.left + size * 1.2)
        : gap.center.dx;
    final base = Offset(center, gap.bottom);
    switch (n % 3) {
      case 0:
        _plant(canvas, base, size);
      case 1:
        _cat(canvas, base, size);
      default:
        _globe(canvas, base, size);
    }
  }

  void _plant(Canvas canvas, Offset base, double size) {
    const leaf = Color(0xFF5E8F62), leafDark = Color(0xFF3F6F4C);
    final pot = size * 0.36, mouth = base.dy - pot;
    for (final (n, (angle, long)) in const [
      (-1.05, 0.52),
      (1.02, 0.54),
      (-0.62, 0.64),
      (0.58, 0.62),
      (-0.22, 0.68),
      (0.2, 0.66),
    ].indexed) {
      canvas.save();
      canvas.translate(base.dx, mouth + pot * 0.08);
      canvas.rotate(angle);
      final l = size * long, w = size * 0.13;
      canvas.drawPath(
        Path()
          ..moveTo(0, 0)
          ..quadraticBezierTo(-w, -l * 0.55, 0, -l)
          ..quadraticBezierTo(w, -l * 0.55, 0, 0),
        Paint()..color = n.isEven ? leafDark : leaf,
      );
      canvas.drawLine(Offset.zero, Offset(0, -l * 0.9), Paint()..color = const Color(0x33FFFFFF)..strokeWidth = size * 0.008);
      canvas.restore();
    }
    final top = size * 0.21, bottom = size * 0.15;
    canvas.drawPath(
      Path()
        ..moveTo(base.dx - top, mouth)
        ..lineTo(base.dx + top, mouth)
        ..lineTo(base.dx + bottom, base.dy)
        ..lineTo(base.dx - bottom, base.dy)
        ..close(),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(base.dx - top, 0),
          Offset(base.dx + top, 0),
          const [Color(0xFFD98A5B), Color(0xFFB5623A)],
        ),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(base.dx - top * 1.12, mouth - size * 0.02, base.dx + top * 1.12, mouth + size * 0.065),
        Radius.circular(size * 0.015),
      ),
      Paint()..color = const Color(0xFFC97548),
    );
  }

  void _globe(Canvas canvas, Offset base, double size) {
    final r = size * 0.33;
    final center = Offset(base.dx, base.dy - size * 0.2 - r);
    final brass = Paint()
      ..color = const Color(0xFFC99A4B)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = size * 0.035;
    canvas.drawArc(Rect.fromCircle(center: center, radius: r * 1.17), -math.pi * 0.62, math.pi * 1.24, false, brass);
    canvas.drawLine(Offset(base.dx, center.dy + r * 1.17), Offset(base.dx, base.dy - size * 0.03), brass);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(base.dx - size * 0.2, base.dy - size * 0.05, base.dx + size * 0.2, base.dy),
        Radius.circular(size * 0.02),
      ),
      Paint()..color = const Color(0xFFC99A4B),
    );
    canvas.save();
    canvas.clipPath(Path()..addOval(Rect.fromCircle(center: center, radius: r)));
    canvas.drawPaint(Paint()..color = const Color(0xFF7FB0B4));
    final land = Paint()..color = const Color(0xFFD9C48F);
    canvas.drawPath(
      Path()
        ..addOval(Rect.fromCenter(center: center + Offset(-r * 0.45, -r * 0.35), width: r * 0.9, height: r * 0.7))
        ..addOval(Rect.fromCenter(center: center + Offset(-r * 0.2, r * 0.45), width: r * 0.5, height: r * 0.85))
        ..addOval(Rect.fromCenter(center: center + Offset(r * 0.65, -r * 0.1), width: r * 0.7, height: r * 1.05)),
      land,
    );
    canvas.drawPaint(
      Paint()
        ..shader = ui.Gradient.radial(
          center + Offset(-r * 0.35, -r * 0.4),
          r * 1.5,
          const [Color(0x33FFFFFF), Color(0x00FFFFFF), Color(0x55000000)],
          const [0, 0.45, 1],
        ),
    );
    canvas.restore();
  }

  /// Un gatto acciambellato che dorme.
  void _cat(Canvas canvas, Offset base, double size) {
    const fur = Color(0xFFE0A35C), stripe = Color(0xFFC27F3A);
    final w = size * 0.95, h = size * 0.46;
    final body = Rect.fromLTRB(base.dx - w / 2, base.dy - h, base.dx + w / 2, base.dy);
    final paint = Paint()..color = fur;
    canvas.drawPath(
      Path()
        ..moveTo(body.left + w * 0.1, body.bottom)
        ..cubicTo(body.left - w * 0.06, body.bottom - h * 0.75, body.left + w * 0.25, body.top, body.left + w * 0.55, body.top)
        ..cubicTo(body.right - w * 0.1, body.top, body.right + w * 0.04, body.bottom - h * 0.35, body.right - w * 0.06, body.bottom)
        ..close(),
      paint,
    );
    final line = Paint()
      ..color = stripe
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = size * 0.03;
    for (final dx in const [0.5, 0.62, 0.74]) {
      canvas.drawArc(
        Rect.fromLTWH(body.left + w * dx, body.top + h * (0.02 + (dx - 0.5) * 0.45), w * 0.14, h * 0.55),
        -math.pi * 0.75,
        math.pi * 0.6,
        false,
        line,
      );
    }
    // La testa, appoggiata a sinistra.
    final r = h * 0.36;
    final head = Offset(body.left + w * 0.2, body.bottom - r * 0.95);
    for (final side in const [-1.0, 1.0]) {
      canvas.drawPath(
        Path()
          ..moveTo(head.dx + side * r * 0.92, head.dy - r * 0.35)
          ..lineTo(head.dx + side * r * 0.72, head.dy - r * 1.35)
          ..lineTo(head.dx + side * r * 0.12, head.dy - r * 0.85)
          ..close(),
        Paint()..color = stripe,
      );
    }
    canvas.drawOval(Rect.fromCenter(center: head, width: r * 2.15, height: r * 1.8), paint);
    final face = Paint()
      ..color = const Color(0xFF5A3719)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = size * 0.012;
    for (final side in const [-1.0, 1.0]) {
      canvas.drawArc(
        Rect.fromCenter(center: head + Offset(side * r * 0.45, -r * 0.05), width: r * 0.42, height: r * 0.3),
        0.15,
        math.pi - 0.3,
        false,
        face,
      );
    }
    canvas.drawCircle(head + Offset(0, r * 0.25), r * 0.07, Paint()..color = const Color(0xFF5A3719));
    // La coda, davanti.
    canvas.drawPath(
      Path()
        ..moveTo(body.right - w * 0.09, body.bottom - size * 0.05)
        ..quadraticBezierTo(base.dx + w * 0.15, body.bottom - size * 0.02, base.dx - w * 0.02, body.bottom - size * 0.055),
      Paint()
        ..color = stripe
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = size * 0.075,
    );
  }
}

TextPainter _text(
  String text,
  double size,
  Color color, {
  String family = 'SourceSans3',
  FontWeight weight = FontWeight.w400,
  double width = double.infinity,
  int lines = 1,
  double? height,
}) => TextPainter(
  text: TextSpan(
    text: text,
    style: TextStyle(fontFamily: family, fontSize: size, fontWeight: weight, color: color, height: height),
  ),
  textDirection: TextDirection.ltr,
  maxLines: lines,
  ellipsis: '…',
)..layout(maxWidth: width);

/// L'immagine come file PNG.
Future<Uint8List> pngOf(ui.Image image) async {
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  return data!.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
}

/// Legge un'immagine portandola all'altezza [height]; null se non si legge.
Future<ui.Image?> decodeAt(Uint8List bytes, int height) async {
  try {
    final codec = await ui.instantiateImageCodec(bytes, targetHeight: height);
    try {
      return (await codec.getNextFrame()).image;
    } finally {
      codec.dispose();
    }
  } catch (_) {
    return null;
  }
}
