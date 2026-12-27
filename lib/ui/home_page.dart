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

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/library.dart';
import '../l10n/l10n.dart';
import '../models/item.dart';
import '../sync/sync_controller.dart';
import '../version.dart';
import 'add_item.dart';
import 'backup_actions.dart';
import 'brand.dart';
import 'bulk_edit.dart';
import 'cover_search.dart';
import 'feedback.dart';
import 'guide.dart';
import 'import_action.dart';
import 'item_cover.dart';
import 'item_detail.dart';
import 'item_status.dart';
import 'language.dart';
import 'legal.dart';
import 'linked_text.dart';
import 'loan.dart';
import 'people_page.dart';
import 'privacy.dart';
import 'readers_icon.dart';
import 'scroll_row.dart';
import 'share_page.dart';
import 'shelf_photo.dart';
import 'shelves_page.dart';
import 'statistics_page.dart';
import 'sync_page.dart';
import 'theme.dart';
import 'view_settings.dart';
import 'view_styles.dart';

/// I filtri sotto la ricerca. «Tutti», «Libri» e «Riviste» mostrano tutti
/// i volumi, anche letti in prestito o ceduti, tranne la lista desideri;
/// «Letti» tutto quello che è stato letto (il catalogo delle letture). «In
/// ritardo» (i prestiti che dovevano già essere tornati) compare solo se
/// ce n'è qualcuno.
enum ItemFilter {
  all,
  books,
  magazines,
  toRead,
  read,
  loaned,
  overdue,
  wishlist,
  notMine,
  gone;

  String label(AppLocalizations t) => switch (this) {
    all => t.filterAll,
    books => t.filterBooks,
    magazines => t.filterMagazines,
    toRead => t.toRead,
    read => t.filterRead,
    loaned => t.filterLoaned,
    overdue => t.filterOverdue,
    wishlist => t.filterWishlist,
    notMine => t.filterNotMine,
    gone => t.filterGone,
  };

  bool matches(Item b) => switch (this) {
    all => !b.wishlist,
    books => !b.wishlist && b.kind == ItemKind.book,
    magazines => !b.wishlist && b.kind == ItemKind.magazine,
    // Anche un libro preso in biblioteca può essere ancora da leggere;
    // uno ceduto no.
    toRead => !b.read && (b.status == ItemStatus.have || b.status == ItemStatus.notMine),
    read => b.read && !b.wishlist,
    loaned => b.isLoaned,
    overdue => b.isOverdue(),
    wishlist => b.wishlist,
    notMine => b.status == ItemStatus.notMine,
    gone => b.status == ItemStatus.gone,
  };
}

/// Filtro per lettore (scheda «Lettori»): i volumi di una
/// persona, quelli che ha letto o quelli che non ha ancora letto.
enum PersonFilterKind { owned, read, notRead }

typedef PersonFilter = ({String name, PersonFilterKind kind});

extension on PersonFilter {
  String label(AppLocalizations t) => switch (kind) {
    PersonFilterKind.owned => t.filterOwnedBy(name),
    PersonFilterKind.read => t.filterReadBy(name),
    PersonFilterKind.notRead => t.filterNotReadBy(name),
  };

  bool matches(Item b) => switch (kind) {
    PersonFilterKind.owned => b.owners.contains(name) && !b.wishlist,
    PersonFilterKind.read => b.readBy.contains(name) && !b.wishlist,
    PersonFilterKind.notRead =>
      !b.readBy.contains(name) && (b.status == ItemStatus.have || b.status == ItemStatus.notMine),
  };
}

/// Oltre questa larghezza (tablet, Chromebook) elenco e scheda stanno affiancati
/// e la navigazione passa sul lato.
const wideLayout = 840.0;

