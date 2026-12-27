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

import 'package:material_ui/material_ui.dart';

import '../data/library.dart';
import '../l10n/l10n.dart';
import '../models/item.dart';
import '../models/location.dart';
import '../models/purchase.dart';
import 'bookcase_view.dart';
import 'item_cover.dart';
import 'item_form.dart';
import 'item_status.dart';
import 'loan.dart';
import 'people_page.dart';
import 'shelf_strip.dart';

/// Apre la scheda a tutto schermo (telefono).
void openItem(BuildContext context, Library library, Item item) {
  Navigator.of(context).push(_itemRoute(library, item));
}

Route<void> _itemRoute(Library library, Item item) => MaterialPageRoute<void>(
      // Da Android 15 le pagine arrivano fin sotto la barra di sistema: senza
      // SafeArea «Modifica», «Duplica» ed «Elimina» ci finiscono dietro.
      builder: (_) => Scaffold(
        appBar: AppBar(),
        body: SafeArea(
          top: false,
          child: ItemDetail(library: library, itemId: item.id!),
        ),
      ),
    );

/// «Duplica»: apre il modulo per un nuovo volume che parte come copia di
/// [original] (stessa collana, stesso autore, stesso ripiano...). Salvata la
/// copia, ne mostra la scheda: con [onOpen] se la scheda sta accanto
/// all'elenco, altrimenti a tutto schermo sopra l'elenco. Un avviso offre di
/// duplicare ancora, per inserire di seguito tutti i volumi di una collana.
Future<void> duplicateItem(BuildContext context, Library library, Item original,
    {ValueChanged<Item>? onOpen}) async {
  final navigator = Navigator.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final t = context.l10n;
  final copy = await editItem(context, library, null, copyOf: original);
  if (copy == null || !navigator.mounted) return;
  if (onOpen != null) {
    onOpen(copy);
  } else {
    navigator.pushAndRemoveUntil(_itemRoute(library, copy), (route) => route.isFirst);
  }
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(t.addedToLibrary(copy.displayTitle)),
      persist: false,
      duration: const Duration(seconds: 8),
      action: SnackBarAction(
        label: t.duplicateAgain,
        onPressed: () {
          // La copia appena salvata, con le eventuali modifiche fatte nel frattempo.
          final latest = library.byId(copy.id!);
          if (latest != null && navigator.mounted) {
            duplicateItem(navigator.context, library, latest, onOpen: onOpen);
          }
        },
      ),
    ));
}

class ItemDetail extends StatelessWidget {
  const ItemDetail({super.key, required this.library, required this.itemId, this.onOpen});

  final Library library;
  final int itemId;

