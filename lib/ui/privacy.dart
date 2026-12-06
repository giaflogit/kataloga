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
import '../lookup/online_lookup.dart';
import 'linked_text.dart';

/// L'informativa privacy (⋮ › Privacy), con in cima l'interruttore della
/// ricerca online nei cataloghi.
Future<void> showPrivacy(BuildContext context, Library library) {
  final t = context.l10n;
  final text = Theme.of(context).textTheme;
  Widget heading(String s) => Padding(
    padding: const EdgeInsets.only(top: 14, bottom: 4),
    child: Text(s, style: text.titleSmall),
  );
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(t.privacy),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        // Come nelle note legali: il testo si può selezionare e copiare, e i
        // link si aprono con un tocco.
        child: SingleChildScrollView(
          child: SelectionArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(t.privacyOpening, style: text.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                ),
                Padding(padding: const EdgeInsets.only(bottom: 12), child: LinkedText(t.privacyCommitment)),
                // Il modo pratico di opporsi alla ricerca online: spegnerla.
                Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ValueListenableBuilder<bool>(
                    valueListenable: onlineLookup,
                    builder: (context, on, _) => SwitchListTile(
                      title: Text(t.onlineLookupSwitch),
                      subtitle: Text(on ? t.onlineLookupOnHint : t.onlineLookupOffHint),
                      value: on,
                      onChanged: library.setOnlineLookup,
                    ),
                  ),
                ),
                LinkedText(t.privacyIntro),
                heading('Google Drive'),
                LinkedText(t.privacyDrive),
                heading(t.privacyIsbnTitle),
                LinkedText(t.privacyIsbn),
                heading(t.privacyCatalogDataTitle),
                LinkedText(t.privacyCatalogData),
                heading(t.privacyCatalogUseTitle),
                LinkedText(t.privacyCatalogUse),
                heading(t.privacyBridgeTitle),
                LinkedText(t.privacyBridge),
                heading(t.privacyCameraTitle),
                LinkedText(t.privacyCamera),
                heading(t.privacyHostingTitle),
                LinkedText(t.privacyHosting),
                heading(t.privacyStorageTitle),
                LinkedText(t.privacyStorage),
                heading(t.privacySecurityTitle),
                LinkedText(t.privacySecurity),
                heading(t.privacyRightsTitle),
                LinkedText(t.privacyRights),
              ],
            ),
          ),
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(t.close))],
    ),
  );
}