/// Le voci del menu ⋮: si aprono dal menu o, quando un testo dell'app le
/// cita (vedi [menuLinks]), con un tocco sul loro nome.
void openMenuItem(BuildContext context, Library library, String item, {SyncController? sync}) {
  final t = context.l10n;
  switch (item) {
    case 'sync':
      if (sync != null) openSyncPage(context, sync);
    case 'backup':
      saveBackup(context, library);
    case 'restore':
      restoreBackup(context, library);
    case 'import':
      importBooks(context, library);
    case 'export':
      saveCsv(context, library);
    case 'share':
      openShare(context, library);
    case 'stats':
      openStatistics(context, library);
    case 'photo':
      openShelfPhoto(context, library);
    case 'covers':
      findMissingCovers(context, library);
    case 'language':
      chooseLanguage(context, library);
    case 'feedback':
      openFeedback(context);
    case 'about':
      showAboutDialog(
        context: context,
        applicationName: 'Katáloga',
        applicationIcon: Image.asset('assets/logo/marchio.png', height: 48),
        applicationVersion: t.aboutVersion(appVersionLabelIn(t)),
        // Al posto di applicationLegalese, che sarebbe testo semplice:
        // così l'email, l'indirizzo del codice e ⋮ › Note legali si possono
        // toccare.
        children: [LinkedText(t.aboutLegalese, style: Theme.of(context).textTheme.bodySmall)],
      );
    case 'privacy':
      showPrivacy(context, library);
    default:
      showLegalNotes(context);
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.library, this.sync});

  final Library library;
  final SyncController? sync;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    // Le voci del menu citate nei testi (informative, guida) si aprono con
    // un tocco.
    for (final item in [
      if (widget.sync != null) 'sync',
      'backup',
      'restore',
      'import',
      'export',
      'share',
      'stats',
      'photo',
      'covers',
      'language',
      'feedback',
      'about',
      'privacy',
      'legal',
    ]) {
      menuLinks[item] = () => openMenuItem(context, widget.library, item, sync: widget.sync);
    }
    // Al primo avvio, appena l'app è sullo schermo: le note legali da accettare.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) askToAcceptLegalNotes(context, widget.library);
    });
  }

  @override
  void dispose() {
    menuLinks.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= wideLayout;
    final pages = [
      LibraryTab(library: widget.library, sync: widget.sync),
      ShelvesPage(library: widget.library),
      PeoplePage(library: widget.library),
      GuidePage(active: _tab == 3),
    ];
    final destinations = [
      (const Icon(Icons.menu_book_outlined), const Icon(Icons.menu_book), context.l10n.libraryTab),
      (const Icon(Icons.shelves), const Icon(Icons.shelves), context.l10n.shelvesTab),
      (const ReadersIcon(), const ReadersIcon(filled: true), context.l10n.readersTab),
      (const Icon(Icons.help_outline), const Icon(Icons.help), context.l10n.guideTab),
    ];
    final body = IndexedStack(index: _tab, children: pages);
    if (wide) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: _tab,
              onDestinationSelected: (i) => setState(() => _tab = i),
              labelType: NavigationRailLabelType.all,
              destinations: [
                for (final (icon, selected, label) in destinations)
                  NavigationRailDestination(icon: icon, selectedIcon: selected, label: Text(label)),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(child: body),
          ],
        ),
      );
    }
    return Scaffold(
      body: body,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: [
          for (final (icon, selected, label) in destinations)
            NavigationDestination(icon: icon, selectedIcon: selected, label: label),
        ],
      ),
    );
  }
}

/// La biblioteca: ricerca, filtri, elenco e (su schermi larghi) la scheda accanto.
class LibraryTab extends StatefulWidget {
  const LibraryTab({super.key, required this.library, this.sync});

  final Library library;
  final SyncController? sync;

  @override
  State<LibraryTab> createState() => _LibraryTabState();
}

class _LibraryTabState extends State<LibraryTab> {
  final _search = TextEditingController();
  final _searchFocus = FocusNode();
  ItemFilter _filter = ItemFilter.all;
  String? _tag;
  PersonFilter? _person;
  int? _selectedId;
  late ViewSettings _view = ViewSettings.decode(widget.library.viewSettings);

  void _setView(ViewSettings v) {
    setState(() => _view = v);
    library.setViewSettings(v.encode());
  }

  /// Scelta di più volumi da modificare insieme: attiva o no, e quali
  /// (nell'ordine in cui sono stati scelti).
  bool _selecting = false;
  final _picked = <int>{};

  Library get library => widget.library;

  void _startSelecting([Item? first]) => setState(() {
    _selecting = true;
    if (first?.id != null) _picked.add(first!.id!);
  });

  void _stopSelecting() => setState(() {
    _selecting = false;
    _picked.clear();
  });

  void _toggle(Item item) => setState(() {
    if (!_picked.remove(item.id)) _picked.add(item.id!);
  });

