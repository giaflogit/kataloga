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

import 'package:archive/archive.dart';

import '../l10n/l10n.dart';
import 'library.dart';

/// Formato del file di backup di Katáloga: uno .zip con `kataloga.json`
/// (libri, riviste, luoghi) e le copertine in `covers/<id>.jpg`.
const backupFormat = 'kataloga-backup';
const backupVersion = 1;

class BackupException implements Exception {
  BackupException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Nome suggerito per il file, con la data di oggi.
String backupFileName([DateTime? now]) {
  final d = now ?? DateTime.now();
  String two(int n) => n.toString().padLeft(2, '0');
  return 'kataloga-backup-${d.year}-${two(d.month)}-${two(d.day)}.zip';
}

Future<Uint8List> buildBackup(Library library) async {
  final data = await library.exportData();
  final json = jsonEncode({
    'format': backupFormat,
    'version': backupVersion,
    'exportedAt': DateTime.now().toIso8601String(),
    'items': data.items,
    'locations': data.locations,
    if (library.people.isNotEmpty) 'people': library.people,
  });
  final archive = Archive()..add(ArchiveFile.string('kataloga.json', json));
  for (final e in data.covers.entries) {
    archive.add(ArchiveFile.bytes('covers/${e.key}.jpg', e.value));
  }
  return Uint8List.fromList(ZipEncoder().encode(archive));
}

/// True se [bytes] è uno .zip di backup di Katáloga.
bool isKatalogaBackup(Uint8List bytes) {
  try {
    return ZipDecoder().decodeBytes(bytes).findFile('kataloga.json') != null;
  } catch (_) {
    return false;
  }
}

/// Legge un backup e dice quanti volumi e luoghi contiene, senza toccare la biblioteca.
typedef BackupContents = ({
  List<Map<String, Object?>> items,
  List<Map<String, Object?>> locations,
  Map<int, Uint8List> covers,
  DateTime? exportedAt,
  List<String> people,
});

BackupContents readBackup(Uint8List bytes) {
  final Archive archive;
  try {
    archive = ZipDecoder().decodeBytes(bytes);
  } catch (_) {
    throw BackupException(tr.backupNotKataloga);
  }
  final file = archive.findFile('kataloga.json');
  if (file == null) throw BackupException(tr.backupNotKataloga);
  final Object? json;
  try {
    json = jsonDecode(utf8.decode(file.content));
  } catch (_) {
    throw BackupException(tr.backupDamaged);
  }
  if (json is! Map || json['format'] != backupFormat) {
    throw BackupException(tr.backupNotKataloga);
  }
  if ((json['version'] as num? ?? 0) > backupVersion) {
    throw BackupException(tr.backupTooNew);
  }
  List<Map<String, Object?>> list(Object? v) => [for (final m in (v as List? ?? const [])) (m as Map).cast<String, Object?>()];
  final covers = <int, Uint8List>{};
  for (final f in archive.files) {
    final m = RegExp(r'^covers/(\d+)\.jpg$').firstMatch(f.name);
    if (m != null && f.isFile) covers[int.parse(m.group(1)!)] = Uint8List.fromList(f.content);
  }
  return (
    items: list(json['items']),
    locations: list(json['locations']),
    covers: covers,
    exportedAt: DateTime.tryParse(json['exportedAt'] as String? ?? ''),
    people: [for (final n in (json['people'] as List? ?? const [])) if (n is String) n],
  );
}
