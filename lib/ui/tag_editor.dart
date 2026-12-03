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

import '../l10n/l10n.dart';

/// Etichette libere: si scrivono e si confermano con Invio (o virgola),
/// suggerendo quelle già usate in biblioteca. Si tolgono con la ×.
class TagEditor extends StatefulWidget {
  const TagEditor({super.key, required this.tags, required this.suggestions, required this.onChanged});

  final List<String> tags;
  final List<String> suggestions;
  final ValueChanged<List<String>> onChanged;

  @override
  State<TagEditor> createState() => _TagEditorState();
}

class _TagEditorState extends State<TagEditor> {
  TextEditingController? _controller;
  FocusNode? _focus;

  void _add(String raw) {
    final next = [...widget.tags];
    for (final part in raw.split(',')) {
      final tag = part.trim();
      if (tag.isEmpty) continue;
      // Se esiste già con maiuscole diverse, si riusa quello.
      final known = widget.suggestions.where((s) => s.toLowerCase() == tag.toLowerCase()).firstOrNull ?? tag;
      if (!next.any((t) => t.toLowerCase() == known.toLowerCase())) next.add(known);
    }
    widget.onChanged(next);
    _controller?.clear();
    // Sul web Invio chiude la tastiera: si riapre il campo per il tag successivo.
    final focus = _focus;
    if (focus != null) {
      focus.unfocus();
      Future.delayed(const Duration(milliseconds: 120), () {
        if (mounted) focus.requestFocus();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.tags.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final t in widget.tags)
                  InputChip(
                    label: Text(t),
                    onDeleted: () => widget.onChanged([...widget.tags]..remove(t)),
                    deleteButtonTooltipMessage: context.l10n.removeTag(t),
                  ),
              ],
            ),
          ),
        Autocomplete<String>(
          optionsBuilder: (value) {
            final q = value.text.trim().toLowerCase();
            final free = widget.suggestions.where((s) => !widget.tags.contains(s));
            return q.isEmpty ? const [] : free.where((s) => s.toLowerCase().contains(q));
          },
          onSelected: _add,
          fieldViewBuilder: (context, controller, focus, onSubmit) {
            _controller = controller;
            _focus = focus;
            return TextField(
              controller: controller,
              focusNode: focus,
              decoration: InputDecoration(
                labelText: context.l10n.addTag,
                helperText: context.l10n.addTagHelper,
                prefixIcon: const Icon(Icons.sell_outlined),
              ),
              onChanged: (v) {
                if (v.endsWith(',')) _add(v);
              },
              // Invio aggiunge il tag e lascia il cursore nel campo per il prossimo.
              onEditingComplete: () {},
              onSubmitted: (v) => _add(v),
            );
          },
        ),
      ],
    );
  }
}
