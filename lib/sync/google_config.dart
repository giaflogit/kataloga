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

/// Identificativo del client OAuth "Applicazione web" di Katáloga nel
/// progetto Google Cloud del manutentore. Non è un segreto: chiunque lo vede
/// nella pagina web. Serve sia al web sia ad Android (come `serverClientId`);
/// su Android Google riconosce l'app anche da nome del pacchetto e impronta
/// SHA-1 della chiave di firma, registrati nello stesso progetto.
///
/// Si può sostituire in fase di build con
/// `--dart-define=KATALOGA_GOOGLE_CLIENT_ID=...` (per esempio in un fork).
const googleClientId = String.fromEnvironment(
  'KATALOGA_GOOGLE_CLIENT_ID',
  defaultValue: '488134521600-kjugoveo689er1bs77bj6m282oihkj17.apps.googleusercontent.com',
);
