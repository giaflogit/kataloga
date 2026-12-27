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
import '../data/csv_export.dart';
import '../data/library.dart';
import '../l10n/l10n.dart';
import 'linked_text.dart';

/// Salva [bytes] come file di backup e dice se il salvataggio è andato a
/// buon fine (false: l'utente ha rinunciato).
typedef SaveBackupFile = Future<bool> Function(Uint8List bytes, {required String dialogTitle, required bool web});

/// Salva tutta la biblioteca in un file .zip scelto dall'utente.
///
/// [web] e [saveFile] servono alle prove (sito o app, e il salvataggio vero).
Future<void> saveBackup(BuildContext context, Library library, {bool web = kIsWeb, SaveBackupFile? saveFile}) async {
  final messenger = ScaffoldMessenger.of(context);
  final t = context.l10n;
  try {
    final bytes = await buildBackup(library);
    final saved = await (saveFile ?? _saveBackupFile)(bytes, dialogTitle: t.backupWhere, web: web);
    if (!saved) return;
    await library.markBackedUp();
    final count = library.items.length;
    messenger.showSnackBar(SnackBar(
      content: Text(web ? t.backupDownloaded(count) : t.backupSaved(count)),
    ));
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(t.backupFailed('$e'))));
  }
}

Future<bool> _saveBackupFile(Uint8List bytes, {required String dialogTitle, required bool web}) async {
  final saved = await FilePicker.saveFile(
    dialogTitle: dialogTitle,
    fileName: backupFileName(),
    bytes: bytes,
    mimeType: 'application/zip',
  );
  return backupFileSaved(saved, web: web);
}

/// ⋮ › Esporta un elenco: salva i dati scritti di tutti i volumi in un file
/// CSV, da aprire con un foglio di calcolo. Non è un backup: le copertine e i
/// mobili non ci sono, e lo si dice.
Future<void> saveCsv(BuildContext context, Library library, {bool web = kIsWeb, SaveBackupFile? saveFile}) async {
  final messenger = ScaffoldMessenger.of(context);
  final t = context.l10n;
  if (library.items.isEmpty) {
    messenger.showSnackBar(SnackBar(content: Text(t.exportEmpty)));
    return;
  }
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(t.exportCsv),
      content: SizedBox(width: 480, child: SingleChildScrollView(child: LinkedText(t.exportText))),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t.cancel)),
        FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(t.exportSave)),
      ],
    ),
  );
  if (ok != true) return;
  try {
    final bytes = buildCsv(library);
    final saved = await (saveFile ?? _saveCsvFile)(bytes, dialogTitle: t.exportWhere, web: web);
    if (!saved) return;
    final count = library.items.length;
    messenger.showSnackBar(SnackBar(content: Text(web ? t.exportDownloaded(count) : t.exportSaved(count))));
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(t.exportFailed('$e'))));
  }
}

Future<bool> _saveCsvFile(Uint8List bytes, {required String dialogTitle, required bool web}) async {
  final saved = await FilePicker.saveFile(
    dialogTitle: dialogTitle,
    fileName: csvFileName(DateTime.now()),
    bytes: bytes,
    mimeType: 'text/csv',
  );
  return backupFileSaved(saved, web: web);
}

/// Se il backup risulta salvato, dato quello che risponde il salvataggio
/// ([saved]: dove è finito il file, null se non si sa).
///
/// Nell'app Android si sceglie dove salvarlo e null vuol dire che l'utente ha
/// rinunciato. Sul sito invece il browser scarica il file da solo (di solito
/// nella cartella Download) e non dice mai dove: la risposta è sempre null,
/// anche se il file c'è. Per questo sul sito il promemoria «Non hai ancora
/// salvato un backup» restava anche dopo il salvataggio.
@visibleForTesting
bool backupFileSaved(Uri? saved, {required bool web}) => saved != null || web;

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
    await library.replaceAll(
        items: contents.items, locations: contents.locations, covers: contents.covers, people: contents.people);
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
  const BackupReminder({super.key, required this.library, this.web = kIsWeb, this.saveFile});

  final Library library;

  /// Vero sul sito (nelle prove si può simulare).
  final bool web;

  /// Il salvataggio del file; null quello vero (serve alle prove).
  final SaveBackupFile? saveFile;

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
          TextButton(
              onPressed: () => saveBackup(context, library, web: web, saveFile: saveFile), child: Text(context.l10n.saveBackupShort)),
        ]),
      ),
    );
  }
}
