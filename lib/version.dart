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

import 'l10n/l10n.dart';

/// Versione dell'app, passata dalla build (`--dart-define=KATALOGA_VERSION=...`).
const appVersion = String.fromEnvironment('KATALOGA_VERSION', defaultValue: 'sviluppo');

/// Canale: "prova" per le versioni di prova, vuoto per quelle ufficiali.
const appChannel = String.fromEnvironment('KATALOGA_CHANNEL');

String get appVersionLabel => appChannel.isEmpty ? appVersion : '$appVersion ($appChannel)';

/// La versione da mostrare nell'app, nella sua lingua: "0.2.40 (prova)" /
/// "0.2.40 (test)".
String appVersionLabelIn(AppLocalizations t) {
  final version = appVersion == 'sviluppo' ? t.versionDevelopment : appVersion;
  return switch (appChannel) {
    '' => version,
    'prova' => '$version (${t.versionTestChannel})',
    final other => '$version ($other)',
  };
}
