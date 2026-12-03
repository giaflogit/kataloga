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
import '../import/old_app_importer.dart';
import '../import/sqlite_loader.dart';
import '../l10n/l10n.dart';

/// Chiede un file di backup e lo importa nella biblioteca.
Future<void> importBackup(BuildContext context, Library library) async {
  final messenger = ScaffoldMessenger.of(context);
  final t = context.l10n;
  final files = await FilePicker.pickFiles(
    dialogTitle: t.importChoose,
    type: FileType.custom,
    allowedExtensions: ['zip', 'sqlite', 'json'],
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
    final books = ext == 'json'
        ? importRecoveredJson(utf8.decode(bytes))
        : await importOldAppBackup(bytes, await loadSqlite(), isZip: ext == 'zip');
    final added = await library.addAll(books);
    final skipped = books.length - added;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(skipped > 0 ? t.importDoneSkipped(added, skipped) : t.importDone(added)),
      ));
  } on ImportException catch (e) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(e.message)));
  } catch (e) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(t.importFailed('$e'))));
  }
}
