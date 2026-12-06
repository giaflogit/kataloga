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

import 'package:flutter/widgets.dart';

import '../data/library.dart';
import '../l10n/l10n.dart';
import 'cloud_store.dart';
import 'google_auth.dart';
import 'google_drive_store.dart';
import 'merge.dart';
import 'sync_engine.dart';

enum SyncStatus {
  /// Sincronizzazione non attiva.
  off,

  /// Tutto allineato (o in attesa della prossima volta).
  idle,

  syncing,

  /// Serve un tocco dell'utente (nel browser Google lo chiede ogni ora).
  needsTap,

  /// Senza connessione: si riprova da soli.
  offline,

  /// Qualcosa non va: c'è un messaggio per l'utente.
  error,
}

/// Tiene la biblioteca sincronizzata con Google Drive mentre l'app è
/// aperta: all'avvio, poco dopo ogni modifica, quando si torna nell'app e
/// ogni qualche minuto. Tutto in sottofondo; l'utente vede solo l'icona.
class SyncController extends ChangeNotifier with WidgetsBindingObserver {
  SyncController(this.library, {CloudStore? store, GoogleDriveAuth? auth}) {
    this.auth = auth ?? GoogleDriveAuth(library);
    this.store = store ?? GoogleDriveStore(accessToken: this.auth.token, onTokenRejected: this.auth.forget);
    engine = SyncEngine(library, this.store);
  }

  final Library library;
  late final GoogleDriveAuth auth;
  late final CloudStore store;
  late final SyncEngine engine;

  /// Attesa dopo una modifica prima di sincronizzare, per raccoglierne più d'una.
  static const debounce = Duration(seconds: 10);
  static const _period = Duration(minutes: 5);

  bool _enabled = false;
  String? _account;
  DateTime? _lastSync;
  SyncStatus _status = SyncStatus.off;
  String? _message, _progress;
  int? _massDelete;
  bool _pending = false, _running = false, _again = false, _started = false;
  DateTime? _seenChange;
  Timer? _debounceTimer, _periodic;

  bool get enabled => _enabled;
  bool get available => auth.configured;
  String? get account => _account;
  DateTime? get lastSync => _lastSync;
  SyncStatus get status => _status;

  /// Ultimo messaggio di errore o di avviso, se c'è.
  String? get message => _message;

  /// Cosa sta facendo la sincronizzazione in corso (es. copertine caricate).
  String? get progress => _status == SyncStatus.syncing ? _progress : null;

  /// Volumi che il cloud eliminerebbe da qui: serve una scelta dell'utente.
  int? get pendingMassDelete => _massDelete;

  /// Ci sono modifiche di questo dispositivo non ancora nel cloud.
  bool get hasPendingChanges => _pending;

  /// Da chiamare una volta all'avvio dell'app.
  Future<void> start() async {
    if (_started) return;
    _started = true;
    _enabled = await library.syncValue('enabled') == '1';
    _account = await library.syncValue('account');
    _lastSync = DateTime.tryParse(await library.syncValue('lastSync') ?? '');
    _seenChange = library.lastChange;
    library.addListener(_onLibraryChanged);
    WidgetsBinding.instance.addObserver(this);
    if (_enabled) {
      auth.warmUp();
      _status = SyncStatus.idle;
      _periodic = Timer.periodic(_period, (_) => syncNow());
      unawaited(syncNow());
    }
    notifyListeners();
  }

  @override
  void dispose() {
    library.removeListener(_onLibraryChanged);
    WidgetsBinding.instance.removeObserver(this);
    _debounceTimer?.cancel();
    _periodic?.cancel();
    super.dispose();
  }

