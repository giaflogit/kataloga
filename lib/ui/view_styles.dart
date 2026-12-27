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
import 'item_cover.dart';
import 'item_status.dart';
import 'loan.dart';
import 'people_page.dart';
import 'spine_style.dart';
import 'view_settings.dart';

/// Il pannello «Vista» di «Libri»: aspetto dell'elenco, ordine e (sugli
/// schermi larghi) dove si apre la scheda. Le scelte si vedono subito.
Future<void> showViewSettings(
  BuildContext context,
  ViewSettings view,
  ValueChanged<ViewSettings> onChanged, {
  required bool wide,
}) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) {
      var v = view;
      return StatefulBuilder(
        builder: (context, setSheet) {
          final t = context.l10n;
          final text = Theme.of(context).textTheme;
          final scheme = Theme.of(context).colorScheme;
          void set(ViewSettings n) {
            setSheet(() => v = n);
            onChanged(n);
          }

          Widget choice<T>(T value, T current, String label, ValueChanged<T> onPick, {IconData? icon}) => ChoiceChip(
            avatar: icon == null ? null : Icon(icon, size: 18),
            label: Text(label),
            selected: value == current,
            showCheckmark: false,
            onSelected: (_) => onPick(value),
          );
          Widget section(String title) => Padding(
            padding: const EdgeInsets.only(top: 16, bottom: 8),
            child: Text(title, style: text.titleSmall),
          );

          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t.viewTitle, style: text.titleMedium),
                  section(t.viewList),
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    for (final (style, label, icon) in [
                      (ListStyle.rows, t.viewRows, Icons.view_agenda_outlined),
                      (ListStyle.compact, t.viewCompact, Icons.view_headline),
                      (ListStyle.table, t.viewTable, Icons.table_rows_outlined),
                      (ListStyle.grid, t.viewGrid, Icons.grid_view),
                    ])
                      choice(style, v.style, label, (s) => set(v.copyWith(style: s)), icon: icon),
                  ]),
                  section(t.viewSort),
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    for (final (sort, label) in [
                      (SortBy.title, t.sortTitle),
                      (SortBy.author, t.sortAuthor),
                      (SortBy.year, t.sortYear),
                      (SortBy.added, t.sortAdded),
                    ])
                      choice(sort, v.sort, label, (s) => set(v.copyWith(sort: s))),
                  ]),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(t.sortReverse),
                    value: v.reverse,
                    onChanged: (r) => set(v.copyWith(reverse: r)),
                  ),
                  if (wide) ...[
                    section(t.viewDetail),
                    Wrap(spacing: 8, runSpacing: 8, children: [
                      for (final (place, label, icon) in [
                        (DetailPlacement.right, t.detailRight, Icons.vertical_split_outlined),
                        (DetailPlacement.bottom, t.detailBottom, Icons.horizontal_split_outlined),
                        (DetailPlacement.full, t.detailFull, Icons.fullscreen),
                      ])
                        choice(place, v.detail, label, (p) => set(v.copyWith(detail: p)), icon: icon),
                    ]),
                    const SizedBox(height: 8),
                    Text(t.viewDetailHint, style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
                  ],
                  const SizedBox(height: 16),
                  Text(t.viewDeviceNote, style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

/// Elenco e scheda affiancati (o uno sopra l'altra, con [vertical]),
/// separati da un bordo che si trascina, come nei programmi di posta.
class SplitView extends StatelessWidget {
  const SplitView({
    super.key,
    required this.first,
    required this.second,
    required this.fraction,
    required this.onChanged,
    required this.onChangeEnd,
    this.vertical = false,
  });

  final Widget first;
  final Widget second;

  /// La parte di spazio che va a [first], da 0 a 1.
  final double fraction;
  final ValueChanged<double> onChanged;
  final VoidCallback onChangeEnd;
  final bool vertical;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final total = vertical ? constraints.maxHeight : constraints.maxWidth;
        // Nessuna delle due parti diventa troppo piccola per servire.
        final minFirst = vertical ? 260.0 : 320.0, minSecond = vertical ? 200.0 : 360.0;
        final size = (fraction * total).clamp(minFirst, (total - minSecond).clamp(minFirst, total));
        final handle = MouseRegion(
          cursor: vertical ? SystemMouseCursors.resizeRow : SystemMouseCursors.resizeColumn,
          child: Tooltip(
            message: context.l10n.resizeTooltip,
            waitDuration: const Duration(milliseconds: 600),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onHorizontalDragUpdate: vertical ? null : (d) => onChanged(((size + d.delta.dx) / total).clamp(0.0, 1.0)),
              onVerticalDragUpdate: vertical ? (d) => onChanged(((size + d.delta.dy) / total).clamp(0.0, 1.0)) : null,
              onHorizontalDragEnd: vertical ? null : (_) => onChangeEnd(),
              onVerticalDragEnd: vertical ? (_) => onChangeEnd() : null,
              child: SizedBox(
                width: vertical ? double.infinity : 12,
                height: vertical ? 12 : double.infinity,
                child: Stack(alignment: Alignment.center, children: [
                  vertical ? const Divider(height: 1) : const VerticalDivider(width: 1),
                  Container(
                    width: vertical ? 40 : 6,
                    height: vertical ? 6 : 40,
                    decoration: BoxDecoration(color: scheme.outline, borderRadius: BorderRadius.circular(3)),
                  ),
                ]),
              ),
            ),
          ),
        );
        return Flex(
          direction: vertical ? Axis.vertical : Axis.horizontal,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(width: vertical ? null : size, height: vertical ? size : null, child: first),
            handle,
            Expanded(child: second),
          ],
        );
      },
    );
  }
}

