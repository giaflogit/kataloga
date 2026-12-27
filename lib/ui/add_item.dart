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
import '../lookup/isbn.dart';
import '../lookup/online_lookup.dart';
import '../models/item.dart';
import 'item_form.dart';
import 'item_status.dart';
import 'privacy.dart';
import 'scan_code.dart';
import 'scan_page.dart';

/// Come aggiungere un volume.
enum AddMode { scan, isbn, manual, gun }

/// Chiede come aggiungere un volume: leggendo il codice a barre, scrivendo
/// l'ISBN o compilando a mano.
Future<AddMode?> pickAddMode(BuildContext context, Library library) {
  return showModalBottomSheet<AddMode>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) {
      final t = context.l10n;
      final text = Theme.of(context).textTheme;
      final scheme = Theme.of(context).colorScheme;
      // Finché l'utente non ha scelto, la domanda arriva alla prima ricerca:
      // qui si descrive la ricerca normale.
      final online = onlineLookup.value || !onlineLookupAsked.value;
      return SafeArea(
        child: SingleChildScrollView(
          child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(t.addBookOrMagazine, style: text.titleMedium),
            ),
            ListTile(
              leading: Icon(Icons.barcode_reader, color: scheme.primary),
              title: Text(t.scanBarcode),
              subtitle: Text(online ? t.scanBarcodeSubtitle : t.scanBarcodeSubtitleOff),
              onTap: () => Navigator.pop(context, AddMode.scan),
            ),
            ListTile(
              leading: Icon(Icons.dialpad, color: scheme.primary),
              title: Text(t.typeIsbn),
              subtitle: Text(t.typeIsbnSubtitle),
              onTap: () => Navigator.pop(context, AddMode.isbn),
            ),
            ListTile(
              leading: Icon(Icons.bolt, color: scheme.primary),
              title: Text(t.gunTitle),
              subtitle: Text(t.gunSubtitle),
              onTap: () => Navigator.pop(context, AddMode.gun),
            ),
            ListTile(
              leading: Icon(Icons.edit_outlined, color: scheme.primary),
              title: Text(t.fillByHand),
              onTap: () => Navigator.pop(context, AddMode.manual),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 4, 24, 12),
              child: Text.rich(
                TextSpan(children: [
                  TextSpan(text: '${online ? t.addPrivacyNote : t.addPrivacyNoteOff} '),
                  WidgetSpan(
                    alignment: PlaceholderAlignment.baseline,
                    baseline: TextBaseline.alphabetic,
                    child: InkWell(
                      onTap: () => showPrivacy(context, library),
                      child: Text(
                        t.privacy,
                        style: text.bodySmall?.copyWith(
                            color: scheme.primary, decoration: TextDecoration.underline),
                      ),
                    ),
                  ),
                ]),
                style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ),
          ],
          ),
        ),
      );
    },
  );
}

/// Aggiunge un volume nel modo scelto. Restituisce il volume salvato, o
/// null se l'utente ci ripensa. Con [like] un volume letto con la fotocamera
/// parte con lo stesso stato di quello (vedi [draftFromCode]).
Future<Item?> addItem(BuildContext context, Library library, AddMode mode, {Item? like}) async {
  switch (mode) {
    case AddMode.gun:
      // Salva da sola un libro dopo l'altro: non c'è un volume da mostrare.
      await openScanAndKeepGoing(context, library);
      return null;
    case AddMode.manual:
      return editItem(context, library, null);
    case AddMode.isbn:
      return editItem(context, library, null, focusIsbn: true);
    case AddMode.scan:
      final code = await scanBookCode(context);
      if (code == null || !context.mounted) return null;
      return editItem(context, library, null,
          draft: draftFromCode(library, code, like: like), search: code is IsbnCode);
  }
}

/// Il volume da completare a partire dal codice letto. Per un libro c'è
/// solo l'ISBN (il resto arriva dai cataloghi); per una rivista si
/// riprendono testata, editore e lingua da un numero già in biblioteca.
/// Con [like] (il volume letto prima, con «Leggi un altro») il nuovo
/// prende lo stesso stato con i suoi dettagli: così una pila di libri
/// presi in biblioteca, ceduti o desiderati si cataloga di seguito.
Item draftFromCode(Library library, BookCode code, {Item? like}) {
  final draft = _draft(library, code);
  if (like != null && like.status != ItemStatus.have) applyStatus(draft, like.status, statusDetailsOf(like));
  return draft;
}

Item _draft(Library library, BookCode code) {
  switch (code) {
    case IsbnCode(:final isbn):
      return Item(title: '', isbn: isbn);
    case IssnCode(:final issn):
      final known = library.items.where((i) => i.isMagazine && i.issn == issn).firstOrNull;
      return Item(
        kind: ItemKind.magazine,
        title: known?.title ?? '',
        issn: issn,
        publisher: known?.publisher,
        language: known?.language,
        format: known?.format,
        genre: known?.genre,
      );
  }
}
