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
import 'privacy.dart';

/// Prima di una ricerca online: torna vero se la ricerca è accesa. La prima
/// volta (nessuna scelta salvata) chiede il consenso con una domanda in cui
/// dire di sì o di no è ugualmente facile, e salva la risposta. Se l'utente ha
/// già detto di no non chiede più: si accende da ⋮ › Privacy. Chiudendo la
/// domanda senza scegliere non si salva niente e la ricerca non parte.
Future<bool> askOnlineLookup(BuildContext context, Library library) async {
  if (onlineLookup.value) return true;
  if (onlineLookupAsked.value) return false;
  final t = context.l10n;
  final yes = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      icon: const Icon(Icons.travel_explore),
      title: Text(t.consentTitle),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LinkedText(t.consentText),
              const SizedBox(height: 4),
              TextButton.icon(
                onPressed: () => showPrivacy(context, library),
                icon: const Icon(Icons.privacy_tip_outlined),
                label: Text(t.consentDetails),
              ),
              const SizedBox(height: 8),
              // Detto in modo esplicito, subito sopra i pulsanti: premere
              // «Attiva» vale come consenso (art. 4.11 e 7 GDPR).
              Text(
                t.consentNotice(t.consentYes),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
      // Le due risposte hanno lo stesso aspetto: nessuna è già scelta.
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t.consentNo)),
        TextButton(onPressed: () => Navigator.pop(context, true), child: Text(t.consentYes)),
      ],
    ),
  );
  if (yes == null) return false;
  // Nel frattempo l'utente può aver usato l'interruttore nell'informativa:
  // vale l'ultima scelta, cioè questa risposta.
  await library.setOnlineLookup(yes, via: 'dialog');
  return yes;
}
