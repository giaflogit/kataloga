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

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../data/library.dart';
import '../l10n/l10n.dart';
import '../lookup/book_lookup.dart';
import '../lookup/isbn.dart';
import '../lookup/online_lookup.dart';
import '../models/item.dart';
import 'linked_text.dart';
import 'online_consent.dart';

/// Il tempo minimo tra un libro e il successivo in «Cerca le copertine
/// mancanti»: i cataloghi chiedono di non mandare più di una richiesta al
/// secondo (Open Library), e il proxy è lo stesso per tutti.
const coverSearchInterval = Duration(milliseconds: 1500);

/// Dopo quanti libri di fila senza risposta da nessun catalogo la ricerca si
/// ferma da sola: probabilmente manca la rete, o il proxy non funziona.
const _offlineLimit = 3;

/// ⋮ › Cerca le copertine mancanti: cerca online, un libro alla volta, la
/// copertina dei volumi che non ce l'hanno e hanno un ISBN valido. Le
/// copertine che ci sono già non si toccano mai. Serve la ricerca online
/// accesa (se non c'è ancora una scelta, la chiede). Alla fine mostra le
/// copertine trovate e salva solo quelle che l'utente tiene.
Future<void> findMissingCovers(
  BuildContext context,
  Library library, {
  BookLookup? lookup,
  Duration interval = coverSearchInterval,
}) async {
  final t = context.l10n;
  final missing = library.items.where((i) => !i.hasCover && i.id != null).toList();
  if (missing.isEmpty) {
    _snack(context, t.coversAllPresent);
    return;
  }
  final todo = [for (final i in missing) if (toIsbn13(i.isbn) != null) i];
  if (todo.isEmpty) {
    await _info(context, t.coversNoIsbn(missing.length));
    return;
  }
  // L'utente ha già detto di no alla ricerca online: si accende solo da lì.
  if (onlineLookupAsked.value && !onlineLookup.value) {
    await _info(context, t.coversOffNotice);
    return;
  }
  final skipped = missing.length - todo.length;
  // Circa due secondi a libro.
  final minutes = (todo.length * 2 / 60).ceil().clamp(1, 1 << 20);
  final go = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      icon: const Icon(Icons.image_search),
      title: Text(t.coversConfirmTitle),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(t.coversConfirmText(todo.length)),
              if (skipped > 0) ...[const SizedBox(height: 8), Text(t.coversConfirmSkipped(skipped))],
              const SizedBox(height: 8),
              Text(t.coversConfirmRules(minutes)),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t.cancel)),
        FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(t.coversStart)),
      ],
    ),
  );
  if (go != true || !context.mounted) return;
  if (!await askOnlineLookup(context, library) || !context.mounted) return;
  final outcome = await showDialog<_Outcome>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _SearchDialog(items: todo, lookup: lookup ?? bookLookup, interval: interval),
  );
  if (outcome == null || !context.mounted) return;
  final chosen = await showDialog<Map<int, Uint8List>>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _ResultDialog(outcome: outcome),
  );
  if (chosen == null || chosen.isEmpty || !context.mounted) return;
  final saved = await library.addCovers(chosen);
  if (context.mounted) _snack(context, t.coversSaved(saved));
}

void _snack(BuildContext context, String text) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(text)));

Future<void> _info(BuildContext context, String text) => showDialog<void>(
  context: context,
  builder: (context) => AlertDialog(
    icon: const Icon(Icons.image_search),
    content: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 480), child: LinkedText(text)),
    actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(context.l10n.close))],
  ),
);

/// Com'è andata la ricerca: le copertine trovate (nell'ordine della ricerca)
/// e i conti per il riepilogo.
class _Outcome {
  _Outcome({
    required this.found,
    required this.searched,
    required this.total,
    required this.notFound,
    required this.unreachable,
    required this.offline,
  });

  final List<(Item, Uint8List)> found;
  final int searched, total, notFound, unreachable;

  /// Fermata da sola perché nessun catalogo rispondeva.
  final bool offline;
}

/// La ricerca in corso: un libro alla volta, con l'avanzamento, le ultime
/// copertine trovate e «Interrompi», che si ferma dopo il libro in corso.
class _SearchDialog extends StatefulWidget {
  const _SearchDialog({required this.items, required this.lookup, required this.interval});

  final List<Item> items;
  final BookLookup lookup;
  final Duration interval;

  @override
  State<_SearchDialog> createState() => _SearchDialogState();
}

class _SearchDialogState extends State<_SearchDialog> {
  final _found = <(Item, Uint8List)>[];
  int _done = 0, _notFound = 0, _unreachable = 0;
  bool _stopping = false;
  String? _current;

  @override
  void initState() {
    super.initState();
    _run();
  }

