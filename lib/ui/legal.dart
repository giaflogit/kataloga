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
import 'language.dart';
import 'linked_text.dart';

/// Versione delle note legali. Se il testo cambia nella sostanza, si aumenta
/// e l'app le mostra di nuovo a tutti, da accettare.
const legalNotesVersion = 1;

/// Le note legali: nessuna garanzia e limitazione di responsabilità.
/// I testi sono nei file delle traduzioni (lib/l10n); lo stesso testo, in
/// italiano e in inglese, è in DISCLAIMER.md.
class LegalNotesText extends StatelessWidget {
  const LegalNotesText({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final text = Theme.of(context).textTheme;
    Widget heading(String s) => Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 4),
      child: Text(s, style: text.titleSmall),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        LinkedText(t.legalIntro),
        heading(t.legalNoWarrantyTitle),
        LinkedText(t.legalNoWarranty),
        heading(t.legalDataTitle),
        LinkedText(t.legalData),
        heading(t.legalDriveTitle),
        LinkedText(t.legalDrive),
        heading(t.legalOthersTitle),
        LinkedText(t.legalOthers),
        heading(t.legalLiabilityTitle),
        LinkedText(t.legalLiability),
        heading(t.legalLicenseTitle),
        LinkedText(t.legalLicense),
        heading(t.legalContactTitle),
        LinkedText(t.legalContact),
      ],
    );
  }
}

Widget _dialog(BuildContext context, {required String title, Widget? trailing, required List<Widget> actions}) =>
    AlertDialog(
      title: trailing == null
          ? Text(title)
          : Row(
              children: [
                Expanded(child: Text(title)),
                trailing,
              ],
            ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        // Il testo si può selezionare, ad esempio per copiare l'indirizzo email,
        // e i link si aprono con un tocco.
        child: const SingleChildScrollView(child: SelectionArea(child: LegalNotesText())),
      ),
      actions: actions,
    );

/// Le note legali, dal menu ⋮ › Note legali.
Future<void> showLegalNotes(BuildContext context) => showDialog<void>(
  context: context,
  builder: (context) => _dialog(
    context,
    title: context.l10n.legalNotes,
    actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(context.l10n.close))],
  ),
);

/// Al primo avvio (e quando le note cambiano) si chiede di leggerle e
/// accettarle: la finestra non si chiude in altro modo.
Future<void> askToAcceptLegalNotes(BuildContext context, Library library) async {
  if (library.legalNotesAccepted >= legalNotesVersion) return;
  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (context) => PopScope(
      canPop: false,
      child: _dialog(
        context,
        title: context.l10n.legalFirstTitle,
        // Chi non legge l'italiano (o l'inglese) cambia lingua già da qui.
        trailing: LanguageFlags(library: library),
        actions: [
          FilledButton(
            onPressed: () async {
              await library.acceptLegalNotes(legalNotesVersion);
              if (context.mounted) Navigator.pop(context);
            },
            child: Text(context.l10n.legalAccept),
          ),
        ],
      ),
    ),
  );
}
