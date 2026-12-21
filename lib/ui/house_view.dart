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
import '../models/location.dart';
import 'bookcase_view.dart';

/// Altezza, sullo schermo, del mobile più alto della vista d'insieme: tutti
/// gli altri si disegnano alla stessa scala, quindi più piccoli.
const _tallestPx = 230.0;
const _tallestPxNarrow = 170.0;

/// Spazio per nome e numero di volumi sotto ogni mobile.
const _labelHeight = 46.0;

/// Larghezza minima di un mobile nella vista (anche se il disegno è stretto,
/// il nome deve starci).
const _minTileWidth = 112.0;

/// La vista d'insieme di «Librerie»: per ogni stanza i suoi mobili, disegnati
/// uno accanto all'altro e tutti alla stessa scala, così si vede la casa
/// intera (o una stanza intera) in una pagina.
///
/// Con [roomId] si vede solo quella stanza; senza, tutte le stanze. Toccando
/// un ripiano si apre il suo primo piano ([onShelfTap]); toccando il nome di
/// un mobile o di una stanza si apre quel luogo ([onOpen]). Alla fine di ogni
/// stanza c'è il riquadro per aggiungere un mobile, e in fondo quello per
/// aggiungere una stanza ([onAdd] riceve il luogo che conterrà il nuovo e il
/// suo livello: 0 stanza, 1 mobile).
class HouseView extends StatelessWidget {
  const HouseView({
    super.key,
    required this.library,
    this.roomId,
    required this.onOpen,
    required this.onShelfTap,
    required this.onAdd,
  });

  final Library library;
  final int? roomId;
  final ValueChanged<Location> onOpen;
  final ValueChanged<Location> onShelfTap;
  final void Function(int? parentId, int depth) onAdd;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final rooms = roomId == null ? library.childrenOf(null) : [?library.location(roomId)];
    final furniture = [for (final room in rooms) ...library.childrenOf(room.id)];
    final tallestCm = furniture.where((l) => l.isBookcase).map(BookcaseView.drawnHeightCm).fold(0.0, math.max);
    final narrow = MediaQuery.sizeOf(context).width < 600;
    final scale = tallestCm == 0 ? 1.0 : (narrow ? _tallestPxNarrow : _tallestPx) / tallestCm;
    final addHeight = tallestCm == 0 ? 96.0 : (tallestCm * scale * 0.55).clamp(96.0, 150.0);

    Widget row(Location room) => _FurnitureRow(
      library: library,
      furniture: library.childrenOf(room.id),
      scale: scale,
      addHeight: addHeight,
      onOpen: onOpen,
      onShelfTap: onShelfTap,
      onAdd: () => onAdd(room.id, 1),
    );

    if (roomId != null) {
      return rooms.isEmpty ? const SizedBox.shrink() : row(rooms.single);
    }
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final room in rooms)
          Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Il nome della stanza: toccandolo si apre.
                  Align(
                    alignment: Alignment.centerLeft,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => onOpen(room),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.meeting_room_outlined, color: scheme.primary),
                            const SizedBox(width: 10),
                            Flexible(
                              child: Text(room.label, style: text.titleLarge, overflow: TextOverflow.ellipsis),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              t.volumes(library.countIn(room.id!)),
                              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                            ),
                            const SizedBox(width: 4),
                            Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  row(room),
                ],
              ),
            ),
          ),
        AddTile(label: t.addPlaceLevel('room'), height: 64, onTap: () => onAdd(null, 0)),
      ],
    );
  }
}

/// I mobili di una stanza, uno accanto all'altro, appoggiati sulla stessa
/// linea; quando non ci stanno vanno a capo. In fondo il riquadro per
/// aggiungerne un altro.
class _FurnitureRow extends StatelessWidget {
  const _FurnitureRow({
    required this.library,
    required this.furniture,
    required this.scale,
    required this.addHeight,
    required this.onOpen,
    required this.onShelfTap,
    required this.onAdd,
  });

