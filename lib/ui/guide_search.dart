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

/// La ricerca nella Guida. Lavora tutta sul dispositivo: quello che si scrive
/// non viene né salvato né mandato da nessuna parte.
///
/// Trova il paragrafo giusto anche se le parole non sono le stesse della
/// Guida: riconosce le forme di una parola (duplico, duplicare), i sinonimi e
/// le domande tipiche (guide_words.dart) e gli errori di battitura.
library;

import 'dart:math';

import 'guide_words.dart';

/// Un paragrafo della Guida, o una voce di un elenco con la frase che la
/// introduce («Qui puoi:»).
class GuidePassage {
  const GuidePassage(this.text, {this.lead, this.gap = false});

  final String text;

  /// Per una voce di un elenco, il numero del paragrafo che la introduce.
  final int? lead;

  bool get bullet => lead != null;

  /// Nel testo c'è una riga vuota prima di questo paragrafo.
  final bool gap;
}

/// I paragrafi di un argomento, nell'ordine in cui si leggono.
List<GuidePassage> guidePassages(String body) {
  final out = <GuidePassage>[];
  var lead = 0;
  var gap = false;
  for (final line in body.split('\n')) {
    if (line.trim().isEmpty) {
      gap = out.isNotEmpty;
      continue;
    }
    if (line.startsWith('• ')) {
      out.add(GuidePassage(line.substring(2), lead: lead, gap: gap));
    } else {
      lead = out.length;
      out.add(GuidePassage(line, gap: gap));
    }
    gap = false;
  }
  return out;
}

/// Un paragrafo trovato: l'argomento, il paragrafo e le radici delle parole da
/// evidenziare (vedi [GuideSearch.marks]).
class GuideHit {
  const GuideHit(this.section, this.passage, this.score, this.stems);

  final int section, passage;
  final double score;
  final Set<String> stems;
}

/// Che cosa può voler dire una parola cercata: le radici, con quanto contano, e
/// se è stata corretta da un errore di battitura.
typedef _Meanings = ({Map<String, double> stems, bool typo});

typedef _Token = ({String stem, int start, int end});

class _Entry {
  _Entry(this.section, this.passage, this.tokens, this.lead, this.title, this.hints);

  final int section, passage;
  final List<_Token> tokens;
  final Set<String> lead, title, hints;
  late final counts = () {
    final m = <String, int>{};
    for (final t in tokens) {
      m[t.stem] = (m[t.stem] ?? 0) + 1;
    }
    return m;
  }();
}

class GuideSearch {
  /// [topics] sono gli argomenti nella lingua dell'app, [words] le parole
  /// della stessa lingua.
  GuideSearch(List<({String title, String body})> topics, this.words) {
    for (final group in words.synonyms) {
      final stems = {for (final w in _words(group)) _learn(w)};
      for (final s in stems) {
        (_synonyms[s] ??= {}).addAll(stems.where((o) => o != s));
      }
    }
    for (var s = 0; s < topics.length; s++) {
      final title = {for (final t in _tokens(topics[s].title)) t.stem};
      final passages = guidePassages(topics[s].body);
      _passages.add(passages);
      for (var p = 0; p < passages.length; p++) {
        final text = passages[p].text;
        _entries.add(_Entry(
          s,
          p,
          _tokens(text),
          {if (passages[p].lead case final l?) for (final t in _tokens(passages[l].text)) t.stem},
          title,
          {
            for (final h in words.hints)
              if (text.contains(h.at)) for (final w in _words(h.words)) _learn(w),
          },
        ));
      }
    }
    var length = 0;
    for (final e in _entries) {
      length += e.tokens.length;
      for (final s in {...e.counts.keys, ...e.title, ...e.hints}) {
        _frequency[s] = (_frequency[s] ?? 0) + 1;
      }
    }
    _averageLength = _entries.isEmpty ? 1 : length / _entries.length;
  }

  final GuideWords words;
  final _entries = <_Entry>[];
  final _passages = <List<GuidePassage>>[];
  final _synonyms = <String, Set<String>>{};

  /// In quanti paragrafi compare ogni radice: più è rara, più conta.
  final _frequency = <String, int>{};

  /// Tutte le parole che la ricerca conosce (della Guida, dei sinonimi e delle
  /// domande tipiche), ognuna con la sua radice.
  final _forms = <String, String>{};
  double _averageLength = 1;

  /// Quanti paragrafi si propongono al massimo, in tutto e per argomento.
  static const maxHits = 6, maxPerTopic = 2;

