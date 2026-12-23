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

import 'furniture.dart';

/// Spessore in cm dei fianchi e del cappello di una libreria disegnata.
const bookcaseFrameCm = 2.0;

/// Spessore in cm di un ripiano o di una mensola.
const bookcasePlankCm = 1.8;

/// Un ripiano o una mensola, con posizione e misure libere dentro il suo lato.
class ShelfSpec {
  ShelfSpec({
    required this.key,
    required this.xCm,
    required this.yCm,
    required this.widthCm,
    required this.heightCm,
    this.autoHeight = false,
  });

  /// Identificativo stabile dentro la libreria: lega il ripiano disegnato
  /// al luogo che contiene i volumi, anche se le misure cambiano.
  final int key;

  /// Distanza da sinistra e da terra del piano su cui poggiano i volumi.
  double xCm, yCm;

  /// Larghezza utile e altezza libera sopra il piano.
  double widthCm, heightCm;

  /// true: l'altezza libera non è stata indicata e si calcola da sola
  /// (fino al ripiano sopra o al cappello): vedi [BookcaseSide.resolveHeights].
  bool autoHeight;

  ShelfSpec copy() =>
      ShelfSpec(key: key, xCm: xCm, yCm: yCm, widthCm: widthCm, heightCm: heightCm, autoHeight: autoHeight);

  Map<String, Object?> toMap() =>
      {'k': key, 'x': xCm, 'y': yCm, 'w': widthCm, 'h': heightCm, if (autoHeight) 'ah': true};

  factory ShelfSpec.fromMap(Map<String, Object?> m) => ShelfSpec(
        key: (m['k'] as num).toInt(),
        xCm: (m['x'] as num?)?.toDouble() ?? 0,
        yCm: (m['y'] as num?)?.toDouble() ?? 0,
        widthCm: (m['w'] as num?)?.toDouble() ?? 80,
        heightCm: (m['h'] as num?)?.toDouble() ?? 30,
        autoHeight: m['ah'] as bool? ?? false,
      );
}

/// Altezza libera predefinita di una mensola a parete senza nulla sopra.
const wallShelfDefaultHeightCm = 35.0;

/// Un lato di una libreria: una parete con le sue misure e i suoi ripiani.
/// Una libreria ad angolo ha due (o più) lati, disegnati uno accanto
/// all'altro come se la si aprisse.
class BookcaseSide {
  BookcaseSide({required this.widthCm, required this.heightCm, this.framed = true, List<ShelfSpec>? shelves})
      : shelves = shelves ?? [];

  double widthCm, heightCm;

  /// true: mobile con fianchi, cappello e fondo; false: mensole su una parete.
  bool framed;
  final List<ShelfSpec> shelves;

  /// Ripiani in ordine di lettura: dall'alto in basso, poi da sinistra.
  List<ShelfSpec> get ordered =>
      [...shelves]..sort((a, b) => (b.yCm - a.yCm).abs() > 1 ? b.yCm.compareTo(a.yCm) : a.xCm.compareTo(b.xCm));

  /// Calcola l'altezza libera dei ripiani che non ce l'hanno indicata:
  /// arriva fino al ripiano più vicino sopra (che si sovrappone in larghezza)
  /// o al cappello del mobile. Una mensola a parete, o il piano sopra un
  /// mobile, senza nulla sopra riceve [wallShelfDefaultHeightCm].
  void resolveHeights() {
    for (final s in shelves) {
      if (!s.autoHeight) continue;
      double? limit;
      for (final o in shelves) {
        if (identical(o, s) || o.yCm <= s.yCm + 0.5) continue;
        if (o.xCm >= s.xCm + s.widthCm || o.xCm + o.widthCm <= s.xCm) continue;
        final l = o.yCm - bookcasePlankCm;
        if (limit == null || l < limit) limit = l;
      }
      limit ??= framed && !onTop(s) ? heightCm - bookcaseFrameCm : s.yCm + wallShelfDefaultHeightCm;
      s.heightCm = (limit - s.yCm).clamp(5, 300).toDouble();
    }
  }

  /// true se [s] è il piano sopra il mobile, non un ripiano dentro.
  bool onTop(ShelfSpec s) => framed && s.yCm >= heightCm - 0.5;

  /// true se sopra [s] non c'è niente che ne limiti l'altezza: una mensola
  /// a parete senza mensole sopra, o il piano sopra un mobile, senza
  /// un'altezza indicata (quella che ha è solo una stima,
  /// [wallShelfDefaultHeightCm]).
  bool openAbove(ShelfSpec s) =>
      (!framed || onTop(s)) &&
      s.autoHeight &&
      !shelves.any((o) =>
          !identical(o, s) && o.yCm > s.yCm + 0.5 && o.xCm < s.xCm + s.widthCm && o.xCm + o.widthCm > s.xCm);

