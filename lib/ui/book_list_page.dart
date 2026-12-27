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
import '../import/book_list.dart';
import '../l10n/l10n.dart';
import '../models/item.dart';
import '../models/volume_match.dart';
import 'linked_text.dart';
import 'place_picker.dart';

/// Mostra i libri di un elenco prima di aggiungerli: si vede che cosa si è
/// capito, si scelgono quelli da tenere e si aggiungono tutti insieme.
Future<void> reviewBookList(BuildContext context, Library library, BookList list) async {
  final t = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  final items = await Navigator.of(context).push<List<Item>>(
    MaterialPageRoute(builder: (_) => BookListPage(library: library, list: list)),
  );
  if (items == null) return;
  final added = await library.addListed(items);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(t.listAdded(items.length)),
        persist: false,
        duration: const Duration(seconds: 10),
        action: SnackBarAction(label: t.undo, onPressed: () => library.undoImport(added)),
      ),
    );
}

/// L'ISBN che l'elenco dice di controllare finisce nelle note, se non lo si usa.
void noteIsbnToCheck(Item item, String isbn) =>
    item.notes = [?item.notes, tr.listIsbnNote(isbn)].join('\n');

enum _Seen { fresh, already, twice }

class BookListPage extends StatefulWidget {
  const BookListPage({super.key, required this.library, required this.list});

  final Library library;
  final BookList list;

  @override
  State<BookListPage> createState() => _BookListPageState();
}

class _BookListPageState extends State<BookListPage> {
  late final List<ListedBook> books = widget.list.books;
  late final List<_Seen> _seen = _lookAround();
  late final Set<int> _chosen = {
    for (final (n, s) in _seen.indexed)
      if (s == _Seen.fresh) n,
  };

  late final int _wanted = books.where((b) => b.wanted).length;
  late final int _isbnsToCheck = books.where((b) => b.isbnToCheck != null).length;
  bool _wishlist = true, _useIsbns = false;

  /// Il luogo scelto per tutti; null: quello scritto nell'elenco, se c'è.
  int? _place;

  List<_Seen> _lookAround() {
    final library = KnownVolumes(widget.library.items), here = KnownVolumes(const []);
    return [
      for (final b in books)
        () {
          if (library.find(b.item) != null) return _Seen.already;
          if (here.find(b.item) != null) return _Seen.twice;
          here.add(b.item);
          return _Seen.fresh;
        }(),
    ];
  }

  void _add() {
    var position = 0;
    final items = <Item>[];
    for (final (n, b) in books.indexed) {
      if (!_chosen.contains(n)) continue;
      final item = b.item;
      if (b.wanted && _wishlist) item.status = ItemStatus.wishlist;
      if (b.isbnToCheck case final isbn?) _useIsbns ? item.isbn = isbn : noteIsbnToCheck(item, isbn);
      if (_place != null && item.status == ItemStatus.have) {
        item
          ..legacyPlacement = null
          ..locationId = _place
          ..shelfPosition = ++position;
      }
      items.add(item);
    }
    Navigator.pop(context, items);
  }

  Future<void> _choosePlace() async {
    final place = await pickPlace(context, widget.library, _place);
    if (place != null && mounted) setState(() => _place = place.id);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final text = Theme.of(context).textTheme;
    final list = widget.list;
    final quiet = text.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant);
    final placed = books.any((b) => b.item.legacyPlacement != null);
    final head = [
      Text(t.listFound(books.length), style: text.headlineSmall),
      const SizedBox(height: 8),
      LinkedText(switch (list.source) {
        BookListSource.goodreads => t.listGoodreads,
        BookListSource.libraryThing => t.listLibraryThing,
        BookListSource.kataloga => t.listOwn,
        BookListSource.other => t.listOther,
      }),
      for (final note in [
        if (list.unknownColumns.isNotEmpty) t.listUnknownColumns(list.unknownColumns.join(', ')),
        if (list.untitled > 0) t.listUntitled(list.untitled),
        if (list.wrongIsbns > 0) t.listWrongIsbns(list.wrongIsbns),
      ])
        Padding(padding: const EdgeInsets.only(top: 8), child: Text(note, style: quiet)),
      const SizedBox(height: 12),
      if (_wanted > 0) ...[
        Text(t.listWanted(_wanted)),
        const SizedBox(height: 8),
        SegmentedButton<bool>(
          segments: [
            ButtonSegment(value: true, label: Text(t.wishlist)),
            ButtonSegment(value: false, label: Text(t.statusHave)),
          ],
          selected: {_wishlist},
          onSelectionChanged: (s) => setState(() => _wishlist = s.single),
        ),
        const SizedBox(height: 12),
      ],
      if (_isbnsToCheck > 0)
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(t.listIsbnToCheck(_isbnsToCheck)),
          subtitle: Text(t.listIsbnToCheckText),
          value: _useIsbns,
          onChanged: (v) => setState(() => _useIsbns = v),
        ),
      ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Icons.shelves),
        title: Text(t.listPlace),
        subtitle: Text(
          _place != null ? widget.library.pathLabel(_place) : (placed ? t.listPlaceAsListed : t.noPosition),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: _choosePlace,
      ),
      CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        controlAffinity: ListTileControlAffinity.leading,
        tristate: true,
        title: Text(t.listAll, style: text.titleMedium),
        value: _chosen.length == books.length ? true : (_chosen.isEmpty ? false : null),
        onChanged: (_) => setState(() {
          if (_chosen.length == books.length) {
            _chosen.clear();
          } else {
            _chosen.addAll([for (var n = 0; n < books.length; n++) n]);
          }
        }),
      ),
      const Divider(height: 1),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(t.listTitle)),
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, box) {
            // Su uno schermo largo le righe non diventano troppo lunghe.
            final side = box.maxWidth > 800 ? (box.maxWidth - 760) / 2 : 20.0;
            return CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(side, 12, side, 0),
                  sliver: SliverList.list(children: head),
                ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(side, 0, side, 24),
                  sliver: SliverList.builder(
                    itemCount: books.length,
                    itemBuilder: (context, n) => CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      title: Text(books[n].item.displayTitle),
                      subtitle: BookListDetails(
                        books[n].item,
                        note: switch (_seen[n]) {
                          _Seen.fresh => null,
                          _Seen.already => t.listAlready,
                          _Seen.twice => t.listTwice,
                        },
                      ),
                      value: _chosen.contains(n),
                      onChanged: (v) => setState(() => v! ? _chosen.add(n) : _chosen.remove(n)),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
      bottomNavigationBar: BottomAction(
        label: t.listAdd(_chosen.length),
        onPressed: _chosen.isEmpty ? null : _add,
      ),
    );
  }
}

/// Autore, editore e anno di un libro di un elenco, e sotto un'annotazione.
class BookListDetails extends StatelessWidget {
  const BookListDetails(this.item, {super.key, this.note});

  final Item item;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final details = [
      if (item.authors.isNotEmpty) item.authorsLabel,
      ?item.publisher,
      ?item.published?.split('-').first,
    ].join(' · ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (details.isNotEmpty) Text(details),
        if (note != null)
          Text(
            note!,
            style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w600),
          ),
      ],
    );
  }
}

/// Il pulsante che chiude una pagina di controllo, sempre in vista in basso,
/// con sopra una riga su quello che sta per succedere.
class BottomAction extends StatelessWidget {
  const BottomAction({super.key, required this.label, required this.onPressed, this.note});

  final String label;
  final String? note;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surfaceContainer,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (note != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(note!, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium),
                ),
              FilledButton(onPressed: onPressed, child: Text(label)),
            ],
          ),
        ),
      ),
    );
  }
}
