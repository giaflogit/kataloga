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

import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../data/library.dart';
import '../models/item.dart';
import 'spine_style.dart';

/// Copertina dell'oggetto o, se manca, un dorso colorato con il titolo.
class ItemCover extends StatelessWidget {
  const ItemCover({super.key, required this.library, required this.item, this.width = 46, this.height, this.titleOnTop = false});

  final Library library;
  final Item item;
  final double width;

  /// Se manca, nelle proporzioni di un libro.
  final double? height;

  /// Senza copertina il titolo sta in basso; true: in alto, se il resto è coperto.
  final bool titleOnTop;

  @override
  Widget build(BuildContext context) {
    final height = this.height ?? width * 1.48;
    final color = spineColorOf(item);
    final placeholder = Container(
      width: width,
      height: height,
      padding: EdgeInsets.all(width * 0.1),
      alignment: titleOnTop ? Alignment.topLeft : Alignment.bottomLeft,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(3),
        boxShadow: const [BoxShadow(color: Color(0x2E3C2814), offset: Offset(2, 2))],
      ),
      child: Text(
        item.title,
        maxLines: 4,
        overflow: TextOverflow.fade,
        style: TextStyle(fontFamily: 'Literata', fontSize: width * 0.17, height: 1.1, color: spineInkOn(color)),
      ),
    );
    if (!item.hasCover || item.id == null) return placeholder;
    return FutureBuilder<Uint8List?>(
      key: ValueKey(item.id),
      future: library.cover(item.id!),
      builder: (context, snap) {
        final bytes = snap.data;
        if (bytes == null) return placeholder;
        return Container(
          decoration: const BoxDecoration(boxShadow: [BoxShadow(color: Color(0x2E3C2814), offset: Offset(2, 2))]),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: Image.memory(bytes, width: width, height: height, fit: BoxFit.cover, errorBuilder: (_, _, _) => placeholder),
          ),
        );
      },
    );
  }
}
