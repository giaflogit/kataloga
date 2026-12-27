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

import '../data/library.dart';
import '../models/item.dart';
import '../models/plain_text.dart';

/// Una riga di un grafico: un nome e quanti volumi. [label] null: quelli per
/// cui il dato non è indicato.
typedef StatsRow = ({String? label, int count});

/// I conti della biblioteca, tutti fatti sul dispositivo.
class LibraryStatistics {
  LibraryStatistics(this.library, {this.reader, DateTime? now}) : now = now ?? DateTime.now();

  final Library library;
  final DateTime now;

  /// Le letture di una persona sola, in una biblioteca condivisa; null: tutte.
  final String? reader;

  late final List<Item> atHome = library.items.where((i) => i.status == ItemStatus.have).toList();
  int get books => atHome.where((i) => !i.isMagazine).length;
  int get magazines => atHome.length - books;
  int get wished => library.items.where((i) => i.wishlist).length;
  int get loaned => atHome.where((i) => i.isLoaned).length;
  int get overdue => atHome.where((i) => i.isOverdue(now)).length;

  bool _isRead(Item i) => reader == null ? i.read : i.readBy.contains(reader);

  /// Letti, anche se non sono in casa (presi in prestito, o ceduti dopo).
  late final List<Item> read = library.items.where((i) => !i.wishlist && _isRead(i)).toList();
  int get toRead => atHome.where((i) => !_isRead(i)).length;
  int get pagesRead => read.fold(0, (n, i) => n + (i.pages ?? 0));

  /// Quando è stato letto: la data di chi si è scelto o, per tutti, l'ultima.
  DateTime? _readDate(Item i) {
    if (reader != null) return i.readOn[reader];
    final dates = [?i.readDate, ...i.readOn.values];
    return dates.isEmpty ? null : dates.reduce((a, b) => a.isAfter(b) ? a : b);
  }

  /// Dall'anno più recente, senza saltare gli anni in cui non si è letto.
  late final List<({int year, int count})> readPerYear = () {
    final years = <int, int>{};
    for (final i in read) {
      final year = _readDate(i)?.toLocal().year;
      if (year != null) years[year] = (years[year] ?? 0) + 1;
    }
    if (years.isEmpty) return const <({int year, int count})>[];
    final sorted = years.keys.toList()..sort();
    // Una data sbagliata di un secolo fa non deve allungare il grafico.
    final first = sorted.last - sorted.first < 15 ? sorted.first : sorted.last - 14;
    return [
      for (var y = sorted.last; y >= first; y--) (year: y, count: years[y] ?? 0),
    ];
  }();
  int get readWithoutDate => read.where((i) => _readDate(i) == null).length;

  /// Quanti voti da 5 a 1 stella.
  late final List<({int stars, int count})> ratings = [
    for (var s = 5; s >= 1; s--) (stars: s, count: library.items.where((i) => i.rating == s).length),
  ];
  double? get averageRating {
    final voted = ratings.fold(0, (n, r) => n + r.count);
    return voted == 0 ? null : ratings.fold(0, (n, r) => n + r.stars * r.count) / voted;
  }

  late final List<StatsRow> authors = _count((i) => i.authors, notSaid: false);
  late final List<StatsRow> publishers = _count((i) => [?i.publisher], notSaid: false);
  late final List<StatsRow> languages = _count((i) => [?i.language]);

  /// Un volume può avere più generi: «Storia, Viaggi».
  late final List<StatsRow> genres = _count((i) => (i.genre ?? '').split(RegExp(r'[,;]')));

  /// Le stanze (o i luoghi di primo livello).
  late final List<StatsRow> places = _count((i) => [?library.pathOf(i.locationId).firstOrNull?.label]);

  /// I decenni di pubblicazione, dal più recente; null: non indicato.
  late final List<({int? decade, int count})> decades = () {
    final counts = <int?, int>{};
    for (final i in atHome) {
      final year = int.tryParse(RegExp(r'(1[4-9]|20)\d\d').firstMatch(i.published ?? '')?.group(0) ?? '');
      final decade = year == null ? null : (year < 1900 ? 0 : year ~/ 10 * 10);
      counts[decade] = (counts[decade] ?? 0) + 1;
    }
    final keys = counts.keys.toList()..sort((a, b) => (b ?? -1).compareTo(a ?? -1));
    return [for (final k in keys) (decade: k, count: counts[k]!)];
  }();

  /// La spesa per ogni valuta, dalla più usata.
  late final List<({String? currency, double total, int count})> spent = () {
    final sums = <String?, (double, int)>{};
    for (final i in library.items) {
      if (i.wishlist || i.purchasePrice == null) continue;
      final (total, count) = sums[i.purchaseCurrency] ?? (0.0, 0);
      sums[i.purchaseCurrency] = (total + i.purchasePrice!, count + 1);
    }
    return [
      for (final e in sums.entries) (currency: e.key, total: e.value.$1, count: e.value.$2),
    ]..sort((a, b) => b.count.compareTo(a.count));
  }();

  /// Conta i valori di [of] tra i volumi in casa, dal più frequente. «Einaudi»
  /// e «EINAUDI» sono lo stesso: si mostra la forma più usata.
  List<StatsRow> _count(Iterable<String> Function(Item) of, {bool notSaid = true}) {
    final counts = <String, int>{}, spellings = <String, Map<String, int>>{};
    var missing = 0;
    for (final i in atHome) {
      final values = {
        for (final v in of(i))
          if (v.trim().isNotEmpty) plainWords(v).isEmpty ? v.trim() : plainWords(v): v.trim(),
      };
      if (values.isEmpty) missing++;
      for (final e in values.entries) {
        counts[e.key] = (counts[e.key] ?? 0) + 1;
        final forms = spellings[e.key] ??= {};
        forms[e.value] = (forms[e.value] ?? 0) + 1;
      }
    }
    // A parità, non quella tutta maiuscola o tutta minuscola.
    int weight(MapEntry<String, int> e) =>
        e.value * 2 + (e.key != e.key.toLowerCase() && e.key != e.key.toUpperCase() ? 1 : 0);
    String label(String key) => spellings[key]!.entries.reduce((a, b) => weight(b) > weight(a) ? b : a).key;
    final keys = counts.keys.toList()
      ..sort((a, b) => counts[b] != counts[a] ? counts[b]!.compareTo(counts[a]!) : a.compareTo(b));
    return [
      for (final k in keys) (label: label(k), count: counts[k]!),
      if (notSaid && missing > 0 && keys.isNotEmpty) (label: null, count: missing),
    ];
  }
}
