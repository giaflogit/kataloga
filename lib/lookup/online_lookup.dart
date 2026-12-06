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

import 'package:flutter/foundation.dart';

/// L'interruttore «Ricerca online nei cataloghi», in ⋮ › Privacy. È spento
/// finché l'utente non dà il consenso (art. 6.1.a GDPR): la prima volta che
/// servirebbe una ricerca, Katáloga glielo chiede (vedi askOnlineLookup in
/// lib/ui/online_consent.dart), e lo si può accendere o spegnere in ogni
/// momento da ⋮ › Privacy. Da spento, Katáloga non manda nessuna richiesta né
/// al proxy né ai cataloghi: il codice a barre riempie solo l'ISBN e il resto
/// si scrive a mano.
///
/// Vale su questo dispositivo: lo salva [Library.setOnlineLookup] e lo
/// rispetta ogni ricerca ([BookLookup.lookup]).
final onlineLookup = ValueNotifier<bool>(false);

/// Vero se l'utente ha già scelto (sì o no) sulla ricerca online: allora
/// Katáloga non lo chiede più, e si cambia idea da ⋮ › Privacy.
final onlineLookupAsked = ValueNotifier<bool>(false);

/// La versione dell'informativa privacy, cioè la data di «Ultimo
/// aggiornamento» in PRIVACY.md. Si salva con ogni scelta sulla ricerca online,
/// per poter dimostrare a quale testo si riferisce il consenso (art. 7.1 GDPR):
/// va aggiornata a ogni modifica dell'informativa.
const privacyNoticeVersion = '2026-12-06';

/// Una scelta sulla ricerca online: sì o no, quando, con quale informativa e
/// quale versione dell'app, e da dove (la domanda alla prima ricerca o
/// l'interruttore). Resta solo sul dispositivo: non va nei backup, nel Drive
/// né a nessun altro.
@immutable
class OnlineLookupConsent {
  const OnlineLookupConsent({
    required this.granted,
    required this.at,
    required this.notice,
    required this.app,
    required this.via,
  });

  final bool granted;
  final DateTime at;
  final String notice;
  final String app;

  /// 'dialog' (la domanda alla prima ricerca) o 'switch' (⋮ › Privacy).
  final String via;

  String encode() => jsonEncode({
        'granted': granted,
        'at': at.toUtc().toIso8601String(),
        'notice': notice,
        'app': app,
        'via': via,
      });

  /// La scelta salvata, o null se non c'è (o non si legge: si richiede).
  static OnlineLookupConsent? decode(String? stored) {
    if (stored == null) return null;
    try {
      final m = jsonDecode(stored) as Map<String, dynamic>;
      return OnlineLookupConsent(
        granted: m['granted'] as bool,
        at: DateTime.parse(m['at'] as String),
        notice: m['notice'] as String,
        app: m['app'] as String,
        via: m['via'] as String,
      );
    } catch (_) {
      return null;
    }
  }
}