  /// Se in [query] c'è qualcosa da cercare, e non solo «come si fa».
  bool canSearch(String query) => _terms(query).isNotEmpty;

  List<String> _terms(String query) => [
    for (final w in _words(query))
      if (w.length > 1 && !words.ignored.contains(w)) w,
  ];

  /// I paragrafi che rispondono a [query], dal più adatto.
  List<GuideHit> find(String query) {
    final terms = _terms(query);
    if (terms.isEmpty) return const [];
    final all = _words(query).toList();
    // L'ultima parola può essere ancora a metà.
    final typing = RegExp(r'[\p{L}\p{N}]$', unicode: true).hasMatch(query) && terms.last == all.last;
    // Una parola che la Guida non conosce pesa contro, ma non quanto una che c'è.
    final unknown = 0.6 * _weight(0);
    final wanted = <_Meanings>[];
    final seen = <String>{};
    var total = 0.0;
    for (var i = 0; i < terms.length; i++) {
      if (!seen.add(_stem(terms[i]))) continue;
      final meanings = _meanings(terms[i], typing: typing && i == terms.length - 1);
      total += meanings.stems.isEmpty ? unknown : meanings.stems.values.reduce(max) / (meanings.typo ? _typo : 1);
      if (meanings.stems.isNotEmpty) wanted.add(meanings);
    }

    final hits = <GuideHit>[];
    for (final e in _entries) {
      var score = 0.0, matched = 0.0;
      final found = <String>{};
      for (final meanings in wanted) {
        var text = 0.0, title = 0.0, lead = 0.0, hint = 0.0, best = 0.0;
        meanings.stems.forEach((stem, v) {
          final n = e.counts[stem];
          if (n != null) {
            // Ripetere una parola conta poco, e nei paragrafi lunghi un po' meno.
            final norm = 0.6 + 0.4 * e.tokens.length / _averageLength;
            text = max(text, v * n * 1.6 / (n + 0.6 * norm));
            found.add(stem);
          }
          if (e.title.contains(stem)) title = max(title, v);
          if (e.lead.contains(stem)) lead = max(lead, v);
          if (e.hints.contains(stem)) hint = max(hint, v);
          if (n != null || e.title.contains(stem) || e.lead.contains(stem) || e.hints.contains(stem)) best = max(best, v);
        });
        score += text + 0.7 * title + 0.3 * lead + 1.2 * hint;
        matched += meanings.typo ? best * _typo : best;
      }
      if (score == 0) continue;
      final coverage = min(1.0, matched / total);
      // Se quasi nulla di quello che si cerca è qui, meglio non proporlo.
      if (coverage < 0.35) continue;
      // A parità, prima l'inizio dell'argomento.
      score *= coverage * (e.passage == 0 ? 1.15 : 1);
      hits.add(GuideHit(e.section, e.passage, score, _toMark(found)));
    }
    hits.sort((a, b) {
      final s = b.score.compareTo(a.score);
      if (s != 0) return s;
      final t = a.section.compareTo(b.section);
      return t != 0 ? t : a.passage.compareTo(b.passage);
    });
    final out = <GuideHit>[];
    for (final h in hits) {
      if (h.score < hits.first.score * 0.5 || out.length == maxHits) break;
      final sameTopic = out.where((o) => o.section == h.section);
      if (sameTopic.length == maxPerTopic || sameTopic.any((o) => _together(o, h))) continue;
      out.add(h);
    }
    return out;
  }

  /// Una voce di un elenco e la frase che la introduce si leggono già insieme.
  bool _together(GuideHit a, GuideHit b) {
    final p = _passages[a.section];
    return p[a.passage].lead == b.passage || p[b.passage].lead == a.passage;
  }

