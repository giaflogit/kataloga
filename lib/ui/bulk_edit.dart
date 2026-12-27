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
import '../lookup/book_lookup.dart';
import '../lookup/isbn.dart';
import '../models/book_size.dart';
import '../models/item.dart';
import '../models/purchase.dart';
import 'online_consent.dart';
import 'people_page.dart';
import 'place_picker.dart';
import 'item_status.dart';
import 'purchase_fields.dart';
import 'share_page.dart';
import 'spine_style.dart';

enum _Action { move, share, color, size, lookup, purchase, owners, readBy, addTag, removeTag, status, read, unread, delete }

/// Le modifiche che si possono fare in un colpo solo su più volumi scelti
/// nella Biblioteca. Restituisce il messaggio da mostrare quando qualcosa è
/// stato fatto, null se l'utente ha rinunciato.
Future<String?> bulkEdit(BuildContext context, Library library, List<Item> items, {BookLookup? lookup}) async {
  if (items.isEmpty) return null;
  final t = context.l10n;
  final hasTags = items.any((i) => i.tags.isNotEmpty);
  final action = await showModalBottomSheet<_Action>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) {
      final scheme = Theme.of(context).colorScheme;
      Widget tile(_Action a, IconData icon, String title, {String? subtitle, Color? color}) => ListTile(
        leading: Icon(icon, color: color),
        title: Text(title, style: color == null ? null : TextStyle(color: color)),
        subtitle: subtitle == null ? null : Text(subtitle),
        onTap: () => Navigator.pop(context, a),
      );
      return SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                child: Text(t.bulkTitle(items.length), style: Theme.of(context).textTheme.titleMedium),
              ),
              tile(_Action.move, Icons.shelves, t.bulkMove, subtitle: t.bulkMoveHint),
              tile(_Action.share, Icons.share, t.bulkShare, subtitle: t.bulkShareHint),
              tile(_Action.color, Icons.palette_outlined, t.spineColorLabel),
              tile(_Action.size, Icons.straighten, t.bulkSize),
              tile(_Action.lookup, Icons.travel_explore, t.bulkLookupSizes, subtitle: t.bulkLookupSizesHint),
              tile(_Action.purchase, Icons.shopping_bag_outlined, t.bulkPurchase, subtitle: t.bulkPurchaseHint),
              if (library.shared) ...[
                tile(_Action.owners, Icons.person_outline, t.bulkOwners, subtitle: t.bulkOwnersHint),
                tile(_Action.readBy, Icons.how_to_reg_outlined, t.bulkReadBy, subtitle: t.bulkReadByHint),
              ],
              tile(_Action.addTag, Icons.sell_outlined, t.bulkAddTag),
              if (hasTags) tile(_Action.removeTag, Icons.label_off_outlined, t.bulkRemoveTag),
              tile(_Action.status, Icons.local_library_outlined, t.bulkStatus, subtitle: t.bulkStatusHint),
              // Con i lettori «Letto» si segna per persona (sopra).
              if (!library.shared) ...[
                tile(_Action.read, Icons.done_all, t.bulkMarkRead),
                tile(_Action.unread, Icons.remove_done, t.bulkMarkUnread),
              ],
              tile(_Action.delete, Icons.delete_outline, t.delete, color: scheme.error),
            ],
          ),
        ),
      );
    },
  );
  if (action == null || !context.mounted) return null;

  Future<String> saveAll(void Function(Item item) change) async {
    for (final item in items) {
      change(item);
    }
    await library.saveAll(items);
    return t.bulkDone(items.length);
  }

  switch (action) {
    case _Action.move:
      final picked = await pickPlace(context, library, items.first.locationId);
      if (picked == null) return null;
      await library.moveAll(items, picked.id);
      return t.bulkMoved(items.length, picked.id == null ? t.noLocation : library.pathLabel(picked.id));
    case _Action.share:
      // I volumi restano scelti: tornando indietro si può continuare.
      await openShare(context, library, chosen: items);
      return null;
    case _Action.color:
      final color = await showDialog<({int? argb})>(context: context, builder: (_) => const _ColorDialog());
      if (color == null) return null;
      return saveAll((i) => i.spineColor = color.argb);
    case _Action.size:
      final size = await showDialog<_Sizes>(context: context, builder: (_) => const _SizeDialog());
      if (size == null) return null;
      return saveAll((i) {
        if (size.clear) {
          i
            ..heightCm = null
            ..thicknessCm = null;
        } else {
          i
            ..heightCm = size.heightCm ?? i.heightCm
            ..thicknessCm = size.thicknessCm ?? i.thicknessCm;
        }
      });
    case _Action.lookup:
      final books = items.where((i) => !i.isMagazine && i.heightCm == null && toIsbn13(i.isbn ?? '') != null).toList();
      if (books.isEmpty) return t.lookupSizesNone;
      if (!await askOnlineLookup(context, library)) return t.onlineLookupOffNotice;
      if (!context.mounted) return null;
      final result = await showDialog<({int found, int total})>(
        context: context,
        barrierDismissible: false,
        builder: (_) => _LookupSizesDialog(library: library, books: books, lookup: lookup ?? bookLookup),
      );
      return result == null ? null : t.lookupSizesResult(result.found, result.total);
    case _Action.purchase:
      final purchase = await showDialog<_Purchase>(
        context: context,
        builder: (_) => _PurchaseDialog(
          stores: library.purchaseStores,
          currency: defaultCurrency(
            library.items.where((i) => i.purchasePrice != null).map((i) => i.purchaseCurrency),
            deviceLocale: View.of(context).platformDispatcher.locale,
          ),
        ),
      );
      if (purchase == null) return null;
      return saveAll((i) {
        if (purchase.clear) {
          i
            ..purchasePrice = null
            ..purchaseCurrency = null
            ..purchaseDate = null
            ..purchaseStore = null;
          return;
        }
        if (purchase.price != null) {
          i
            ..purchasePrice = purchase.price
            ..purchaseCurrency = purchase.currency;
        }
        i
          ..purchaseDate = purchase.date ?? i.purchaseDate
          ..purchaseStore = purchase.store ?? i.purchaseStore;
      });
    case _Action.owners:
      final owners = await showDialog<List<String>>(
        context: context,
        builder: (_) => _OwnersDialog(people: library.people, count: items.length),
      );
      if (owners == null) return null;
      return saveAll((i) => i.owners = owners);
    case _Action.readBy:
      final choice = await showDialog<(String, bool)>(
        context: context,
        builder: (context) => SimpleDialog(
          title: Text(t.bulkReadByTitle(items.length)),
          children: [
            for (final name in library.people) ...[
              SimpleDialogOption(
                onPressed: () => Navigator.pop(context, (name, true)),
                child: Row(children: [
                  PersonAvatar(name: name, radius: 14, people: library.people),
                  const SizedBox(width: 12),
                  Expanded(child: Text(t.bulkReadByAdd(name))),
                ]),
              ),
              if (items.any((i) => i.readBy.contains(name)))
                SimpleDialogOption(
                  onPressed: () => Navigator.pop(context, (name, false)),
                  child: Padding(
                    padding: const EdgeInsets.only(left: 40),
                    child: Text(t.bulkReadByRemove(name)),
                  ),
                ),
            ],
          ],
        ),
      );
      if (choice == null) return null;
      return saveAll((i) {
        if (choice.$2 || i.readBy.contains(choice.$1)) i.setReadBy(choice.$1, choice.$2);
      });
    case _Action.addTag:
      final tag = await showDialog<String>(
        context: context,
        builder: (_) => _AddTagDialog(suggestions: library.tags.keys.toList()),
      );
      if (tag == null || tag.isEmpty) return null;
      return saveAll((i) {
        if (!i.tags.contains(tag)) i.tags = [...i.tags, tag];
      });
    case _Action.removeTag:
      final present = {for (final i in items) ...i.tags}.toList()..sort();
      final tag = await showDialog<String>(
        context: context,
        builder: (context) => SimpleDialog(
          title: Text(t.tagToRemove),
          children: [
            for (final tag in present)
              SimpleDialogOption(onPressed: () => Navigator.pop(context, tag), child: Text(tag)),
          ],
        ),
      );
      if (tag == null) return null;
      return saveAll((i) => i.tags = [...i.tags]..remove(tag));
    case _Action.status:
      final status = await pickStatus(context);
      if (status == null || !context.mounted) return null;
      StatusDetails details = (borrowedFrom: null, goneHow: null, goneOn: null, goneTo: null);
      if (!status.atHome) {
        final asked = await askStatusDetails(context, library, status, bulk: true);
        if (asked == null) return null;
        details = asked;
      }
      return saveAll((i) => applyStatus(i, status, details));
    case _Action.read:
      return saveAll((i) => i.read = true);
    case _Action.unread:
      return saveAll((i) => i.read = false);
    case _Action.delete:
      final ok = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(t.bulkDeleteTitle(items.length)),
          content: Text(t.bulkDeleteText),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t.cancel)),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(t.delete)),
          ],
        ),
      );
      if (ok != true) return null;
      await library.deleteAll(items);
      return t.bulkDeleted(items.length);
  }
}

