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
import '../models/book_size.dart';
import '../models/furniture.dart';
import '../models/item.dart';
import '../models/location.dart';
import 'bookcase_colors.dart';
import 'bookcase_editor.dart';
import 'bookcase_view.dart';
import 'drag.dart';
import 'home_page.dart' show wideLayout;
import 'house_view.dart';
import 'item_cover.dart';
import 'item_detail.dart';
import 'place_dialog.dart';
import 'shelf_photo.dart';
import 'shelf_strip.dart';

/// Gli scaffali: si scende di livello in livello (stanza › mobile › ripiano)
/// e in ogni luogo si vedono i luoghi che contiene e i volumi in ordine.
class ShelvesPage extends StatefulWidget {
  const ShelvesPage({super.key, required this.library});

  final Library library;

  @override
  State<ShelvesPage> createState() => _ShelvesPageState();
}

class _ShelvesPageState extends State<ShelvesPage> {
  int? _currentId;

  Library get library => widget.library;

  /// Aggiunge un luogo dentro [parentId] (di solito quello che si sta
  /// guardando); [depth] è il suo livello: 0 stanza, 1 mobile, 2 ripiano.
  /// Una libreria appena disegnata si apre subito.
  Future<void> _add(int? parentId, int depth) async {
    final saved = await addPlace(context, library, parentId: parentId, depth: depth);
    if (saved != null && saved.isBookcase && mounted) setState(() => _currentId = saved.id);
  }

  void _setDrawings(bool on) {
    library.setShelvesView(on ? 'drawings' : 'list');
    setState(() {});
  }

  Future<void> _measures(Location bookcase) => editBookcase(context, library, bookcase);

  Future<void> _type(Location furniture) => changeFurniture(context, library, furniture);

  Future<void> _colors(Location bookcase) => editBookcaseColors(context, library, bookcase);

  /// Cambia il nome di un luogo. Un ripiano di una libreria disegnata si può
  /// lasciare senza nome: riprende quello automatico («Ripiano 3»).
  Future<void> _rename(Location loc) async {
    final t = context.l10n;
    final parent = library.location(loc.parentId);
    final drawnShelf = loc.isBookcaseShelf && parent != null && parent.isBookcase;
    final auto = drawnShelf ? Location(name: Library.autoShelfNames(parent)[loc.shelfKey] ?? '', shelfKey: loc.shelfKey).label : null;
    final custom = !Library.isAutoShelfName(loc.name, parent);
    final name = await askPlaceName(
      context,
      // Un nome automatico non si riscrive: il campo resta vuoto.
      initial: drawnShelf && !custom ? '' : loc.label,
      autoName: auto,
      suggestions: drawnShelf ? const [] : placeSuggestions(t, placeLevel(library.pathOf(loc.id).length - 1)),
      taken: [
        for (final l in library.childrenOf(loc.parentId))
          if (l.id != loc.id) l.label,
      ],
    );
    if (name == null || !mounted) return;
    if (name.isEmpty) {
      if (drawnShelf) await library.resetShelfName(loc);
      return;
    }
    if (name == loc.label) return;
    await library.saveLocation(loc..name = name);
  }

