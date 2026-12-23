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

import '../models/furniture.dart';
import '../models/location.dart';
import 'bookcase_paint.dart';

/// Quanto sporge dalla parte dei cassetti che contengono dei volumi: il
/// frontale si abbassa e dietro si vedono i dorsi.
const _openDrawerFront = 0.56;

/// Quanto del davanti di una tasca copre le riviste.
const _pocketFront = 0.4;

/// Spessore del piano di scrivanie, comodini, credenze e cassettiere.
const _topCm = 2.4;

/// Dove si disegna un posto del mobile, in centimetri: da sinistra del
/// disegno e da terra. I volumi poggiano a [floor] dal fondo del riquadro.
typedef PartBox = ({double x, double y, double width, double height, double floor});

/// Il disegno di un mobile con la sua forma ([Location.shape]): quanto è
/// grande, dove stanno i suoi posti e come si dipinge, davanti e dietro ai
/// volumi. Tutto in centimetri, da sinistra e da terra.
class FurnitureDrawing {
  FurnitureDrawing(this.side, this.shape, this.colors, {this.empty = false});

  /// Null se [loc] si disegna come una libreria o delle mensole.
  static FurnitureDrawing? of(Location loc, {bool empty = false}) {
    final shape = loc.shape;
    return shape == null
        ? null
        : FurnitureDrawing(loc.sides!.single, shape, BookcasePaint.of(loc.colors), empty: empty);
  }

  final BookcaseSide side;
  final Furniture shape;
  final BookcasePaint colors;

  /// True: solo il mobile, senza lasciare sopra il piano lo spazio per i volumi.
  final bool empty;

  FurnitureType get type => shape.type;
  double get _w => side.widthCm;
  double get _h => side.heightCm;

  FurniturePart partOf(ShelfSpec spec) => shape.partOf(side, spec);

  Iterable<ShelfSpec> _parts(FurniturePart part) => side.shelves.where((s) => partOf(s) == part);

  // ------------------------------------------------------------- dimensioni

  /// Quanto si disegna oltre i fianchi: la cornice, o le ante aperte.
  late final double overhangCm = _doors.isEmpty ? 2 : _doors.map((d) => d.leaf).reduce(math.max) + 1;

  double get widthCm => _w + 2 * overhangCm;

  /// Con lo spazio per i volumi sopra il piano e per il coperchio di un baule.
  late final double heightCm = type == FurnitureType.chest
      ? _bodyCm + _lidCm
      : side.shelves.where((s) => !empty && side.onTop(s)).fold(_h, (m, s) => math.max(m, s.yCm + s.heightCm));

  /// Un baule: la cassa e il coperchio alzato dietro.
  double get _bodyCm => _h * 0.74;
  double get _lidCm => math.min(_w * 0.4, 36);

  /// Da che altezza parte il mobile: sotto ci sono i piedini o lo zoccolo.
  late final double _bodyBottom = () {
    final inside = side.shelves.where((s) => !side.onTop(s)).map((s) => s.yCm - bookcaseFrameCm);
    return inside.isEmpty ? 0.0 : math.max(0.0, inside.reduce(math.min));
  }();

  PartBox boxOf(ShelfSpec s) => switch (partOf(s)) {
        // Il piano si può toccare anche sul suo spessore, non solo sopra.
        FurniturePart.top => (
            x: s.xCm + overhangCm,
            y: s.yCm - _topCm,
            width: s.widthCm,
            height: s.heightCm + _topCm,
            floor: _topCm,
          ),
        // Di un baule si tocca tutto; i volumi spuntano dalla cassa.
        FurniturePart.inside => (
            x: s.xCm + overhangCm,
            y: 0,
            width: s.widthCm,
            height: heightCm - 2,
            floor: math.max(1, _bodyCm - 11),
          ),
        _ => (x: s.xCm + overhangCm, y: s.yCm, width: s.widthCm, height: s.heightCm, floor: 0),
      };

  /// Se dietro ai volumi si vede il fondo del mobile.
  bool hasBack(ShelfSpec s) => switch (partOf(s)) {
        FurniturePart.top || FurniturePart.inside || FurniturePart.pocket => false,
        _ => type != FurnitureType.shelving,
      };

