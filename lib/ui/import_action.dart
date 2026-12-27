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
import '../import/book_list.dart';
import '../import/handylib_importer.dart';
import '../import/old_app_importer.dart';
import '../import/sqlite_loader.dart';
import '../import/table_file.dart';
import '../l10n/l10n.dart';
import 'book_list_page.dart';
import 'feedback.dart';
import 'shelf_photo.dart';

/// Da dove arrivano i libri da importare.
enum _ImportFrom { file, pasted, photo }

/// ⋮ › Importa libri: spiega che cosa si può importare e chiede da dove.
Future<void> importBooks(BuildContext context, Library library) async {
  final from = await showDialog<_ImportFrom>(
    context: context,
    builder: (context) {
      final t = context.l10n;
      final scheme = Theme.of(context).colorScheme;
      Widget choice(_ImportFrom value, IconData icon, String title, String text) => ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
        titleAlignment: ListTileTitleAlignment.titleHeight,
        leading: Icon(icon, color: scheme.primary),
        title: Text(title),
        subtitle: Text(text),
        onTap: () => Navigator.pop(context, value),
      );
      return AlertDialog(
        title: Text(t.importFromOtherApp),
        contentPadding: const EdgeInsets.fromLTRB(0, 16, 0, 0),
        content: SizedBox(
          width: 520,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(padding: const EdgeInsets.fromLTRB(24, 0, 24, 8), child: Text(t.importIntro)),
                choice(_ImportFrom.file, Icons.upload_file, t.importFileTitle, t.importFileFormats),
                choice(_ImportFrom.pasted, Icons.content_paste, t.importPasteTitle, t.importPasteText),
                choice(_ImportFrom.photo, Icons.photo_camera_outlined, t.importPhotoTitle, t.importPhotoText),
              ],
            ),
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(t.cancel))],
      );
    },
  );
  if (from == null || !context.mounted) return;
  switch (from) {
    case _ImportFrom.file:
      await importBackup(context, library);
    case _ImportFrom.pasted:
      final list = await pasteBookList(context);
      if (list != null && context.mounted) await openBookList(context, library, list);
    case _ImportFrom.photo:
      await openShelfPhoto(context, library);
  }
}

/// Apre l'elenco da controllare: se dice il posto dei libri sui ripiani è
/// quello di una foto, altrimenti sono libri da aggiungere.
Future<void> openBookList(BuildContext context, Library library, BookList list) => list.hasShelves
    ? reviewShelfPhoto(context, library, list, addMissing: true)
    : reviewBookList(context, library, list);

/// Fa scegliere un file con un elenco di libri e lo legge; null se si rinuncia
/// o se non si può leggere (e allora un messaggio dice perché).
Future<BookList?> pickBookList(BuildContext context) async {
  final files = await FilePicker.pickFiles(
    dialogTitle: context.l10n.importChoose,
    type: FileType.custom,
    allowedExtensions: tableExtensions,
  );
  if (files.isEmpty || !context.mounted) return null;
  try {
    final bytes = await files.first.readAsBytes();
    return readBookList(readTables(bytes));
  } on ImportException catch (e) {
    if (context.mounted) _cannotRead(context, e);
  } catch (e) {
    if (context.mounted) _say(context, context.l10n.importFailed('$e'));
  }
  return null;
}

/// Fa incollare un elenco di libri come testo; null se si rinuncia.
Future<BookList?> pasteBookList(BuildContext context) =>
    showDialog<BookList>(context: context, builder: (_) => const _PasteDialog());

class _PasteDialog extends StatefulWidget {
  const _PasteDialog();

  @override
  State<_PasteDialog> createState() => _PasteDialogState();
}

class _PasteDialogState extends State<_PasteDialog> {
  final _text = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _read() {
    try {
      Navigator.pop(context, readBookList([parsePastedTable(_text.text)]));
    } on ImportException catch (e) {
      setState(() => _error = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return AlertDialog(
      title: Text(t.importPasteTitle),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(t.importPasteText),
              const SizedBox(height: 16),
              TextField(
                controller: _text,
                autofocus: true,
                minLines: 6,
                maxLines: 10,
                keyboardType: TextInputType.multiline,
                decoration: InputDecoration(
                  labelText: t.importPasteHint,
                  alignLabelWithHint: true,
                  errorText: _error,
                  errorMaxLines: 4,
                ),
                onChanged: (_) => _error == null ? null : setState(() => _error = null),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(t.cancel)),
        FilledButton(onPressed: _read, child: Text(t.importContinue)),
      ],
    );
  }
}

void _say(BuildContext context, String text) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(text)));

/// Un file che Katáloga non sa leggere: con un tocco lo si può segnalare.
void _cannotRead(BuildContext context, ImportException e) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(
    SnackBar(
      content: Text(e.message),
      persist: false,
      duration: const Duration(seconds: 10),
      action: SnackBarAction(
        label: context.l10n.feedbackReport,
        onPressed: () {
          if (context.mounted) openFeedback(context, kind: FeedbackKind.import);
        },
      ),
    ),
  );

/// Chiede un file da importare: un elenco di libri o il backup di un'altra app.
Future<void> importBackup(BuildContext context, Library library) async {
  final messenger = ScaffoldMessenger.of(context);
  final t = context.l10n;
  final files = await FilePicker.pickFiles(
    dialogTitle: t.importChoose,
    type: FileType.custom,
    allowedExtensions: ['zip', 'sqlite', 'json', ...tableExtensions],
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
    final List<ImportedItem> books;
    if (tableExtensions.contains(ext)) {
      final tables = readTables(bytes);
      if (tables.length == 1 && tables.first.isNotEmpty && isHandyLibHeader(tables.first.first)) {
        books = importHandyLibCsv(decodeCsvBytes(bytes));
        // Per HandyLib si spiega prima come verranno trattati i dati.
        messenger.hideCurrentSnackBar();
        if (!context.mounted || !await _confirmHandyLib(context, books.length)) return;
      } else {
        final list = readBookList(tables);
        messenger.hideCurrentSnackBar();
        if (context.mounted) await openBookList(context, library, list);
        return;
      }
    } else {
      books = ext == 'json'
          ? importLibraryJson(utf8.decode(bytes))
          : await importOldAppBackup(bytes, await loadSqlite(), isZip: ext == 'zip');
    }
    final added = await library.addAll(books);
    final skipped = books.length - added;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(skipped > 0 ? t.importDoneSkipped(added, skipped) : t.importDone(added)),
      ));
  } on ImportException catch (e) {
    messenger.hideCurrentSnackBar();
    if (context.mounted) _cannotRead(context, e);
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
