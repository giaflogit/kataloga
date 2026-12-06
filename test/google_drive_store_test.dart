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
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kataloga/data/library.dart';
import 'package:kataloga/models/item.dart';
import 'package:kataloga/sync/cloud_store.dart';
import 'package:kataloga/sync/google_drive_store.dart';
import 'package:kataloga/sync/sync_engine.dart';
import 'package:sembast/sembast_memory.dart';

/// Un Google Drive finto, quanto basta per le richieste di Katáloga.
class FakeDrive {
  final files = <String, Map<String, Object?>>{};
  final content = <String, Uint8List>{};
  var _next = 0;
  var expiredTokens = <String>{};
  final requests = <String>[];

  late final client = MockClient((req) async {
    requests.add('${req.method} ${req.url.path}');
    final token = req.headers['Authorization']?.replaceFirst('Bearer ', '');
    if (token == null || expiredTokens.contains(token)) return http.Response('{"error":"unauthorized"}', 401);
    final path = req.url.path;
    final q = req.url.queryParameters;
    if (path == '/drive/v3/about') {
      return _json({
        'user': {'emailAddress': 'prova@example.com'},
      });
    }
    if (path == '/drive/v3/files' && req.method == 'GET') {
      var list = files.values.where((f) => f['trashed'] != true);
      final query = q['q']!;
      final parent = RegExp(r"'([^']+)' in parents").firstMatch(query)?.group(1);
      final role = RegExp(r"value='([^']+)'").firstMatch(query)?.group(1);
      if (parent != null) list = list.where((f) => (f['parents'] as List).contains(parent));
      if (role != null) list = list.where((f) => (f['appProperties'] as Map)['kataloga'] == role);
      return _json({'files': list.toList()});
    }
    if (path == '/drive/v3/files' && req.method == 'POST') {
      return _json(_add(jsonDecode(req.body) as Map<String, Object?>, null));
    }
    if (path == '/upload/drive/v3/files' && req.method == 'POST') {
      expect(q['uploadType'], 'multipart');
      final boundary = req.headers['Content-Type']!.split('boundary=').last;
      final bytes = req.bodyBytes;
      final text = latin1.decode(bytes);
      final parts = text.split('--$boundary');
      final meta = jsonDecode(utf8.decode(latin1.encode(parts[1].split('\r\n\r\n').last.trim())));
      final dataPart = parts[2];
      final start = text.indexOf(dataPart) + dataPart.indexOf('\r\n\r\n') + 4;
      final end = text.lastIndexOf('\r\n--$boundary--');
      return _json(_add(meta as Map<String, Object?>, Uint8List.fromList(bytes.sublist(start, end))));
    }
    final id = path.split('/').last;
    final file = files[id];
    if (file == null) return http.Response('{"error":"notFound"}', 404);
    if (path.startsWith('/upload/') && req.method == 'PATCH') {
      expect(q['uploadType'], 'media');
      content[id] = req.bodyBytes;
      file['md5Checksum'] = 'md5-${_next++}';
      return _json(file);
    }
    if (req.method == 'DELETE') {
      files.remove(id);
      content.remove(id);
      return http.Response('', 204);
    }
    if (q['alt'] == 'media') return http.Response.bytes(content[id]!, 200);
    return _json(file);
  });

  Map<String, Object?> _add(Map<String, Object?> meta, Uint8List? bytes) {
    final id = 'f${_next++}';
    files[id] = {
      'id': id,
      'name': meta['name'],
      'parents': meta['parents'] ?? ['root'],
      'appProperties': meta['appProperties'] ?? {},
      if (bytes != null) 'md5Checksum': 'md5-${_next++}',
    };
    if (bytes != null) content[id] = bytes;
    return files[id]!;
  }

  static http.Response _json(Object json) =>
      http.Response(jsonEncode(json), 200, headers: {'content-type': 'application/json; charset=utf-8'});

  Iterable<Map<String, Object?>> withRole(String role) =>
      files.values.where((f) => (f['appProperties'] as Map)['kataloga'] == role);
}

void main() {
  test('due dispositivi si sincronizzano attraverso il Drive', () async {
    final drive = FakeDrive();
    var token = 'token-1';
    GoogleDriveStore store() => GoogleDriveStore(
      accessToken: () async => token,
      onTokenRejected: (_) async => token = 'token-2',
      client: drive.client,
    );
    final phone = Library(await newDatabaseFactoryMemory().openDatabase('telefono'));
    await phone.load();
    final laptop = Library(await newDatabaseFactoryMemory().openDatabase('portatile'));
    await laptop.load();

    await phone.save(Item(title: 'Con copertina'), cover: Uint8List.fromList([0, 13, 10, 45, 45, 255]));
    await phone.save(Item(title: 'Senza'));
    await SyncEngine(phone, store()).sync();

    expect(drive.withRole('root').single['name'], 'Katáloga');
    expect(drive.withRole('library').single['name'], 'biblioteca.json.gz');
    expect(drive.withRole('covers').single['name'], 'copertine');
    expect(drive.withRole('cover'), hasLength(1));

    final laptopStore = store();
    expect(await laptopStore.accountLabel(), 'prova@example.com');
    await SyncEngine(laptop, laptopStore).sync();
    expect(laptop.items.map((i) => i.title).toSet(), {'Con copertina', 'Senza'});
    final withCover = laptop.items.singleWhere((i) => i.title == 'Con copertina');
    expect(await laptop.cover(withCover.id!), [0, 13, 10, 45, 45, 255]);

    // Un token scaduto viene rinnovato una volta, senza errori.
    drive.expiredTokens.add('token-1');
    await laptop.save(withCover.copy()..notes = 'dal portatile');
    await SyncEngine(laptop, laptopStore).sync();
    expect(token, 'token-2');
    await SyncEngine(phone, store()).sync();
    expect(phone.items.singleWhere((i) => i.title == 'Con copertina').notes, 'dal portatile');
    expect(drive.withRole('library'), hasLength(1), reason: 'il file si aggiorna, non se ne crea un altro');

    // Senza modifiche, la verifica costa poche richieste.
    drive.requests.clear();
    final r = await SyncEngine(phone, store()).sync();
    expect(r.uploaded, isFalse);
    expect(drive.requests.where((x) => x.contains('upload')), isEmpty);
  });

  test('un token rifiutato due volte chiede di accedere di nuovo', () async {
    final drive = FakeDrive()..expiredTokens.add('vecchio');
    final store = GoogleDriveStore(accessToken: () async => 'vecchio', client: drive.client);
    await expectLater(
      store.libraryVersion(),
      throwsA(isA<SyncException>().having((e) => e.needsSignIn, 'needsSignIn', isTrue)),
    );
  });

  test('senza rete l\'errore dice di riprovare più tardi', () async {
    final store = GoogleDriveStore(
      accessToken: () async => 't',
      client: MockClient((_) async => throw http.ClientException('rete assente')),
    );
    await expectLater(
      store.libraryVersion(),
      throwsA(isA<SyncException>().having((e) => e.offline, 'offline', isTrue)),
    );
  });
}