/// I volumi di «Libri» nell'aspetto scelto in «Vista».
class ItemsView extends StatelessWidget {
  const ItemsView({
    super.key,
    required this.library,
    required this.items,
    required this.view,
    required this.onSort,
    required this.onTap,
    required this.onLongPress,
    required this.rowBuilder,
    this.selectedId,
    this.picked,
  });

  final Library library;
  final List<Item> items;
  final ViewSettings view;
  final ValueChanged<SortBy> onSort;
  final ValueChanged<Item> onTap;
  final ValueChanged<Item> onLongPress;

  /// La riga «Con copertina», quella di sempre.
  final Widget Function(Item item, bool selected, bool? checked) rowBuilder;

  /// Il volume la cui scheda è aperta accanto; [picked]: i volumi scelti,
  /// null se non si stanno scegliendo volumi.
  final int? selectedId;
  final Set<int>? picked;

  bool? _checked(Item i) => picked?.contains(i.id);

  @override
  Widget build(BuildContext context) {
    const pad = EdgeInsets.fromLTRB(20, 0, 20, 96);
    switch (view.style) {
      case ListStyle.rows:
        return ListView.separated(
          padding: pad,
          itemCount: items.length,
          separatorBuilder: (_, _) => const Divider(),
          itemBuilder: (context, i) => rowBuilder(items[i], items[i].id == selectedId, _checked(items[i])),
        );
      case ListStyle.compact:
        return ListView.separated(
          padding: pad,
          itemCount: items.length,
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (context, i) => _CompactRow(
            library: library,
            item: items[i],
            selected: items[i].id == selectedId,
            checked: _checked(items[i]),
            onTap: () => onTap(items[i]),
            onLongPress: () => onLongPress(items[i]),
          ),
        );
      case ListStyle.table:
        return _TableView(
          library: library,
          items: items,
          view: view,
          onSort: onSort,
          selectedId: selectedId,
          checked: _checked,
          onTap: onTap,
          onLongPress: onLongPress,
        );
      case ListStyle.grid:
        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 128,
            mainAxisExtent: 226,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: items.length,
          itemBuilder: (context, i) => _GridTile(
            library: library,
            item: items[i],
            selected: items[i].id == selectedId,
            checked: _checked(items[i]),
            onTap: () => onTap(items[i]),
            onLongPress: () => onLongPress(items[i]),
          ),
        );
    }
  }
}

