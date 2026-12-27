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
import '../import/book_list.dart';
import '../l10n/l10n.dart';
import '../models/item.dart';
import '../models/plain_text.dart';
import '../models/volume_match.dart';
import 'book_list_page.dart';
import 'import_action.dart';
import 'place_picker.dart';

/// «Sistema i libri da una foto»: spiega come far scrivere l'elenco a un
/// assistente AI, poi lo riceve. Katáloga non vede la foto e non parla con
/// nessun assistente: è l'utente che porta la foto di là e l'elenco di qua.
///
/// [place] è il ripiano o il mobile da cui si è partiti, se c'è.
Future<void> openShelfPhoto(BuildContext context, Library library, {int? place}) => Navigator.of(context).push<void>(
  MaterialPageRoute(builder: (_) => ShelfPhotoPage(library: library, place: place)),
);

/// Mostra i libri di [list] accanto a quelli della biblioteca e, se l'utente
/// conferma, li mette sui ripiani. Con [addMissing] i libri che non ci sono
/// sono già scelti per essere aggiunti. Restituisce true se li ha sistemati.
Future<bool> reviewShelfPhoto(
  BuildContext context,
  Library library,
  BookList list, {
  bool addMissing = false,
  int? place,
}) async {
  final t = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  final shelves = await Navigator.of(context).push<Map<int, List<Item>>>(
    MaterialPageRoute(
      builder: (_) => PhotoReviewPage(library: library, list: list, addMissing: addMissing, place: place),
    ),
  );
  if (shelves == null) return false;
  final count = shelves.values.fold(0, (n, l) => n + l.length);
  final arranged = await library.arrange(shelves);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(t.photoDone(count)),
        persist: false,
        duration: const Duration(seconds: 10),
        action: SnackBarAction(label: t.undo, onPressed: () => library.undoArrange(arranged)),
      ),
    );
  return true;
}

class ShelfPhotoPage extends StatelessWidget {
  const ShelfPhotoPage({super.key, required this.library, this.place});

  final Library library;
  final int? place;

  Future<void> _use(BuildContext context, Future<BookList?> Function(BuildContext) read) async {
    final list = await read(context);
    if (list == null || !context.mounted) return;
    final done = await reviewShelfPhoto(context, library, list, place: place);
    if (done && context.mounted) Navigator.pop(context);
  }

  Future<void> _copy(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final t = context.l10n;
    await Clipboard.setData(ClipboardData(text: t.photoPrompt));
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(t.photoPromptCopied)));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    Widget step(int n, String title, String body, List<Widget> children) => Padding(
      padding: const EdgeInsets.only(bottom: 28),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 15,
            backgroundColor: scheme.primary,
            foregroundColor: scheme.onPrimary,
            child: Text('$n', style: text.titleSmall?.copyWith(color: scheme.onPrimary)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(padding: const EdgeInsets.only(top: 3), child: Text(title, style: text.titleMedium)),
                const SizedBox(height: 4),
                Text(body),
                ...children,
              ],
            ),
          ),
        ],
      ),
    );
    return Scaffold(
      appBar: AppBar(title: Text(t.photoTitle)),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              children: [
                Text(t.photoIntro, style: text.bodyLarge),
                const SizedBox(height: 24),
                step(1, t.photoStep1, t.photoStep1Text, const []),
                step(2, t.photoStep2, t.photoStep2Text, [
                  const SizedBox(height: 12),
                  Card(
                    margin: EdgeInsets.zero,
                    color: scheme.secondaryContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.privacy_tip_outlined, color: scheme.onSecondaryContainer),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(t.photoPrivacy, style: TextStyle(color: scheme.onSecondaryContainer)),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () => _copy(context),
                    icon: const Icon(Icons.copy),
                    label: Text(t.photoCopyPrompt),
                  ),
                  ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    shape: const Border(),
                    title: Text(t.photoShowPrompt),
                    expandedCrossAxisAlignment: CrossAxisAlignment.start,
                    childrenPadding: const EdgeInsets.only(bottom: 8),
                    children: [SelectableText(t.photoPrompt, style: text.bodyMedium)],
                  ),
                ]),
                step(3, t.photoStep3, t.photoStep3Text, [
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () => _use(context, pickBookList),
                        icon: const Icon(Icons.upload_file),
                        label: Text(t.importFileTitle),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => _use(context, pasteBookList),
                        icon: const Icon(Icons.content_paste),
                        label: Text(t.importPasteTitle),
                      ),
                    ],
                  ),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Un libro della foto e quello che ne facciamo.
