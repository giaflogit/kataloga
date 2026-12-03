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

import 'dart:js_interop';

@JS('navigator.storage.persist')
external JSPromise<JSBoolean>? _persist();

/// Chiede al browser di non cancellare mai da solo i dati di Katáloga
/// (senza questa richiesta un browser con poco spazio potrebbe liberarlo).
Future<bool> requestPersistentStorage() async {
  try {
    final promise = _persist();
    if (promise == null) return false;
    return (await promise.toDart).toDart;
  } catch (_) {
    return false;
  }
}
