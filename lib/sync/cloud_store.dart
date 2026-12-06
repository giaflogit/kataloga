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

import 'dart:typed_data';

/// Errore della sincronizzazione, con un messaggio da mostrare all'utente.
class SyncException implements Exception {
  const SyncException(this.message, {this.needsSignIn = false, this.offline = false});

  final String message;

  /// Serve di nuovo l'accesso all'account (permesso scaduto o revocato).
  final bool needsSignIn;

  /// Manca la connessione: si riprova più tardi da soli.
  final bool offline;

  @override
  String toString() => message;
}

/// Il file della biblioteca nel cloud e la sua versione.
typedef RemoteLibrary = ({Uint8List bytes, String version});

/// Uno spazio nel cloud personale dell'utente dove Katáloga tiene la
/// biblioteca (un file) e le copertine (un file per copertina, con
/// l'impronta come nome).
abstract class CloudStore {
  /// Nome del servizio da mostrare, es. "Google Drive".
  String get serviceName;

  /// L'account collegato, se il servizio lo dice (es. l'indirizzo email).
  Future<String?> accountLabel();

  /// Versione attuale del file della biblioteca, null se non c'è ancora.
  /// Serve a capire in fretta se è cambiato qualcosa.
  Future<String?> libraryVersion();

  Future<RemoteLibrary?> readLibrary();

  /// Scrive il file della biblioteca e restituisce la nuova versione.
  Future<String> writeLibrary(Uint8List bytes);

  /// Impronte delle copertine presenti.
  Future<Set<String>> listCovers();

  Future<Uint8List?> readCover(String hash);
  Future<void> writeCover(String hash, Uint8List bytes);
  Future<void> deleteCover(String hash);
}

/// Cloud finto in memoria, per le prove automatiche.
class MemoryCloudStore implements CloudStore {
  Uint8List? library;
  int _version = 0;
  final covers = <String, Uint8List>{};

  /// Se impostato, viene chiamato una volta subito dopo una lettura della
  /// biblioteca: serve a simulare un altro dispositivo che scrive nello
  /// stesso momento.
  Future<void> Function()? afterRead;

  @override
  String get serviceName => 'Cloud di prova';

  @override
  Future<String?> accountLabel() async => 'prova@example.com';

  @override
  Future<String?> libraryVersion() async => library == null ? null : '$_version';

  @override
  Future<RemoteLibrary?> readLibrary() async {
    final RemoteLibrary? result = library == null ? null : (bytes: library!, version: '$_version');
    final hook = afterRead;
    afterRead = null;
    await hook?.call();
    return result;
  }

  @override
  Future<String> writeLibrary(Uint8List bytes) async {
    library = bytes;
    return '${++_version}';
  }

  @override
  Future<Set<String>> listCovers() async => covers.keys.toSet();

  @override
  Future<Uint8List?> readCover(String hash) async => covers[hash];

  @override
  Future<void> writeCover(String hash, Uint8List bytes) async => covers[hash] = bytes;

  @override
  Future<void> deleteCover(String hash) async => covers.remove(hash);
}