/// Di chi sono i volumi scelti: una o più persone, o nessuna (non indicato).
class _OwnersDialog extends StatefulWidget {
  const _OwnersDialog({required this.people, required this.count});

  final List<String> people;
  final int count;

  @override
  State<_OwnersDialog> createState() => _OwnersDialogState();
}

class _OwnersDialogState extends State<_OwnersDialog> {
  final _chosen = <String>[];

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return AlertDialog(
      title: Text(t.bulkOwnersTitle(widget.count)),
      content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final name in widget.people)
            PersonChip(
              name: name,
              people: widget.people,
              selected: _chosen.contains(name),
              onSelected: (v) => setState(() => v ? _chosen.add(name) : _chosen.remove(name)),
            ),
        ]),
        const SizedBox(height: 12),
        Text(t.ownersHelper, style: Theme.of(context).textTheme.bodySmall),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(t.cancel)),
        FilledButton(onPressed: () => Navigator.pop(context, [..._chosen]), child: Text(t.save)),
      ],
    );
  }
}

class _ColorDialog extends StatefulWidget {
  const _ColorDialog();

  @override
  State<_ColorDialog> createState() => _ColorDialogState();
}

class _ColorDialogState extends State<_ColorDialog> {
  int? _argb;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return AlertDialog(
      content: SizedBox(
        width: 360,
        child: SingleChildScrollView(
          child: SpineColorPicker(value: _argb, onChanged: (c) => setState(() => _argb = c)),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(t.cancel)),
        FilledButton(onPressed: () => Navigator.pop(context, (argb: _argb)), child: Text(t.apply)),
      ],
    );
  }
}

