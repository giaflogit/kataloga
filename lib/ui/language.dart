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

/// ⋮ › Lingua: italiano, inglese o come il dispositivo. La scelta vale solo
/// per questo dispositivo e cambia l'app subito.
Future<void> chooseLanguage(BuildContext context, Library library) async {
  final t = context.l10n;
  final current = library.language.value;
  final device = resolveAppLocale(null, WidgetsBinding.instance.platformDispatcher.locales);
  Widget option(BuildContext context, String? code, String title, {String? subtitle}) => ListTile(
    leading: Icon(
      code == current ? Icons.radio_button_checked : Icons.radio_button_unchecked,
      color: code == current ? Theme.of(context).colorScheme.primary : null,
    ),
    title: Text(title),
    subtitle: subtitle == null ? null : Text(subtitle),
    selected: code == current,
    onTap: () => Navigator.pop(context, (code: code)),
  );
  final picked = await showDialog<({String? code})>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(t.languageTitle),
      contentPadding: const EdgeInsets.fromLTRB(8, 16, 8, 0),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          option(context, null, t.languageDevice, subtitle: t.languageDeviceNow(appLanguages[device.languageCode]!)),
          for (final MapEntry(key: code, value: name) in appLanguages.entries) option(context, code, name),
        ],
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(t.cancel))],
    ),
  );
  if (picked != null && picked.code != current) await library.setLanguage(picked.code);
}

/// Le bandierine per cambiare lingua con un tocco, sempre a portata di mano
/// in cima alla biblioteca e al primo avvio. Quella della lingua in uso è
/// cerchiata; ⋮ › Lingua resta per tornare alla lingua del dispositivo.
class LanguageFlags extends StatelessWidget {
  const LanguageFlags({super.key, required this.library});

  final Library library;

  @override
  Widget build(BuildContext context) {
    final current = Localizations.localeOf(context).languageCode;
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final MapEntry(key: code, value: name) in appLanguages.entries)
          Semantics(
            button: true,
            selected: code == current,
            label: name,
            excludeSemantics: true,
            child: Tooltip(
              message: name,
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: code == current ? null : () => library.setLanguage(code),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: code == current ? scheme.primary : Colors.transparent, width: 2),
                    ),
                    child: Opacity(opacity: code == current ? 1 : 0.6, child: Flag(code)),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// La bandiera di una lingua dell'app, disegnata qui (niente immagini né
/// caratteri da scaricare): l'Italia per l'italiano, il Regno Unito per
/// l'inglese.
class Flag extends StatelessWidget {
  const Flag(this.languageCode, {super.key, this.height = 16});

  final String languageCode;
  final double height;

  @override
  Widget build(BuildContext context) {
    final uk = languageCode == 'en';
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: Colors.black26, width: 0.5),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(2),
        child: CustomPaint(
          size: Size(height * (uk ? 2 : 1.5), height),
          painter: uk ? const _UnionJack() : const _Tricolore(),
        ),
      ),
    );
  }
}

class _Tricolore extends CustomPainter {
  const _Tricolore();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width / 3;
    for (final (i, color) in const [(0, Color(0xFF009246)), (1, Color(0xFFFFFFFF)), (2, Color(0xFFCE2B37))]) {
      canvas.drawRect(Rect.fromLTWH(w * i, 0, w + 0.5, size.height), Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// La Union Jack, sul modello 60×30 della bandiera ufficiale.
class _UnionJack extends CustomPainter {
  const _UnionJack();

  static const _blue = Color(0xFF012169), _red = Color(0xFFC8102E), _white = Color(0xFFFFFFFF);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 60, size.height / 30);
    canvas.drawRect(const Rect.fromLTWH(0, 0, 60, 30), Paint()..color = _blue);
    Paint stroke(Color color, double width) => Paint()
      ..color = color
      ..strokeWidth = width
      ..style = PaintingStyle.stroke;
    void diagonals(Paint paint) {
      canvas.drawLine(Offset.zero, const Offset(60, 30), paint);
      canvas.drawLine(const Offset(60, 0), const Offset(0, 30), paint);
    }

    diagonals(stroke(_white, 6));
    // Le diagonali rosse sono spostate da un lato, diverso in ogni quarto.
    canvas.save();
    canvas.clipPath(
      Path()
        ..addPolygon(const [Offset(30, 15), Offset(60, 15), Offset(60, 30)], true)
        ..addPolygon(const [Offset(30, 15), Offset(30, 30), Offset(0, 30)], true)
        ..addPolygon(const [Offset(30, 15), Offset(0, 15), Offset(0, 0)], true)
        ..addPolygon(const [Offset(30, 15), Offset(30, 0), Offset(60, 0)], true),
    );
    diagonals(stroke(_red, 4));
    canvas.restore();
    void cross(Paint paint) {
      canvas.drawLine(const Offset(30, 0), const Offset(30, 30), paint);
      canvas.drawLine(const Offset(0, 15), const Offset(60, 15), paint);
    }

    cross(stroke(_white, 10));
    cross(stroke(_red, 6));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