  Future<void> _run() async {
    var offlineInARow = 0;
    var offline = false;
    for (final item in widget.items) {
      if (_stopping || !mounted) break;
      setState(() => _current = item.displayTitle);
      final started = DateTime.now();
      final r = await widget.lookup.findCover(item.isbn!);
      if (!mounted) return;
      // Spenta nel frattempo: da qui non si chiede più niente.
      if (r.disabled) break;
      setState(() {
        _done++;
        if (r.cover case final cover?) {
          _found.add((item, cover));
        } else if (r.unreachable) {
          _unreachable++;
        } else {
          _notFound++;
        }
      });
      offlineInARow = r.offline ? offlineInARow + 1 : 0;
      if (offlineInARow >= _offlineLimit) {
        offline = true;
        break;
      }
      // Con calma: almeno [interval] tra un libro e l'altro, se si è chiesto
      // qualcosa ai cataloghi.
      final wait = widget.interval - DateTime.now().difference(started);
      if (!r.cached && wait > Duration.zero && !_stopping && item != widget.items.last) {
        await Future<void>.delayed(wait);
      }
    }
    if (!mounted) return;
    Navigator.pop(
      context,
      _Outcome(
        found: _found,
        searched: _done,
        total: widget.items.length,
        notFound: _notFound,
        unreachable: _unreachable,
        offline: offline,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final total = widget.items.length;
    final latest = _found.reversed.take(5).toList();
    return PopScope(
      canPop: false,
      child: AlertDialog(
        title: Text(t.coversProgressTitle),
        content: SizedBox(
          width: 380,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(t.coversProgress(_done, total)),
              const SizedBox(height: 8),
              LinearProgressIndicator(value: _done / total),
              const SizedBox(height: 12),
              Text(t.coversFoundSoFar(_found.length), style: text.titleSmall),
              const SizedBox(height: 8),
              // Le ultime copertine trovate, la più recente a sinistra.
              SizedBox(
                height: 74,
                child: Row(
                  children: [
                    for (final (item, cover) in latest)
                      Padding(
                        key: ValueKey(item.id),
                        padding: const EdgeInsets.only(right: 8),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(3),
                          child: Image.memory(cover, width: 50, height: 74, fit: BoxFit.cover, cacheHeight: 148),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _stopping ? t.coversStopping : _current ?? '',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: _stopping ? null : () => setState(() => _stopping = true), child: Text(t.stop)),
        ],
      ),
    );
  }
}

/// Il riepilogo e, se se ne sono trovate, le copertine da controllare: tutte
/// scelte all'inizio, un tocco ne scarta una (o la riprende). Restituisce le
/// copertine da salvare (id del volume → immagine), null per non salvarne
/// nessuna.
class _ResultDialog extends StatefulWidget {
  const _ResultDialog({required this.outcome});

  final _Outcome outcome;

  @override
  State<_ResultDialog> createState() => _ResultDialogState();
}

class _ResultDialogState extends State<_ResultDialog> {
  final _left = <int>{};

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final o = widget.outcome;
    final scheme = Theme.of(context).colorScheme;
    final kept = [for (final (item, cover) in o.found) if (!_left.contains(item.id)) (item, cover)];
    final summary = [
      t.coversSearched(o.searched, o.total),
      if (o.notFound > 0) t.coversNotFound(o.notFound),
      if (o.unreachable > 0) t.coversUnreachable(o.unreachable),
      if (o.offline) t.coversOffline,
    ].join('\n');
    return PopScope(
      canPop: false,
      child: AlertDialog(
        title: Text(t.coversResultTitle(o.found.length)),
        content: SizedBox(
          width: 560,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(summary),
              if (o.found.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(t.coversReviewHint, style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 12),
                Flexible(
                  child: GridView.builder(
                    shrinkWrap: true,
                    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 112,
                      mainAxisExtent: 196,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                    ),
                    itemCount: o.found.length,
                    itemBuilder: (context, n) {
                      final (item, cover) = o.found[n];
                      final keep = !_left.contains(item.id);
                      void toggle() => setState(() => keep ? _left.add(item.id!) : _left.remove(item.id));
                      return InkWell(
                        key: ValueKey(item.id),
                        onTap: toggle,
                        borderRadius: BorderRadius.circular(6),
                        child: Column(
                          children: [
                            Stack(
                              children: [
                                AnimatedOpacity(
                                  opacity: keep ? 1 : 0.3,
                                  duration: const Duration(milliseconds: 150),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(3),
                                    child: Image.memory(
                                      cover,
                                      width: 96,
                                      height: 142,
                                      fit: BoxFit.cover,
                                      cacheHeight: 284,
                                    ),
                                  ),
                                ),
                                Positioned(
                                  top: 2,
                                  right: 2,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(color: scheme.surface, shape: BoxShape.circle),
                                    child: Icon(
                                      keep ? Icons.check_circle : Icons.radio_button_unchecked,
                                      size: 26,
                                      color: keep ? scheme.primary : scheme.outline,
                                      semanticLabel: keep ? t.save : t.coversDiscard,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              item.displayTitle,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: keep ? null : scheme.onSurfaceVariant,
                                decoration: keep ? null : TextDecoration.lineThrough,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
        actions: o.found.isEmpty
            ? [TextButton(onPressed: () => Navigator.pop(context), child: Text(t.close))]
            : [
                TextButton(onPressed: () => Navigator.pop(context), child: Text(t.coversDiscard)),
                FilledButton(
                  onPressed: kept.isEmpty
                      ? null
                      : () => Navigator.pop<Map<int, Uint8List>>(context, {
                          for (final (item, cover) in kept) item.id!: cover,
                        }),
                  child: Text(t.coversSave(kept.length)),
                ),
              ],
      ),
    );
  }
}