typedef _Sizes = ({double? heightCm, double? thicknessCm, bool clear});

/// I dati di acquisto da dare a tutti i volumi scelti: null lascia com'è.
typedef _Purchase = ({double? price, String currency, DateTime? date, String? store, bool clear});

class _PurchaseDialog extends StatefulWidget {
  const _PurchaseDialog({required this.stores, required this.currency});

  final List<String> stores;
  final String currency;

  @override
  State<_PurchaseDialog> createState() => _PurchaseDialogState();
}

class _PurchaseDialogState extends State<_PurchaseDialog> {
  final _price = TextEditingController();
  final _store = TextEditingController();
  final _storeFocus = FocusNode();
  final _form = GlobalKey<FormState>();
  late String _currency = widget.currency;
  DateTime? _date;
  bool _clear = false;

  @override
  void dispose() {
    _price.dispose();
    _store.dispose();
    _storeFocus.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final initial = _date ?? today;
    final picked = await showDatePicker(
      context: context,
      // Una data salvata nel futuro (per esempio da un altro dispositivo) non blocca il calendario.
      initialDate: initial.isAfter(today) ? today : initial,
      firstDate: initial.year < 1800 ? DateTime(initial.year) : DateTime(1800),
      lastDate: today,
      helpText: context.l10n.fieldPurchaseDate,
    );
    if (picked != null) setState(() => _date = picked);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return AlertDialog(
      title: Text(t.bulkPurchase),
      content: SizedBox(
        width: 380,
        child: Form(
          key: _form,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.bulkPurchaseHelp),
                const SizedBox(height: 12),
                IgnorePointer(
                  ignoring: _clear,
                  child: Opacity(
                    opacity: _clear ? 0.4 : 1,
                    child: Column(children: [
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: TextFormField(
                          controller: _price,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: InputDecoration(
                            labelText: t.fieldPurchasePrice,
                            errorMaxLines: 2,
                            suffixIcon: CurrencyButton(value: _currency, onChanged: (c) => setState(() => _currency = c)),
                          ),
                          validator: (s) =>
                              _clear || (s ?? '').trim().isEmpty || parsePrice(s) != null ? null : t.invalidPrice,
                        ),
                      ),
                      PurchaseDateField(date: _date, onTap: _pickDate, onClear: () => setState(() => _date = null)),
                      StoreField(controller: _store, focusNode: _storeFocus, stores: widget.stores),
                    ]),
                  ),
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(t.bulkPurchaseClear),
                  value: _clear,
                  onChanged: (v) => setState(() => _clear = v ?? false),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(t.cancel)),
        FilledButton(
          onPressed: () {
            if (!_form.currentState!.validate()) return;
            final price = parsePrice(_price.text);
            final store = _store.text.trim().isEmpty ? null : _store.text.trim();
            if (!_clear && price == null && _date == null && store == null) {
              Navigator.pop(context);
              return;
            }
            Navigator.pop<_Purchase>(
              context,
              (price: price, currency: _currency, date: _date, store: store, clear: _clear),
            );
          },
          child: Text(t.apply),
        ),
      ],
    );
  }
}

