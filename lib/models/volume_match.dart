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

import 'dart:math';

import '../lookup/isbn.dart';
import 'item.dart';
import 'plain_text.dart';

/// Il numero del fascicolo distingue due riviste con la stessa testata.
String _titleKey(Item i) => '${plainWords(i.title)}|${i.isMagazine ? plainWords(i.issueNumber) : ''}';

Set<String> _authorWords(Iterable<String> authors) => {
  for (final a in authors)
    for (final w in plainWords(a).split(' '))
      if (w.length > 2 && !const {'the', 'von', 'van', 'del', 'della', 'aavv'}.contains(w)) w,
};

/// Se due elenchi di autori vanno d'accordo: almeno una parola in comune
/// («Tolkien» e «J.R.R. Tolkien»), con un errore di lettura tollerato nelle
/// parole lunghe. null se di uno dei due non si sa l'autore.
bool? _sameAuthors(Set<String> a, Set<String> b) =>
    a.isEmpty || b.isEmpty ? null : a.any((x) => b.any((y) => _sameWord(x, y)));

bool _sameWord(String a, String b) {
  if (a == b) return true;
  final longest = max(a.length, b.length);
  return longest >= 5 && editDistance(a, b, longest >= 9 ? 2 : 1) <= (longest >= 9 ? 2 : 1);
}

/// I volumi già in biblioteca, per riconoscere quelli di un elenco che ci
/// sono già.
class KnownVolumes {
  KnownVolumes(Iterable<Item> items) {
    items.forEach(add);
  }

  final _byIsbn = <String, Item>{};
  final _byTitle = <String, List<Item>>{};

  void add(Item item) {
    if (toIsbn13(item.isbn) case final isbn?) _byIsbn.putIfAbsent(isbn, () => item);
    (_byTitle[_titleKey(item)] ??= []).add(item);
  }

  /// Il volume uguale a [item], o null: lo stesso ISBN oppure lo stesso
  /// titolo e lo stesso autore. Con due ISBN diversi sono due edizioni.
  Item? find(Item item) {
    final isbn = toIsbn13(item.isbn);
    if (_byIsbn[isbn] case final same?) return same;
    final authors = _authorWords(item.authors);
    for (final other in _byTitle[_titleKey(item)] ?? const <Item>[]) {
      if (isbn != null && toIsbn13(other.isbn) != null) continue;
      if (_sameAuthors(authors, _authorWords(other.authors)) ?? true) return other;
    }
    return null;
  }
}

/// Com'è andato il confronto tra un libro visto in una foto e la biblioteca.
enum PhotoMatchKind {
  /// Riconosciuto senza dubbi.
  sure,

  /// C'è un volume che gli somiglia, o più d'uno: decide l'utente.
  unsure,

  /// In biblioteca non c'è.
  missing,
}

class PhotoMatch {
  const PhotoMatch(this.kind, [this.candidates = const []]);

  final PhotoMatchKind kind;

  /// I volumi che potrebbero essere, dal più probabile.
  final List<Item> candidates;

  Item? get item => candidates.firstOrNull;
}

/// Quanto si somigliano due volumi, da 0 a 1.
typedef _Score = ({double value, bool? author, bool sameIsbn});

class _Known {
  _Known(this.item)
    : titles = {
        _bare(plainWords(item.title)),
        if (item.subtitle != null) _bare(plainWords('${item.title} ${item.subtitle}')),
        if (item.isMagazine && item.issueNumber != null) _bare(plainWords('${item.title} ${item.issueNumber}')),
        if (item.series != null) _bare(plainWords('${item.series} ${item.title}')),
      }.where((t) => t.isNotEmpty).toList(),
      authors = _authorWords(item.authors),
      publisher = plainWords(item.publisher),
      isbn = toIsbn13(item.isbn);

  final Item item;
  final List<String> titles;
  final Set<String> authors;
  final String publisher;
  final String? isbn;
}

/// Senza l'articolo iniziale, che sul dorso o in catalogo spesso manca.
String _bare(String title) =>
    title.replaceFirst(RegExp(r'^(il|lo|la|i|gli|le|l|un|uno|una|the|a|an)\s+(?=\S)'), '');

