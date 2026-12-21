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

import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../data/backup.dart';
import '../data/library.dart';
import '../import/handylib_importer.dart';
import '../import/old_app_importer.dart';
import '../import/sqlite_loader.dart';
import '../l10n/l10n.dart';
import 'feedback.dart';

/// Chiede un file di backup e lo importa nella biblioteca.
Future<void> importBackup(BuildContext context, Library library) async {
  final messenger = ScaffoldMessenger.of(context);
  final t = context.l10n;
  final files = await FilePicker.pickFiles(
    dialogTitle: t.importChoose,
    type: FileType.custom,
    allowedExtensions: ['zip', 'sqlite', 'json', 'csv'],
  );
  if (files.isEmpty) return;
  final file = files.first;
  messenger.showSnackBar(SnackBar(content: Text(t.importRunning)));
  try {
    final bytes = await file.readAsBytes();
    if (isKatalogaBackup(bytes)) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(t.importIsBackup)));
      return;
    }
    final ext = (file.extension ?? '').toLowerCase();
    final books = switch (ext) {
      'json' => importLibraryJson(utf8.decode(bytes)),
      'csv' => importHandyLibCsv(decodeCsvBytes(bytes)),
      _ => await importOldAppBackup(bytes, await loadSqlite(), isZip: ext == 'zip'),
    };
    // Per HandyLib si spiega prima come verranno trattati i dati.
    if (ext == 'csv') {
      messenger.hideCurrentSnackBar();
      if (!context.mounted || !await _confirmHandyLib(context, books.length)) return;
    }
    final added = await library.addAll(books);
    final skipped = books.length - added;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(skipped > 0 ? t.importDoneSkipped(added, skipped) : t.importDone(added)),
      ));
  } on ImportException catch (e) {
    // Un file che Katáloga non sa leggere: con un tocco lo si può segnalare.
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(e.message),
          persist: false,
          duration: const Duration(seconds: 10),
          action: SnackBarAction(
            label: t.feedbackReport,
            onPressed: () {
              if (context.mounted) openFeedback(context, kind: FeedbackKind.import);
            },
          ),
        ),
      );
  } catch (e) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(t.importFailed('$e'))));
  }
}

/// La finestra che, prima di importare da HandyLib, dice quanti libri ci sono
/// e come Katáloga tratta i loro dati.
Future<bool> _confirmHandyLib(BuildContext context, int count) async {
  final t = context.l10n;
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(t.handylibConfirmTitle(count)),
      content: SizedBox(
        width: 560,
        child: SingleChildScrollView(child: Text('${t.handylibConfirmIntro}\n\n${t.handylibRules}')),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t.cancel)),
        FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(t.importConfirm)),
      ],
    ),
  );
  return ok == true;
}
