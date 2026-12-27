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

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/library.dart';
import '../data/statistics.dart';
import '../l10n/l10n.dart';
import '../models/purchase.dart';

/// ⋮ › Statistiche: quanti volumi ci sono, quanti letti, e di chi, di che
/// genere, in che lingua e dove sono.
Future<void> openStatistics(BuildContext context, Library library) =>
    Navigator.of(context).push<void>(MaterialPageRoute(builder: (_) => StatisticsPage(library: library)));

/// Quante righe si mostrano negli elenchi lunghi (autori, editori…).
const _most = 10;

class StatisticsPage extends StatefulWidget {
  const StatisticsPage({super.key, required this.library});

  final Library library;

  @override
  State<StatisticsPage> createState() => _StatisticsPageState();
}

class _StatisticsPageState extends State<StatisticsPage> {
  String? _reader;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(t.statsTitle)),
      body: SafeArea(
        top: false,
        child: ListenableBuilder(
          listenable: widget.library,
          builder: (context, _) => widget.library.items.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Text(t.statsEmpty, textAlign: TextAlign.center),
                  ),
                )
              : _page(context),
        ),
      ),
    );
  }

  Widget _page(BuildContext context) {
    final t = context.l10n;
    final library = widget.library;
    final text = Theme.of(context).textTheme;
    final reader = library.people.contains(_reader) ? _reader : null;
    final s = LibraryStatistics(library, reader: reader);
    final number = NumberFormat.decimalPattern(t.localeName).format;
    final average = s.averageRating;

    List<_Bar> top(List<StatsRow> rows) {
      final named = rows.where((r) => r.label != null).toList();
      final others = named.skip(_most).fold(0, (n, r) => n + r.count);
      return [
        for (final r in named.take(_most)) _Bar(r.label!, r.count),
        if (others > 0) _Bar(t.statsOthers, others, quiet: true),
        for (final r in rows)
          if (r.label == null) _Bar(t.statsNotSaid, r.count, quiet: true),
      ];
    }

    final reading = [
      if (s.readPerYear.isNotEmpty)
        _Chart(
          title: t.statsPerYear,
          bars: [for (final y in s.readPerYear) _Bar('${y.year}', y.count)],
          total: s.read.length,
          note: s.readWithoutDate > 0 ? t.statsNoDate(s.readWithoutDate) : null,
        ),
      if (average != null)
        _Chart(
          title: t.statsRatings,
          bars: [for (final r in s.ratings) _Bar(t.statsStars(r.stars), r.count)],
          note: t.statsAverage(NumberFormat('0.0', t.localeName).format(average)),
        ),
    ];
    // Gli autori e gli editori solo se qualcuno compare più di una volta: un
    // elenco di «1» non dice niente.
    bool repeats(List<StatsRow> rows) => rows.isNotEmpty && rows.first.count > 1;
    final collection = [
      if (s.genres.isNotEmpty) _Chart(title: t.statsGenres, bars: top(s.genres), total: s.atHome.length),
      if (repeats(s.authors))
        _Chart(title: t.statsAuthors, bars: top(s.authors.take(_most).toList()), total: s.atHome.length),
      if (s.languages.isNotEmpty) _Chart(title: t.statsLanguages, bars: top(s.languages), total: s.atHome.length),
      if (repeats(s.publishers))
        _Chart(title: t.statsPublishers, bars: top(s.publishers.take(_most).toList()), total: s.atHome.length),
      if (s.decades.any((d) => d.decade != null))
        _Chart(
          title: t.statsDecades,
          bars: [
            for (final d in s.decades)
              switch (d.decade) {
                null => _Bar(t.statsNotSaid, d.count, quiet: true),
                0 => _Bar(t.statsBefore('1900'), d.count),
                final from => _Bar(t.statsDecade('$from', '${from + 9}'), d.count),
              },
          ],
          total: s.atHome.length,
        ),
      if (s.places.isNotEmpty) _Chart(title: t.statsPlaces, bars: top(s.places), total: s.atHome.length),
      if (s.spent.isNotEmpty)
        _Panel(
          title: t.statsSpent,
          children: [
            for (final p in s.spent) ...[
              Text(formatPrice(p.total, p.currency, t.localeName), style: text.headlineSmall),
              Text(t.statsSpentNote(p.count), style: _quiet(context)),
              const SizedBox(height: 8),
            ],
          ],
        ),
    ];

    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth > 1140 ? 1100.0 : box.maxWidth - 40;
        final columns = width >= 760 ? 2 : 1;
        Widget grid(List<Widget> panels) => _Columns(columns: columns, children: panels);
        return ListView(
          padding: EdgeInsets.symmetric(horizontal: (box.maxWidth - width) / 2, vertical: 16),
          children: [
            _Tiles(
              children: [
                _Tile(t.statsHome, number(s.atHome.length)),
                if (s.magazines > 0) ...[
                  _Tile(t.statsBooks, number(s.books)),
                  _Tile(t.statsMagazines, number(s.magazines)),
                ],
                if (s.loaned > 0)
                  _Tile(t.statsLoaned, number(s.loaned), note: s.overdue > 0 ? t.statsOverdue(s.overdue) : null),
                if (s.wished > 0) _Tile(t.wishlist, number(s.wished)),
              ],
            ),
            const SizedBox(height: 28),
            Text(t.statsReading, style: text.titleLarge),
            const SizedBox(height: 12),
            if (library.shared) ...[
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final name in [null, ...library.people])
                    ChoiceChip(
                      label: Text(name ?? t.statsEveryone),
                      selected: reader == name,
                      onSelected: (_) => setState(() => _reader = name),
                    ),
                ],
              ),
              const SizedBox(height: 12),
            ],
            _Tiles(
              children: [
                _Tile(t.statsRead, number(s.read.length)),
                _Tile(t.statsToRead, number(s.toRead)),
                if (s.pagesRead > 0) _Tile(t.statsPages, number(s.pagesRead)),
              ],
            ),
            const SizedBox(height: 12),
            grid(reading),
            if (collection.isNotEmpty) ...[
              const SizedBox(height: 28),
              Text(t.statsCollection, style: text.titleLarge),
              const SizedBox(height: 12),
              grid(collection),
            ],
          ],
        );
      },
    );
  }
}

