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
import '../models/location.dart';
import 'bookcase_view.dart';
import 'place_dialog.dart';

/// Fa scegliere dove si trova un volume, scendendo stanza › mobile › ripiano,
/// con la possibilità di creare al volo i luoghi che mancano.
/// Restituisce `(id: ...)` con il luogo scelto (null = nessuna posizione),
/// oppure null se l'utente annulla.
Future<({int? id})?> pickPlace(BuildContext context, Library library, int? initialId) {
  final wide = MediaQuery.sizeOf(context).width >= 700;
  final picker = _PlacePicker(library: library, initialId: initialId);
  return showDialog<({int? id})>(
    context: context,
    builder: (_) => wide
        ? Dialog(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 560, maxHeight: 760), child: picker))
        : Dialog.fullscreen(child: picker),
  );
}

class _PlacePicker extends StatefulWidget {
  const _PlacePicker({required this.library, required this.initialId});

  final Library library;
  final int? initialId;

  @override
  State<_PlacePicker> createState() => _PlacePickerState();
}

class _PlacePickerState extends State<_PlacePicker> {
  Library get library => widget.library;

  /// Si parte dal luogo che contiene la posizione attuale.
  late int? _currentId = library.location(widget.initialId)?.parentId;

  void _choose(int? id) => Navigator.pop(context, (id: id));

  Future<void> _add(int depth) async {
    final saved = await addPlace(context, library, parentId: _currentId, depth: depth);
    if (saved == null || !mounted) return;
    // Un ripiano o una scatola si sceglie subito; dentro stanze e mobili si entra.
    if (depth >= 2 && !saved.isBookcase) {
      _choose(saved.id);
    } else {
      setState(() => _currentId = saved.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: library,
      builder: (context, _) {
        final path = library.pathOf(_currentId);
        final current = path.isEmpty ? null : path.last;
        final children = library.childrenOf(_currentId);
        final t = context.l10n;
        final text = Theme.of(context).textTheme;
        final scheme = Theme.of(context).colorScheme;
        final depth = path.length;
        return Scaffold(
          appBar: AppBar(
            leading: IconButton(icon: const Icon(Icons.close), tooltip: t.cancel, onPressed: () => Navigator.pop(context)),
            title: Text(t.whereItIs),
          ),
          body: ListView(padding: const EdgeInsets.all(16), children: [
            Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [
              InkWell(
                onTap: () => setState(() => _currentId = null),
                child: Text(t.home, style: text.bodyLarge?.copyWith(color: scheme.primary)),
              ),
              for (final loc in path) ...[
                const Text(' › '),
                InkWell(
                  onTap: () => setState(() => _currentId = loc.id),
                  child: Text(loc.label,
                      style: text.bodyLarge?.copyWith(
                          color: loc == current ? null : scheme.primary,
                          fontWeight: loc == current ? FontWeight.w600 : null)),
                ),
              ],
            ]),
            const SizedBox(height: 12),
            if (current != null && current.isBookcase) ...[
              BookcaseView(
                library: library,
                bookcase: current,
                highlightShelfId: widget.initialId,
                maxHeight: 360,
                onShelfTap: (shelf) => _choose(shelf.id),
              ),
              const SizedBox(height: 8),
              Text(current.shape == null ? t.tapShelfWhere : t.tapPartWhere, textAlign: TextAlign.center, style: text.bodyMedium),
              const SizedBox(height: 16),
            ],
            if (current != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: FilledButton.icon(
                  onPressed: () => _choose(current.id),
                  icon: const Icon(Icons.check),
                  label: Text(t.putIn(current.label)),
                ),
              ),
            // Di una libreria si tocca il ripiano nel disegno; le parti degli altri
            // mobili (il piano, i cassetti...) si possono scegliere anche per nome.
            if (!(current?.isBookcase ?? false) || current?.shape != null)
              for (final loc in children)
                Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: loc.isBookcase
                        ? PlaceThumb(library: library, place: loc)
                        : Icon(_icon(loc, depth), color: scheme.primary),
                    title: Text(loc.label),
                    selected: loc.id == widget.initialId,
                    trailing: library.childrenOf(loc.id).isEmpty && !loc.isBookcase
                        ? const Icon(Icons.check)
                        : const Icon(Icons.chevron_right),
                    onTap: () => library.childrenOf(loc.id).isEmpty && !loc.isBookcase
                        ? _choose(loc.id)
                        : setState(() => _currentId = loc.id),
                  ),
                ),
            if (!(current?.isBookcase ?? false))
              ListTile(
                leading: const Icon(Icons.add),
                title: Text(t.newPlaceLevel(placeLevel(depth))),
                subtitle: depth == 1 ? Text(t.newFurnitureHint) : null,
                onTap: () => _add(depth),
              ),
            const Divider(height: 32),
            TextButton(onPressed: () => _choose(null), child: Text(t.noPosition)),
          ]),
        );
      },
    );
  }

  IconData _icon(Location loc, int depth) {
    if (loc.isBookcaseShelf) return Icons.shelves;
    return depth == 0 ? Icons.meeting_room_outlined : Icons.inventory_2_outlined;
  }
}