class _Row {
  _Row(this.book, this.match, {required this.position, required bool addMissing})
    : item = match.item,
      chosen = match.kind == PhotoMatchKind.sure || (match.kind == PhotoMatchKind.missing && addMissing);

  final ListedBook book;
  final PhotoMatch match;

  /// Il posto nella foto, contando da sinistra.
  final int position;

  /// Il volume della biblioteca a cui corrisponde; null: non c'è.
  Item? item;
  bool chosen;

  /// L'ha deciso l'utente: non si cambia più da soli.
  bool decided = false;
}

/// I libri che nella foto stanno sullo stesso ripiano.
class _Shelf {
  _Shelf(this.name, this.rows);

  /// Com'è scritto nell'elenco («1», «in alto»); vuoto se non lo dice.
  final String name;
  final List<_Row> rows;
  int? place;
}

class PhotoReviewPage extends StatefulWidget {
  const PhotoReviewPage({super.key, required this.library, required this.list, this.addMissing = false, this.place});

  final Library library;
  final BookList list;
  final bool addMissing;
  final int? place;

  @override
  State<PhotoReviewPage> createState() => _PhotoReviewPageState();
}

class _PhotoReviewPageState extends State<PhotoReviewPage> {
  Library get library => widget.library;
  late final List<_Shelf> _shelves = _group();

  @override
  void initState() {
    super.initState();
    if (widget.place case final place?) _putFrom(0, place);
  }

  List<_Shelf> _group() {
    final byShelf = <String, List<ListedBook>>{};
    for (final b in widget.list.books) {
      (byShelf[b.shelf?.trim() ?? ''] ??= []).add(b);
    }
    // Un elenco può essere in un ordine qualsiasi: conta il posto scritto.
    final names = [...byShelf.keys];
    if (names.every((n) => int.tryParse(n) != null)) names.sort((a, b) => int.parse(a).compareTo(int.parse(b)));
    for (final list in byShelf.values) {
      final order = {for (final (n, b) in list.indexed) b: (b.position ?? 1 << 30, n)};
      list.sort((a, b) {
        final (pa, na) = order[a]!;
        final (pb, nb) = order[b]!;
        return pa != pb ? pa.compareTo(pb) : na.compareTo(nb);
      });
    }
    final books = [for (final n in names) ...byShelf[n]!];
    final matches = matchPhoto([for (final b in books) b.item], library.items);
    var next = 0;
    return [
      for (final name in names)
        _Shelf(name, [
          for (final (n, b) in byShelf[name]!.indexed)
            _Row(b, matches[next++], position: b.position ?? n + 1, addMissing: widget.addMissing),
        ]),
    ];
  }

  /// Mette il gruppo [index] in [id] (un ripiano, o un mobile: allora si parte
  /// dal primo) e i gruppi successivi, che nella foto stanno sotto, nei
  /// ripiani che stanno sotto a quello.
  void _putFrom(int index, int? id) {
    final place = library.location(id);
    if (place == null) return;
    final shelves = library.shelvesDown(library.shelvesInOrder(place).firstOrNull ?? place);
    for (final (n, shelf) in _shelves.skip(index).indexed) {
      shelf.place = n < shelves.length ? shelves[n].id : null;
      _preferHere(shelf);
    }
  }

  /// Tra più libri che somigliano a quello della foto, di solito è quello che
  /// su questo ripiano c'è già.
  void _preferHere(_Shelf shelf) {
    final used = {for (final r in _rows) r.item?.id};
    for (final row in shelf.rows) {
      if (row.decided || row.match.kind != PhotoMatchKind.unsure || shelf.place == null) continue;
      final here = row.match.candidates.where((i) => i.locationId == shelf.place).toList();
      if (here.length != 1 || (here.single.id != row.item?.id && used.contains(here.single.id))) continue;
      row
        ..item = here.single
        ..chosen = true;
    }
  }

  Future<void> _choosePlace(int index) async {
    final place = await pickPlace(context, library, _shelves[index].place ?? widget.place);
    if (place == null || !mounted) return;
    setState(() => place.id == null ? _shelves[index].place = null : _putFrom(index, place.id));
  }

  Future<void> _chooseItem(_Row row) async {
    final choice = await showDialog<({Item? item})>(
      context: context,
      builder: (_) => _ItemChooser(library: library, title: row.book.item.title, candidates: row.match.candidates),
    );
    if (choice == null || !mounted) return;
    setState(() {
      final item = choice.item;
      if (item != null) {
        // Lo stesso volume non può stare in due posti della foto.
        for (final other in _rows) {
          if (other != row && other.item?.id == item.id) {
            other
              ..item = null
              ..chosen = false
              ..decided = true;
          }
        }
      }
      row
        ..item = item
        ..chosen = true
        ..decided = true;
    });
  }