  BookcaseSide copy() =>
      BookcaseSide(widthCm: widthCm, heightCm: heightCm, framed: framed, shelves: [for (final s in shelves) s.copy()]);

  Map<String, Object?> toMap() =>
      {'w': widthCm, 'h': heightCm, 'framed': framed, 'shelves': [for (final s in shelves) s.toMap()]};

  factory BookcaseSide.fromMap(Map<String, Object?> m) => BookcaseSide(
        widthCm: (m['w'] as num?)?.toDouble() ?? 100,
        heightCm: (m['h'] as num?)?.toDouble() ?? 200,
        framed: m['framed'] as bool? ?? true,
        shelves: [for (final s in (m['shelves'] as List? ?? const [])) ShelfSpec.fromMap((s as Map).cast<String, Object?>())],
      );
}

/// Le parti di una libreria disegnata (o di un gruppo di mensole) a cui si
/// può dare un colore.
enum BookcasePart {
  /// Fianchi, cappello, zoccolo e divisori delle colonne.
  frame,

  /// I ripiani dentro il mobile.
  shelves,

  /// Il fondo (lo schienale) del mobile.
  back,

  /// Le mensole appese a una parete.
  wallShelves,

  /// Il muro dietro le mensole.
  wall,
}

/// I colori scelti per le parti di una libreria disegnata, come 0xRRGGBB.
/// Una parte che non c'è ha il colore predefinito del disegno; i ripiani
/// senza un colore loro prendono quello della struttura.
class BookcaseColors {
  BookcaseColors([Map<BookcasePart, int>? values]) : values = {...?values};

  final Map<BookcasePart, int> values;

  int? operator [](BookcasePart part) => values[part];

  bool get isEmpty => values.isEmpty;

  BookcaseColors copy() => BookcaseColors(values);

  /// Si salva come {"frame": "#6B4423", ...}: leggibile anche nei backup.
  Map<String, Object?> toMap() => {
        for (final part in BookcasePart.values)
          if (values[part] case final v?) part.name: '#${(v & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}',
      };

  /// Legge i colori salvati; quelli scritti male si ignorano.
  static BookcaseColors? fromMap(Object? m) {
    if (m is! Map) return null;
    final values = <BookcasePart, int>{};
    for (final part in BookcasePart.values) {
      final v = parseHexColor(m[part.name]);
      if (v != null) values[part] = v;
    }
    return values.isEmpty ? null : BookcaseColors(values);
  }
}

/// «#6B4423» (o «6B4423») come 0x6B4423; null se non è un colore.
int? parseHexColor(Object? v) {
  if (v is! String) return null;
  final hex = v.trim().replaceFirst('#', '');
  if (!RegExp(r'^[0-9a-fA-F]{6}$').hasMatch(hex)) return null;
  return int.parse(hex, radix: 16);
}

/// Un luogo della casa: stanza, mobile, ripiano, scatola... I livelli
/// sono liberi: ogni luogo può contenerne altri.
///
/// Un luogo può essere una **libreria disegnata** (o un gruppo di mensole):
/// uno o più lati, ciascuno con ripiani di posizione e misure libere. I
/// ripiani diventano luoghi figli e vengono disegnati in proporzione.
/// Da che parte stanno i volumi su un ripiano che non riempiono.
enum ShelfAlign {
  left,
  center,
  right;

  static ShelfAlign fromName(Object? name) =>
      ShelfAlign.values.where((a) => a.name == name).firstOrNull ?? ShelfAlign.left;
}

class Location {
  Location({
    this.id,
    this.uid,
    required this.name,
    this.parentId,
    this.order = 0,
    this.sides,
    this.shelfKey,
    this.full = false,
    this.align = ShelfAlign.left,
    this.colors,
    this.furniture,
  });

  int? id;

  /// Identificativo uguale su tutti i dispositivi (vedi [Item.uid]).
  String? uid;
  String name;

  /// Luogo che lo contiene; null per i luoghi di primo livello.
  int? parentId;

  /// Ordine tra i luoghi con lo stesso genitore.
  int order;

  /// Solo per una libreria disegnata: i suoi lati, da sinistra.
  List<BookcaseSide>? sides;

  /// Solo per un ripiano di una libreria disegnata: il suo [ShelfSpec.key].
  int? shelfKey;

  /// Solo per un ripiano: l'utente dice che è pieno, cioè che i volumi
  /// registrati occupano tutta la sua larghezza. Nel disegno i dorsi si
  /// allargano (o si stringono) finché lo riempiono, e da questi ripiani
  /// l'app impara quanto sono spessi davvero i libri.
  bool full;

  /// Solo per un ripiano: dove stanno i volumi se non lo riempiono.
  ShelfAlign align;

