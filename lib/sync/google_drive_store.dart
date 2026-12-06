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
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../l10n/l10n.dart';
import 'cloud_store.dart';

/// La biblioteca nel Google Drive dell'utente, in una cartella visibile
/// "Katáloga" con il file `biblioteca.json.gz` e la sottocartella
/// `copertine`.
///
/// Usa il permesso `drive.file`: Katáloga vede e tocca solo i file che ha
/// creato lei, non il resto del Drive. I file si ritrovano dalle loro
/// proprietà nascoste (`appProperties`), anche se l'utente li rinomina.
class GoogleDriveStore implements CloudStore {
  GoogleDriveStore({required this.accessToken, this.onTokenRejected, http.Client? client})
    : _client = client ?? http.Client();

  /// Dà un token d'accesso valido, o lancia [SyncException] con `needsSignIn`.
  final Future<String> Function() accessToken;

  /// Chiamato quando Google rifiuta un token (scaduto o revocato).
  final Future<void> Function(String token)? onTokenRejected;

  final http.Client _client;

  static const _api = 'https://www.googleapis.com/drive/v3';
  static const _upload = 'https://www.googleapis.com/upload/drive/v3';
  static const _folderType = 'application/vnd.google-apps.folder';
  static const _tag = 'kataloga';

  String? _rootId, _coversId, _libraryId;
  Map<String, String>? _coverIds;

  /// Dimentica gli identificativi dei file (es. dopo un cambio di account).
  void forgetFiles() {
    _rootId = _coversId = _libraryId = null;
    _coverIds = null;
  }

  @override
  String get serviceName => 'Google Drive';

  @override
  Future<String?> accountLabel() async {
    final json = await _json('GET', Uri.parse('$_api/about?fields=user(displayName,emailAddress)'));
    final user = json['user'] as Map?;
    return (user?['emailAddress'] ?? user?['displayName']) as String?;
  }

  @override
  Future<String?> libraryVersion() async => (await _libraryFile())?.version;

  @override
  Future<RemoteLibrary?> readLibrary() async {
    final file = await _libraryFile();
    if (file == null) return null;
    final bytes = await _bytes(Uri.parse('$_api/files/${file.id}?alt=media'));
    return (bytes: bytes, version: file.version);
  }

  @override
  Future<String> writeLibrary(Uint8List bytes) async {
    final existing = await _libraryFile();
    final Map<String, Object?> json;
    if (existing != null) {
      json = await _json(
        'PATCH',
        Uri.parse('$_upload/files/${existing.id}?uploadType=media&fields=id,md5Checksum,version'),
        body: bytes,
        contentType: 'application/gzip',
      );
    } else {
      json = await _create(
        name: 'biblioteca.json.gz',
        parent: await _root(),
        role: 'library',
        mimeType: 'application/gzip',
        bytes: bytes,
      );
    }
    _libraryId = json['id'] as String;
    return _versionOf(json);
  }

  @override
  Future<Set<String>> listCovers() async {
    final folder = await _covers();
    final files = await _list("'$folder' in parents and trashed = false", 'id,name');
    final ids = <String, String>{};
    for (final f in files) {
      final name = f['name'] as String? ?? '';
      if (name.endsWith('.jpg')) ids[name.substring(0, name.length - 4)] = f['id'] as String;
    }
    _coverIds = ids;
    return ids.keys.toSet();
  }

  @override
  Future<Uint8List?> readCover(String hash) async {
    if (_coverIds == null) await listCovers();
    final id = _coverIds![hash];
    if (id == null) return null;
    try {
      return await _bytes(Uri.parse('$_api/files/$id?alt=media'));
    } on _NotFound {
      return null;
    }
  }

  @override
  Future<void> writeCover(String hash, Uint8List bytes) async {
    final json = await _create(
      name: '$hash.jpg',
      parent: await _covers(),
      role: 'cover',
      mimeType: 'image/jpeg',
      bytes: bytes,
    );
    (_coverIds ??= {})[hash] = json['id'] as String;
  }

  @override
  Future<void> deleteCover(String hash) async {
    final id = _coverIds?[hash];
    if (id == null) return;
    try {
      await _send('DELETE', Uri.parse('$_api/files/$id'));
    } on _NotFound {
      // Già sparita.
    }
    _coverIds!.remove(hash);
  }

  // ------------------------------------------------------------------ file

  Future<String> _root() async {
    if (_rootId != null) return _rootId!;
    final found = await _list("appProperties has { key='$_tag' and value='root' } and trashed = false", 'id');
    _rootId = found.isNotEmpty
        ? found.first['id'] as String
        : (await _create(name: 'Katáloga', role: 'root', mimeType: _folderType))['id'] as String;
    return _rootId!;
  }

  Future<String> _covers() async {
    if (_coversId != null) return _coversId!;
    final root = await _root();
    final found = await _list(
      "'$root' in parents and appProperties has { key='$_tag' and value='covers' } and trashed = false",
      'id',
    );
    _coversId = found.isNotEmpty
        ? found.first['id'] as String
        : (await _create(name: tr.driveCoversFolder, parent: root, role: 'covers', mimeType: _folderType))['id'] as String;
    return _coversId!;
  }