  Future<void> _bulk() async {
    final items = [for (final id in _picked) ?library.byId(id)];
    final message = await bulkEdit(context, library, items);
    if (message == null || !mounted) return;
    _stopSelecting();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    _search.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  List<Item> _visible() {
    // Tornato l'ultimo libro in ritardo, il suo filtro non c'è più.
    if (_filter == ItemFilter.overdue && !library.items.any(_filter.matches)) _filter = ItemFilter.loaned;
    final terms = _search.text.toLowerCase().split(RegExp(r'\s+')).where((t) => t.isNotEmpty).toList();
    final found = library.items
        .where(_filter.matches)
        .where((b) => _tag == null || b.tags.contains(_tag))
        .where((b) => _person == null || !library.people.contains(_person!.name) || _person!.matches(b))
        .where((b) => terms.every(b.searchText.contains))
        .toList();
    return sortItems(found, _view);
  }

  Future<void> _add() async {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    final mode = await pickAddMode(context, library);
    if (mode != null && mounted) await _addWith(mode);
  }

  /// Con [like], il volume letto prima con «Leggi un altro»: il nuovo parte
  /// con il suo stesso stato (per esempio una pila di libri della biblioteca).
  Future<void> _addWith(AddMode mode, {Item? like}) async {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    final item = await addItem(context, library, mode, like: like);
    if (item == null || !mounted) return;
    setState(() => _selectedId = item.id);
    // Per catalogare una pila di libri: subito il prossimo codice.
    if (mode == AddMode.scan) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(context.l10n.addedToLibrary(item.displayTitle)),
            persist: false,
            duration: const Duration(seconds: 8),
            action: SnackBarAction(
              label: context.l10n.scanAnother,
              onPressed: () => _addWith(AddMode.scan, like: item),
            ),
          ),
        );
    }
  }

  Future<void> _pickTag() async {
    final tags = library.tags;
    final picked = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(context.l10n.tagFilterTitle, style: Theme.of(context).textTheme.titleMedium),
            ),
            for (final MapEntry(key: tag, value: n) in tags.entries)
              ListTile(
                leading: const Icon(Icons.sell_outlined),
                title: Text(tag),
                trailing: Text('$n'),
                selected: tag == _tag,
                onTap: () => Navigator.pop(context, tag),
              ),
          ],
        ),
      ),
    );
    if (picked != null) setState(() => _tag = picked);
  }

  Future<void> _pickPerson() async {
    final t = context.l10n;
    final picked = await showModalBottomSheet<PersonFilter>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(t.peopleFilterTitle, style: Theme.of(context).textTheme.titleMedium),
            ),
            for (final name in library.people) ...[
              ListTile(
                leading: PersonAvatar(name: name, radius: 16, people: library.people),
                title: Text(name, style: Theme.of(context).textTheme.titleMedium),
                dense: true,
              ),
              for (final kind in PersonFilterKind.values)
                Builder(builder: (context) {
                  final f = (name: name, kind: kind);
                  return ListTile(
                    contentPadding: const EdgeInsets.only(left: 72, right: 24),
                    title: Text(f.label(t)),
                    trailing: Text('${library.items.where(f.matches).length}'),
                    selected: _person == f,
                    onTap: () => Navigator.pop(context, f),
                  );
                }),
            ],
          ],
        ),
      ),
    );
    if (picked != null) setState(() => _person = picked);
  }

  void _open(Item item, bool wide) {
    if (wide && _view.detail != DetailPlacement.full) {
      setState(() => _selectedId = item.id);
    } else {
      openItem(context, library, item);
    }
  }

  @override
  Widget build(BuildContext context) {
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyF, control: true): () => _searchFocus.requestFocus(),
        const SingleActivator(LogicalKeyboardKey.keyN, control: true): _add,
        const SingleActivator(LogicalKeyboardKey.escape): () {
          if (_selecting) _stopSelecting();
        },
      },
      child: Focus(
        autofocus: true,
        child: ListenableBuilder(
          listenable: library,
          builder: (context, _) => LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= wideLayout - 80;
              final items = _visible();
              final list = _buildList(items, wide);
              return Scaffold(
                floatingActionButton: _selecting
                    ? (_picked.isEmpty
                          ? null
                          : FloatingActionButton.extended(
                              heroTag: null,
                              onPressed: _bulk,
                              icon: const Icon(Icons.edit_note),
                              label: Text('${context.l10n.bulkEdit} (${_picked.length})'),
                            ))
                    : FloatingActionButton.extended(
                        onPressed: _add,
                        tooltip: context.l10n.addTooltip,
                        icon: const Icon(Icons.add),
                        label: Text(context.l10n.add),
                      ),
                body: SafeArea(
                  child: wide && _view.detail != DetailPlacement.full
                      ? SplitView(
                          vertical: _view.detail == DetailPlacement.bottom,
                          fraction: _view.detail == DetailPlacement.bottom
                              ? (_view.splitBottom ?? 0.62)
                              : (_view.splitRight ?? 420 / constraints.maxWidth),
                          onChanged: (f) => setState(() => _view = _view.detail == DetailPlacement.bottom
                              ? _view.copyWith(splitBottom: f)
                              : _view.copyWith(splitRight: f)),
                          onChangeEnd: () => library.setViewSettings(_view.encode()),
                          first: list,
                          second: _selectedId != null && library.byId(_selectedId!) != null
                              ? ItemDetail(
                                  key: ValueKey(_selectedId),
                                  library: library,
                                  itemId: _selectedId!,
                                  onOpen: (item) => setState(() => _selectedId = item.id),
                                )
                              : Center(child: Text(context.l10n.selectItem)),
                        )
                      : list,
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildList(List<Item> items, bool wide) {
    final t = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_selecting)
          _SelectionBar(
            count: _picked.length,
            allPicked: items.isNotEmpty && items.every((i) => _picked.contains(i.id)),
            onClose: _stopSelecting,
            onAll: (all) => setState(() {
              if (all) {
                _picked.addAll([for (final i in items) i.id!]);
              } else {
                _picked.removeAll([for (final i in items) i.id]);
              }
            }),
          )
        else
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 12, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const KatalogaLogo(),
                    const Spacer(),
                    LanguageFlags(library: library),
                    if (widget.sync != null) SyncStatusButton(sync: widget.sync!),
                    PopupMenuButton<String>(
                      tooltip: t.more,
                      onSelected: (v) => openMenuItem(context, library, v, sync: widget.sync),
                      itemBuilder: (_) => [
                        if (widget.sync != null) ...[
                          PopupMenuItem(
                            value: 'sync',
                            child: ListTile(leading: const Icon(Icons.cloud_outlined), title: Text(t.syncTitle)),
                          ),
                          const PopupMenuDivider(),
                        ],
                        PopupMenuItem(
                          value: 'backup',
                          child: ListTile(leading: const Icon(Icons.save_outlined), title: Text(t.saveBackup)),
                        ),
                        PopupMenuItem(
                          value: 'restore',
                          child: ListTile(leading: const Icon(Icons.restore), title: Text(t.restoreBackup)),
                        ),
                        const PopupMenuDivider(),
                        PopupMenuItem(
                          value: 'import',
                          child: ListTile(leading: const Icon(Icons.upload_file), title: Text(t.importFromOtherApp)),
                        ),
                        PopupMenuItem(
                          value: 'export',
                          child: ListTile(leading: const Icon(Icons.table_view_outlined), title: Text(t.exportCsv)),
                        ),
                        const PopupMenuDivider(),
                        PopupMenuItem(
                          value: 'share',
                          child: ListTile(leading: const Icon(Icons.share), title: Text(t.shareTitle)),
                        ),
                        PopupMenuItem(
                          value: 'stats',
                          child: ListTile(leading: const Icon(Icons.bar_chart), title: Text(t.statsTitle)),
                        ),
                        PopupMenuItem(
                          value: 'photo',
                          child: ListTile(leading: const Icon(Icons.photo_camera_outlined), title: Text(t.photoTitle)),
                        ),
                        PopupMenuItem(
                          value: 'covers',
                          child: ListTile(leading: const Icon(Icons.image_search), title: Text(t.findMissingCovers)),
                        ),
                        const PopupMenuDivider(),
                        PopupMenuItem(
                          value: 'language',
                          child: ListTile(leading: const Icon(Icons.translate), title: Text(t.languageMenu)),
                        ),
                        const PopupMenuDivider(),
                        PopupMenuItem(
                          value: 'feedback',
                          child: ListTile(leading: const Icon(Icons.rate_review_outlined), title: Text(t.feedbackMenu)),
                        ),
                        PopupMenuItem(
                          value: 'about',
                          child: ListTile(leading: const Icon(Icons.info_outline), title: Text(t.aboutMenu)),
                        ),
                        PopupMenuItem(
                          value: 'privacy',
                          child: ListTile(leading: const Icon(Icons.privacy_tip_outlined), title: Text(t.privacy)),
                        ),
                        PopupMenuItem(
                          value: 'legal',
                          child: ListTile(leading: const Icon(Icons.gavel_outlined), title: Text(t.legalNotes)),
                        ),
                      ],
                    ),
                  ],
                ),
                Text(t.myLibrary, style: text.headlineMedium),
              ],
            ),
          ),
        if (!_selecting)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 12, 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    t.itemsAndVersion(library.volumeCount, appVersionLabelIn(t)),
                    style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ),
                if (library.items.isNotEmpty)
                  TextButton.icon(
                    onPressed: () => showViewSettings(context, _view, _setView, wide: wide),
                    icon: const Icon(Icons.view_quilt_outlined, size: 20),
                    label: Text(t.viewButton),
                  ),
                if (library.items.isNotEmpty)
                  TextButton.icon(
                    onPressed: _startSelecting,
                    icon: const Icon(Icons.checklist, size: 20),
                    label: Text(t.selectItems),
                  ),
              ],
            ),
          ),
        BackupReminder(library: library),
        if (_filter != ItemFilter.overdue)
          OverdueReminder(
            library: library,
            onShow: () => setState(() {
              _filter = ItemFilter.overdue;
              _tag = null;
              _person = null;
              _search.clear();
            }),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: TextField(
            controller: _search,
            focusNode: _searchFocus,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: t.searchHint,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _search.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: t.clear,
                      icon: const Icon(Icons.close),
                      onPressed: () => setState(_search.clear),
                    ),
            ),
          ),
        ),
        // Una riga sola che scorre: sul bordo dove ci sono altri filtri
        // compaiono una sfumatura e una freccia, che con il mouse si clicca.
        ScrollRow(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
          children: [
            if (_tag != null && library.tags.containsKey(_tag))
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: InputChip(
                  avatar: const Icon(Icons.sell, size: 16, color: Palette.paperLight),
                  labelStyle: const TextStyle(color: Palette.paperLight),
                  deleteIconColor: Palette.paperLight,
                  label: Text(_tag!),
                  selected: true,
                  showCheckmark: false,
                  onPressed: _pickTag,
                  onDeleted: () => setState(() => _tag = null),
                  deleteButtonTooltipMessage: t.removeFilter,
                ),
              )
            else if (library.tags.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ActionChip(
                  avatar: const Icon(Icons.sell_outlined, size: 16),
                  label: Text(t.tags),
                  onPressed: _pickTag,
                ),
              ),
            if (_person != null && library.people.contains(_person!.name))
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: InputChip(
                  avatar: const Icon(Icons.person, size: 16, color: Palette.paperLight),
                  labelStyle: const TextStyle(color: Palette.paperLight),
                  deleteIconColor: Palette.paperLight,
                  label: Text(_person!.label(t)),
                  selected: true,
                  showCheckmark: false,
                  onPressed: _pickPerson,
                  onDeleted: () => setState(() => _person = null),
                  deleteButtonTooltipMessage: t.removeFilter,
                ),
              )
            else if (library.shared)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ActionChip(
                  avatar: const ReadersIcon(size: 16),
                  label: Text(t.filterPeople),
                  onPressed: _pickPerson,
                ),
              ),
            for (final f in ItemFilter.values)
              if (f != ItemFilter.overdue || library.items.any(f.matches))
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Builder(
                    builder: (chip) => ChoiceChip(
                      label: Text(f.label(t)),
                      selected: _filter == f,
                      showCheckmark: false,
                      onSelected: (_) {
                        setState(() => _filter = f);
                        ScrollRow.reveal(chip);
                      },
                    ),
                  ),
                ),
          ],
        ),
        Expanded(
          child: library.items.isEmpty
              ? _EmptyLibrary(onImport: () => importBooks(context, library), onAdd: _add)
              : items.isEmpty
              ? Center(child: Text(t.noResults))
              : ItemsView(
                  library: library,
                  items: items,
                  view: _view,
                  onSort: (sort) => _setView(
                    _view.sort == sort ? _view.copyWith(reverse: !_view.reverse) : _view.copyWith(sort: sort, reverse: false),
                  ),
                  selectedId: wide && !_selecting && _view.detail != DetailPlacement.full ? _selectedId : null,
                  picked: _selecting ? _picked : null,
                  onTap: (item) => _selecting ? _toggle(item) : _open(item, wide),
                  onLongPress: (item) => _selecting ? _toggle(item) : _startSelecting(item),
                  rowBuilder: (item, selected, checked) => _ItemRow(
                    library: library,
                    item: item,
                    selected: selected,
                    checked: checked,
                    onTap: () => _selecting ? _toggle(item) : _open(item, wide),
                    onLongPress: () => _selecting ? _toggle(item) : _startSelecting(item),
                  ),
                ),
        ),
      ],
    );
  }
}