  /// Mostra la scheda di un altro oggetto al posto di questa (accanto
  /// all'elenco); null: la scheda è a tutto schermo.
  final ValueChanged<Item>? onOpen;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: library,
      builder: (context, _) {
        final item = library.byId(itemId);
        final t = context.l10n;
        if (item == null) return Center(child: Text(t.notFound));
        final text = Theme.of(context).textTheme;
        final scheme = Theme.of(context).colorScheme;
        String? date(DateTime? d) => d == null ? null : context.formatDate(d);
        final facts = <(String, String?)>[
          if (item.isMagazine) (t.fieldIssue, item.issueNumber),
          if (item.isMagazine) ('ISSN', item.issn),
          (t.fieldPublisher, item.publisher),
          (item.isMagazine ? t.fieldIssueDateShort : t.fieldPublishedShort, item.published),
          ('ISBN', item.isbn),
          (t.fieldPages, item.pages?.toString()),
          (
            t.fieldSize,
            [
              if (item.heightCm != null) t.sizeHeight(t.cm(item.heightCm!)),
              if (item.thicknessCm != null) t.sizeThickness(t.cm(item.thicknessCm!)),
            ].join(', '),
          ),
          (t.fieldLanguage, item.language),
          (t.fieldFormat, item.format),
          (t.fieldSeries, item.series),
          (t.fieldGenre, item.genre),
          // Con i lettori la data di lettura è di ciascuno (in «Letto da»).
          if (!library.shared) (t.fieldReadOn, date(item.readDate)),
          (t.fieldPurchaseDate, date(item.purchaseDate)),
          (t.fieldPurchaseStore, item.purchaseStore),
          (
            t.fieldPurchasePrice,
            item.purchasePrice == null ? null : formatPrice(item.purchasePrice!, item.purchaseCurrency, t.localeName),
          ),
          (t.fieldAddedOn, date(item.addedOn)),
        ].where((f) => f.$2 != null && f.$2!.isNotEmpty);
        final byline = item.isMagazine ? t.magazine : item.authorsLabel;

        return ListView(padding: const EdgeInsets.all(24), children: [
          Wrap(spacing: 20, runSpacing: 16, crossAxisAlignment: WrapCrossAlignment.end, children: [
            ItemCover(library: library, item: item, width: 112),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                SelectableText(item.displayTitle, style: text.headlineSmall),
                if (item.subtitle != null) Text(item.subtitle!, style: text.titleSmall),
                if (byline.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(byline, style: text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant)),
                ],
                const SizedBox(height: 8),
                _Rating(value: item.rating, onChanged: (r) => library.save(item.copy()..rating = r)),
              ]),
            ),
          ]),
          const SizedBox(height: 20),
          if (item.status.atHome) _WhereCard(library: library, item: item) else _StatusCard(library: library, item: item),
          if (item.isLoaned) ...[const SizedBox(height: 12), LoanCard(library: library, item: item)],
          const SizedBox(height: 16),
          Wrap(spacing: 8, runSpacing: 8, children: [
            // Con i lettori, «Letto» si segna persona per persona
            // (sotto, in «Letto da»).
            if (!library.shared)
              FilterChip(
                label: Text(item.read ? t.read : t.toRead),
                labelStyle: item.read ? Theme.of(context).chipTheme.secondaryLabelStyle : null,
                selected: item.read,
                onSelected: (v) => library.save(item.copy()..read = v),
              ),
            // Quando: la data conta nelle statistiche, anno per anno.
            if (!library.shared && item.read)
              ActionChip(
                avatar: const Icon(Icons.event_outlined, size: 18),
                label: Text(item.readDate == null ? t.readAddDate : context.formatDate(item.readDate!)),
                tooltip: t.fieldReadOn,
                onPressed: () => _pickReadDate(context, library, item),
              ),
            // Lo stato: «Ce l'ho» o «Lista desideri» (per «Letto in prestito» e
            // «Ceduto» c'è il riquadro qui sopra, con «Cambia»).
            if (item.status.atHome)
              ActionChip(
                avatar: Icon(statusIcon(item.status), size: 18),
                label: Row(mainAxisSize: MainAxisSize.min, children: [
                  Text(item.status.label),
                  const Icon(Icons.arrow_drop_down, size: 18),
                ]),
                tooltip: t.fieldStatus,
                onPressed: () => changeStatus(context, library, item),
              ),
            for (final t in item.tags) Chip(avatar: const Icon(Icons.sell_outlined, size: 16), label: Text(t)),
          ]),
          if (library.shared) ...[
            const SizedBox(height: 16),
            _HouseholdCard(library: library, item: item),
          ],
          const SizedBox(height: 16),
          for (final (label, value) in facts)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                SizedBox(width: 130, child: Text(label, style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant))),
                Expanded(child: SelectableText(value!)),
              ]),
            ),
          if (item.description != null) ...[
            const SizedBox(height: 16),
            Text(t.fieldDescription, style: text.titleSmall),
            const SizedBox(height: 4),
            SelectableText(item.description!),
          ],
          if (item.notes != null) ...[
            const SizedBox(height: 16),
            Text(t.fieldNotes, style: text.titleSmall),
            const SizedBox(height: 4),
            SelectableText(item.notes!),
          ],
          const SizedBox(height: 24),
          Wrap(spacing: 8, runSpacing: 8, children: [
            FilledButton.icon(
              onPressed: () => editItem(context, library, item),
              icon: const Icon(Icons.edit_outlined),
              label: Text(t.edit),
            ),
            Tooltip(
              message: t.duplicateTooltip,
              child: OutlinedButton.icon(
                onPressed: () => duplicateItem(context, library, item, onOpen: onOpen),
                icon: const Icon(Icons.content_copy),
                label: Text(t.duplicate),
              ),
            ),
            TextButton.icon(
              onPressed: () => _confirmDelete(context, item),
              icon: const Icon(Icons.delete_outline),
              label: Text(t.delete),
            ),
          ]),
        ]);
      },
    );
  }

  Future<void> _confirmDelete(BuildContext context, Item item) async {
    final t = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.deleteItemTitle),
        content: Text(t.deleteItemText(item.displayTitle)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(t.delete)),
        ],
      ),
    );
    if (ok == true) {
      await library.delete(item);
      if (context.mounted && Navigator.canPop(context)) Navigator.pop(context);
    }
  }
}

