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

/// L'icona della sezione «Lettori»: una famiglia, cioè un uomo, una donna con
/// i capelli lunghi e, davanti in mezzo, un bambino o una bambina (scelta di
/// dicembre 2026, al posto dell'icona Material «group» con due uomini).
///
/// È disegnata come le icone Material che ha accanto, su una griglia di
/// 24 × 24: vuota quando la sezione non è scelta, piena ([filled]) quando lo
/// è. Prende colore, trasparenza e misura da [IconTheme], come [Icon].
class ReadersIcon extends StatelessWidget {
  const ReadersIcon({super.key, this.filled = false, this.size, this.color});

  final bool filled;
  final double? size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final s = size ?? theme.size ?? 24;
    var c = color ?? theme.color ?? const Color(0xFF000000);
    final opacity = theme.opacity ?? 1;
    if (opacity != 1) c = c.withValues(alpha: c.a * opacity);
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: s,
        child: CustomPaint(
          painter: _ReadersPainter(color: c, filled: filled),
        ),
      ),
    );
  }
}

/// Come è disegnata una persona dell'icona.
enum _Kind { shortHair, longHair, child }

/// Una persona: [x] è il centro, [scale] la grandezza (1 = adulto), [drop]
/// quanto la testa sta più in basso di quella di un adulto.
typedef _Figure = ({_Kind kind, double x, double scale, double drop});

class _ReadersPainter extends CustomPainter {
  _ReadersPainter({required this.color, required this.filled});

  final Color color;
  final bool filled;

  /// Prima chi sta dietro, poi chi sta davanti.
  static const _figures = <_Figure>[
    (kind: _Kind.shortHair, x: 6.2, scale: 1, drop: 0),
    (kind: _Kind.longHair, x: 17.8, scale: 1, drop: 0),
    (kind: _Kind.child, x: 12, scale: 0.82, drop: 3.4),
  ];

  /// Lo spazio vuoto intorno a chi sta davanti e lo spessore del contorno.
  static const _gap = 1.0;
  static const _line = 1.4;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 24);
    // Un livello a parte, così lo spazio vuoto intorno al bambino toglie solo
    // il disegno degli adulti e non lo sfondo.
    canvas.saveLayer(const Rect.fromLTWH(-2, -2, 28, 28), Paint());
    final ink = Paint()..color = color;
    final clear = Paint()..blendMode = BlendMode.clear;
    final clearEdge = Paint()
      ..blendMode = BlendMode.clear
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2 * _gap
      ..strokeJoin = StrokeJoin.round;
    final outline = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2 * _line;
    for (final f in _figures) {
      final head = _head(f);
      final bust = _bust(f);
      for (final p in [head, bust]) {
        canvas.drawPath(p, clear);
        canvas.drawPath(p, clearEdge);
      }
      for (final p in [head, bust]) {
        if (filled) {
          canvas.drawPath(p, ink);
        } else if (p == head && f.kind == _Kind.longHair) {
          // I capelli restano pieni, con il viso vuoto dentro, come
          // nell'icona Material «person_2».
          canvas.drawPath(Path.combine(PathOperation.difference, p, _face(f)), ink);
        } else {
          // Il contorno tutto dentro la forma, così l'icona vuota e quella
          // piena hanno la stessa misura.
          canvas.save();
          canvas.clipPath(p);
          canvas.drawPath(p, outline);
          canvas.restore();
        }
      }
    }
    canvas.restore();
    canvas.restore();
  }

  static double _radius(_Figure f) => 2.9 * f.scale;
  static double _headY(_Figure f) => 7.6 + f.drop;

  /// La testa: un cerchio, oppure i capelli lunghi a caschetto (sopra tondi,
  /// ai lati scendono fin sotto il mento allargandosi un poco).
  static Path _head(_Figure f) {
    final r = _radius(f);
    final cx = f.x;
    final cy = _headY(f);
    if (f.kind != _Kind.longHair) {
      return Path()..addOval(Rect.fromCircle(center: Offset(cx, cy), radius: r));
    }
    final hr = r * 1.08;
    final low = cy + r * 1.2;
    return Path()
      ..moveTo(cx - hr, cy)
      ..arcToPoint(Offset(cx + hr, cy), radius: Radius.circular(hr))
      ..cubicTo(cx + hr, cy + r * 0.5, cx + hr + 0.35, low - 0.6, cx + hr + 0.35, low)
      ..lineTo(cx - hr - 0.35, low)
      ..cubicTo(cx - hr - 0.35, low - 0.6, cx - hr, cy + r * 0.5, cx - hr, cy)
      ..close();
  }

  /// Il viso dentro i capelli lunghi, nell'icona vuota.
  static Path _face(_Figure f) {
    final r = _radius(f);
    final cy = _headY(f);
    final w = r * 0.56;
    return Path()..addRRect(
      RRect.fromLTRBAndCorners(
        f.x - w,
        cy - r * 0.2,
        f.x + w,
        cy + r * 1.2 - 0.9,
        topLeft: Radius.circular(w),
        topRight: Radius.circular(w),
      ),
    );
  }

  /// Il busto, con le spalle arrotondate come l'icona Material «person»;
  /// finisce in basso alla stessa altezza per tutti.
  static Path _bust(_Figure f) {
    const bottom = 20.0;
    final half = 5.4 * f.scale;
    final x0 = f.x - half;
    final x1 = f.x + half;
    final top = _headY(f) + _radius(f) + 2.1 * f.scale;
    final k = (x1 - x0) / 16;
    final shoulder = top + 4 * k;
    return Path()
      ..moveTo(x0, bottom)
      ..lineTo(x0, shoulder)
      ..cubicTo(x0, shoulder - 2.66 * k, x0 + 5.33 * k, top, f.x, top)
      ..cubicTo(x1 - 5.33 * k, top, x1, shoulder - 2.66 * k, x1, shoulder)
      ..lineTo(x1, bottom)
      ..close();
  }

  @override
  bool shouldRepaint(_ReadersPainter old) => old.color != color || old.filled != filled;
}