  /// Le radici che rispondono a [word], con quanto contano.
  _Meanings _meanings(String word, {required bool typing}) {
    final out = <String, double>{};
    void add(String stem, double value) {
      if (_frequency.containsKey(stem) && value > (out[stem] ?? 0)) out[stem] = value;
    }

    void addWithSynonyms(String stem, double quality) {
      add(stem, quality * _rarity(stem));
      for (final s in _synonyms[stem] ?? const <String>{}) {
        // Un sinonimo raro non conta più della parola cercata.
        add(s, quality * 0.75 * min(_rarity(s), _rarity(stem)));
      }
    }

    final stem = _stem(word);
    addWithSynonyms(stem, 1);
    if (typing || (out.isEmpty && word.length >= 4)) {
      // Una parola ancora a metà, o una forma che la radice non riconosce.
      final start = typing ? word : stem;
      final known = out.isNotEmpty;
      _forms.forEach((form, s) {
        if (!form.startsWith(start)) return;
        if (known) {
          add(s, 0.5 * min(_rarity(s), _rarity(stem)));
        } else {
          _frequency.containsKey(s) ? add(s, 0.9 * _rarity(s)) : addWithSynonyms(s, 0.9);
        }
      });
    }
    if (out.isNotEmpty) return (stems: out, typo: false);

    // Un errore di battitura: le parole più vicine.
    int allowedFor(String s) => s.length >= 8 ? 2 : (s.length >= 5 ? 1 : 0);
    final allowed = allowedFor(word), stemAllowed = allowedFor(stem);
    var nearest = allowed + 1;
    final near = <String>{};
    _forms.forEach((form, s) {
      // Nelle parole corte l'iniziale deve essere giusta: «torta» non è «porta».
      if (word.length < 8 && form[0] != word[0]) return;
      // Nelle parole corte cambiare una lettera dà spesso un'altra parola
      // («torta» e «torna»): lì valgono solo lettere mancanti, in più o scambiate.
      final whole = editDistance(word, form, allowed, wrong: word.length > 5 ? 1 : 2);
      final root = editDistance(stem, s, stemAllowed, wrong: stem.length > 6 ? 1 : 2);
      if (whole > allowed && root > stemAllowed) return;
      final d = min(whole, root);
      if (d > nearest) return;
      if (d < nearest) near.clear();
      nearest = d;
      near.add(s);
    });
    for (final s in near) {
      addWithSynonyms(s, _typo);
    }
    return (stems: out, typo: true);
  }

  /// Quanto ci si fida di una parola corretta da un errore di battitura.
  static const _typo = 0.65;

  double _weight(int frequency) => log(1 + (_entries.length - frequency + 0.5) / (frequency + 0.5));

  double _rarity(String stem) => _weight(_frequency[stem] ?? 0);

  /// Una parola che è dappertutto («libro») si evidenzia solo se è l'unica.
  Set<String> _toMark(Set<String> found) {
    final rare = {
      for (final s in found)
        if ((_frequency[s] ?? 0) <= _entries.length / 4) s,
    };
    return rare.isEmpty ? found : rare;
  }

  /// Dove stanno, in un testo della Guida, le parole trovate da [hit].
  List<({int start, int end})> marks(GuideHit hit, String text) => [
    for (final t in _tokens(text))
      if (hit.stems.contains(t.stem)) (start: t.start, end: t.end),
  ];

  String _stem(String word) => words.stem(word);

  String _learn(String word) => _forms[word] ??= _stem(word);

  static final _word = RegExp(r'[\p{L}\p{N}]+', unicode: true);

  static Iterable<String> _words(String text) => _word.allMatches(text).map((m) => foldLetters(m[0]!));

  List<_Token> _tokens(String text) => [
    for (final m in _word.allMatches(text))
      if (foldLetters(m[0]!) case final w when !words.ignored.contains(w))
        (stem: _learn(w), start: m.start, end: m.end),
  ];
}

const _accented = 'àáâãäåèéêëìíîïòóôõöùúûüçñ';
const _plain = 'aaaaaaeeeeiiiiooooouuuucn';

/// Minuscole e senza accenti: «Perché» e «perche» sono la stessa parola.
String foldLetters(String s) {
  final out = StringBuffer();
  for (final c in s.toLowerCase().split('')) {
    final i = _accented.indexOf(c);
    out.write(i < 0 ? c : _plain[i]);
  }
  return out.toString();
}

/// Quante lettere sbagliate, mancanti, in più o scambiate ci sono tra [a] e
/// [b]; oltre [limit] il numero esatto non conta. Una lettera al posto di
/// un'altra vale [wrong].
int editDistance(String a, String b, int limit, {int wrong = 1}) {
  if ((a.length - b.length).abs() > limit) return limit + 1;
  var beforeLast = <int>[];
  var last = [for (var j = 0; j <= b.length; j++) j];
  for (var i = 1; i <= a.length; i++) {
    final row = List.filled(b.length + 1, i);
    for (var j = 1; j <= b.length; j++) {
      final same = a[i - 1] == b[j - 1];
      row[j] = min(min(last[j], row[j - 1]) + 1, last[j - 1] + (same ? 0 : wrong));
      if (i > 1 && j > 1 && a[i - 1] == b[j - 2] && a[i - 2] == b[j - 1]) {
        row[j] = min(row[j], beforeLast[j - 2] + 1);
      }
    }
    if (row.reduce(min) > limit) return limit + 1;
    beforeLast = last;
    last = row;
  }
  return last[b.length];
}