/// Chi ha letto il volume, con le iniziali (solo con i lettori).
class ReadersDots extends StatelessWidget {
  const ReadersDots({super.key, required this.library, required this.names, this.radius = 9});

  final Library library;
  final List<String> names;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      for (final name in library.inPeopleOrder(names))
        Padding(
          padding: const EdgeInsets.only(left: 2),
          child: Tooltip(message: name, child: PersonAvatar(name: name, radius: radius, people: library.people)),
        ),
    ]);
  }
}

Color _rowColor(BuildContext context, bool selected, bool? checked) =>
    selected || (checked ?? false) ? Theme.of(context).colorScheme.secondaryContainer : Colors.transparent;

class _CompactRow extends StatelessWidget {
  const _CompactRow({
    required this.library,
    required this.item,
    required this.selected,
    required this.checked,
    required this.onTap,
    required this.onLongPress,
  });

  final Library library;
  final Item item;
  final bool selected;
  final bool? checked;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final byline = item.isMagazine ? (item.published ?? t.magazine) : item.authorsLabel;
    return Material(
      color: _rowColor(context, selected, checked),
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: SizedBox(
          height: 44,
          child: Row(children: [
            if (checked != null) Checkbox(value: checked, onChanged: (_) => onTap()),
            Container(
              width: 6,
              height: 28,
              decoration: BoxDecoration(color: spineColorOf(item), borderRadius: BorderRadius.circular(2)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text.rich(
                TextSpan(children: [
                  TextSpan(text: item.displayTitle, style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
                  if (byline.isNotEmpty)
                    TextSpan(text: '  $byline', style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
                ]),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (item.isOverdue()) ...[OverdueMark(item: item), const SizedBox(width: 8)],
            if (library.shared && item.readBy.isNotEmpty)
              ReadersDots(library: library, names: item.readBy, radius: 8)
            else if (item.read)
              Text(t.read, style: text.labelSmall?.copyWith(color: scheme.onSurfaceVariant)),
            const SizedBox(width: 4),
          ]),
        ),
      ),
    );
  }
}

class _GridTile extends StatelessWidget {
  const _GridTile({
    required this.library,
    required this.item,
    required this.selected,
    required this.checked,
    required this.onTap,
    required this.onLongPress,
  });

  final Library library;
  final Item item;
  final bool selected;
  final bool? checked;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: _rowColor(context, selected, checked),
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Stack(children: [
              ItemCover(library: library, item: item, width: 96),
              if (item.isOverdue())
                Positioned(
                  left: 4,
                  top: 4,
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: scheme.surface, shape: BoxShape.circle),
                    child: Padding(padding: const EdgeInsets.all(3), child: OverdueMark(item: item)),
                  ),
                ),
              if (checked != null)
                Positioned(
                  right: 2,
                  top: 2,
                  child: Icon(checked! ? Icons.check_circle : Icons.radio_button_unchecked, color: scheme.primary),
                ),
            ]),
            const SizedBox(height: 6),
            Text(item.displayTitle, maxLines: 2, overflow: TextOverflow.ellipsis, style: text.labelLarge),
            if (library.shared && item.readBy.isNotEmpty) ...[
              const SizedBox(height: 4),
              ReadersDots(library: library, names: item.readBy, radius: 8),
            ],
          ]),
        ),
      ),
    );
  }
}

/// Una colonna della tabella: quanto è larga (in parti), da che larghezza
/// della finestra si vede, e per cosa si ordina toccandone il nome.
typedef _Column = ({String label, int flex, SortBy? sort, Widget Function(Item) cell});

class _TableView extends StatelessWidget {
  const _TableView({
    required this.library,
    required this.items,
    required this.view,
    required this.onSort,
    required this.selectedId,
    required this.checked,
    required this.onTap,
    required this.onLongPress,
  });

