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

import 'location.dart';

/// Che mobile è, quando non è una libreria o delle mensole: ognuno ha il suo
/// disegno e i suoi posti (il piano, i cassetti, i vani, le tasche...).
///
/// Si salva con il nome inglese ([Enum.name]): i nomi non si cambiano più.
enum FurnitureType {
  /// Scaffale aperto: montanti e ripiani, senza fianchi né fondo.
  shelving,

  /// Scrivania: il piano e una o due cassettiere sotto.
  desk,

  /// Comodino.
  nightstand,

  /// Armadio, disegnato con le ante aperte.
  wardrobe,

  /// Credenza: cassetti in alto e vani con le ante sotto.
  sideboard,

  /// Vetrinetta: ripiani dietro le ante di vetro.
  cabinet,

  /// Cassettiera.
  drawers,

  /// Baule, disegnato con il coperchio alzato.
  chest,

  /// Portariviste: tasche con le riviste viste di fronte.
  magazineRack;

  static FurnitureType? fromName(Object? name) => FurnitureType.values.where((t) => t.name == name).firstOrNull;

  /// Se ha un piano su cui appoggiare i volumi.
  bool get hasTop => switch (this) { desk || nightstand || sideboard || drawers => true, _ => false };

  /// Quali parti si scelgono quando lo si disegna.
  bool get choosesColumns => switch (this) { shelving || wardrobe || sideboard || cabinet || drawers => true, _ => false };
  bool get choosesShelves =>
      switch (this) { shelving || nightstand || wardrobe || sideboard || cabinet => true, _ => false };
  bool get choosesDrawers => switch (this) { shelving || chest || magazineRack => false, _ => true };
}

/// Che cos'è un posto di un mobile disegnato.
enum FurniturePart {
  /// Un ripiano o un vano aperto.
  shelf,

  /// Il piano sopra il mobile: i volumi ci stanno appoggiati, senza niente sopra.
  top,

  drawer,

  /// L'interno di un baule.
  inside,

  /// Una tasca di un portariviste.
  pocket,
}

/// La forma di un mobile disegnato ([Location.furniture]): il tipo e quali
/// dei suoi posti sono cassetti (per [ShelfSpec.key]). Misure e posizione dei
/// posti stanno in [Location.sides], come per una libreria.
class Furniture {
  Furniture(this.type, {Iterable<int> drawers = const []}) : drawers = {...drawers};

  final FurnitureType type;
  final Set<int> drawers;

  Furniture copy() => Furniture(type, drawers: drawers);

  Map<String, Object?> toMap() => {
        'type': type.name,
        if (drawers.isNotEmpty) 'drawers': drawers.toList()..sort(),
      };

  /// Null se non c'è, o se è un tipo che questa versione dell'app non
  /// conosce: il mobile si disegna come una libreria.
  static Furniture? fromMap(Object? m) {
    if (m is! Map) return null;
    final type = FurnitureType.fromName(m['type']);
    if (type == null) return null;
    return Furniture(type, drawers: [
      for (final k in (m['drawers'] as List? ?? const []))
        if (k is num) k.toInt(),
    ]);
  }

  /// Che cos'è il posto [spec] di questo mobile, che ha le misure di [side].
  FurniturePart partOf(BookcaseSide side, ShelfSpec spec) => switch (type) {
        FurnitureType.chest => FurniturePart.inside,
        FurnitureType.magazineRack => FurniturePart.pocket,
        _ when drawers.contains(spec.key) => FurniturePart.drawer,
        _ when type.hasTop && side.onTop(spec) => FurniturePart.top,
        _ => FurniturePart.shelf,
      };
}

/// Da che parte stanno i cassetti di una scrivania.
enum DeskDrawers { left, right, both }

/// Le scelte di massima da cui si disegna un mobile: misure esterne e quante
/// parti ha. Da qui [build] ricava i posti; poi le misure di ognuno si
/// possono cambiare una per una.
class FurniturePlan {
  FurniturePlan(
    this.type, {
    required this.widthCm,
    required this.heightCm,
    this.columns = 1,
    this.shelves = 0,
    this.drawers = 0,
    this.pockets = 1,
    this.deskDrawers = DeskDrawers.right,
  });

  final FurnitureType type;
  double widthCm, heightCm;

  /// Colonne; ripiani e cassetti si contano per ogni colonna.
  int columns, shelves, drawers;

