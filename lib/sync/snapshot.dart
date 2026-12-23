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
import 'package:crypto/crypto.dart';

import '../l10n/l10n.dart';
import '../models/item.dart';
import '../models/location.dart';

/// Formato del file della biblioteca nel cloud.
const syncFormat = 'kataloga-sync';
const syncVersion = 1;

typedef SyncRecord = Map<String, Object?>;

/// Tutta la biblioteca in una forma che non dipende dal dispositivo: ogni
/// volume e ogni luogo è indicato dal suo identificativo stabile (`uid`) e i
/// riferimenti fra loro usano quegli identificativi, non i numeri locali.
///
/// Un volume ha `location` (uid del luogo) e `cover` (impronta della
/// copertina) al posto di `locationId` e `hasCover`; un luogo ha `parent`
/// al posto di `parentId`.
class SyncSnapshot {
  SyncSnapshot({Map<String, SyncRecord>? items, Map<String, SyncRecord>? locations, this.people})
    : items = items ?? {},
      locations = locations ?? {};

  final Map<String, SyncRecord> items;
  final Map<String, SyncRecord> locations;

  /// I lettori (scheda «Lettori»), nell'ordine scelto. null: chi ha scritto
  /// questa biblioteca non li conosceva (un'app fino alla 1.1.6), quindi non
  /// può averli cambiati; una lista vuota vuol dire che non ce ne sono.
  List<String>? people;

  bool get isEmpty => items.isEmpty && locations.isEmpty;

  /// Volumi veri (esclusi i desideri), per i messaggi all'utente.
  int get volumeCount => items.values.where((m) => m['wishlist'] != true).length;

  Set<String> get coverHashes => {
    for (final m in items.values)
      if (m['cover'] is String) m['cover'] as String,
  };

  Map<String, Object?> toJson() => {'items': items, 'locations': locations, 'people': ?people};

  factory SyncSnapshot.fromJson(Map<String, Object?> json) {
    Map<String, SyncRecord> read(Object? v) => {
      for (final e in ((v as Map?) ?? const {}).entries) e.key as String: (e.value as Map).cast<String, Object?>(),
    };
    final people = json['people'];
    return SyncSnapshot(
      items: read(json['items']),
      locations: read(json['locations']),
      people: people is List ? [for (final n in people) if (n is String) n] : null,
    );
  }

  SyncSnapshot copy() => SyncSnapshot.fromJson(jsonDecode(jsonEncode(toJson())) as Map<String, Object?>);

  bool sameAs(SyncSnapshot other) =>
      deepEquals(items, other.items) && deepEquals(locations, other.locations) && deepEquals(people, other.people);

  /// Il file da mettere nel cloud: JSON compresso.
  Uint8List encode({DateTime? now}) {
    final json = jsonEncode({
      'format': syncFormat,
      'version': syncVersion,
      'updatedAt': (now ?? DateTime.now()).toUtc().toIso8601String(),
      ...toJson(),
    });
    return Uint8List.fromList(const GZipEncoder().encodeBytes(utf8.encode(json)));
  }

  static SyncSnapshot decode(Uint8List bytes) {
    final Object? json;
    try {
      json = jsonDecode(utf8.decode(const GZipDecoder().decodeBytes(bytes)));
    } catch (_) {
      throw FormatException(tr.cloudDamaged);
    }
    if (json is! Map || json['format'] != syncFormat) {
      throw FormatException(tr.cloudNotKataloga);
    }
    if ((json['version'] as num? ?? 0) > syncVersion) {
      throw FormatException(tr.cloudTooNew);
    }
    return SyncSnapshot.fromJson(json.cast<String, Object?>());
  }
}

/// Impronta di una copertina: le stesse immagini hanno la stessa impronta,
/// così ogni copertina si carica nel cloud una volta sola.
String coverHash(Uint8List bytes) => sha256.convert(bytes).toString().substring(0, 32);

/// Quali campi dei volumi conosce questa versione dell'app: ogni volume
/// sincronizzato lo porta scritto in `fv`. Va aumentato di uno quando si
/// aggiunge un campo, segnandolo in [itemFieldsSince].
const itemFieldsVersion = 4;

/// I campi dei volumi aggiunti dopo la prima versione, con il numero di
/// [itemFieldsVersion] da cui esistono. Un'app più vecchia non li conosce
/// e, quando rimanda un volume, li perde: vedi [withFieldsFrom].
const itemFieldsSince = {
  'purchasePrice': 2,
  'purchaseCurrency': 2,
  'purchaseDate': 2,
  'purchaseStore': 2,
  'owners': 3,
  'readBy': 3,
  'readOn': 3,
  'ownership': 4,
  'borrowedFrom': 4,
  'goneHow': 4,
  'goneOn': 4,
  'goneTo': 4,
};

/// Come [itemFieldsVersion], per i luoghi: quali campi dei luoghi conosce
/// questa versione dell'app (ogni luogo sincronizzato lo porta in `fv`).
const locationFieldsVersion = 3;

/// I campi dei luoghi aggiunti dopo la prima versione (vedi [itemFieldsSince]).
const locationFieldsSince = {
  'colors': 2,
  'furniture': 3,
};

/// Il valore di `fv` di un volume o luogo sincronizzato (1 se non c'è:
/// volumi scritti da un'app fino a 1.1.1, luoghi fino a 1.1.3). I volumi
/// scritti dalla 1.1.2 alla 1.1.6 hanno 2, quelli della 1.1.7 hanno 3.
int fieldsVersionOf(SyncRecord r) => (r['fv'] as num?)?.toInt() ?? 1;