  Iterable<_Row> get _rows => _shelves.expand((s) => s.rows);

  void _arrange() {
    final shelves = <int, List<Item>>{};
    for (final shelf in _shelves) {
      for (final row in shelf.rows) {
        if (!row.chosen) continue;
        final item = row.item ?? row.book.item;
        if (row.item == null) {
          item.status = ItemStatus.have;
          if (row.book.isbnToCheck case final isbn?) noteIsbnToCheck(item, isbn);
        }
        (shelves[shelf.place!] ??= []).add(item);
      }
    }
    Navigator.pop(context, shelves);
  }

  String _shelfLabel(_Shelf s) {
    final t = context.l10n;
    if (s.name.isEmpty) return t.photoShelfOnly;
    return int.tryParse(s.name) != null ? t.photoShelfNumber(s.name) : t.photoShelfOther(s.name);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final quiet = text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant);
    final chosen = [
      for (final s in _shelves)
        for (final r in s.rows)
          if (r.chosen) (s, r),
    ];
    final moving = chosen.where((c) {
      final from = c.$2.item?.locationId;
      return from != null && from != c.$1.place;
    }).length;
    final adding = chosen.where((c) => c.$2.item == null).length;
    final places = _newPlaces();
    final reordered = chosen.where((c) {
      final item = c.$2.item;
      return item != null && item.locationId == c.$1.place && item.shelfPosition != places[c.$2];
    }).length;
    final here = {for (final s in _shelves) ?s.place};
    final chosenIds = {for (final (_, r) in chosen) r.item?.id};
    final left = [
      for (final id in here)
        for (final item in library.itemsAt(id))
          if (!chosenIds.contains(item.id)) item,
    ];
    // Il primo gruppo con libri scelti a cui manca il ripiano.
    final unplaced = _shelves.indexWhere((s) => s.place == null && s.rows.any((r) => r.chosen));

    List<Widget> section(PhotoMatchKind kind, String title, String? help) {
      final rows = [
        for (final s in _shelves)
          for (final r in s.rows)
            if (r.match.kind == kind) (s, r),
      ];
      return [
        if (rows.isNotEmpty) ...[
          const SizedBox(height: 20),
          Text('$title (${rows.length})', style: text.titleLarge),
          if (help != null) Padding(padding: const EdgeInsets.only(top: 4), child: Text(help, style: quiet)),
          const SizedBox(height: 4),
          for (final (s, r) in rows) _tile(s, r, places[r]),
        ],
      ];
    }