  /// Solo per un portariviste.
  int pockets;

  /// Solo per una scrivania; con «ai due lati» i cassetti sono per lato.
  DeskDrawers deskDrawers;

  /// Un mobile come se ne vedono di solito.
  factory FurniturePlan.standard(FurnitureType type) => switch (type) {
        FurnitureType.shelving => FurniturePlan(type, widthCm: 90, heightCm: 180, shelves: 5),
        FurnitureType.desk => FurniturePlan(type, widthCm: 120, heightCm: 75, drawers: 3),
        FurnitureType.nightstand => FurniturePlan(type, widthCm: 45, heightCm: 55, drawers: 1, shelves: 1),
        FurnitureType.wardrobe => FurniturePlan(type, widthCm: 100, heightCm: 200, shelves: 4),
        FurnitureType.sideboard => FurniturePlan(type, widthCm: 160, heightCm: 90, columns: 3, drawers: 1, shelves: 1),
        FurnitureType.cabinet => FurniturePlan(type, widthCm: 80, heightCm: 180, shelves: 4, drawers: 1),
        FurnitureType.drawers => FurniturePlan(type, widthCm: 80, heightCm: 95, drawers: 4),
        FurnitureType.chest => FurniturePlan(type, widthCm: 90, heightCm: 50),
        FurnitureType.magazineRack =>
          FurniturePlan(type, widthCm: 40, heightCm: magazineRackHeightCm(2), pockets: 2),
      };

  /// L'altezza di un portariviste con [pockets] tasche, una sopra l'altra: in
  /// ognuna sta una rivista in piedi.
  static double magazineRackHeightCm(int pockets) => 8.0 + magazineRackHandleCm + 31 * pockets;

  /// Quanto resta libero in cima a un portariviste, per la maniglia.
  static const magazineRackHandleCm = 10.0;

  /// Le scelte da cui potrebbe venire il mobile [loc], per cambiarle; null se
  /// non è un mobile con la sua forma.
  static FurniturePlan? of(Location loc) {
    final furniture = loc.shape;
    if (furniture == null) return null;
    final side = loc.sides!.single;
    final plan = FurniturePlan.standard(furniture.type)
      ..widthCm = side.widthCm
      ..heightCm = side.heightCm;
    int columnsOf(Iterable<ShelfSpec> specs) => {for (final s in specs) s.xCm.round()}.length;
    int rowsOf(Iterable<ShelfSpec> specs) => {for (final s in specs) s.yCm.round()}.length;
    Iterable<ShelfSpec> parts(FurniturePart p) => side.shelves.where((s) => furniture.partOf(side, s) == p);
    final drawers = parts(FurniturePart.drawer), shelves = parts(FurniturePart.shelf);
    plan
      ..columns = math.max(1, columnsOf(side.shelves.where((s) => furniture.partOf(side, s) != FurniturePart.top)))
      ..shelves = rowsOf(shelves)
      ..drawers = rowsOf(drawers)
      ..pockets = math.max(1, side.shelves.length);
    if (furniture.type == FurnitureType.desk) {
      final left = drawers.any((s) => s.xCm + s.widthCm / 2 < side.widthCm / 2);
      final right = drawers.any((s) => s.xCm + s.widthCm / 2 >= side.widthCm / 2);
      plan.deskDrawers = left && right ? DeskDrawers.both : (left ? DeskDrawers.left : DeskDrawers.right);
    }
    return plan;
  }

  /// Quanto è alto da terra il mobile, cioè piedini o zoccolo.
  static double legsCm(FurnitureType type, double heightCm) => math.min(
      switch (type) {
        FurnitureType.shelving => 8,
        FurnitureType.desk => 6,
        FurnitureType.nightstand => 12,
        FurnitureType.wardrobe => 7,
        FurnitureType.sideboard => 14,
        FurnitureType.cabinet => 8,
        FurnitureType.drawers => 8,
        FurnitureType.chest => 0,
        FurnitureType.magazineRack => 8,
      },
      heightCm * 0.22);