/// Al posto di «Dove si trova», per un volume «Letto in prestito» o «Ceduto»: lo
/// stato con i suoi dettagli e il pulsante per cambiarlo.
class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.library, required this.item});

  final Library library;
  final Item item;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final details = <(String, String?)>[
      if (item.status == ItemStatus.notMine) (t.fieldBorrowedFrom, item.borrowedFrom),
      if (item.status == ItemStatus.gone) ...[
        (t.fieldGoneHow, item.goneHow?.label),
        (t.fieldGoneOn, item.goneOn == null ? null : context.formatDate(item.goneOn!)),
        (t.fieldGoneTo, item.goneTo),
      ],
    ].where((d) => d.$2 != null && d.$2!.isNotEmpty);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(statusIcon(item.status), color: scheme.primary),
            const SizedBox(width: 8),
            Expanded(child: Text(item.status.label, style: text.titleMedium)),
            TextButton(onPressed: () => changeStatus(context, library, item), child: Text(t.change)),
          ]),
          const SizedBox(height: 4),
          for (final (label, value) in details)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                SizedBox(width: 100, child: Text(label, style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant))),
                Expanded(child: SelectableText(value!)),
              ]),
            ),
          const SizedBox(height: 4),
          Text(t.statusNoPlace, style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
        ]),
      ),
    );
  }
}

/// "Dove si trova": percorso, posto sul ripiano e il ripiano disegnato.
class _WhereCard extends StatelessWidget {
  const _WhereCard({required this.library, required this.item});

  final Library library;
  final Item item;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final text = Theme.of(context).textTheme;
    final path = library.pathOf(item.locationId);
    final shelf = path.isEmpty ? null : path.last;
    final parent = path.length < 2 ? null : path[path.length - 2];
    final bookcase = shelf != null && shelf.isBookcaseShelf && parent != null && parent.isBookcase ? parent : null;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(t.whereItIs, style: text.titleMedium)),
            TextButton(
              onPressed: () => editItem(context, library, item),
              child: Text(path.isEmpty ? t.placeSet : t.placeMove),
            ),
          ]),
          const SizedBox(height: 4),
          if (path.isEmpty)
            Text(t.noLocationYet)
          else ...[
            Text.rich(TextSpan(children: [
              for (final (i, loc) in path.indexed) ...[
                if (i > 0) const TextSpan(text: ' › '),
                TextSpan(text: loc.label, style: i == path.length - 1 ? const TextStyle(fontWeight: FontWeight.w600) : null),
              ],
              if (item.shelfPosition != null) TextSpan(text: ', ${t.fromLeft(t.ordinal(item.shelfPosition!))}'),
            ])),
            const SizedBox(height: 12),
            if (bookcase != null) ...[
              BookcaseView(
                library: library,
                bookcase: bookcase,
                highlightItemId: item.id,
                maxHeight: 320,
                onItemTap: (other) {
                  if (other.id != item.id) openItem(context, library, other);
                },
              ),
              const SizedBox(height: 12),
            ],
            ShelfStrip(
              items: library.itemsAt(item.locationId!),
              thicknessFactor: library.thicknessFactor,
              align: library.location(item.locationId)?.align ?? ShelfAlign.left,
              furniture: bookcase ?? (shelf!.isBookcase ? shelf : null),
              highlightId: item.id,
              onTap: (other) {
                if (other.id != item.id) openItem(context, library, other);
              },
            ),
          ],
        ]),
      ),
    );
  }
}