  void _onLibraryChanged() {
    final change = library.lastChange;
    if (change == null || change == _seenChange) return;
    _seenChange = change;
    if (!_enabled) return;
    _pending = true;
    _debounceTimer?.cancel();
    _debounceTimer = Timer(debounce, syncNow);
    notifyListeners();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_enabled) return;
    switch (state) {
      case AppLifecycleState.resumed:
        if (_lastSync == null || DateTime.now().difference(_lastSync!) > const Duration(minutes: 1)) syncNow();
      case AppLifecycleState.paused || AppLifecycleState.hidden:
        // Prima che il sistema metta l'app da parte, si manda quello che c'è.
        if (_pending) syncNow();
      default:
    }
  }

  /// Collega Google Drive (con la finestra di Google) e fa la prima
  /// sincronizzazione. [chooseFirst] decide se nel Drive c'è già una
  /// biblioteca e anche qui ci sono dei libri.
  Future<SyncResult?> connect({required FirstSyncChooser chooseFirst}) async {
    _message = null;
    _status = SyncStatus.syncing;
    notifyListeners();
    try {
      await auth.token(interactive: true);
      if (store is GoogleDriveStore) (store as GoogleDriveStore).forgetFiles();
      _account = await store.accountLabel();
    } catch (e) {
      _status = _enabled ? SyncStatus.needsTap : SyncStatus.off;
      _message = e is SyncException ? e.message : tr.syncConnectFailed('$e');
      notifyListeners();
      return null;
    }
    await engine.reset();
    _enabled = true;
    await library.setSyncValue('enabled', '1');
    await library.setSyncValue('account', _account);
    _periodic ??= Timer.periodic(_period, (_) => syncNow());
    final result = await syncNow(interactive: true, chooseFirst: chooseFirst);
    if (result != null && result.cancelled) {
      await disconnect();
      _message = null;
      notifyListeners();
    }
    return result;
  }

  /// Smette di sincronizzare. I dati restano qui e nel Drive.
  Future<void> disconnect() async {
    _enabled = false;
    _debounceTimer?.cancel();
    _periodic?.cancel();
    _periodic = null;
    _status = SyncStatus.off;
    _account = null;
    _message = null;
    _massDelete = null;
    _pending = false;
    await engine.reset();
    await library.setSyncValue('enabled', null);
    await library.setSyncValue('account', null);
    await auth.disconnect();
    notifyListeners();
  }

  /// Dopo un avviso di eliminazione in massa: [keepLocal] rimette nel cloud
  /// i volumi di questo dispositivo (unendoli a quelli che ci sono),
  /// altrimenti si eliminano anche qui.
  Future<SyncResult?> resolveMassDelete({required bool keepLocal}) async {
    _massDelete = null;
    if (keepLocal) {
      await engine.reset();
      return syncNow(interactive: true, chooseFirst: (_) async => FirstSyncChoice.merge);
    }
    return syncNow(interactive: true, allowMassDelete: true);
  }

  /// Sincronizza adesso. [interactive] solo da un tocco dell'utente: può
  /// aprire la finestra di Google se serve di nuovo il permesso.
  Future<SyncResult?> syncNow({
    bool interactive = false,
    FirstSyncChooser? chooseFirst,
    bool allowMassDelete = false,
  }) async {
    if (!_enabled) return null;
    if (_running) {
      _again = true;
      return null;
    }
    _debounceTimer?.cancel();
    if (!interactive && auth.needsUserGesture && !await auth.hasFreshToken()) {
      _setStatus(SyncStatus.needsTap, null);
      return null;
    }
    _running = true;
    final changeAtStart = library.lastChange;
    _setStatus(SyncStatus.syncing, _message);
    SyncResult? result;
    try {
      if (interactive) await auth.token(interactive: true);
      _progress = null;
      result = await engine.sync(
        chooseFirst: chooseFirst,
        allowMassDelete: allowMassDelete,
        onProgress: (m) {
          _progress = m;
          notifyListeners();
        },
      );
      if (!result.cancelled) {
        _lastSync = DateTime.now();
        await library.setSyncValue('lastSync', _lastSync!.toIso8601String());
        if (library.lastChange == changeAtStart) _pending = false;
      }
      _massDelete = null;
      _setStatus(SyncStatus.idle, null);
    } on MassDeleteException catch (e) {
      _massDelete = e.count;
      _setStatus(SyncStatus.error, e.message);
    } on SyncException catch (e) {
      _setStatus(
        e.needsSignIn
            ? SyncStatus.needsTap
            : e.offline
            ? SyncStatus.offline
            : SyncStatus.error,
        e.message,
      );
    } on FormatException catch (e) {
      _setStatus(SyncStatus.error, e.message);
    } catch (e) {
      _setStatus(SyncStatus.error, tr.syncFailedError('$e'));
    } finally {
      _running = false;
    }
    if (_again) {
      _again = false;
      unawaited(syncNow());
    } else if (_pending && _status == SyncStatus.idle) {
      _debounceTimer = Timer(debounce, syncNow);
    }
    return result;
  }

  void _setStatus(SyncStatus status, String? message) {
    _status = status;
    _message = message;
    notifyListeners();
  }
}
