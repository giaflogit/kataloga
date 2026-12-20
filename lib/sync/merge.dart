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

import 'snapshot.dart';

/// Cosa fare con due biblioteche che non sono mai state sincronizzate fra
/// loro (la prima volta che un dispositivo si collega al cloud).
enum FirstSyncChoice {
  /// Le unisce: lo stesso volume presente in tutte e due conta una volta sola.
  merge,

  /// Il dispositivo prende la biblioteca del cloud.
  useRemote,

  /// Il cloud prende la biblioteca del dispositivo.
  useLocal,
}

/// Unione a tre vie: [base] è com'era tutto all'ultima sincronizzazione,
/// [local] com'è ora su questo dispositivo, [remote] com'è ora nel cloud.
///
/// Per ogni volume e luogo, campo per campo: vince la parte che l'ha
/// cambiato; se l'hanno cambiato tutte e due, vince questo dispositivo.
/// Una modifica vince su un'eliminazione, così nulla si perde in silenzio.
/// Un record nuovo da tutte e due le parti senza [base] (dopo un
/// abbinamento della prima volta) tiene i campi del cloud, completati con
/// quelli che ha solo il dispositivo.
///
/// Gli elenchi di nomi (lettori, «Di chi è», «Letto da») si uniscono nome
/// per nome: vedi [mergeNames].
///
/// [localKnew]: quali campi conosceva l'app che ha fatto qui l'ultima
/// sincronizzazione (vedi [withMissingFieldsFrom]).
SyncSnapshot mergeSnapshots(
  SyncSnapshot base,
  SyncSnapshot local,
  SyncSnapshot remote, {
  FieldsVersions localKnew = currentFieldsVersions,
}) {
  final merged = SyncSnapshot(
    items: _mergeRecords(
      base.items,
      local.items,
      remote.items,
      version: itemFieldsVersion,
      since: itemFieldsSince,
      localKnew: localKnew.items,
    ),
    locations: _mergeRecords(
      base.locations,
      local.locations,
      remote.locations,
      version: locationFieldsVersion,
      since: locationFieldsSince,
      localKnew: localKnew.locations,
    ),
    people: mergePeople(base.people, local.people, remote.people),
  );
  repairReferences(merged, [local, remote, base]);
  return merged;
}

Map<String, SyncRecord> _mergeRecords(
  Map<String, SyncRecord> base,
  Map<String, SyncRecord> local,
  Map<String, SyncRecord> remote, {
  required int version,
  required Map<String, int> since,
  required int localKnew,
}) {
  final out = <String, SyncRecord>{};
  for (final uid in {...base.keys, ...local.keys, ...remote.keys}) {
    final b = base[uid];
    var l = local[uid], r = remote[uid];
    // Un volume o luogo scritto da un'app più vecchia non ha i campi che
    // non conosceva: non vuol dire che li abbia tolti. Vale per il cloud
    // (un altro dispositivo) e per questo dispositivo prima dell'aggiornamento.
    if (l != null) {
      l = withFieldsFrom(l, b, version: version, since: since);
      if (localKnew < version) l = withMissingFieldsFrom(l, b, knew: localKnew, since: since);
    }
    if (r != null) r = withFieldsFrom(r, b, version: version, since: since);
    SyncRecord? result;
    if (l == null && r == null) {
      result = null;
    } else if (b == null) {
      result = (l != null && r != null) ? _combine(prefer: r, other: l) : (l ?? r);
    } else if (l == null) {
      // Eliminato qui: resta solo se nel frattempo nel cloud è stato cambiato.
      result = sameContent(r, b) ? null : r;
    } else if (r == null) {
      result = sameContent(l, b) ? null : l;
    } else {
      result = _mergeFields(b, l, r);
    }
    if (result != null) out[uid] = {...result};
  }
  return out;
}

SyncRecord _mergeFields(SyncRecord b, SyncRecord l, SyncRecord r) {
  final out = <String, Object?>{};
  for (final k in {...b.keys, ...l.keys, ...r.keys}) {
    final bv = b[k], lv = l[k], rv = r[k];
    final v = switch (k) {
      'owners' || 'readBy' => mergeNames(bv, lv, rv),
      'readOn' => _mergeDates(bv, lv, rv),
      _ => deepEquals(lv, bv) ? rv : lv,
    };
    if (v != null) out[k] = v;
  }
  _fixReaders(out, [b, l, r]);
  return out;
}

SyncRecord _combine({required SyncRecord prefer, required SyncRecord other}) {
  final out = {...other, ...prefer};
  for (final k in ['owners', 'readBy']) {
    final names = _union(prefer[k], other[k]);
    if (names != null) out[k] = names;
  }
  final dates = {...?(other['readOn'] as Map?), ...?(prefer['readOn'] as Map?)};
  if (dates.isNotEmpty) out['readOn'] = dates;
  _fixReaders(out, [prefer, other]);
  return out;
}

