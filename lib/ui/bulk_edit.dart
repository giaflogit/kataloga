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
import 'online_consent.dart';
import 'place_picker.dart';
import 'spine_style.dart';

enum _Action { move, color, size, lookup, addTag, removeTag, read, unread, delete }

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
              tile(_Action.color, Icons.palette_outlined, t.spineColorLabel),
              tile(_Action.size, Icons.straighten, t.bulkSize),
              tile(_Action.lookup, Icons.travel_explore, t.bulkLookupSizes, subtitle: t.bulkLookupSizesHint),
              tile(_Action.addTag, Icons.sell_outlined, t.bulkAddTag),
              if (hasTags) tile(_Action.removeTag, Icons.label_off_outlined, t.bulkRemoveTag),
              tile(_Action.read, Icons.done_all, t.bulkMarkRead),
              tile(_Action.unread, Icons.remove_done, t.bulkMarkUnread),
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
