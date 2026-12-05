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

/// Un testo con le parti tra due asterischi (**così**) in grassetto.
@visibleForTesting
Widget withBold(String text) {
  final parts = text.split('**');
  return Text.rich(TextSpan(children: [
    for (var i = 0; i < parts.length; i++)
      if (parts[i].isNotEmpty)
        TextSpan(text: parts[i], style: i.isOdd ? const TextStyle(fontWeight: FontWeight.bold) : null),
  ]));
}

/// L'informativa privacy, in breve. La versione completa è in PRIVACY.md.
Future<void> showPrivacy(BuildContext context) {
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
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(t.privacyIntro),
              heading('Google Drive'),
              Text(t.privacyDrive),
              heading(t.privacyIsbnTitle),
              Text(t.privacyIsbn),
              heading(t.privacyBridgeTitle),
              withBold(t.privacyBridge),
              heading(t.privacyCameraTitle),
              Text(t.privacyCamera),
              heading(t.privacyHostingTitle),
              Text(t.privacyHosting),
              heading(t.privacyRightsTitle),
              Text(t.privacyRights),
            ],
          ),
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(t.close))],
    ),
  );
}