  Future<void> _delete(Location loc) async {
    final count = library.countIn(loc.id!);
    final parent = library.location(loc.parentId);
    final t = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.deletePlaceTitle(loc.label)),
        content: Text(
          [
            t.deletePlaceChildren,
            if (count > 0)
              parent == null ? t.deletePlaceItemsNoPlace(count) : t.deletePlaceItemsMove(count, parent.label),
          ].join('\n\n'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(t.delete)),
        ],
      ),
    );
    if (ok != true) return;
    if (_currentId != null && library.subtreeIds(loc.id!).contains(_currentId)) {
      setState(() => _currentId = loc.parentId);
    }
    await library.deleteLocation(loc);
  }

  /// Un libro trascinato al posto [index] (da 0) del ripiano che si sta
  /// guardando. Il nuovo ordine vale subito: si ridisegna senza aspettare il
  /// salvataggio, così il libro non torna indietro per un attimo.
  void _move(Item item, int index) {
    library.moveOnShelf(item, index);
    setState(() {});
  }

  /// Un libro trascinato su un ripiano (lo stesso o un altro), nel punto
  /// [slot] tra i volumi che ci sono. Se ha cambiato ripiano lo si dice, con
  /// la possibilità di rimetterlo dov'era.
  void _drop(Item item, Location shelf, int slot) {
    final (fromId, fromPosition) = (item.locationId, item.shelfPosition);
    library.dropItem(item, shelf.id!, slot);
    setState(() {});
    if (fromId == shelf.id) return;
    final t = context.l10n;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(t.movedToShelf(item.displayTitle, library.pathLabel(shelf.id))),
          persist: false,
          action: SnackBarAction(label: t.undo, onPressed: () => library.placeItem(item, fromId, fromPosition)),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: library,
      builder: (context, _) {
        if (_currentId != null && library.location(_currentId) == null) _currentId = null;
        final path = library.pathOf(_currentId);
        final current = path.isEmpty ? null : path.last;
        final children = library.childrenOf(_currentId);
        final items = current == null ? const <Item>[] : library.itemsAt(current.id!);
        final text = Theme.of(context).textTheme;
        final scheme = Theme.of(context).colorScheme;
        final t = context.l10n;
        final parent = current == null ? null : library.location(current.parentId);
        final bookcase = current != null && current.isBookcaseShelf && parent != null && parent.isBookcase
            ? parent
            : null;
        // Sul computer il pulsante per aggiungere sta in alto, accanto al
        // titolo, e in fondo all'elenco: non più nell'angolo in basso.
        final wide = MediaQuery.sizeOf(context).width >= wideLayout;
        final canAdd = current?.isBookcase != true;
        final addLabel = t.addPlaceLevel(placeLevel(path.length));
        // La vista d'insieme (i mobili disegnati) c'è per tutta la casa e per
        // una stanza; si sceglie con i due pulsanti in cima.
        final canDraw = path.length <= 1 && children.isNotEmpty;
        final drawings = canDraw && library.shelvesView == 'drawings';

        return PopScope(
          canPop: current == null,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) setState(() => _currentId = current?.parentId);
          },
          child: Scaffold(
            floatingActionButton: !canAdd || wide || drawings
                ? null
                : FloatingActionButton.extended(
                    // Anche la Biblioteca ha il suo pulsante: senza animazione condivisa
                    // tra i due, aprire una scheda non crea confusione.
                    heroTag: null,
                    onPressed: () => _add(_currentId, path.length),
                    icon: const Icon(Icons.add),
                    label: Text(addLabel),
                  ),
            body: SafeArea(
              child: CustomScrollView(
                // Ogni luogo si apre dall'inizio della pagina, anche se il
                // precedente era stato fatto scorrere.
                key: ValueKey(_currentId),
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    sliver: SliverList.list(
                      children: [
                        Row(
                          children: [
                            if (current != null)
                              IconButton(
                                tooltip: t.back,
                                icon: const Icon(Icons.arrow_back),
                                onPressed: () => setState(() => _currentId = current.parentId),
                              ),
                            Expanded(
                              child: current == null
                                  ? Text(t.shelvesTab, style: text.headlineMedium)
                                  // Il nome si cambia toccandolo, o con la matita accanto.
                                  : Row(
                                      children: [
                                        Flexible(
                                          child: InkWell(
                                            borderRadius: BorderRadius.circular(6),
                                            onTap: () => _rename(current),
                                            child: Text(current.label, style: text.headlineMedium),
                                          ),
                                        ),
                                        IconButton(
                                          tooltip: t.rename,
                                          icon: const Icon(Icons.edit_outlined),
                                          onPressed: () => _rename(current),
                                        ),
                                      ],
                                    ),
                            ),
                            if (wide && canAdd && !(current == null && children.isEmpty))
                              Padding(
                                padding: const EdgeInsets.only(left: 12),
                                child: FilledButton.tonalIcon(
                                  onPressed: () => _add(_currentId, path.length),
                                  icon: const Icon(Icons.add),
                                  label: Text(addLabel),
                                ),
                              ),
                            if (current != null)
                              PopupMenuButton<String>(
                                tooltip: t.more,
                                onSelected: (v) => switch (v) {
                                  'rename' => _rename(current),
                                  'type' => _type(current),
                                  'measures' => _measures(bookcase ?? current),
                                  'colors' => _colors(bookcase ?? current),
                                  'photo' => openShelfPhoto(context, library, place: current.id),
                                  _ => _delete(current),
                                },
                                itemBuilder: (_) => [
                                  PopupMenuItem(value: 'rename', child: Text(t.rename)),
                                  if (path.length >= 2 && !current.isBookcaseShelf)
                                    PopupMenuItem(
                                      value: 'type',
                                      child: Text(current.isBookcase ? t.furnitureTypeButton : t.drawFurniture),
                                    ),
                                  if (current.isBookcase || bookcase != null)
                                    PopupMenuItem(
                                      value: 'measures',
                                      child: Text(
                                        (bookcase ?? current).shape == null ? t.bookcaseMeasures : t.furnitureMeasures,
                                      ),
                                    ),
                                  if (current.isBookcase || bookcase != null)
                                    PopupMenuItem(value: 'colors', child: Text(t.colorsButton)),
                                  if (path.length >= 2) PopupMenuItem(value: 'photo', child: Text(t.photoTitle)),
                                  PopupMenuItem(value: 'delete', child: Text(t.delete)),
                                ],
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        _Breadcrumbs(path: path, onTap: (id) => setState(() => _currentId = id)),
                        const SizedBox(height: 12),
                        if (canDraw) ...[
                          Align(
                            alignment: Alignment.centerLeft,
                            child: SegmentedButton<bool>(
                              showSelectedIcon: false,
                              segments: [
                                ButtonSegment(
                                  value: false,
                                  icon: const Icon(Icons.view_agenda_outlined),
                                  label: Text(t.shelvesViewList),
                                ),
                                ButtonSegment(
                                  value: true,
                                  icon: const Icon(Icons.shelves),
                                  label: Text(current == null ? t.shelvesViewHouse : t.shelvesViewRoom),
                                ),
                              ],
                              selected: {drawings},
                              onSelectionChanged: (v) => _setDrawings(v.first),
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        if (drawings) ...[
                          Text(t.shelvesViewHelp, style: text.bodySmall),
                          const SizedBox(height: 8),
                          HouseView(
                            library: library,
                            roomId: current?.id,
                            onOpen: (loc) => setState(() => _currentId = loc.id),
                            onShelfTap: (shelf) => setState(() => _currentId = shelf.id),
                            onAdd: _add,
                          ),
                        ],
                        if (current == null && children.isEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 32),
                            child: Column(
                              children: [
                                const Icon(Icons.shelves, size: 56),
                                const SizedBox(height: 12),
                                Text(t.describeHomeTitle, style: text.titleLarge),
                                const SizedBox(height: 8),
                                Text(t.describeHomeText, textAlign: TextAlign.center),
                                if (wide) ...[
                                  const SizedBox(height: 20),
                                  FilledButton.icon(
                                    onPressed: () => _add(null, 0),
                                    icon: const Icon(Icons.add),
                                    label: Text(addLabel),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        if (current != null && current.isBookcase) ...[
                          BookcaseView(
                            library: library,
                            bookcase: current,
                            onShelfTap: (shelf) => setState(() => _currentId = shelf.id),
                            onItemTap: (item) => openItem(context, library, item),
                            onDropItem: _drop,
                          ),
                          const SizedBox(height: 8),
                          Text(current.shape == null ? t.tapShelfCloseUp : t.tapPartCloseUp, textAlign: TextAlign.center, style: text.bodySmall),
                          if (library.countIn(current.id!) > 0)
                            Text(t.dragBetweenShelvesHelp, textAlign: TextAlign.center, style: text.bodySmall),
                          const SizedBox(height: 4),
                          Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 8,
                            children: [
                              TextButton.icon(
                                onPressed: () => _measures(current),
                                icon: const Icon(Icons.straighten),
                                label: Text(current.shape == null ? t.shelfMeasuresButton : t.furnitureMeasures),
                              ),
                              TextButton.icon(
                                onPressed: () => _colors(current),
                                icon: const Icon(Icons.palette_outlined),
                                label: Text(t.colorsButton),
                              ),
                              TextButton.icon(
                                onPressed: () => _type(current),
                                icon: const Icon(Icons.chair_outlined),
                                label: Text(t.furnitureTypeButton),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                        ],
                        if (bookcase != null) ...[
                          BookcaseView(
                            library: library,
                            bookcase: bookcase,
                            highlightShelfId: current!.id,
                            maxHeight: 240,
                            onShelfTap: (shelf) => setState(() => _currentId = shelf.id),
                            onDropItem: _drop,
                          ),
                          const SizedBox(height: 16),
                        ],
                        if (current != null &&
                            (items.isNotEmpty || (children.isEmpty && path.length >= 2 && !current.isBookcase))) ...[
                          ShelfStrip(
                            items: items,
                            height: 150,
                            thicknessFactor: library.thicknessFactor,
                            align: current.align,
                            furniture: bookcase ?? (current.isBookcase ? current : null),
                            onTap: (item) => openItem(context, library, item),
                            onReorder: _move,
                            onAccept: (item, slot) => _drop(item, current, slot),
                          ),
                          if (items.length > 1) ...[
                            const SizedBox(height: 6),
                            Text(t.reorderHelp, textAlign: TextAlign.center, style: text.bodySmall),
                          ],
                          // Volumi nel mobile ma in nessuna delle sue parti: nel
                          // disegno non ci sono, e con un tocco ci vanno.
                          if (current.isBookcase)
                            if (library.firstPart(current) case final part?) ...[
                              const SizedBox(height: 6),
                              Text(
                                t.looseItems(items.length),
                                textAlign: TextAlign.center,
                                style: text.bodySmall,
                              ),
                              Center(
                                child: TextButton.icon(
                                  onPressed: () => library.placeLoose(current),
                                  icon: const Icon(Icons.move_up),
                                  label: Text(t.looseItemsPlace(part.label)),
                                ),
                              ),
                            ],
                          if (bookcase != null && items.isNotEmpty)
                            Text(t.dragToOtherShelfHelp, textAlign: TextAlign.center, style: text.bodySmall),
                          const SizedBox(height: 16),
                        ],
                        // Nelle tasche di un portariviste i volumi si vedono di fronte:
                        // non c'è un ripiano da riempire né un lato da scegliere.
                        if (bookcase != null && bookcase.shape?.type != FurnitureType.magazineRack) ...[
                          _ShelfStyle(library: library, shelf: current!),
                          const SizedBox(height: 16),
                        ],
                        if (!drawings)
                          for (final loc in children.where(
                            (l) =>
                                !(current?.isBookcase ?? false) || current?.shape != null || library.countIn(l.id!) > 0,
                          ))
                            Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                // Ogni mobile con il suo disegno in piccolo.
                                leading: path.length == 1 || loc.isBookcase
                                    ? PlaceThumb(library: library, place: loc)
                                    : Icon(
                                        path.isEmpty ? Icons.meeting_room_outlined : Icons.shelves,
                                        color: scheme.primary,
                                      ),
                                title: Text(loc.label),
                                subtitle: Text(_summary(t, loc)),
                                trailing: const Icon(Icons.chevron_right),
                                onTap: () => setState(() => _currentId = loc.id),
                              ),
                            ),
                        // Sul computer, il riquadro per aggiungere subito sotto
                        // stanze, mobili o ripiani.
                        if (wide &&
                            canAdd &&
                            !drawings &&
                            path.length <= 2 &&
                            current?.isBookcaseShelf != true &&
                            !(current == null && children.isEmpty))
                          AddTile(label: addLabel, onTap: () => _add(_currentId, path.length)),
                        if (items.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(t.leftToRight, style: text.titleSmall),
                          if (items.length > 1) Text(t.reorderHandleHelp, style: text.bodySmall),
                          const SizedBox(height: 4),
                        ],
                      ],
                    ),
                  ),
                  if (items.isNotEmpty)
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      sliver: SliverReorderableList(
                        itemCount: items.length,
                        itemBuilder: (context, i) => _ShelfRow(
                          key: ValueKey(items[i].id),
                          library: library,
                          item: items[i],
                          index: i,
                          draggable: items.length > 1,
                        ),
                        proxyDecorator: (child, i, animation) => AnimatedBuilder(
                          animation: animation,
                          builder: (context, child) => Material(
                            elevation: 6 * Curves.easeOut.transform(animation.value),
                            color: Theme.of(context).colorScheme.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(8),
                            child: child,
                          ),
                          child: child,
                        ),
                        onReorderItem: (from, to) => _move(items[from], to),
                      ),
                    ),
                  const SliverToBoxAdapter(child: SizedBox(height: 96)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  String _summary(AppLocalizations t, Location loc) {
    final subs = library.childrenOf(loc.id).length;
    final count = library.countIn(loc.id!);
    return [if (subs > 0) t.placesInside(subs), t.volumes(count)].join(' · ');
  }
}

/// Come stanno i libri su un ripiano di una libreria disegnata: se lo
/// riempiono e da che parte sono, con la taratura degli spessori.
class _ShelfStyle extends StatelessWidget {
  const _ShelfStyle({required this.library, required this.shelf});

  final Library library;
  final Location shelf;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final full = library.fullShelves().toList();
    final spec = library.shelfSpec(shelf);
    final excluded =
        shelf.full && spec != null && !countsForCalibration((widthCm: spec.widthCm, items: library.itemsAt(shelf.id!)));
    final percent = ((library.thicknessFactor - 1) * 100).round();
    final calibrated = full.any(countsForCalibration);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SwitchListTile(
              title: Text(t.shelfFullSwitch),
              subtitle: Text(t.shelfFullHelp),
              value: shelf.full,
              onChanged: (v) => library.saveLocation(shelf..full = v),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              child: Wrap(
                spacing: 12,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(t.shelfAlignLabel, style: text.bodyLarge),
                  SegmentedButton<ShelfAlign>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(
                        value: ShelfAlign.left,
                        icon: const Icon(Icons.align_horizontal_left),
                        tooltip: t.alignLeft,
                      ),
                      ButtonSegment(
                        value: ShelfAlign.center,
                        icon: const Icon(Icons.align_horizontal_center),
                        tooltip: t.alignCenter,
                      ),
                      ButtonSegment(
                        value: ShelfAlign.right,
                        icon: const Icon(Icons.align_horizontal_right),
                        tooltip: t.alignRight,
                      ),
                    ],
                    selected: {shelf.align},
                    // Su un ripiano pieno i libri occupano tutto: l'allineamento non conta.
                    onSelectionChanged: shelf.full ? null : (v) => library.saveLocation(shelf..align = v.first),
                  ),
                ],
              ),
            ),
            if (excluded || calibrated)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(excluded ? Icons.info_outline : Icons.straighten, size: 18, color: scheme.onSurfaceVariant),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        excluded
                            ? t.shelfNotCalibrated
                            : percent > 0
                            ? t.calibrationThicker(percent)
                            : percent < 0
                            ? t.calibrationThinner(-percent)
                            : t.calibrationExact,
                        style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Una riga dell'elenco "Da sinistra a destra". Si trascina dai puntini a destra
/// (subito, col dito o col mouse) o da qualunque punto della riga (col
/// mouse subito, col dito dopo averla tenuta premuta un attimo).
class _ShelfRow extends StatelessWidget {
  const _ShelfRow({super.key, required this.library, required this.item, required this.index, required this.draggable});

  final Library library;
  final Item item;
  final int index;
  final bool draggable;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final byline = item.isMagazine ? null : item.authorsLabel;
    return ReorderGrip(
      index: index,
      enabled: draggable,
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: ItemCover(library: library, item: item, width: 32),
        title: Text(item.displayTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          [
            item.shelfPosition != null ? t.fromLeft(t.ordinal(item.shelfPosition!)) : t.positionNotSet,
            if (byline != null && byline.isNotEmpty) byline,
          ].join(' · '),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: draggable
            ? ReorderGrip(
                index: index,
                handle: true,
                child: MouseRegion(
                  cursor: SystemMouseCursors.grab,
                  child: Tooltip(
                    message: t.dragToMove,
                    triggerMode: TooltipTriggerMode.manual,
                    child: const Padding(padding: EdgeInsets.all(8), child: Icon(Icons.drag_indicator)),
                  ),
                ),
              )
            : null,
        onTap: () => openItem(context, library, item),
      ),
    );
  }
}

class _Breadcrumbs extends StatelessWidget {
  const _Breadcrumbs({required this.path, required this.onTap});

  final List<Location> path;
  final ValueChanged<int?> onTap;

  @override
  Widget build(BuildContext context) {
    if (path.isEmpty) {
      return Text(
        context.l10n.shelvesSubtitle,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
      );
    }
    final link = Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.primary);
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        InkWell(
          onTap: () => onTap(null),
          child: Text(context.l10n.shelvesTab, style: link),
        ),
        for (final loc in path.take(path.length - 1)) ...[
          const Text(' › '),
          InkWell(
            onTap: () => onTap(loc.id),
            child: Text(loc.label, style: link),
          ),
        ],
      ],
    );
  }
}
