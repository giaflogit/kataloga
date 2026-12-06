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

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../data/backup.dart';
import '../data/library.dart';
import '../l10n/l10n.dart';

/// Salva tutta la biblioteca in un file .zip scelto dall'utente.
Future<void> saveBackup(BuildContext context, Library library) async {
  final messenger = ScaffoldMessenger.of(context);
  final t = context.l10n;
  try {
    final bytes = await buildBackup(library);
    final saved = await FilePicker.saveFile(
      dialogTitle: t.backupWhere,
      fileName: backupFileName(),
      bytes: bytes,
      mimeType: 'application/zip',
    );
    if (saved == null) return;
    await library.markBackedUp();
    messenger.showSnackBar(SnackBar(
      content: Text(t.backupSaved(library.items.length)),
    ));
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(t.backupFailed('$e'))));
  }
}

/// Sostituisce la biblioteca con quella di un backup di Katáloga, dopo conferma.
Future<void> restoreBackup(BuildContext context, Library library) async {
  final messenger = ScaffoldMessenger.of(context);
  final t = context.l10n;
  final files = await FilePicker.pickFiles(
    dialogTitle: t.restoreChoose,
    type: FileType.custom,
    allowedExtensions: ['zip'],
  );
  if (files.isEmpty || !context.mounted) return;
  try {
    final contents = readBackup(await files.first.readAsBytes());
    if (!context.mounted) return;
    final now = library.items.length;
    final items = t.volumes(contents.items.length), places = t.places(contents.locations.length);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.restoreTitle),
        content: Text([
          contents.exportedAt == null
              ? t.restoreContains(items, places)
              : t.restoreContainsDated(context.formatDate(contents.exportedAt!), items, places),
          if (now > 0) t.restoreReplaces(t.volumes(now)),
        ].join('\n\n')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(t.restore)),
        ],
      ),
    );
    if (ok != true) return;
    await library.replaceAll(items: contents.items, locations: contents.locations, covers: contents.covers);
    await library.markBackedUp();
    messenger.showSnackBar(SnackBar(content: Text(t.restored(contents.items.length))));
  } on BackupException catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(e.message)));
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(t.restoreFailed('$e'))));
  }
}

/// Promemoria in cima all'elenco quando ci sono modifiche non salvate in un backup.
class BackupReminder extends StatelessWidget {
  const BackupReminder({super.key, required this.library, this.web = kIsWeb});

  final Library library;

  /// Vero sul sito (nelle prove si può simulare).
  final bool web;

  @override
  Widget build(BuildContext context) {
    if (!library.backupDue) return const SizedBox.shrink();
    final last = library.lastBackup;
    final scheme = Theme.of(context).colorScheme;
    return Card(
      color: scheme.secondaryContainer,
      margin: const EdgeInsets.fromLTRB(20, 4, 20, 8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
        child: Row(children: [
          Icon(Icons.save_outlined, color: scheme.onSecondaryContainer),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                last == null ? context.l10n.backupNever : context.l10n.backupLast(context.formatDate(last)),
                style: TextStyle(color: scheme.onSecondaryContainer),
              ),
              // Sul sito i dati stanno solo nel browser: lo si dice chiaro,
              // perché è lì che si perdono più facilmente.
              if (web)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    context.l10n.backupWebOnly,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSecondaryContainer),
                  ),
                ),
            ]),
          ),
          TextButton(onPressed: () => saveBackup(context, library), child: Text(context.l10n.saveBackupShort)),
        ]),
      ),
    );
  }
}
