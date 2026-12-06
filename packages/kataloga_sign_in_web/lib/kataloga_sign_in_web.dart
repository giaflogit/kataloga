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

/// L'accesso a Google del sito, uguale a google_sign_in_web tranne che in una
/// cosa: lo script di Google (accounts.google.com/gsi/client) si scarica solo
/// quando serve, cioè quando si usa la sincronizzazione con Google Drive.
///
/// google_sign_in_web lo scarica appena si apre il sito, così Google vedrebbe
/// l'indirizzo IP di chiunque apra Katáloga, anche di chi non usa il Drive.
///
/// Google sign-in for the website, identical to google_sign_in_web except that
/// Google's script is downloaded only when Drive sync is actually used.
library;

import 'dart:async';

import 'package:flutter_web_plugins/flutter_web_plugins.dart';
import 'package:google_identity_services_web/loader.dart' as gis;
import 'package:google_sign_in_platform_interface/google_sign_in_platform_interface.dart';
import 'package:google_sign_in_web/google_sign_in_web.dart';

class KatalogaSignInWeb extends GoogleSignInPlugin {
  // debugOverrideLoader: il plugin originale non scarica lo script nel
  // costruttore; lo scarica init() qui sotto.
  // ignore: invalid_use_of_visible_for_testing_member
  KatalogaSignInWeb() : super(debugOverrideLoader: true);

  /// Quanto si aspetta lo script di Google prima di arrendersi.
  static const loadTimeout = Duration(seconds: 30);

  static void registerWith(Registrar registrar) {
    GoogleSignInPlatform.instance = KatalogaSignInWeb();
  }

  Future<void>? _sdk;

  @override
  Future<void> init(InitParameters params) async {
    try {
      await (_sdk ??= gis.loadWebSdk().timeout(loadTimeout));
    } catch (_) {
      // Si riproverà alla prossima richiesta.
      _sdk = null;
      rethrow;
    }
    return super.init(params);
  }
}