class _SizeDialog extends StatefulWidget {
  const _SizeDialog();

  @override
  State<_SizeDialog> createState() => _SizeDialogState();
}

class _SizeDialogState extends State<_SizeDialog> {
  final _height = TextEditingController();
  final _thickness = TextEditingController();
  final _form = GlobalKey<FormState>();
  bool _clear = false;

  @override
  void dispose() {
    _height.dispose();
    _thickness.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    String? validate(String? s) => (s ?? '').trim().isEmpty || parseCm(s) != null ? null : t.invalidCm;
    Widget field(TextEditingController c, String label) => Expanded(
      child: TextFormField(
        controller: c,
        enabled: !_clear,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(labelText: label, errorMaxLines: 3),
        validator: validate,
      ),
    );
    return AlertDialog(
      title: Text(t.bulkSize),
      content: SizedBox(
        width: 360,
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(t.bulkSizeHelp),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  field(_height, t.fieldHeightCm),
                  const SizedBox(width: 12),
                  field(_thickness, t.fieldThicknessCm),
                ],
              ),
              const SizedBox(height: 8),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(t.bulkSizeClear),
                value: _clear,
                onChanged: (v) => setState(() => _clear = v ?? false),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(t.cancel)),
        FilledButton(
          onPressed: () {
            if (!_form.currentState!.validate()) return;
            final h = parseCm(_height.text), th = parseCm(_thickness.text);
            if (!_clear && h == null && th == null) {
              Navigator.pop(context);
              return;
            }
            Navigator.pop<_Sizes>(context, (heightCm: h, thicknessCm: th, clear: _clear));
          },
          child: Text(t.apply),
        ),
      ],
    );
  }
}

class _AddTagDialog extends StatefulWidget {
  const _AddTagDialog({required this.suggestions});

  final List<String> suggestions;

  @override
  State<_AddTagDialog> createState() => _AddTagDialogState();
}

class _AddTagDialogState extends State<_AddTagDialog> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final typed = _text.text.trim().toLowerCase();
    final matches = widget.suggestions.where((s) => typed.isEmpty || s.toLowerCase().contains(typed)).take(12);
    return AlertDialog(
      title: Text(t.bulkAddTag),
      content: SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _text,
              autofocus: true,
              decoration: InputDecoration(labelText: t.tags, helperText: t.addTagHelper, helperMaxLines: 2),
              onChanged: (_) => setState(() {}),
              onSubmitted: (v) => Navigator.pop(context, v.trim()),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in matches) ActionChip(label: Text(s), onPressed: () => Navigator.pop(context, s)),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(t.cancel)),
        FilledButton(onPressed: () => Navigator.pop(context, _text.text.trim()), child: Text(t.apply)),
      ],
    );
  }
}

/// Cerca nei cataloghi, uno alla volta, le misure dei libri scelti. Si può
/// interrompere: quello che è già stato trovato resta.
class _LookupSizesDialog extends StatefulWidget {
  const _LookupSizesDialog({required this.library, required this.books, required this.lookup});

  final Library library;
  final List<Item> books;
  final BookLookup lookup;

  @override
  State<_LookupSizesDialog> createState() => _LookupSizesDialogState();
}

class _LookupSizesDialogState extends State<_LookupSizesDialog> {
  int _done = 0;
  bool _stopped = false;

  @override
  void initState() {
    super.initState();
    _run();
  }

  Future<void> _run() async {
    final found = <Item>[];
    for (final item in widget.books) {
      if (_stopped) break;
      final isbn = toIsbn13(item.isbn ?? '');
      final book = isbn == null ? null : (await widget.lookup.lookup(isbn)).book;
      if (book != null && (book.heightCm != null || book.thicknessCm != null)) {
        item
          ..heightCm ??= book.heightCm
          ..thicknessCm ??= book.thicknessCm;
        found.add(item);
      }
      if (!mounted) return;
      setState(() => _done++);
    }
    await widget.library.saveAll(found);
    if (mounted) Navigator.pop(context, (found: found.length, total: _done));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final total = widget.books.length;
    return PopScope(
      canPop: false,
      child: AlertDialog(
        title: Text(t.bulkLookupSizes),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(t.lookupSizesProgress(_done, total)),
            const SizedBox(height: 12),
            LinearProgressIndicator(value: total == 0 ? null : _done / total),
          ],
        ),
        actions: [TextButton(onPressed: _stopped ? null : () => setState(() => _stopped = true), child: Text(t.stop))],
      ),
    );
  }
}