  /// I lati (uno solo) e la forma. I posti, dall'alto in basso e da sinistra,
  /// prendono in ordine le chiavi [keys]; finite quelle, numeri nuovi da
  /// [nextKey] in poi.
  ({List<BookcaseSide> sides, Furniture furniture}) build({List<int> keys = const [], int nextKey = 1}) {
    final w = widthCm, h = heightCm;
    const frame = bookcaseFrameCm, plank = bookcasePlankCm;
    final specs = <ShelfSpec>[];
    final drawerSpecs = <ShelfSpec>{};
    ShelfSpec add(double x, double y, double width, double height, {bool auto = true}) {
      final s = ShelfSpec(
          key: 0, xCm: _tenth(x), yCm: _tenth(y), widthCm: _tenth(width), heightCm: _tenth(height), autoHeight: auto);
      specs.add(s);
      return s;
    }

    final bottom = legsCm(type, h) + frame;

    /// Una colonna larga [width] da [x], fino a [top]: cassetti e ripiani uno
    /// sopra l'altro, con i cassetti in alto o in basso.
    void column(double x, double width, double top, {bool drawersFirst = true, int? shelfRows}) {
      final open = shelfRows ?? shelves, rows = drawers + open;
      if (rows == 0) return;
      final room = top - bottom - (rows - 1) * plank;
      final drawerH = open == 0 ? room / rows : math.min(16.0, room / rows);
      final openH = open == 0 ? 0.0 : (room - drawers * drawerH) / open;
      var y = top;
      for (var i = 0; i < rows; i++) {
        final isDrawer = drawersFirst ? i < drawers : i >= open;
        final height = isDrawer ? drawerH : openH;
        y -= height;
        final s = add(x, y, width, height);
        if (isDrawer) drawerSpecs.add(s);
        y -= plank;
      }
    }

    if (type.hasTop) add(0, h, w, wallShelfDefaultHeightCm);
    switch (type) {
      case FurnitureType.shelving:
        // Il ripiano più alto è in cima ai montanti, senza niente sopra.
        final post = frame + 0.5;
        final cw = (w - (columns + 1) * post) / columns;
        final low = legsCm(type, h);
        for (var r = 0; r < shelves; r++) {
          final y = shelves == 1 ? h : h - r * (h - low) / (shelves - 1);
          for (var c = 0; c < columns; c++) {
            add(post + c * (cw + post), y, cw, wallShelfDefaultHeightCm);
          }
        }
      case FurnitureType.desk:
        final width = math.min(40.0, w * 0.34) - 2 * frame;
        if (deskDrawers != DeskDrawers.right) column(frame, width, h - frame, shelfRows: 0);
        if (deskDrawers != DeskDrawers.left) column(w - frame - width, width, h - frame, shelfRows: 0);
      case FurnitureType.chest:
        add(frame, frame, w - 2 * frame, h - 2 * frame);
      case FurnitureType.magazineRack:
        final low = legsCm(type, h);
        final pitch = (h - math.min(magazineRackHandleCm, h * 0.2) - low) / pockets;
        for (var i = 0; i < pockets; i++) {
          add(frame, low + (pockets - 1 - i) * pitch, w - 2 * frame, pitch - plank, auto: false);
        }
      default:
        final cw = (w - 2 * frame - (columns - 1) * plank) / columns;
        // I cassetti di armadi e vetrinette stanno in basso, gli altri in alto.
        final low = type == FurnitureType.wardrobe || type == FurnitureType.cabinet;
        for (var c = 0; c < columns; c++) {
          column(frame + c * (cw + plank), cw, h - frame, drawersFirst: !low);
        }
    }

    final side = BookcaseSide(widthCm: w, heightCm: h, shelves: specs);
    // Le chiavi nell'ordine di lettura, dopo aver messo tutti i posti.
    var next = nextKey;
    final furniture = Furniture(type);
    final ordered = side.ordered;
    side.shelves
      ..clear()
      ..addAll([
        for (final (i, s) in ordered.indexed)
          ShelfSpec(
            key: i < keys.length ? keys[i] : next++,
            xCm: s.xCm,
            yCm: s.yCm,
            widthCm: s.widthCm,
            heightCm: s.heightCm,
            autoHeight: s.autoHeight,
          ),
      ]);
    for (final (i, s) in ordered.indexed) {
      if (drawerSpecs.contains(s)) furniture.drawers.add(side.shelves[i].key);
    }
    side.resolveHeights();
    return (sides: [side], furniture: furniture);
  }

  static double _tenth(double v) => (v * 10).roundToDouble() / 10;
}
