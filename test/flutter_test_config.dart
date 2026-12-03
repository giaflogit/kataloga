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

import 'dart:async';

import 'package:sembast/sembast.dart';

/// Vale per tutte le prove della cartella test/.
///
/// Il database (sembast) ogni pochi millesimi di secondo di tempo vero si
/// ferma un attimo per lasciare respirare l'interfaccia. Nelle prove delle
/// schermate il tempo è finto: quella pausa arriva solo su un computer lento
/// (come quelli di GitHub) e lascia un salvataggio a metà, così una prova
/// passa o fallisce a caso. Nelle prove la pausa non serve: la si spegne.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  disableSembastCooperator();
  await testMain();
}
