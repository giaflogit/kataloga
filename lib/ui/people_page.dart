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
import 'linked_text.dart';

/// La sezione «Lettori» (tra Librerie e Guida): l'elenco facoltativo delle
/// persone con cui si condivide la biblioteca. Con almeno un nome, la scheda
/// di ogni volume mostra «Di chi è» e «Letto da».
class PeoplePage extends StatelessWidget {
  const PeoplePage({super.key, required this.library});

  final Library library;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: library,
          builder: (context, _) => Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                children: [
                  Text(t.readersTab, style: text.headlineMedium),
                  const SizedBox(height: 8),
                  Text(t.peopleIntro, style: text.bodyLarge),
                  const SizedBox(height: 16),
                  if (library.people.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(t.peopleEmpty, style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
                    )
                  else
                    Card(
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          for (final (i, name) in library.people.indexed) ...[
                            if (i > 0) const Divider(height: 1),
                            ListTile(
                              leading: PersonAvatar(name: name, people: library.people),
                              title: Text(name, style: text.titleMedium),
                              subtitle: Text(t.peopleCounts(library.ownedBy(name), library.readByCount(name))),
                              trailing: PopupMenuButton<String>(
                                tooltip: t.more,
                                onSelected: (v) => v == 'rename' ? _rename(context, name) : _remove(context, name),
                                itemBuilder: (_) => [
                                  PopupMenuItem(
                                    value: 'rename',
                                    child: ListTile(
                                      leading: const Icon(Icons.edit_outlined),
                                      title: Text(t.peopleRename),
                                    ),
                                  ),
                                  PopupMenuItem(
                                    value: 'remove',
                                    child: ListTile(
                                      leading: const Icon(Icons.person_remove_outlined),
                                      title: Text(t.peopleRemove),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: FilledButton.tonalIcon(
                      onPressed: () => _add(context),
                      icon: const Icon(Icons.person_add_alt_1_outlined),
                      label: Text(t.peopleAdd),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.lock_outline, size: 20, color: scheme.primary),
                      const SizedBox(width: 10),
                      Expanded(child: Text(t.peoplePrivacy, style: text.bodyMedium)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.cloud_outlined, size: 20, color: scheme.primary),
                      const SizedBox(width: 10),
                      Expanded(child: LinkedText(t.peopleSyncHint, style: text.bodyMedium)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _add(BuildContext context) async {
    final name = await _askName(context, title: context.l10n.peopleAdd);
    if (name == null || !context.mounted || _taken(context, name)) return;
    await library.addPerson(name);
  }

  Future<void> _rename(BuildContext context, String name) async {
    final t = context.l10n;
    final to = await _askName(context, title: t.peopleRename, initial: name, helper: t.peopleRenameHint);
    if (to == null || to == name || !context.mounted || _taken(context, to)) return;
    await library.renamePerson(name, to);
  }

  /// Due lettori con lo stesso nome non si distinguerebbero: lo dice.
  bool _taken(BuildContext context, String name) {
    if (!library.people.contains(name)) return false;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.peopleExists(name))));
    return true;
  }

  Future<void> _remove(BuildContext context, String name) async {
    final t = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.peopleRemoveTitle(name)),
        content: Text(t.peopleRemoveText),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(t.peopleRemove)),
        ],
      ),
    );
    if (ok == true) await library.removePerson(name);
  }

  Future<String?> _askName(BuildContext context, {required String title, String? initial, String? helper}) {
    final t = context.l10n;
    final controller = TextEditingController(text: initial);
    return showDialog<String>(
      context: context,
      builder: (context) {
        void done() {
          final v = controller.text.trim();
          Navigator.pop(context, v.isEmpty ? null : v);
        }

        return AlertDialog(
          title: Text(title),
          content: TextField(
            controller: controller,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(labelText: t.peopleName, hintText: t.peopleNameHint, helperText: helper),
            onSubmitted: (_) => done(),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: Text(t.cancel)),
            FilledButton(onPressed: done, child: Text(t.save)),
          ],
        );
      },
    );
  }
}

/// Il cerchio con l'iniziale di una persona, sempre dello stesso colore.
class PersonAvatar extends StatelessWidget {
  const PersonAvatar({super.key, required this.name, this.radius = 20, this.people = const []});

  final String name;
  final double radius;

  /// L'elenco dei lettori: ognuno ha il colore del suo posto
  /// nell'elenco, così due persone non hanno mai lo stesso colore (fino a sei).
  final List<String> people;

  static const _colors = [
    Color(0xFF8C4A2F),
    Color(0xFF3F6B4E),
    Color(0xFF41618A),
    Color(0xFF8A6A1F),
    Color(0xFF6E4A7E),
    Color(0xFF2F7A7A),
  ];

  @override
  Widget build(BuildContext context) {
    final i = people.indexOf(name);
    final color = _colors[(i >= 0 ? i : name.codeUnits.fold(0, (a, b) => (a * 31 + b) & 0xFFFFFF)) % _colors.length];
    return CircleAvatar(
      radius: radius,
      backgroundColor: color,
      child: Text(
        name.characters.first.toUpperCase(),
        style: TextStyle(color: Colors.white, fontSize: radius * 0.9, fontWeight: FontWeight.w600),
      ),
    );
  }
}

/// Il pulsante di una lettore, acceso o spento (per «Di chi è» e
/// «Letto da»).
class PersonChip extends StatelessWidget {
  const PersonChip({
    super.key,
    required this.name,
    required this.people,
    required this.selected,
    required this.onSelected,
    this.label,
  });

  final String name;

  /// Il testo, se non è solo il nome (per esempio con la data di lettura).
  final String? label;
  final List<String> people;
  final bool selected;
  final ValueChanged<bool> onSelected;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      avatar: selected ? null : PersonAvatar(name: name, radius: 10, people: people),
      label: Text(label ?? name),
      labelStyle: selected ? Theme.of(context).chipTheme.secondaryLabelStyle : null,
      selected: selected,
      onSelected: onSelected,
    );
  }
}