/// Unione a tre vie di un elenco di nomi (i lettori, «Di chi è» o «Letto
/// da» di un volume): se una parte non l'ha cambiato vale l'altra; se
/// l'hanno cambiato tutte e due si tengono i nomi aggiunti da ciascuna e si
/// tolgono quelli tolti da ciascuna, nell'ordine di questo dispositivo.
/// Così se in due segnano lo stesso libro come letto, ciascuno dal suo
/// telefono, restano tutti e due. null se non resta nessun nome.
List<Object?>? mergeNames(Object? base, Object? local, Object? remote) {
  List<Object?> list(Object? v) => v is List ? v : const [];
  final b = list(base), l = list(local), r = list(remote);
  if (deepEquals(l, b)) return r.isEmpty ? null : [...r];
  if (deepEquals(r, b)) return l.isEmpty ? null : [...l];
  final out = [
    for (final n in l)
      if (!b.contains(n) || r.contains(n)) n,
  ];
  for (final n in r) {
    if (!b.contains(n) && !out.contains(n)) out.add(n);
  }
  return out.isEmpty ? null : out;
}

/// I lettori di tutta la biblioteca (vedi [SyncSnapshot.people]): chi non li
/// conosceva (null) non può averli cambiati; senza un'ultima sincronizzazione
/// che li avesse, si tengono quelli di tutte e due le parti.
List<String>? mergePeople(List<String>? base, List<String>? local, List<String>? remote) {
  if (remote == null) return local == null ? null : [...local];
  if (local == null) return [...remote];
  final names = base == null ? _union(local, remote) : mergeNames(base, local, remote);
  return [...?names?.cast<String>()];
}

/// I nomi di [a] e poi quelli di [b] che non ci sono già; null se nessuno.
List<Object?>? _union(Object? a, Object? b) {
  final out = [...?(a as List?)];
  for (final n in [...?(b as List?)]) {
    if (!out.contains(n)) out.add(n);
  }
  return out.isEmpty ? null : out;
}

/// Le date di lettura (chi → quando): nome per nome, come i campi.
Map<String, Object?>? _mergeDates(Object? base, Object? local, Object? remote) {
  Map<Object?, Object?> map(Object? v) => v is Map ? v : const {};
  final b = map(base), l = map(local), r = map(remote);
  final out = <String, Object?>{};
  for (final name in {...b.keys, ...l.keys, ...r.keys}) {
    final v = deepEquals(l[name], b[name]) ? r[name] : l[name];
    if (v != null) out['$name'] = v;
  }
  return out.isEmpty ? null : out;
}

/// Tiene d'accordo i campi dei lettori di un volume appena unito: una data
/// di lettura solo per chi è in «Letto da», e «letto» quando qualcuno l'ha
/// letto (o non letto, se dopo l'unione non ne resta nessuno). Un volume che
/// nessuno ha mai segnato con un lettore ([sources]) tiene il suo «letto».
void _fixReaders(SyncRecord m, List<SyncRecord> sources) {
  final readers = (m['readBy'] as List?) ?? const [];
  final dates = m['readOn'];
  if (dates is Map) {
    final kept = {
      for (final e in dates.entries)
        if (readers.contains(e.key)) e.key: e.value,
    };
    if (kept.isEmpty) {
      m.remove('readOn');
    } else {
      m['readOn'] = kept;
    }
  }
  if (readers.isNotEmpty) {
    m['read'] = true;
  } else if (sources.any((s) => (s['readBy'] as List?)?.isNotEmpty ?? false)) {
    m['read'] = false;
  }
}

/// Sistema i riferimenti dopo un'unione: un volume messo in un luogo che
/// dall'altra parte è stato eliminato fa tornare quel luogo (e quelli che
/// lo contengono), prendendolo da [sources]; un luogo che non si trova più
/// toglie il riferimento. Allo stesso modo un lettore scritto in un volume
/// torna nell'elenco dei lettori. Due ripiani della stessa libreria nati in due
/// dispositivi diversi diventano uno solo. Toglie anche i cicli fra luoghi.
void repairReferences(SyncSnapshot s, List<SyncSnapshot> sources) {
  bool restore(String uid) {
    if (s.locations.containsKey(uid)) return true;
    for (final src in sources) {
      final loc = src.locations[uid];
      if (loc != null) {
        s.locations[uid] = {...loc};
        return true;
      }
    }
    return false;
  }

  // Un nome scritto in un volume fa tornare quel lettore, se nel frattempo
  // dall'altra parte era stato tolto dall'elenco.
  final people = s.people;
  if (people != null) {
    for (final item in s.items.values) {
      for (final k in ['owners', 'readBy']) {
        for (final n in [...?(item[k] as List?)]) {
          if (n is String && !people.contains(n)) people.add(n);
        }
      }
    }
  }
  // Luoghi che servono ai volumi.
  for (final item in s.items.values) {
    final loc = item['location'];
    if (loc is String && !restore(loc)) {
      item
        ..remove('location')
        ..remove('shelfPosition');
    }
  }
  // Luoghi che contengono altri luoghi (anche quelli appena ripristinati).
  var changed = true;
  while (changed) {
    changed = false;
    for (final loc in s.locations.values.toList()) {
      final parent = loc['parent'];
      if (parent is String && !s.locations.containsKey(parent)) {
        if (!restore(parent)) loc.remove('parent');
        changed = true;
      }
    }
  }
  // Cicli: chi contiene chi non può tornare su se stesso.
  for (final uid in (s.locations.keys.toList()..sort())) {
    final seen = <String>{uid};
    var cur = s.locations[uid]!['parent'];
    while (cur is String) {
      if (!seen.add(cur)) {
        s.locations[uid]!.remove('parent');
        break;
      }
      cur = s.locations[cur]?['parent'];
    }
  }
  // Ripiani doppi della stessa libreria: resta quello con l'uid minore.
  final byShelf = <String, String>{};
  final replaced = <String, String>{};
  for (final uid in (s.locations.keys.toList()..sort())) {
    final loc = s.locations[uid]!;
    final parent = loc['parent'], key = loc['shelfKey'];
    if (parent is! String || key is! num) continue;
    final k = '$parent/${key.toInt()}';
    final keep = byShelf[k];
    if (keep == null) {
      byShelf[k] = uid;
    } else {
      replaced[uid] = keep;
    }
  }
  if (replaced.isNotEmpty) {
    for (final uid in replaced.keys) {
      s.locations.remove(uid);
    }
    for (final item in s.items.values) {
      final to = replaced[item['location']];
      if (to != null) item['location'] = to;
    }
    for (final loc in s.locations.values) {
      final to = replaced[loc['parent']];
      if (to != null) loc['parent'] = to;
    }
  }
}