  /// Le ante aperte, una per parte.
  late final List<({bool left, double bottom, double top, double leaf})> _doors = () {
    final shelves = _parts(FurniturePart.shelf);
    if (shelves.isEmpty || (type != FurnitureType.wardrobe && type != FurnitureType.sideboard)) {
      return const <({bool left, double bottom, double top, double leaf})>[];
    }
    final bottom = shelves.map((s) => s.yCm).reduce(math.min) - 0.6;
    final top = shelves.map((s) => s.yCm + s.heightCm).reduce(math.max) + 0.6;
    final columns = {for (final s in shelves) s.xCm.round()}.length;
    final door = columns == 1 ? _w / 2 : _w / columns;
    final leaf = (door * 0.26).clamp(4.0, 14.0);
    return [
      (left: true, bottom: bottom, top: top, leaf: leaf),
      (left: false, bottom: bottom, top: top, leaf: leaf),
    ];
  }();

  // ----------------------------------------------------------------- colori

  Color get _frame => colors.frame;
  bool get _light => _frame.computeLuminance() > 0.45;
  Color _shade(double k) => Color.lerp(_frame, Colors.black, k)!;

  /// Ante, frontali dei cassetti e piani: come la struttura, un po' più chiari.
  Color get _front => Color.lerp(_frame, Colors.white, _light ? 0.25 : 0.11)!;
  Color get _line => _shade(_light ? 0.28 : 0.42);
  Color get _metal => _light ? const Color(0xFF77716A) : const Color(0xFFD9B46A);

  // ---------------------------------------------------------------- pittura

  /// Prepara [canvas] per disegnare in centimetri, da sinistra e da terra.
  void _inCm(Canvas canvas, Size size, double scale, void Function(_Pen) draw) {
    canvas
      ..save()
      ..translate(0, size.height)
      ..scale(scale, -scale);
    draw(_Pen(canvas, scale));
    canvas.restore();
  }