  final Library library;
  final List<Item> items;
  final ViewSettings view;
  final ValueChanged<SortBy> onSort;
  final int? selectedId;
  final bool? Function(Item) checked;
  final ValueChanged<Item> onTap;
  final ValueChanged<Item> onLongPress;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    Widget plain(String? s, {TextStyle? style}) =>
        Text(s ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: style ?? text.bodyMedium);
    String place(Item i) {
      if (statusLine(context, i) case final status?) return status;
      final path = library.pathOf(i.locationId);
      return path.length <= 2 ? path.map((l) => l.label).join(' › ') : path.skip(path.length - 2).map((l) => l.label).join(' › ');
    }

    return LayoutBuilder(builder: (context, constraints) {
      final w = constraints.maxWidth;
      final columns = <_Column>[
        (
          label: t.colTitle,
          flex: 5,
          sort: SortBy.title,
          cell: (i) => Row(children: [
            if (i.isOverdue()) ...[OverdueMark(item: i), const SizedBox(width: 6)],
            Expanded(child: plain(i.displayTitle, style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600))),
          ]),
        ),
        (label: t.colAuthor, flex: 3, sort: SortBy.author, cell: (i) => plain(i.authorsLabel)),
        if (w >= 760) (label: t.colPublisher, flex: 3, sort: null, cell: (i) => plain(i.publisher)),
        if (w >= 460) (label: t.colYear, flex: 1, sort: SortBy.year, cell: (i) => plain(yearOf(i)?.toString())),
        if (w >= 900) (label: t.colPlace, flex: 3, sort: null, cell: (i) => plain(place(i))),
        if (library.shared && w >= 1000)
          (
            label: t.fieldOwners,
            flex: 2,
            sort: null,
            cell: (i) => Align(alignment: Alignment.centerLeft, child: ReadersDots(library: library, names: i.owners)),
          ),
        if (library.shared && w >= 600)
          (
            label: t.fieldReadBy,
            flex: 2,
            sort: null,
            cell: (i) => Align(alignment: Alignment.centerLeft, child: ReadersDots(library: library, names: i.readBy)),
          )
        else if (w >= 600)
          (label: t.read, flex: 1, sort: null, cell: (i) => plain(i.read ? '✓' : '')),
      ];
      final selecting = items.isNotEmpty && checked(items.first) != null;
      Widget row(List<Widget> cells, {Widget? lead}) => Row(children: [
        ?lead,
        for (final (i, c) in cells.indexed)
          Expanded(
            flex: columns[i].flex,
            child: Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: c),
          ),
      ]);
      final header = Container(
        height: 40,
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: scheme.outline))),
        child: row(lead: selecting ? const SizedBox(width: 48) : null, [
          for (final c in columns)
            InkWell(
              onTap: c.sort == null ? null : () => onSort(c.sort!),
              child: Row(children: [
                Flexible(
                  child: Text(
                    c.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.labelLarge?.copyWith(
                      color: c.sort == view.sort ? scheme.primary : scheme.onSurfaceVariant,
                      fontWeight: c.sort == view.sort ? FontWeight.w700 : null,
                    ),
                  ),
                ),
                if (c.sort != null && c.sort == view.sort)
                  Icon(
                    // Anno e data partono dai più recenti: la freccia dice in che verso.
                    (view.reverse != (c.sort == SortBy.year || c.sort == SortBy.added))
                        ? Icons.arrow_downward
                        : Icons.arrow_upward,
                    size: 16,
                    color: scheme.primary,
                  ),
              ]),
            ),
        ]),
      );
      return Column(children: [
        Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: header),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 96),
            itemCount: items.length,
            itemBuilder: (context, n) {
              final item = items[n];
              final check = checked(item);
              return Material(
                color: item.id == selectedId || (check ?? false)
                    ? scheme.secondaryContainer
                    : n.isOdd
                    ? scheme.surfaceContainerLow
                    : Colors.transparent,
                child: InkWell(
                  onTap: () => onTap(item),
                  onLongPress: () => onLongPress(item),
                  child: SizedBox(
                    height: 40,
                    child: row(
                      lead: check == null ? null : Checkbox(value: check, onChanged: (_) => onTap(item)),
                      [for (final c in columns) c.cell(item)],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ]);
    });
  }
}
