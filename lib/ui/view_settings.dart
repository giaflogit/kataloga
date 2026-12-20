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

import 'dart:convert';

import '../models/item.dart';

/// Come si vedono i volumi in «Libri», scelto con il pulsante «Vista», come
/// nei programmi di posta: l'aspetto dell'elenco, l'ordine e, sugli schermi
/// larghi, dove si apre la scheda. Vale per il dispositivo, non si
/// sincronizza (ogni schermo ha le sue misure).
enum ListStyle { rows, compact, table, grid }

enum SortBy { title, author, year, added }

enum DetailPlacement { right, bottom, full }

class ViewSettings {
  const ViewSettings({
    this.style = ListStyle.rows,
    this.sort = SortBy.title,
    this.reverse = false,
    this.detail = DetailPlacement.right,
    this.splitRight,
    this.splitBottom,
  });

  final ListStyle style;
  final SortBy sort;
  final bool reverse;
  final DetailPlacement detail;

  /// Quanta parte della finestra va all'elenco (da 0 a 1), con la scheda a
  /// destra o sotto; null: la misura di partenza.
  final double? splitRight;
  final double? splitBottom;

  ViewSettings copyWith({
    ListStyle? style,
    SortBy? sort,
    bool? reverse,
    DetailPlacement? detail,
    double? splitRight,
    double? splitBottom,
  }) => ViewSettings(
    style: style ?? this.style,
    sort: sort ?? this.sort,
    reverse: reverse ?? this.reverse,
    detail: detail ?? this.detail,
    splitRight: splitRight ?? this.splitRight,
    splitBottom: splitBottom ?? this.splitBottom,
  );

  String encode() => jsonEncode({
    'style': style.name,
    'sort': sort.name,
    if (reverse) 'reverse': true,
    'detail': detail.name,
    'splitRight': ?splitRight,
    'splitBottom': ?splitBottom,
  });

  static ViewSettings decode(String? s) {
    if (s == null) return const ViewSettings();
    try {
      final m = jsonDecode(s) as Map<String, Object?>;
      T pick<T extends Enum>(List<T> values, Object? name, T fallback) =>
          values.where((v) => v.name == name).firstOrNull ?? fallback;
      return ViewSettings(
        style: pick(ListStyle.values, m['style'], ListStyle.rows),
        sort: pick(SortBy.values, m['sort'], SortBy.title),
        reverse: m['reverse'] == true,
        detail: pick(DetailPlacement.values, m['detail'], DetailPlacement.right),
        splitRight: (m['splitRight'] as num?)?.toDouble(),
        splitBottom: (m['splitBottom'] as num?)?.toDouble(),
      );
    } catch (_) {
      return const ViewSettings();
    }
  }
}

/// [items] nell'ordine scelto. Anno e data di aggiunta partono dai più
/// recenti, titolo e autore dalla A; [ViewSettings.reverse] li rovescia. A
/// parità, e per i volumi senza autore o anno (sempre in fondo), conta il
/// titolo.
List<Item> sortItems(List<Item> items, ViewSettings v) {
  String title(Item i) => i.displayTitle.toLowerCase();
  int byTitle(Item a, Item b) => title(a).compareTo(title(b));
  int Function(Item, Item) cmp;
  switch (v.sort) {
    case SortBy.title:
      cmp = (a, b) => v.reverse ? byTitle(b, a) : byTitle(a, b);
    case SortBy.author:
      cmp = (a, b) => _missingLast(authorKey(a), authorKey(b), descending: v.reverse) ?? byTitle(a, b);
    case SortBy.year:
      cmp = (a, b) => _missingLast(yearOf(a), yearOf(b), descending: !v.reverse) ?? byTitle(a, b);
    case SortBy.added:
      cmp = (a, b) => v.reverse ? a.addedOn.compareTo(b.addedOn) : b.addedOn.compareTo(a.addedOn);
  }
  return [...items]..sort(cmp);
}

/// Confronta due valori mettendo in fondo quelli che mancano; null se sono uguali.
int? _missingLast<T extends Comparable<Object>>(T? a, T? b, {required bool descending}) {
  if (a == null && b == null) return null;
  if (a == null) return 1;
  if (b == null) return -1;
  final c = descending ? b.compareTo(a) : a.compareTo(b);
  return c == 0 ? null : c;
}

/// Il cognome del primo autore (l'ultima parola di «Nome Cognome»), per
/// l'ordine; «Cognome, Nome» ha già il cognome davanti.
String? authorKey(Item i) {
  final a = i.authors.firstOrNull?.trim();
  if (a == null || a.isEmpty) return null;
  if (a.contains(',')) return a.replaceAll(',', ' ').replaceAll(RegExp(r'\s+'), ' ').toLowerCase();
  final parts = a.split(RegExp(r'\s+'));
  return '${parts.last} ${parts.take(parts.length - 1).join(' ')}'.toLowerCase();
}

int? yearOf(Item i) => int.tryParse(RegExp(r'\d{4}').firstMatch(i.published ?? '')?.group(0) ?? '');