  final Library library;
  final List<Location> furniture;
  final double scale, addHeight;
  final ValueChanged<Location> onOpen;
  final ValueChanged<Location> onShelfTap;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return LayoutBuilder(
      builder: (context, constraints) {
        final max = constraints.maxWidth;
        return Wrap(
          spacing: 28,
          runSpacing: 20,
          crossAxisAlignment: WrapCrossAlignment.end,
          children: [
            for (final loc in furniture)
              loc.isBookcase
                  ? _DrawnFurniture(
                      library: library,
                      bookcase: loc,
                      scale: scale,
                      width: math.min(max, math.max(_minTileWidth, BookcaseView.drawnWidthCm(loc) * scale)),
                      onOpen: onOpen,
                      onShelfTap: onShelfTap,
                    )
                  : _PlainFurniture(library: library, place: loc, onOpen: onOpen),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AddTile(label: t.addPlaceLevel('furniture'), width: 150, height: addHeight, onTap: onAdd),
                const SizedBox(height: _labelHeight),
              ],
            ),
          ],
        );
      },
    );
  }
}

/// Un mobile disegnato, con sotto nome e volumi.
class _DrawnFurniture extends StatelessWidget {
  const _DrawnFurniture({
    required this.library,
    required this.bookcase,
    required this.scale,
    required this.width,
    required this.onOpen,
    required this.onShelfTap,
  });

  final Library library;
  final Location bookcase;
  final double scale, width;
  final ValueChanged<Location> onOpen;
  final ValueChanged<Location> onShelfTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          BookcaseView(library: library, bookcase: bookcase, scale: scale, details: false, onShelfTap: onShelfTap),
          _Label(library: library, place: bookcase, onOpen: onOpen),
        ],
      ),
    );
  }
}

/// Un mobile che non è disegnato (o un altro luogo): un riquadro semplice.
class _PlainFurniture extends StatelessWidget {
  const _PlainFurniture({required this.library, required this.place, required this.onOpen});

  final Library library;
  final Location place;
  final ValueChanged<Location> onOpen;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: 150,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Material(
            color: scheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(8),
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => onOpen(place),
              child: SizedBox(
                height: 96,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.shelves, size: 32, color: scheme.primary),
                      const SizedBox(height: 4),
                      Text(
                        context.l10n.notDrawn,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          _Label(library: library, place: place, onOpen: onOpen),
        ],
      ),
    );
  }
}

/// Nome e volumi di un mobile, sotto il disegno: toccandoli si apre.
class _Label extends StatelessWidget {
  const _Label({required this.library, required this.place, required this.onOpen});

  final Library library;
  final Location place;
  final ValueChanged<Location> onOpen;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: _labelHeight,
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        onTap: () => onOpen(place),
        child: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                place.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: text.titleSmall?.copyWith(color: scheme.primary),
              ),
              Text(
                context.l10n.volumes(library.countIn(place.id!)),
                maxLines: 1,
                textAlign: TextAlign.center,
                style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Riquadro tratteggiato con «+ Aggiungi …», messo dove si guarda: in fondo
/// all'elenco o ai mobili di una stanza.
class AddTile extends StatelessWidget {
  const AddTile({super.key, required this.label, required this.onTap, this.width, this.height = 56});

  final String label;
  final VoidCallback onTap;
  final double? width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final style = Theme.of(context).textTheme.titleSmall?.copyWith(color: scheme.primary);
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: SizedBox(
        width: width,
        height: height,
        child: CustomPaint(
          painter: _DashedBorder(color: scheme.primary.withValues(alpha: 0.6)),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: onTap,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 6,
                    children: [
                      Icon(Icons.add, color: scheme.primary),
                      Text(label, textAlign: TextAlign.center, style: style),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedBorder extends CustomPainter {
  _DashedBorder({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final path = Path()..addRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(10)).deflate(0.75));
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 10) {
        canvas.drawPath(metric.extractPath(d, math.min(d + 6, metric.length)), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder old) => old.color != color;
}