/// Prima sincronizzazione con "unisci": cerca nella biblioteca del cloud gli
/// stessi luoghi (stesso percorso di nomi) e gli stessi volumi (stesso id
/// della vecchia app, stesso ISBN, oppure stesso titolo e autori) e dà a quelli
/// del dispositivo l'identificativo del cloud. Restituisce [local] rinominato
/// e gli identificativi cambiati (vecchio → nuovo).
(SyncSnapshot, Map<String, String>) matchFirstSync(SyncSnapshot local, SyncSnapshot remote) {
  final renames = <String, String>{};

  // Luoghi: per percorso completo dei nomi.
  String path(SyncSnapshot s, String uid) {
    final names = <String>[];
    String? cur = uid;
    while (cur != null && names.length < 32) {
      final loc = s.locations[cur];
      if (loc == null) break;
      names.insert(0, (loc['name'] as String? ?? '').trim().toLowerCase());
      cur = loc['parent'] as String?;
    }
    return names.join('\u0000');
  }

  final remoteByPath = <String, List<String>>{};
  for (final uid in remote.locations.keys) {
    remoteByPath.putIfAbsent(path(remote, uid), () => []).add(uid);
  }
  final takenLocations = <String>{...local.locations.keys.where(remote.locations.containsKey)};
  for (final uid in local.locations.keys) {
    if (remote.locations.containsKey(uid)) continue;
    final candidates = remoteByPath[path(local, uid)] ?? const [];
    final match = candidates.where((c) => !takenLocations.contains(c) && !local.locations.containsKey(c)).firstOrNull;
    if (match != null) {
      takenLocations.add(match);
      renames[uid] = match;
    }
  }

  // Volumi: per id della vecchia app, ISBN o titolo e autori.
  String key(SyncRecord m) {
    final legacy = m['legacyId'];
    if (legacy is num) return 'legacy:${legacy.toInt()}';
    final isbn = (m['isbn'] as String?)?.replaceAll(RegExp(r'[^0-9Xx]'), '');
    if (isbn != null && isbn.isNotEmpty) return 'isbn:${isbn.toUpperCase()}';
    final authors = ((m['authors'] as List?) ?? const []).map((a) => '$a'.trim().toLowerCase()).join(',');
    final issue = m['issueNumber'] ?? '';
    return 'title:${(m['title'] as String? ?? '').trim().toLowerCase()}|$issue|$authors';
  }

  final remoteByKey = <String, List<String>>{};
  for (final e in remote.items.entries) {
    remoteByKey.putIfAbsent(key(e.value), () => []).add(e.key);
  }
  final takenItems = <String>{...local.items.keys.where(remote.items.containsKey)};
  for (final e in local.items.entries) {
    if (remote.items.containsKey(e.key)) continue;
    final candidates = remoteByKey[key(e.value)] ?? const [];
    final match = candidates.where((c) => !takenItems.contains(c) && !local.items.containsKey(c)).firstOrNull;
    if (match != null) {
      takenItems.add(match);
      renames[e.key] = match;
    }
  }

  if (renames.isEmpty) return (local, renames);
  String rename(String uid) => renames[uid] ?? uid;
  final renamed = SyncSnapshot(
    people: local.people,
    items: {
      for (final e in local.items.entries)
        rename(e.key): {
          ...e.value,
          if (e.value['location'] is String) 'location': rename(e.value['location'] as String),
        },
    },
    locations: {
      for (final e in local.locations.entries)
        rename(e.key): {...e.value, if (e.value['parent'] is String) 'parent': rename(e.value['parent'] as String)},
    },
  );
  return (renamed, renames);
}