TextStyle? _quiet(BuildContext context) =>
    Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant);

/// I riquadri in una o due colonne.
class _Columns extends StatelessWidget {
  const _Columns({required this.columns, required this.children});

  final int columns;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (var c = 0; c < columns; c++) ...[
        if (c > 0) const SizedBox(width: 12),
        Expanded(
          child: Column(
            children: [
              for (final (n, child) in children.indexed)
                if (n % columns == c) Padding(padding: const EdgeInsets.only(bottom: 12), child: child),
            ],
          ),
        ),
      ],
    ],
  );
}

/// I numeri in evidenza: larghi uguali, e alti uguali quelli della stessa riga.
class _Tiles extends StatelessWidget {
  const _Tiles({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      const gap = 12.0;
      final least = MediaQuery.textScalerOf(context).scale(104);
      final perRow = ((box.maxWidth + gap) ~/ (least + gap)).clamp(1, 6);
      final width = math.min(172.0, (box.maxWidth - gap * (perRow - 1)) / perRow);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var first = 0; first < children.length; first += perRow)
            Padding(
              padding: EdgeInsets.only(top: first == 0 ? 0 : gap),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (n, tile) in children.skip(first).take(perRow).indexed) ...[
                      if (n > 0) const SizedBox(width: gap),
                      SizedBox(width: width, child: tile),
                    ],
                  ],
                ),
              ),
            ),
        ],
      );
    },
  );
}

/// Un numero in evidenza con il suo nome.
class _Tile extends StatelessWidget {
  const _Tile(this.label, this.value, {this.note});

  final String label, value;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: _quiet(context)),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(value, style: text.headlineMedium),
              ),
              if (note != null)
                Text(
                  note!,
                  style: text.bodyMedium?.copyWith(color: scheme.error, fontWeight: FontWeight.w600),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    ),
  );
}

class _Bar {
  const _Bar(this.label, this.count, {this.quiet = false});

  final String label;
  final int count;

  /// «Altri» e «Non indicato»: ci sono, ma non sono una voce come le altre.
  final bool quiet;
}

/// Un grafico a barre orizzontali di un solo colore, con il nome a sinistra e
/// il numero in fondo alla barra. Se [total] è dato, passando sopra una riga
/// (o tenendola premuta) si legge anche la percentuale.
class _Chart extends StatelessWidget {
  const _Chart({required this.title, required this.bars, this.total, this.note});

  final String title;
  final List<_Bar> bars;
  final int? total;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final longest = bars.fold<int>(1, (m, b) => b.count > m ? b.count : m);
    final sum = total ?? bars.fold<int>(0, (n, b) => n + b.count);
    return _Panel(
      title: title,
      children: [
        LayoutBuilder(
          builder: (context, box) {
            // I nomi in una colonna: larga quanto basta, al massimo metà.
            final style = text.bodyMedium!;
            final widest = bars.fold(0.0, (w, b) {
              final p = TextPainter(
                text: TextSpan(text: b.label, style: style),
                textDirection: Directionality.of(context),
                textScaler: MediaQuery.textScalerOf(context),
                maxLines: 1,
              )..layout();
              final width = p.width;
              p.dispose();
              return width > w ? width : w;
            });
            final names = (widest + 1).clamp(0.0, box.maxWidth * 0.45);
            return Column(
              children: [
                for (final b in bars)
                  Tooltip(
                    message: t.statsBar(b.label, b.count, sum == 0 ? 0 : (b.count * 100 / sum).round()),
                    child: Semantics(
                      label: '${b.label}: ${b.count}',
                      excludeSemantics: true,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            SizedBox(
                              width: names,
                              child: Text(b.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: style),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: LayoutBuilder(
                                builder: (context, space) {
                                  // Il posto per il numero in fondo alla barra.
                                  final room = (space.maxWidth - 46).clamp(0.0, double.infinity);
                                  return Row(
                                    children: [
                                      Container(
                                        width: b.count == 0
                                            ? 0
                                            : (room * b.count / longest).clamp(3.0, double.infinity),
                                        height: 14,
                                        decoration: BoxDecoration(
                                          color: b.quiet ? scheme.outlineVariant : scheme.primary,
                                          borderRadius: const BorderRadius.horizontal(right: Radius.circular(4)),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Text('${b.count}', style: style),
                                    ],
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        if (note != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(note!, style: _quiet(context)),
          ),
      ],
    );
  }
}
