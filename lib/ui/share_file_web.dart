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
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

import 'package:web/web.dart';

/// Se il browser ha una finestra «Condividi» che accetta un file di tipo
/// [mimeType]: di solito sì sui telefoni, non sempre sui computer. Dove manca
/// c'è solo «Salva».
bool canShareFile(String name, String mimeType) {
  try {
    if (!(window.navigator as JSObject).has('canShare')) return false;
    final file = File([Uint8List(1).toJS].toJS, name, FilePropertyBag(type: mimeType));
    return window.navigator.canShare(ShareData(files: [file].toJS));
  } catch (_) {
    return false;
  }
}