/// Fa scegliere quando si è letto un volume, in una biblioteca di una persona
/// sola (con i lettori la data è di ciascuno).
Future<void> _pickReadDate(BuildContext context, Library library, Item item) async {
  final today = DateTime.now();
  final before = item.readDate?.toLocal();
  final picked = await showDatePicker(
    context: context,
    initialDate: before == null || before.isAfter(today) || before.year < 1900 ? today : before,
    firstDate: DateTime(1900),
    lastDate: today,
    helpText: context.l10n.fieldReadOn,
  );
  final latest = library.byId(item.id!);
  if (picked != null && latest != null) await library.save(latest.copy()..readDate = picked);
}

/// Segna (o toglie) un lettore con un tocco; un avviso offre di aggiungere
/// la data di lettura.
/// «Di chi è» e «Letto da», quando la biblioteca è condivisa in casa
/// (scheda «Lettori»). «Letto da» si cambia con un tocco, come «Letto».
class _HouseholdCard extends StatelessWidget {
  const _HouseholdCard({required this.library, required this.item});

  final Library library;
  final Item item;

  Future<void> _markRead(BuildContext context, String name, bool value) async {
    final t = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    await library.save(item.copy()..setReadBy(name, value));
    if (!value || !context.mounted) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(t.readMarked(name)),
        persist: false,
        duration: const Duration(seconds: 8),
        action: SnackBarAction(
          label: t.readAddDate,
          onPressed: () async {
            final today = DateTime.now();
            final picked = await showDatePicker(
              context: context,
              initialDate: today,
              firstDate: DateTime(1900),
              lastDate: today,
              helpText: t.readByDate(name),
            );
            final latest = library.byId(item.id!);
            if (picked != null && latest != null) await library.save(latest.copy()..setReadBy(name, true, date: picked));
          },
        ),
      ));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final label = text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant);
    // Anche chi non è (più) nell'elenco, se il volume lo nomina.
    final readers = [...library.people, ...item.readBy.where((n) => !library.people.contains(n))];

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
            SizedBox(width: 90, child: Text(t.fieldOwners, style: label)),
            Expanded(
              child: item.owners.isEmpty
                  ? Text(t.notSpecified, style: label?.copyWith(fontStyle: FontStyle.italic))
                  : Wrap(spacing: 12, runSpacing: 6, children: [
                      for (final name in library.inPeopleOrder(item.owners))
                        Row(mainAxisSize: MainAxisSize.min, children: [
                          PersonAvatar(name: name, radius: 12, people: library.people),
                          const SizedBox(width: 6),
                          Text(name, style: text.bodyLarge),
                        ]),
                    ]),
            ),
            IconButton(
              tooltip: t.edit,
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.edit_outlined, size: 20),
              onPressed: () => editItem(context, library, item),
            ),
          ]),
          const SizedBox(height: 8),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(width: 90, child: Padding(padding: const EdgeInsets.only(top: 8), child: Text(t.fieldReadBy, style: label))),
            Expanded(
              child: Wrap(spacing: 8, runSpacing: 8, children: [
                for (final name in readers)
                  PersonChip(
                    name: name,
                    label: item.readOn[name] == null ? null : t.readByOn(name, context.formatDate(item.readOn[name]!)),
                    people: library.people,
                    selected: item.readBy.contains(name),
                    onSelected: (v) => _markRead(context, name, v),
                  ),
              ]),
            ),
          ]),
          if (item.read && item.readBy.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8, left: 90),
              child: Text(
                item.readDate == null ? t.readNobodySaid : t.readNobodySaidOn(context.formatDate(item.readDate!)),
                style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ),
        ]),
      ),
    );
  }
}

class _Rating extends StatelessWidget {
  const _Rating({required this.value, required this.onChanged});

  final int? value;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.secondary;
    return Row(mainAxisSize: MainAxisSize.min, children: [
      for (var i = 1; i <= 5; i++)
        IconButton(
          tooltip: context.l10n.ratingOf(i),
          visualDensity: VisualDensity.compact,
          icon: Icon(i <= (value ?? 0) ? Icons.star : Icons.star_border, color: color),
          onPressed: () => onChanged(value == i ? null : i),
        ),
    ]);
  }
}