  /// Solo per una libreria disegnata: i colori scelti per le sue parti
  /// (null: i colori predefiniti).
  BookcaseColors? colors;

  /// Solo per un mobile disegnato che non è una libreria né delle mensole:
  /// che mobile è. Per sapere come disegnarlo si usa [shape].
  Furniture? furniture;

  /// La forma del mobile; null se si disegna come una libreria o delle
  /// mensole. Una forma propria vale per un mobile con un lato solo: se una
  /// versione vecchia dell'app ne ha fatto una libreria ad angolo, resta quella.
  Furniture? get shape => furniture != null && sides?.length == 1 && sides!.single.framed ? furniture : null;

  bool get isBookcase => sides != null && sides!.isNotEmpty;
  bool get isBookcaseShelf => shelfKey != null;

  /// Tutti i ripiani della libreria, lato per lato.
  Iterable<ShelfSpec> get allShelves => sides?.expand((s) => s.shelves) ?? const [];

  int get nextShelfKey => allShelves.fold(0, (m, s) => s.key > m ? s.key : m) + 1;

  /// Libreria con fianchi e ripiani tutti uguali, ricavati dalle misure esterne.
  static List<BookcaseSide> uniformLayout({
    required int columns,
    required int rows,
    required double widthCm,
    required double heightCm,
  }) {
    final w = _half((widthCm - 2 * bookcaseFrameCm - (columns - 1) * bookcasePlankCm) / columns);
    final h = _half((heightCm - 2 * bookcaseFrameCm - (rows - 1) * bookcasePlankCm) / rows);
    var key = 0;
    return [
      BookcaseSide(widthCm: widthCm, heightCm: heightCm, shelves: [
        for (var r = 0; r < rows; r++)
          for (var c = 0; c < columns; c++)
            ShelfSpec(
              key: ++key,
              xCm: bookcaseFrameCm + c * (w + bookcasePlankCm),
              yCm: bookcaseFrameCm + (rows - 1 - r) * (h + bookcasePlankCm),
              widthCm: w,
              heightCm: h,
              autoHeight: true,
            ),
      ]),
    ];
  }

  /// Mensole a parete una sopra l'altra, distanziate di [gapCm].
  static List<BookcaseSide> wallShelves({required int count, required double widthCm, double gapCm = 35}) {
    final height = 40 + count * gapCm;
    return [
      BookcaseSide(widthCm: widthCm + 20, heightCm: height, framed: false, shelves: [
        for (var i = 0; i < count; i++)
          ShelfSpec(key: i + 1, xCm: 10, yCm: 40 + (count - 1 - i) * gapCm, widthCm: widthCm,
              heightCm: gapCm - bookcasePlankCm,
              autoHeight: true),
      ]),
    ];
  }

  static double _half(double v) => (v * 2).roundToDouble() / 2;

  Map<String, Object?> toMap() => {
        'uid': uid,
        'name': name,
        'parentId': parentId,
        'order': order,
        'sides': sides?.map((s) => s.toMap()).toList(),
        'shelfKey': shelfKey,
        if (full) 'full': true,
        if (align != ShelfAlign.left) 'align': align.name,
        if (colors != null && !colors!.isEmpty) 'colors': colors!.toMap(),
        if (furniture != null) 'furniture': furniture!.toMap(),
      }..removeWhere((_, v) => v == null);

  factory Location.fromMap(Map<String, Object?> m, {int? id}) {
    List<BookcaseSide>? sides;
    if (m['sides'] is List) {
      sides = [for (final s in m['sides'] as List) BookcaseSide.fromMap((s as Map).cast<String, Object?>())];
    } else if (m['columns'] is num && m['rows'] is num) {
      // Formato compatto: colonne e ripiani tutti uguali.
      sides = uniformLayout(
        columns: (m['columns'] as num).toInt(),
        rows: (m['rows'] as num).toInt(),
        widthCm: (m['widthCm'] as num?)?.toDouble() ?? 160,
        heightCm: (m['heightCm'] as num?)?.toDouble() ?? 200,
      );
    }
    return Location(
      id: id,
      uid: m['uid'] as String?,
      name: m['name'] as String? ?? '',
      parentId: (m['parentId'] as num?)?.toInt(),
      order: (m['order'] as num?)?.toInt() ?? 0,
      sides: sides,
      shelfKey: (m['shelfKey'] as num?)?.toInt() ??
          // Ripiano indicato solo per riga: non corrisponde a nessun ripiano e
          // viene tolto alla prima sistemazione (i volumi restano nella libreria).
          (m['row'] is num ? -1 : null),
      full: m['full'] as bool? ?? false,
      align: ShelfAlign.fromName(m['align']),
      colors: BookcaseColors.fromMap(m['colors']),
      furniture: Furniture.fromMap(m['furniture']),
    );
  }

  Location copy() => Location.fromMap(toMap(), id: id);
}
