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

import 'package:flutter/foundation.dart';

/// L'interruttore «Ricerca online nei cataloghi», in ⋮ › Privacy. Da spento,
/// Katáloga non manda nessuna richiesta né al proxy né ai cataloghi: il codice
/// a barre riempie solo l'ISBN e il resto si scrive a mano. È il modo pratico
/// di opporsi al trattamento dei dati della ricerca (art. 21 GDPR).
///
/// Vale su questo dispositivo: lo salva [Library.setOnlineLookup] e lo
/// rispetta ogni ricerca ([BookLookup.lookup]).
final onlineLookup = ValueNotifier<bool>(true);
