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
import 'package:google_sign_in/google_sign_in.dart';

import '../data/library.dart';
import '../l10n/l10n.dart';
import 'cloud_store.dart';
import 'google_config.dart';

/// Il permesso per Google Drive: solo i file creati da Katáloga.
const driveFileScope = 'https://www.googleapis.com/auth/drive.file';

/// Accesso a Google Drive con l'account Google dell'utente.
///
/// Su Android, dopo il primo consenso, il token si rinnova da solo. Nel
/// browser Google lo dà solo dopo un tocco dell'utente e vale un'ora: lo si
/// tiene da parte (anche se si ricarica la pagina) finché vale.
class GoogleDriveAuth {
  GoogleDriveAuth(this._library);

  final Library _library;

  static const _tokenKey = 'googleToken';
  static const _tokenLife = Duration(minutes: 50);

  bool get configured => googleClientId.isNotEmpty;

  /// Nel browser serve un tocco dell'utente per avere un token nuovo.
  bool get needsUserGesture => kIsWeb;

  Future<void>? _init;
  String? _token;
  DateTime? _tokenTime;

  Future<void> _initialize() => _init ??= GoogleSignIn.instance
      .initialize(
        clientId: kIsWeb ? googleClientId : null,
        serverClientId: kIsWeb ? null : googleClientId,
      )
      .catchError((Object e) {
        // Per esempio senza rete: si riproverà alla prossima richiesta.
        _init = null;
        throw e;
      });

  /// Sul sito, prepara l'accesso a Google in anticipo, così la finestra di
  /// Google si apre subito al tocco. Lo script di Google si scarica solo da
  /// qui o alla prima richiesta di un token: chi non usa la sincronizzazione
  /// non contatta mai Google (vedi packages/kataloga_sign_in_web).
  void warmUp() {
    if (!kIsWeb || !configured) return;
    _initialize().ignore();
  }

  /// True se c'è un token valido senza chiedere nulla all'utente (nel browser).
  Future<bool> hasFreshToken() async {
    await _loadSaved();
    return _fresh;
  }

  bool get _fresh => _token != null && _tokenTime != null && DateTime.now().difference(_tokenTime!) < _tokenLife;

  Future<void> _loadSaved() async {
    if (_token != null || !kIsWeb) return;
    final saved = await _library.syncValue(_tokenKey);
    if (saved == null) return;
    try {
      final m = jsonDecode(saved) as Map;
      _token = m['t'] as String?;
      _tokenTime = DateTime.tryParse(m['at'] as String? ?? '');
    } catch (_) {}
  }

  /// Un token per Google Drive. Con [interactive] può mostrare la finestra di
  /// Google (scelta dell'account e consenso); senza, se servirebbe, lancia
  /// [SyncException] con `needsSignIn`.
  Future<String> token({bool interactive = false}) async {
    if (!configured) throw SyncException(tr.authNotActive);
    await _loadSaved();
    if (_fresh) return _token!;
    await _initialize();
    final client = GoogleSignIn.instance.authorizationClient;
    GoogleSignInClientAuthorization? auth;
    try {
      auth = await client.authorizationForScopes([driveFileScope]);
      if (auth == null && interactive) auth = await client.authorizeScopes([driveFileScope]);
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw SyncException(tr.authCancelled, needsSignIn: true);
      }
      throw SyncException(tr.authFailed(e.description ?? e.code.name), needsSignIn: true);
    }
    if (auth == null) throw SyncException(tr.authTapToSync, needsSignIn: true);
    _token = auth.accessToken;
    _tokenTime = DateTime.now();
    if (kIsWeb) {
      await _library.setSyncValue(_tokenKey, jsonEncode({'t': _token, 'at': _tokenTime!.toIso8601String()}));
    }
    return _token!;
  }

  /// Google ha rifiutato [token]: non lo si usa più.
  Future<void> forget(String token) async {
    if (_token == token) {
      _token = null;
      await _library.setSyncValue(_tokenKey, null);
    }
    try {
      await _initialize();
      await GoogleSignIn.instance.authorizationClient.clearAuthorizationToken(accessToken: token);
    } catch (_) {}
  }

  /// Scollega l'account: toglie il permesso dato a Katáloga.
  Future<void> disconnect() async {
    final token = _token;
    _token = null;
    await _library.setSyncValue(_tokenKey, null);
    if (!configured) return;
    try {
      await _initialize();
      if (token != null) await GoogleSignIn.instance.authorizationClient.clearAuthorizationToken(accessToken: token);
      await GoogleSignIn.instance.disconnect();
    } catch (_) {
      // Su alcuni dispositivi non c'è un account "collegato" da scollegare: va bene così.
    }
  }
}
