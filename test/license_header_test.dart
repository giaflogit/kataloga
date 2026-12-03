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

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Ogni file sorgente comincia con il copyright e l'avviso della licenza GPLv3.
void main() {
  test('ogni file .dart ha l\'intestazione con copyright e licenza', () {
    final missing = [
      for (final dir in ['lib', 'test'])
        for (final f in Directory(dir).listSync(recursive: true).whereType<File>())
          if (f.path.endsWith('.dart') &&
              !f
                  .readAsLinesSync()
                  .take(3)
                  .join('\n')
                  .contains('Copyright (C) 2026 Gianmarco Florio\n// SPDX-License-Identifier: GPL-3.0-or-later'))
            f.path,
    ];
    expect(missing, isEmpty, reason: 'Manca l\'intestazione: copiala da lib/main.dart');
  });
}