/// In cima alla Biblioteca mentre si scelgono più volumi.
class _SelectionBar extends StatelessWidget {
  const _SelectionBar({required this.count, required this.allPicked, required this.onClose, required this.onAll});

  final int count;
  final bool allPicked;
  final VoidCallback onClose;
  final ValueChanged<bool> onAll;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 12, 12, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(tooltip: t.exitSelection, icon: const Icon(Icons.close), onPressed: onClose),
              const SizedBox(width: 4),
              Expanded(child: Text(t.selectedCount(count), style: text.headlineSmall)),
              TextButton(onPressed: () => onAll(!allPicked), child: Text(allPicked ? t.deselectAll : t.selectAll)),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(left: 12),
            child: Text(t.selectionHint, style: text.bodyMedium),
          ),
        ],
      ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({
    required this.library,
    required this.item,
    required this.selected,
    required this.onTap,
    this.checked,
    this.onLongPress,
  });

  final Library library;
  final Item item;
  final bool selected;
  final VoidCallback onTap;

  /// Mentre si scelgono più volumi: se questo è tra quelli scelti.
  final bool? checked;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final status = statusLine(context, item);
    final where = status ??
        (item.isLoaned
            ? loanLine(context, item)
            : library.pathLabel(item.locationId).isEmpty
            ? t.noLocation
            : library.pathLabel(item.locationId));
    final late = item.isOverdue();
    final whereColor = late ? scheme.error : scheme.primary;
    final subtitle = item.isMagazine ? (item.published ?? t.magazine) : item.authorsLabel;
    final tag = item.isMagazine ? t.magazine : (item.read ? t.read : '');
    return Material(
      color: selected || (checked ?? false) ? scheme.secondaryContainer : Colors.transparent,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          child: Row(
            children: [
              if (checked != null) Checkbox(value: checked, onChanged: (_) => onTap()),
              ItemCover(library: library, item: item),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.displayTitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: text.titleMedium),
                    if (subtitle.isNotEmpty)
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(
                          status != null
                              ? statusIcon(item.status)
                              : item.isLoaned
                              ? (late ? Icons.running_with_errors : Icons.swap_horiz)
                              : Icons.shelves,
                          size: 14,
                          color: whereColor,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            where,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: text.bodySmall?.copyWith(
                              color: whereColor,
                              fontWeight: late ? FontWeight.w600 : null,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Con i lettori: chi l'ha letto, con le iniziali.
              if (library.shared && item.readBy.isNotEmpty && !item.isMagazine)
                Tooltip(
                  message: '${t.fieldReadBy} ${item.readBy.join(', ')}',
                  child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Text(t.read, style: text.labelSmall?.copyWith(color: scheme.onSurfaceVariant)),
                    const SizedBox(height: 4),
                    Row(mainAxisSize: MainAxisSize.min, children: [
                      for (final name in library.inPeopleOrder(item.readBy))
                        Padding(
                          padding: const EdgeInsets.only(left: 2),
                          child: PersonAvatar(name: name, radius: 9, people: library.people),
                        ),
                    ]),
                  ]),
                )
              else if (tag.isNotEmpty)
                Text(tag, style: text.labelSmall?.copyWith(color: scheme.onSurfaceVariant)),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyLibrary extends StatelessWidget {
  const _EmptyLibrary({required this.onImport, required this.onAdd});

  final VoidCallback onImport;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    // Scorre se lo schermo è basso (telefono girato, tastiera aperta).
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.auto_stories_outlined, size: 64),
            const SizedBox(height: 16),
            Text(t.emptyLibraryTitle, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(t.emptyLibraryText, textAlign: TextAlign.center),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onImport,
              icon: const Icon(Icons.upload_file),
              label: Text(t.importFromOtherApp),
            ),
            const SizedBox(height: 8),
            TextButton(onPressed: onAdd, child: Text(t.addBookOrMagazine)),
          ],
        ),
      ),
    );
  }
}