  Future<({String id, String version})?> _libraryFile() async {
    if (_libraryId != null) {
      try {
        final json = await _json('GET', Uri.parse('$_api/files/$_libraryId?fields=id,md5Checksum,version,trashed'));
        if (json['trashed'] != true) return (id: _libraryId!, version: _versionOf(json));
      } on _NotFound {
        // Cancellato: si cerca di nuovo (o si ricrea).
      }
      _libraryId = null;
    }
    final root = await _root();
    final found = await _list(
      "'$root' in parents and appProperties has { key='$_tag' and value='library' } and trashed = false",
      'id,md5Checksum,version',
    );
    if (found.isEmpty) return null;
    _libraryId = found.first['id'] as String;
    return (id: _libraryId!, version: _versionOf(found.first));
  }

  static String _versionOf(Map<String, Object?> json) => (json['md5Checksum'] ?? json['version'] ?? '').toString();

  Future<List<Map<String, Object?>>> _list(String q, String fields) async {
    final out = <Map<String, Object?>>[];
    String? page;
    do {
      final uri = Uri.parse('$_api/files').replace(
        queryParameters: {
          'q': q,
          'spaces': 'drive',
          'orderBy': 'createdTime',
          'pageSize': '1000',
          'fields': 'nextPageToken,files($fields)',
          'pageToken': ?page,
        },
      );
      final json = await _json('GET', uri);
      out.addAll([for (final f in (json['files'] as List? ?? const [])) (f as Map).cast<String, Object?>()]);
      page = json['nextPageToken'] as String?;
    } while (page != null);
    return out;
  }

  Future<Map<String, Object?>> _create({
    required String name,
    required String role,
    required String mimeType,
    String? parent,
    Uint8List? bytes,
  }) {
    final parents = parent == null ? null : [parent];
    final meta = {
      'name': name,
      'mimeType': mimeType,
      'parents': ?parents,
      'appProperties': {_tag: role},
    };
    if (bytes == null) {
      return _json(
        'POST',
        Uri.parse('$_api/files?fields=id'),
        body: utf8.encode(jsonEncode(meta)),
        contentType: 'application/json',
      );
    }
    const boundary = 'kataloga-confine-7d4f1c';
    final body = BytesBuilder(copy: false)
      ..add(utf8.encode('--$boundary\r\nContent-Type: application/json; charset=UTF-8\r\n\r\n${jsonEncode(meta)}\r\n'))
      ..add(utf8.encode('--$boundary\r\nContent-Type: $mimeType\r\n\r\n'))
      ..add(bytes)
      ..add(utf8.encode('\r\n--$boundary--\r\n'));
    return _json(
      'POST',
      Uri.parse('$_upload/files?uploadType=multipart&fields=id,md5Checksum,version'),
      body: body.takeBytes(),
      contentType: 'multipart/related; boundary=$boundary',
    );
  }

  // --------------------------------------------------------------- richieste

  Future<Map<String, Object?>> _json(String method, Uri uri, {List<int>? body, String? contentType}) async {
    final res = await _send(method, uri, body: body, contentType: contentType);
    return res.body.isEmpty ? {} : (jsonDecode(res.body) as Map).cast<String, Object?>();
  }

  Future<Uint8List> _bytes(Uri uri) async => (await _send('GET', uri)).bodyBytes;

  Future<http.Response> _send(String method, Uri uri, {List<int>? body, String? contentType}) async {
    for (var attempt = 0; ; attempt++) {
      final token = await accessToken();
      final http.Response res;
      try {
        final req = http.Request(method, uri)..headers['Authorization'] = 'Bearer $token';
        if (contentType != null) req.headers['Content-Type'] = contentType;
        if (body != null) req.bodyBytes = body;
        res = await _client.send(req).then(http.Response.fromStream).timeout(const Duration(minutes: 2));
      } on SyncException {
        rethrow;
      } catch (_) {
        throw SyncException(tr.driveOffline, offline: true);
      }
      if (res.statusCode >= 200 && res.statusCode < 300) return res;
      if (res.statusCode == 404) throw _NotFound();
      if (res.statusCode == 401) {
        await onTokenRejected?.call(token);
        if (attempt == 0) continue;
        throw SyncException(tr.driveAuthAgain, needsSignIn: true);
      }
      final retry =
          res.statusCode == 429 ||
          res.statusCode >= 500 ||
          (res.statusCode == 403 && res.body.contains('ateLimitExceeded'));
      if (retry && attempt < 4) {
        await Future<void>.delayed(Duration(milliseconds: 500 * (1 << attempt)));
        continue;
      }
      if (res.statusCode == 403 && res.body.contains('storageQuotaExceeded')) {
        throw SyncException(tr.driveFull);
      }
      if (res.statusCode == 403 &&
          (res.body.contains('accessNotConfigured') || res.body.contains('SERVICE_DISABLED'))) {
        throw SyncException(tr.driveNotEnabled);
      }
      throw SyncException(tr.driveError(res.statusCode));
    }
  }
}

class _NotFound extends SyncException {
  _NotFound() : super(tr.driveFileMissing);
}