/// [r] come se l'avesse scritto questa versione dell'app: i campi che chi
/// l'ha scritto non conosceva (un'app più vecchia, su un altro dispositivo)
/// non può averli cambiati né tolti, quindi prendono il valore di [base]
/// (com'erano all'ultima sincronizzazione). Così aggiornare l'app su un
/// dispositivo prima che sugli altri non fa perdere i dati nuovi.
/// Per i luoghi si passano [version] e [since] dei luoghi.
SyncRecord withFieldsFrom(
  SyncRecord r,
  SyncRecord? base, {
  int version = itemFieldsVersion,
  Map<String, int> since = itemFieldsSince,
}) {
  final written = fieldsVersionOf(r);
  if (base == null || written >= version) return r;
  final out = {...r};
  for (final MapEntry(key: field, value: from) in since.entries) {
    if (from <= written) continue;
    if (base[field] != null) {
      out[field] = base[field];
    } else {
      out.remove(field);
    }
  }
  if (base['fv'] != null) {
    out['fv'] = base['fv'];
  } else {
    out.remove('fv');
  }
  return out;
}

/// Quali campi conosceva l'app che ha fatto l'ultima sincronizzazione su
/// questo dispositivo (i suoi [itemFieldsVersion] e [locationFieldsVersion]):
/// si salva accanto a com'era tutto in quel momento (vedi sync_engine.dart).
typedef FieldsVersions = ({int items, int locations});

const currentFieldsVersions = (items: itemFieldsVersion, locations: locationFieldsVersion);

String encodeFieldsVersions(FieldsVersions v) => jsonEncode({'items': v.items, 'locations': v.locations});

/// Senza indicazione l'ultima sincronizzazione l'ha fatta un'app fino alla
/// 1.1.4, che non la salvava: si considera la più vecchia (1 e 1).
FieldsVersions decodeFieldsVersions(String? json) {
  const oldest = (items: 1, locations: 1);
  if (json == null) return oldest;
  try {
    final m = jsonDecode(json) as Map;
    return (items: (m['items'] as num?)?.toInt() ?? 1, locations: (m['locations'] as num?)?.toInt() ?? 1);
  } catch (_) {
    return oldest;
  }
}

/// [local], un volume o luogo di questo dispositivo, con i campi che mancano
/// qui ma ci sono in [base] presi da lì, se l'app dell'ultima
/// sincronizzazione su questo dispositivo non li conosceva ([knew]).
///
/// Quell'app li ha ricevuti dal cloud (e li ha in [base]) ma non li ha
/// salvati, perché non sapeva cosa fossero: qui mancano senza che l'utente
/// li abbia tolti. Senza questo, dopo l'aggiornamento dell'app sembrerebbe
/// che l'utente li abbia cancellati, e si cancellerebbero ovunque.
/// Un valore che qui c'è resta com'è: può averlo scelto l'utente con l'app nuova.
SyncRecord withMissingFieldsFrom(
  SyncRecord local,
  SyncRecord? base, {
  required int knew,
  required Map<String, int> since,
}) {
  if (base == null) return local;
  SyncRecord? out;
  for (final MapEntry(key: field, value: from) in since.entries) {
    if (from <= knew || local[field] != null || base[field] == null) continue;
    (out ??= {...local})[field] = base[field];
  }
  return out ?? local;
}

/// Lo stesso volume o luogo, senza contare `fv` (quali campi conosceva l'app
/// che l'ha scritto): un volume salvato dall'app nuova non è «cambiato» solo
/// perché ora lo porta scritto.
bool sameContent(SyncRecord? a, SyncRecord? b) {
  if (a == null || b == null) return a == b;
  return deepEquals({...a}..remove('fv'), {...b}..remove('fv'));
}

/// Un volume in forma di sincronizzazione.
SyncRecord itemRecord(Item item, {required String? locationUid, required String? cover}) {
  final m = item.toMap()
    ..remove('uid')
    ..remove('locationId')
    ..remove('hasCover');
  if (locationUid != null) m['location'] = locationUid;
  if (cover != null) m['cover'] = cover;
  m['fv'] = itemFieldsVersion;
  return m;
}

/// Mappa da salvare nel database locale per un volume arrivato dal cloud.
Map<String, Object?> itemFromRecord(String uid, SyncRecord r, {required int? locationId}) {
  final m = {...r}
    ..remove('location')
    ..remove('cover');
  // Passa dal modello: tiene solo i campi conosciuti e li normalizza.
  final item = Item.fromMap(m)
    ..uid = uid
    ..locationId = locationId
    ..hasCover = r['cover'] != null;
  if (locationId == null) item.shelfPosition = null;
  item.fixStatus();
  return item.toMap();
}

SyncRecord locationRecord(Location loc, {required String? parentUid}) {
  final m = loc.toMap()
    ..remove('uid')
    ..remove('parentId');
  if (parentUid != null) m['parent'] = parentUid;
  m['fv'] = locationFieldsVersion;
  return m;
}

Map<String, Object?> locationFromRecord(String uid, SyncRecord r, {required int? parentId}) {
  final m = {...r}..remove('parent');
  return (Location.fromMap(m)
        ..uid = uid
        ..parentId = parentId)
      .toMap();
}

/// Uguaglianza profonda fra valori JSON. I numeri si confrontano per valore
/// (80 e 80.0 sono uguali: il web non li distingue).
bool deepEquals(Object? a, Object? b) {
  if (a is num && b is num) return a == b;
  if (a is List && b is List) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (!deepEquals(a[i], b[i])) return false;
    }
    return true;
  }
  if (a is Map && b is Map) {
    if (a.length != b.length) return false;
    for (final k in a.keys) {
      if (!b.containsKey(k) || !deepEquals(a[k], b[k])) return false;
    }
    return true;
  }
  return a == b;
}