  void paintBehind(Canvas canvas, Size size, double scale) => _inCm(canvas, size, scale, (pen) {
        canvas.translate(overhangCm, 0);
        // Un'ombra appena accennata sul pavimento.
        pen.canvas.drawOval(
          Rect.fromLTRB(1, -1.2, _w - 1, 2.2),
          Paint()
            ..color = const Color(0x33000000)
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, 1.2 * scale),
        );
        switch (type) {
          case FurnitureType.shelving:
            _shelvingBehind(pen);
          case FurnitureType.desk:
            _deskBehind(pen);
          case FurnitureType.chest:
            _chestBehind(pen);
          case FurnitureType.magazineRack:
            _rackBehind(pen);
          default:
            _cabinetBehind(pen);
        }
      });

  void paintInFront(Canvas canvas, Size size, double scale) => _inCm(canvas, size, scale, (pen) {
        canvas.translate(overhangCm, 0);
        switch (type) {
          case FurnitureType.shelving:
            _shelvingInFront(pen);
          case FurnitureType.cabinet:
            _glassDoors(pen);
          default:
            if (type.hasTop) _tableTop(pen);
        }
      });

  /// La parte che copre i volumi del posto [spec]: il frontale di un cassetto
  /// (aperto se [filled]), la cassa di un baule, il davanti di una tasca.
  /// Null se non c'è niente davanti.
  CustomPainter? frontOf(ShelfSpec spec, double scale, {required bool filled}) {
    final box = boxOf(spec);
    final void Function(_Pen)? draw = switch (partOf(spec)) {
      FurniturePart.drawer => (pen) => _drawerFront(pen, box.width, box.height, filled),
      FurniturePart.inside => (pen) {
          pen.canvas.translate(-spec.xCm, 0);
          _chestFront(pen);
        },
      FurniturePart.pocket => (pen) => _pocketPanel(pen, box.width, box.height),
      _ => null,
    };
    if (draw == null) return null;
    return FurniturePainter((canvas, size) => _inCm(canvas, size, scale, draw), key: (_key, spec.key, filled, scale));
  }

  CustomPainter behind(double scale) => FurniturePainter((c, s) => paintBehind(c, s, scale), key: (_key, 0, scale));
  CustomPainter inFront(double scale) => FurniturePainter((c, s) => paintInFront(c, s, scale), key: (_key, 1, scale));

  /// Tutto quello da cui dipende il disegno: se cambia, si ridipinge.
  late final String _key = [
    type.name,
    _w,
    _h,
    for (final s in side.shelves) ...[s.key, s.xCm, s.yCm, s.widthCm, s.heightCm, shape.drawers.contains(s.key)],
    colors.frame.toARGB32(),
    colors.shelves.toARGB32(),
    colors.back.toARGB32(),
  ].join(' ');

  // ------------------------------------------ armadi, credenze, cassettiere

  void _cabinetBehind(_Pen pen) {
    final bottom = _bodyBottom;
    if (bottom > 0.5) {
      switch (type) {
        case FurnitureType.wardrobe:
          pen.fill(Rect.fromLTRB(2, 0, _w - 2, bottom + 0.5), _shade(0.35));
        case FurnitureType.nightstand || FurnitureType.sideboard:
          // Gambe affusolate, appena inclinate.
          for (final m in [1.0, -1.0]) {
            final x = m > 0 ? 0.0 : _w;
            pen.polygon([
              Offset(x + m * 3.5, bottom + 0.5),
              Offset(x + m * 7.5, bottom + 0.5),
              Offset(x + m * 4, 0),
              Offset(x + m * 2, 0),
            ], _shade(0.18));
          }
        default:
          for (final x in [1.5, _w - 7.5]) {
            pen.fill(Rect.fromLTRB(x, 0, x + 6, bottom + 0.5), _shade(0.25));
          }
      }
    }
    for (final door in _doors) {
      _openDoor(pen, door.left, door.bottom, door.top, door.leaf);
    }
    final body = Rect.fromLTRB(0, bottom, _w, _h);
    pen.fill(body, _frame, radius: 0.8);
    if (_light) pen.stroke(body, _line, radius: 0.8);
    // I ripiani dentro il mobile (quello più in basso poggia sul fondo).
    for (final s in _parts(FurniturePart.shelf)) {
      if (s.yCm < bottom + bookcaseFrameCm + 0.5) continue;
      pen.fill(Rect.fromLTRB(s.xCm, s.yCm - bookcasePlankCm, s.xCm + s.widthCm, s.yCm), colors.shelves);
    }
    if (type == FurnitureType.wardrobe || type == FurnitureType.cabinet) {
      final cornice = Rect.fromLTRB(-1.6, _h - 2.2, _w + 1.6, _h);
      pen.fill(cornice, _front, radius: 0.6);
      pen.stroke(cornice, _line, radius: 0.6);
    }
  }

  /// Un'anta aperta verso chi guarda: il bordo libero è più vicino, quindi
  /// più alto.
  void _openDoor(_Pen pen, bool left, double bottom, double top, double leaf) {
    final m = left ? -1.0 : 1.0, hinge = left ? 0.0 : _w;
    // Senza uscire dal disegno: né sotto il pavimento né sopra la cima.
    final grow = math.min((top - bottom) * 0.035, 3.5);
    final down = math.min(grow, bottom), up = math.min(grow, _h - top);
    Offset at(double u, double v) {
      // u: 0 = cardini, 1 = bordo libero; v: 0 = sotto, 1 = sopra.
      final lo = bottom - down * u, hi = top + up * u;
      return Offset(hinge + m * leaf * u, lo + (hi - lo) * v);
    }

    final outline = [at(0, 0), at(1, 0), at(1, 1), at(0, 1)];
    pen.polygon(outline, _shade(0.1));
    // Lo specchio incassato e il pomello.
    pen.polygon([at(0.22, 0.05), at(0.8, 0.05), at(0.8, 0.95), at(0.22, 0.95)], _shade(0.24));
    pen.polygonLine(outline, _line);
    pen.dot(at(0.9, 0.5), 0.9, _metal);
  }

  void _drawerFront(_Pen pen, double width, double height, bool open) {
    final top = open ? height * _openDrawerFront : height;
    final front = Rect.fromLTRB(open ? -0.6 : 0.3, open ? -0.6 : 0.3, width + (open ? 0.6 : -0.3), top - (open ? 0 : 0.3));
    if (open) {
      // Il cassetto è tirato fuori: fa ombra sui volumi e sul mobile.
      pen.fill(front.translate(0, -1).inflate(0.3), const Color(0x40000000), radius: 0.8);
    } else {
      // Chiuso: intorno si vede solo la fessura.
      pen.fill(Rect.fromLTRB(0, 0, width, height), _shade(0.3));
    }
    pen.fill(front, _front, radius: 0.6);
    pen.stroke(front, _line, radius: 0.6);
    if (open) {
      // Lo spessore del frontale, visto un po' dall'alto.
      pen.fill(Rect.fromLTRB(front.left + 0.4, front.bottom - 1, front.right - 0.4, front.bottom - 0.2), _frame);
    }
    final y = front.center.dy;
    for (final x in width > 50 ? [width * 0.24, width * 0.76] : [width / 2]) {
      final handle = Rect.fromCenter(center: Offset(x, y), width: 7, height: 1.3);
      pen.fill(handle.translate(0, -0.5), const Color(0x40000000), radius: 0.6);
      pen.fill(handle, _metal, radius: 0.6);
    }
  }

  /// Il piano, che sporge un poco.
  void _tableTop(_Pen pen) {
    final top = Rect.fromLTRB(-1.2, _h - _topCm, _w + 1.2, _h);
    pen.fill(Rect.fromLTRB(0, _h - _topCm - 0.8, _w, _h - _topCm), const Color(0x33000000));
    pen.fill(top, _front, radius: 0.7);
    pen.stroke(top, _line, radius: 0.7);
  }

  // ------------------------------------------------------------- vetrinetta

  void _glassDoors(_Pen pen) {
    final shelves = _parts(FurniturePart.shelf).toList();
    if (shelves.isEmpty) return;
    final bottom = shelves.map((s) => s.yCm).reduce(math.min);
    final top = shelves.map((s) => s.yCm + s.heightCm).reduce(math.max);
    final lefts = {for (final s in shelves) s.xCm: s.xCm + s.widthCm}.entries.toList();
    final doors = <Rect>[
      for (final e in lefts)
        if (lefts.length == 1 && e.value - e.key > 50) ...[
          Rect.fromLTRB(e.key, bottom, (e.key + e.value) / 2, top),
          Rect.fromLTRB((e.key + e.value) / 2, bottom, e.value, top),
        ] else
          Rect.fromLTRB(e.key, bottom, e.value, top),
    ];
    for (final (i, door) in doors.indexed) {
      // Il vetro: un velo chiaro con due riflessi in diagonale.
      pen.fill(door, const Color(0x14FFFFFF));
      pen.canvas
        ..save()
        ..clipRect(door);
      for (final (at, width) in [(0.30, 0.16), (0.55, 0.06)]) {
        final x = door.left + door.width * at, w = door.width * width, slant = door.height * 0.22;
        pen.polygon([
          Offset(x - slant, door.top),
          Offset(x - slant + w, door.top),
          Offset(x + slant + w, door.bottom),
          Offset(x + slant, door.bottom),
        ], const Color(0x24FFFFFF));
      }
      pen.canvas.restore();
      final stile = door.deflate(0.6);
      pen.stroke(stile, _line, width: 2.6);
      pen.stroke(stile, _front, width: 1.9);
      // Le maniglie stanno dove due ante si incontrano.
      final atRight = doors.length == 1 || i.isEven;
      final x = atRight ? door.right - 1.4 : door.left + 1.4;
      final y = door.center.dy;
      pen.fill(Rect.fromCenter(center: Offset(x, y), width: 1.1, height: 8), _metal, radius: 0.5);
    }
  }

  // -------------------------------------------------------------- scrivania

  void _deskBehind(_Pen pen) {
    final under = _h - _topCm + 0.4;
    // Le cassettiere: i posti sotto il piano, raccolti colonna per colonna.
    final pedestals = <Rect>[];
    final parts = side.shelves.where((s) => !side.onTop(s)).toList()..sort((a, b) => a.xCm.compareTo(b.xCm));
    for (final s in parts) {
      final r = Rect.fromLTRB(s.xCm - bookcaseFrameCm, s.yCm - bookcaseFrameCm, s.xCm + s.widthCm + bookcaseFrameCm, under);
      if (pedestals.isNotEmpty && r.left < pedestals.last.right - 0.1) {
        pedestals.last = pedestals.last.expandToInclude(r);
      } else {
        pedestals.add(r);
      }
    }
    // La traversa dietro, in ombra, e le gambe dove non c'è una cassettiera.
    pen.fill(Rect.fromLTRB(3, under - 12, _w - 3, under), _shade(0.3));
    for (final x in [1.0, _w - 5.5]) {
      final leg = Rect.fromLTRB(x, 0, x + 4.5, under);
      if (pedestals.any((p) => p.left < leg.right && p.right > leg.left)) continue;
      pen.fill(leg, _frame);
      if (_light) pen.stroke(leg, _line);
    }
    for (final p in pedestals) {
      for (final x in [p.left + 1, p.right - 5]) {
        pen.fill(Rect.fromLTRB(x, 0, x + 4, p.top + 0.5), _shade(0.25));
      }
      pen.fill(p, _frame, radius: 0.5);
      if (_light) pen.stroke(p, _line, radius: 0.5);
    }
  }

  // ---------------------------------------------------------------- scaffale

  void _shelvingBehind(_Pen pen) {
    // Le crociere di rinforzo sul retro.
    final brace = _shade(0.1).withValues(alpha: 0.35);
    final low = side.shelves.isEmpty ? 0.0 : side.shelves.map((s) => s.yCm).reduce(math.min);
    pen.line(Offset(2, low), Offset(_w - 2, _h - 2), brace, 0.7);
    pen.line(Offset(_w - 2, low), Offset(2, _h - 2), brace, 0.7);
    for (final s in side.shelves) {
      final plank = Rect.fromLTRB(s.xCm - 0.5, s.yCm - bookcasePlankCm, s.xCm + s.widthCm + 0.5, s.yCm);
      pen.fill(plank.translate(0, -0.8), const Color(0x26000000));
      pen.fill(plank, colors.shelves);
      if (colors.shelves.computeLuminance() > 0.5) {
        pen.stroke(plank, Color.lerp(colors.shelves, Colors.black, 0.3)!);
      }
    }
  }

  void _shelvingInFront(_Pen pen) {
    // I montanti, tra una colonna e l'altra.
    const post = bookcaseFrameCm + 0.5;
    final lefts = {for (final s in side.shelves) s.xCm.round(): s.xCm - post}.values;
    for (final x in {...lefts, _w - post}) {
      final r = Rect.fromLTRB(x, 0, x + post, _h);
      pen.fill(r, _frame, radius: 0.4);
      if (_light) pen.stroke(r, _line, radius: 0.4);
      // I fori per spostare i ripiani.
      for (var y = 6.0; y < _h - 3; y += 6) {
        pen.dot(Offset(x + post / 2, y), 0.35, _shade(_light ? 0.35 : 0.5));
      }
    }
  }

  // ------------------------------------------------------------------- baule

  void _chestBehind(_Pen pen) {
    final body = _bodyCm;
    // Il coperchio alzato, visto da dentro.
    final lid = RRect.fromRectAndCorners(
      Rect.fromLTRB(1.2, body - 3, _w - 1.2, body + _lidCm),
      // Con l'asse verticale verso l'alto, «bottom» è il lato in cima.
      bottomLeft: const Radius.circular(9),
      bottomRight: const Radius.circular(9),
    );
    pen.canvas.drawRRect(lid, Paint()..color = _frame);
    if (_light) pen.canvas.drawRRect(lid, pen.pencil(_line));
    final lining = Rect.fromLTRB(lid.left + 2.6, body - 3, lid.right - 2.6, lid.bottom - 2.6);
    pen.canvas.drawRRect(
      RRect.fromRectAndCorners(lining, bottomLeft: const Radius.circular(7), bottomRight: const Radius.circular(7)),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: colors.backGradient,
        ).createShader(lining),
    );
    // Dentro è buio.
    pen.fill(Rect.fromLTRB(2, body - 8, _w - 2, body + 1.6), _shade(0.55));
  }

  void _chestFront(_Pen pen) {
    final body = Rect.fromLTRB(0, 0, _w, _bodyCm);
    pen.fill(body, _frame, radius: 1);
    // Le assi, il bordo e le fasce di metallo.
    for (var i = 1; i < 4; i++) {
      final y = body.bottom * i / 4;
      pen.line(Offset(1, y), Offset(_w - 1, y), _line, 0.35);
    }
    pen.fill(Rect.fromLTRB(-0.8, body.bottom - 3, _w + 0.8, body.bottom), _front, radius: 0.5);
    pen.stroke(Rect.fromLTRB(-0.8, body.bottom - 3, _w + 0.8, body.bottom), _line, radius: 0.5);
    if (_light) pen.stroke(body, _line, radius: 1);
    final band = _shade(_light ? 0.45 : 0.5);
    for (final x in [_w * 0.18, _w * 0.82]) {
      pen.fill(Rect.fromLTRB(x - 2, 0, x + 2, body.bottom), band);
      for (final y in [body.bottom * 0.15, body.bottom * 0.5, body.bottom * 0.85]) {
        pen.dot(Offset(x, y), 0.6, _metal);
      }
    }
    for (final m in [0.0, _w - 4]) {
      pen.fill(Rect.fromLTRB(m, 0, m + 4, 4), band, radius: 0.5);
    }
    final lock = Rect.fromCenter(center: Offset(_w / 2, body.bottom - 4.5), width: 7, height: 8);
    pen.fill(lock, _metal, radius: 1);
    pen.dot(lock.center.translate(0, -0.6), 0.9, _shade(0.6));
  }

  // ------------------------------------------------------------ portariviste

  /// La tavola dietro, con la cima arrotondata e il foro che fa da maniglia,
  /// e i piedini.
  void _rackBehind(_Pen pen) {
    final bottom = _bodyBottom + bookcaseFrameCm - 1.4;
    for (final x in [3.0, _w - 7]) {
      pen.fill(Rect.fromLTRB(x, 0, x + 4, bottom + 1), _shade(0.25), radius: 0.6);
    }
    final board = Rect.fromLTRB(1.2, bottom, _w - 1.2, _h);
    final outline = Path()
      ..fillType = PathFillType.evenOdd
      ..addRRect(RRect.fromRectAndCorners(
        board,
        // Con l'asse verticale verso l'alto, «bottom» è il lato in cima.
        bottomLeft: Radius.circular(math.min(9, _w * 0.2)),
        bottomRight: Radius.circular(math.min(9, _w * 0.2)),
      ))
      ..addRRect(RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(_w / 2, _h - 4.6), width: math.min(13, _w * 0.35), height: 3),
        const Radius.circular(1.5),
      ));
    pen.canvas.drawPath(
      outline,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: colors.backGradient,
        ).createShader(board),
    );
    pen.canvas.drawPath(outline, pen.pencil(Color.lerp(colors.back, Colors.black, 0.35)!));
  }

  /// Il davanti di una tasca: più basso delle riviste, che spuntano.
  void _pocketPanel(_Pen pen, double width, double height) {
    final panel = Rect.fromLTRB(-2, -1.4, width + 2, height * _pocketFront);
    // L'ombra cade solo dentro la tasca, sulle riviste.
    pen.fill(Rect.fromLTRB(0, 0, width, panel.bottom + 0.8), const Color(0x38000000));
    pen.fill(panel, _front, radius: 1);
    pen.stroke(panel, _line, radius: 1);
    for (final k in [0.36, 0.68]) {
      final y = panel.top + panel.height * k;
      pen.line(Offset(-0.6, y), Offset(width + 0.6, y), _line, 0.35);
    }
  }
}

