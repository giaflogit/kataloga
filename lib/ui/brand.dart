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

import 'theme.dart';

/// Colore oro del marchio (l'arco interno e "ál" nel nome).
const brandGold = Color(0xFFB8893A);

/// Marchio e nome di Katáloga, come nel logo.
class KatalogaLogo extends StatelessWidget {
  const KatalogaLogo({super.key, this.size = 30});

  /// Altezza del marchio; il nome si adegua.
  final double size;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = dark ? Palette.nightInk : Palette.ink;
    Widget mark = Image.asset('assets/logo/marchio.png', height: size, semanticLabel: '');
    if (dark) {
      // Su fondo scuro il verde del marchio si perde: lo si appoggia su un tassello di carta.
      mark = Container(
        padding: EdgeInsets.all(size * 0.12),
        decoration: BoxDecoration(color: Palette.paper, borderRadius: BorderRadius.circular(size * 0.25)),
        child: Image.asset('assets/logo/marchio.png', height: size * 0.76),
      );
    }
    final style = TextStyle(
      fontFamily: 'SourceSans3',
      fontWeight: FontWeight.w700,
      fontSize: size * 0.82,
      height: 1,
      letterSpacing: 0.2,
      color: ink,
    );
    return Semantics(
      label: 'Katáloga',
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            mark,
            SizedBox(width: size * 0.3),
            Text.rich(
              TextSpan(style: style, children: const [
                TextSpan(text: 'Kat'),
                TextSpan(text: 'ál', style: TextStyle(color: brandGold)),
                TextSpan(text: 'oga'),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}