/// Riconosce i libri di una foto ([listed], nell'ordine in cui stanno sullo
/// scaffale) tra i volumi della biblioteca. Lavora tutto sul dispositivo.
///
/// Sopporta gli errori di lettura (qualche lettera sbagliata, il sottotitolo
/// o l'autore che mancano). Un volume della biblioteca va a un solo libro
/// della foto, quello che gli somiglia di più.
List<PhotoMatch> matchPhoto(List<Item> listed, Iterable<Item> library) {
  final known = [for (final i in library) _Known(i)];
  // Per non confrontare tutto con tutto: i volumi per inizio di parola.
  final byWord = <String, Set<int>>{};
  final byIsbn = <String, List<int>>{};
  for (final (n, k) in known.indexed) {
    for (final w in _starts(k)) {
      (byWord[w] ??= {}).add(n);
    }
    if (k.isbn case final isbn?) (byIsbn[isbn] ??= []).add(n);
  }

  final scores = <Map<int, _Score>>[];
  for (final item in listed) {
    final seen = _Known(item);
    final near = <int>{for (final w in _starts(seen)) ...?byWord[w], ...?byIsbn[seen.isbn]};
    scores.add({
      for (final n in near)
        if (_compare(seen, known[n]) case final s when s.value >= _maybe) n: s,
    });
  }

  // Prima le coppie più simili; a parità, il libro che viene prima.
  final pairs = [
    for (final (row, found) in scores.indexed)
      for (final e in found.entries) (row: row, known: e.key, value: e.value.value),
  ]..sort((a, b) => b.value != a.value ? b.value.compareTo(a.value) : a.row.compareTo(b.row));
  final taken = <int>{};
  final best = <int, int>{};
  for (final p in pairs) {
    if (best.containsKey(p.row) || taken.contains(p.known)) continue;
    best[p.row] = p.known;
    taken.add(p.known);
  }

  return [
    for (final (row, found) in scores.indexed)
      if (best[row] case final chosen?)
        () {
          final others = [for (final n in found.keys) if (n != chosen && !taken.contains(n)) n]
            ..sort((a, b) => found[b]!.value.compareTo(found[a]!.value));
          final score = found[chosen]!;
          final rival = others.isEmpty ? 0.0 : found[others.first]!.value;
          // Sicuro: lo stesso ISBN, o un titolo quasi uguale di un autore che
          // non è un altro, senza un secondo volume altrettanto simile. Se
          // l'autore non si sa, il titolo deve essere proprio quello.
          final sure =
              known[chosen].item.status == ItemStatus.have &&
              (score.sameIsbn || score.value >= (score.author == true ? _sure : _sureWithoutAuthor)) &&
              score.author != false &&
              score.value - rival >= 0.04;
          return PhotoMatch(sure ? PhotoMatchKind.sure : PhotoMatchKind.unsure, [
            known[chosen].item,
            for (final n in others.take(4)) known[n].item,
          ]);
        }()
      else
        const PhotoMatch(PhotoMatchKind.missing),
  ];
}

const _maybe = 0.62, _sure = 0.84, _sureWithoutAuthor = 0.94;

Iterable<String> _starts(_Known k) => {
  for (final t in k.titles)
    for (final w in t.split(' '))
      if (w.length > 2) w.substring(0, 3) else if (t.length <= 3) t,
};

_Score _compare(_Known seen, _Known known) {
  if (seen.isbn != null && seen.isbn == known.isbn) return (value: 1.2, author: true, sameIsbn: true);
  var title = 0.0;
  for (final a in seen.titles) {
    for (final b in known.titles) {
      title = max(title, _similarTitles(a, b));
    }
  }
  final author = _sameAuthors(seen.authors, known.authors);
  var value = title * (author == false ? 0.8 : 1);
  // L'autore conferma un titolo letto male; l'editore distingue due edizioni.
  if (author == true) value += (1 - value) * 0.2;
  if (seen.publisher.isNotEmpty && known.publisher.isNotEmpty) {
    final same = seen.publisher.contains(known.publisher) || known.publisher.contains(seen.publisher);
    value += same ? 0.03 : -0.03;
  }
  return (value: title < 0.5 ? 0 : value, author: author, sameIsbn: false);
}

double _similarTitles(String a, String b) {
  if (a == b) return 1;
  final longest = max(a.length, b.length), shortest = min(a.length, b.length);
  final limit = (longest * 0.4).ceil();
  final d = editDistance(a, b, limit);
  var value = d > limit ? 0.0 : 1 - d / longest;
  final wa = a.split(' '), wb = b.split(' ');
  // Uno dei due è solo l'inizio dell'altro: manca il sottotitolo.
  final (few, many) = wa.length <= wb.length ? (wa, wb) : (wb, wa);
  var start = 0;
  while (start < few.length && _sameWord(few[start], many[start])) {
    start++;
  }
  if (start == few.length && shortest >= 5) value = max(value, few.length > 1 ? 0.93 : 0.8);
  // Le stesse parole in un altro ordine, o con qualcosa in mezzo.
  final common = few.where((w) => many.any((x) => _sameWord(w, x))).length;
  value = max(value, 2 * common / (few.length + many.length) * 0.95);
  // «Volume 1» e «volume 2» si somigliano, ma sono due libri.
  final na = _numbers(wa), nb = _numbers(wb);
  if (na.isNotEmpty && nb.isNotEmpty && na.intersection(nb).isEmpty) value *= 0.8;
  if (na.isEmpty != nb.isEmpty) value *= 0.95;
  return value;
}

Set<String> _numbers(List<String> words) => {
  for (final w in words)
    if (RegExp(r'^(\d+|[ivx]+)$').hasMatch(w)) w,
};