/// Le forme semplici con cui si disegnano i mobili, in centimetri. I tratti
/// non scendono mai sotto un pixel.
class _Pen {
  _Pen(this.canvas, this.scale);

  final Canvas canvas;
  final double scale;

  Paint pencil(Color color, [double width = 0]) => Paint()
    ..style = PaintingStyle.stroke
    ..color = color
    ..strokeWidth = math.max(width, 0.8 / scale);

  void fill(Rect r, Color color, {double radius = 0}) =>
      canvas.drawRRect(RRect.fromRectAndRadius(r, Radius.circular(radius)), Paint()..color = color);

  void stroke(Rect r, Color color, {double radius = 0, double width = 0}) =>
      canvas.drawRRect(RRect.fromRectAndRadius(r, Radius.circular(radius)), pencil(color, width));

  void line(Offset a, Offset b, Color color, double width) => canvas.drawLine(a, b, pencil(color, width));

  void dot(Offset center, double radius, Color color) => canvas.drawCircle(center, radius, Paint()..color = color);

  void polygon(List<Offset> points, Color color) =>
      canvas.drawPath(Path()..addPolygon(points, true), Paint()..color = color);

  void polygonLine(List<Offset> points, Color color) =>
      canvas.drawPath(Path()..addPolygon(points, true), pencil(color));
}

/// Dipinge con una funzione; ridipinge solo se cambia [key].
class FurniturePainter extends CustomPainter {
  FurniturePainter(this.draw, {required this.key});

  final void Function(Canvas canvas, Size size) draw;
  final Object key;

  @override
  void paint(Canvas canvas, Size size) => draw(canvas, size);

  @override
  bool shouldRepaint(FurniturePainter old) => old.key != key;
}