    final children = [
      Text(t.photoWhere, style: text.titleLarge),
      const SizedBox(height: 4),
      for (final (n, s) in _shelves.indexed)
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(Icons.shelves, color: scheme.primary),
          title: Text('${_shelfLabel(s)} · ${t.photoGroup(s.rows.length)}'),
          subtitle: Text(
            s.place == null ? t.photoChoosePlace : library.pathLabel(s.place),
            style: s.place == null ? TextStyle(color: scheme.error) : null,
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _choosePlace(n),
        ),
      Text(t.photoOnlyPosition, style: quiet),
      if (widget.list.untitled > 0)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(t.photoUnreadable(widget.list.untitled), style: quiet),
        ),
      ...section(PhotoMatchKind.unsure, t.photoUnsure, t.photoUnsureText),
      ...section(PhotoMatchKind.missing, t.photoMissing, t.photoMissingText),
      ...section(PhotoMatchKind.sure, t.photoSure, null),
      if (left.isNotEmpty) ...[
        const SizedBox(height: 20),
        Text('${t.photoLeft} (${left.length})', style: text.titleLarge),
        const SizedBox(height: 4),
        Text(t.photoLeftText, style: quiet),
        const SizedBox(height: 8),
        for (final item in left)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text([item.displayTitle, if (item.authors.isNotEmpty) item.authorsLabel].join(' · ')),
          ),
      ],
    ];
    return Scaffold(
      appBar: AppBar(title: Text(t.photoReviewTitle)),
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, box) {
            final side = box.maxWidth > 800 ? (box.maxWidth - 760) / 2 : 20.0;
            return ListView.builder(
              padding: EdgeInsets.fromLTRB(side, 12, side, 24),
              itemCount: children.length,
              itemBuilder: (_, n) => children[n],
            );
          },
        ),
      ),
      bottomNavigationBar: BottomAction(
        label: chosen.isNotEmpty && unplaced >= 0 ? t.photoChoosePlace : t.photoArrange(chosen.length),
        note: unplaced >= 0 || (moving == 0 && adding == 0 && reordered == 0)
            ? null
            : [
                if (reordered > 0) t.photoReorders(reordered),
                if (moving > 0) t.photoMoves(moving),
                if (adding > 0) t.photoAdds(adding),
              ].join(' '),
        onPressed: chosen.isEmpty ? null : (unplaced >= 0 ? () => _choosePlace(unplaced) : _arrange),
      ),
    );
  }

  /// Il posto che ogni libro scelto avrà sul suo ripiano.
  Map<_Row, int> _newPlaces() {
    final next = <int?, int>{};
    return {
      for (final s in _shelves)
        for (final r in s.rows)
          if (r.chosen) r: next[s.place] = (next[s.place] ?? 0) + 1,
    };
  }

  Widget _tile(_Shelf shelf, _Row row, int? place) {
    final t = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final item = row.item, seen = row.book.item;
    final same = item != null && plainWords(item.title) == plainWords(seen.title);
    final where = shelf.name.isEmpty
        ? null
        : int.tryParse(shelf.name) != null
        ? t.photoPosition(shelf.name, row.position)
        : t.photoPositionNamed(shelf.name, row.position);
    final lines = [
      if (item == null)
        [seen.authorsLabel, ?seen.publisher].where((s) => s.isNotEmpty).join(' · ')
      else
        item.authorsLabel,
      if (!same && item != null)
        where == null ? t.photoInList(seen.title) : t.photoInListAt(seen.title, where)
      else
        ?where,
    ];
    final (String now, bool strong) = item == null
        ? (row.chosen ? t.photoNew : '', true)
        : !item.status.atHome || item.status == ItemStatus.wishlist
        ? (t.photoStatusNow(item.status.label), true)
        : item.locationId == null
        ? (t.photoNoPlace, false)
        : item.locationId == shelf.place
        ? (place == null || item.shelfPosition == null || item.shelfPosition == place
              ? (t.photoHere, false)
              : (t.photoReorder(item.shelfPosition!, place), true))
        : (t.photoNowIn(library.pathLabel(item.locationId)), true);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Checkbox(value: row.chosen, onChanged: (v) => setState(() {
          row
            ..chosen = v!
            ..decided = true;
        })),
      title: Text(item?.displayTitle ?? seen.displayTitle),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final l in lines)
            if (l.isNotEmpty) Text(l),
          if (now.isNotEmpty) Text(now, style: strong ? TextStyle(color: scheme.primary, fontWeight: FontWeight.w600) : null),
        ],
      ),
      trailing: IconButton(
        tooltip: t.photoChoose,
        icon: const Icon(Icons.manage_search),
        onPressed: () => _chooseItem(row),
      ),
      onTap: () => _chooseItem(row),
    );
  }
}

/// Fa scegliere a quale volume della biblioteca corrisponde un libro della
/// foto: prima quelli che gli somigliano, poi si può cercare tra tutti.
class _ItemChooser extends StatefulWidget {
  const _ItemChooser({required this.library, required this.title, required this.candidates});

  final Library library;
  final String title;
  final List<Item> candidates;

  @override
  State<_ItemChooser> createState() => _ItemChooserState();
}

class _ItemChooserState extends State<_ItemChooser> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final words = plainWords(_query).split(' ').where((w) => w.isNotEmpty).toList();
    final found = words.isEmpty
        ? widget.candidates
        : widget.library.items.where((i) {
            final s = foldLetters(i.searchText);
            return words.every(s.contains);
          }).take(30).toList();
    return AlertDialog(
      title: Text(t.photoChoose),
      contentPadding: const EdgeInsets.fromLTRB(0, 16, 0, 0),
      content: SizedBox(
        width: 520,
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
              child: Text(t.photoInList(widget.title)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: TextField(
                decoration: InputDecoration(labelText: t.photoChooseSearch, prefixIcon: const Icon(Icons.search)),
                onChanged: (v) => setState(() => _query = v),
              ),
            ),
            for (final item in found)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                leading: const Icon(Icons.menu_book_outlined),
                title: Text(item.displayTitle),
                subtitle: Text(
                  [
                    item.authorsLabel,
                    ?item.publisher,
                    if (item.locationId != null) widget.library.pathLabel(item.locationId),
                  ].where((s) => s.isNotEmpty).join(' · '),
                ),
                onTap: () => Navigator.pop(context, (item: item)),
              ),
            if (words.isNotEmpty && found.isEmpty)
              Padding(padding: const EdgeInsets.fromLTRB(24, 8, 24, 8), child: Text(t.photoNothing)),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 24),
              leading: const Icon(Icons.add),
              title: Text(t.photoNotMine),
              onTap: () => Navigator.pop(context, (item: null)),
            ),
          ],
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(t.cancel))],
    );
  }
}
