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

import '../data/library.dart';
import '../l10n/l10n.dart';
import 'cloud_store.dart';
import 'merge.dart';
import 'snapshot.dart';

/// Quanti volumi ha ciascuna parte la prima volta che un dispositivo si
/// collega a una biblioteca che nel cloud c'è già.
typedef FirstSyncInfo = ({int localVolumes, int remoteVolumes});

typedef FirstSyncChooser = Future<FirstSyncChoice?> Function(FirstSyncInfo info);

/// La sincronizzazione cancellerebbe molti volumi da questo dispositivo:
/// prima di farlo si chiede all'utente.
class MassDeleteException extends SyncException {
  MassDeleteException(this.count) : super(tr.syncMassDelete(count));
  final int count;
}

/// Com'è andata una sincronizzazione.
class SyncResult {
  const SyncResult({this.added = 0, this.updated = 0, this.removed = 0, this.uploaded = false, this.cancelled = false});

  /// Volumi e luoghi arrivati, cambiati o tolti su questo dispositivo.
  final int added, updated, removed;

  /// Le modifiche di questo dispositivo sono state mandate al cloud.
  final bool uploaded;

  /// L'utente ha annullato la prima sincronizzazione.
  final bool cancelled;

  bool get receivedChanges => added + updated + removed > 0;

  String get summary {
    if (cancelled) return tr.syncCancelled;
    final parts = <String>[
      if (added > 0) tr.syncNewCount(added),
      if (updated > 0) tr.syncUpdatedCount(updated),
      if (removed > 0) tr.syncRemovedCount(removed),
    ];
    if (parts.isEmpty) return uploaded ? tr.syncUploaded : tr.syncUpToDate;
    return tr.syncFromCloud(parts.join(', '));
  }
}

/// Allinea la biblioteca di questo dispositivo con quella nel cloud.
///
/// Ricorda com'era tutto all'ultima sincronizzazione ("base"): così capisce
/// cosa è cambiato qui e cosa nel cloud, e li unisce volume per volume e
/// campo per campo (vedi [mergeSnapshots]).
class SyncEngine {
  SyncEngine(this.library, this.store);

  final Library library;
  final CloudStore store;

  static const _base = 'base', _version = 'version', _syncedChange = 'syncedChange', _covers = 'coverCache';

  /// Quali campi conosceva l'app che ha salvato [_base] (vedi [FieldsVersions]).
  static const _fields = 'fields';

  /// Dimentica l'ultima sincronizzazione: la prossima sarà come la prima.
  Future<void> reset() async {
    for (final k in [_base, _version, _syncedChange, _fields]) {
      await library.setSyncValue(k, null);
    }
  }

  /// True se questo dispositivo si è già sincronizzato con il cloud attuale.
  Future<bool> get hasSynced async => await library.syncValue(_base) != null;

  /// Sincronizza. [chooseFirst] decide cosa fare se questo dispositivo e il
  /// cloud hanno ciascuno una biblioteca e non si sono mai sincronizzati:
  /// senza, la sincronizzazione si ferma con un [SyncException].
  ///
  /// [onProgress] riceve frasi brevi su cosa sta facendo (la prima volta,
  /// con centinaia di copertine, ci vuole qualche minuto).
  Future<SyncResult> sync({
    FirstSyncChooser? chooseFirst,
    bool allowMassDelete = false,
    void Function(String message)? onProgress,
  }) async {
    void progress(String m) => onProgress?.call(m);
    final baseJson = await library.syncValue(_base);
    SyncSnapshot? base = baseJson == null ? null : SyncSnapshot.fromJson(jsonDecode(baseJson) as Map<String, Object?>);
    final startChange = library.lastChange?.toIso8601String() ?? '';
    // L'ultima sincronizzazione l'ha fatta un'app che non conosceva alcuni
    // campi (prima di un aggiornamento): qui mancano, e si riprendono.
    var localKnew = decodeFieldsVersions(await library.syncValue(_fields));

    // Controllo veloce: niente di nuovo né qui né nel cloud.
    if (base != null && localKnew == currentFieldsVersions) {
      final remoteVersion = await store.libraryVersion();
      if (remoteVersion != null &&
          remoteVersion == await library.syncValue(_version) &&
          startChange == (await library.syncValue(_syncedChange) ?? '')) {
        return const SyncResult();
      }
    }

    var added = 0, updated = 0, removed = 0;
    var uploaded = false;
    for (var attempt = 0; ; attempt++) {
      progress(tr.progressPreparing);
      final local = await _localState();
      progress(tr.progressReading(store.serviceName));
      final remoteFile = await store.readLibrary();
      final remote = remoteFile == null ? null : SyncSnapshot.decode(remoteFile.bytes);

      // ---- Unione
      SyncSnapshot merged;
      var choice = FirstSyncChoice.merge;
      if (base == null || remote == null) {
        // Prima volta (o il file nel cloud è stato cancellato).
        if (remote == null || remote.isEmpty) {
          choice = FirstSyncChoice.useLocal;
        } else if (local.snapshot.isEmpty) {
          choice = FirstSyncChoice.useRemote;
        } else {
          if (chooseFirst == null) {
            throw SyncException(tr.syncChooseFirst);
          }
          final picked = await chooseFirst((
            localVolumes: local.snapshot.volumeCount,
            remoteVolumes: remote.volumeCount,
          ));
          if (picked == null) return const SyncResult(cancelled: true);
          choice = picked;
        }
        switch (choice) {
          case FirstSyncChoice.useLocal:
            merged = local.snapshot.copy();
          case FirstSyncChoice.useRemote:
            // I lettori, se il cloud non li conosce (un'app più vecchia), restano quelli di qui.
            merged = remote!.copy()..people ??= local.snapshot.people;
          case FirstSyncChoice.merge:
            final (renamed, renames) = matchFirstSync(local.snapshot, remote!);
            local.rename(renamed, renames);
            merged = mergeSnapshots(SyncSnapshot(), local.snapshot, remote);
        }
      } else {
        merged = mergeSnapshots(base, local.snapshot, remote, localKnew: localKnew);
      }

      // ---- Protezione: niente eliminazioni in massa senza conferma.
      final deleting = local.snapshot.items.keys.where((u) => !merged.items.containsKey(u)).length;
      if (!allowMassDelete &&
          choice != FirstSyncChoice.useRemote &&
          deleting > 10 &&
          deleting > local.snapshot.items.length * 0.3) {
        throw MassDeleteException(deleting);
      }

      // ---- Copertine che mancano su questo dispositivo.
      Set<String>? remoteCovers;
      final coverBytes = <String, Uint8List>{};
      final missing = merged.coverHashes.where((h) => !local.coverItem.containsKey(h)).toList();
      if (missing.isNotEmpty) {
        remoteCovers ??= await store.listCovers();
        final toDownload = missing.where(remoteCovers.contains).toList();
        var done = 0;
        await _inParallel(toDownload, (hash) async {
          final bytes = await store.readCover(hash);
          if (bytes != null) coverBytes[hash] = bytes;
          progress(tr.progressDownloadingCovers(++done, toDownload.length));
        });
      }
      Future<Uint8List?> coverFor(String hash) async {
        final b = coverBytes[hash];
        if (b != null) return b;
        final id = local.coverItem[hash];
        return id == null ? null : library.cover(id);
      }

      // ---- Applica qui.
      if (!merged.sameAs(local.snapshot)) {
        progress(tr.progressUpdatingLocal);
        final counts = await _apply(merged, local, coverFor);
        added += counts.added;
        updated += counts.updated;
        removed += counts.removed;
      }
      // Da qui i dati di questo dispositivo li ha scritti quest'app.
      localKnew = currentFieldsVersions;

      // ---- Manda al cloud.
      String? newVersion = remoteFile?.version;
      if (remote == null || !merged.sameAs(remote)) {
        remoteCovers ??= await store.listCovers();
        // Prima le copertine, poi il file della biblioteca: così chi lo legge
        // trova già tutte le copertine a cui rimanda.
        final toUpload = merged.coverHashes.difference(remoteCovers).toList();
        var done = 0;
        await _inParallel(toUpload, (hash) async {
          final bytes = await coverFor(hash);
          if (bytes != null) await store.writeCover(hash, bytes);
          progress(tr.progressUploadingCovers(store.serviceName, ++done, toUpload.length));
        });
        remoteCovers.addAll(toUpload);
        // Se un altro dispositivo ha scritto nel frattempo, si rifà l'unione
        // partendo da quello che abbiamo appena unito.
        if (await store.libraryVersion() != remoteFile?.version && attempt < 3) {
          base = remote ?? SyncSnapshot();
          continue;
        }
        progress(tr.progressSaving(store.serviceName));
        newVersion = await store.writeLibrary(merged.encode());
        uploaded = true;
        for (final hash in remoteCovers.difference(merged.coverHashes)) {
          try {
            await store.deleteCover(hash);
          } catch (_) {
            // Una copertina in più nel cloud non fa danni: si riprova la prossima volta.
          }
        }
      }

      await library.setSyncValue(_base, jsonEncode(merged.toJson()));
      await library.setSyncValue(_fields, encodeFieldsVersions(currentFieldsVersions));
      await library.setSyncValue(_version, newVersion);
      await library.setSyncValue(_syncedChange, startChange);
      return SyncResult(added: added, updated: updated, removed: removed, uploaded: uploaded);
    }
  }

  /// Trasferimenti delle copertine contemporanei: molto più veloce che uno
  /// alla volta, senza esagerare con le richieste al servizio.
  static const parallelTransfers = 6;

  static Future<void> _inParallel<T>(List<T> items, Future<void> Function(T item) task) async {
    var next = 0;
    Future<void> worker() async {
      while (next < items.length) {
        await task(items[next++]);
      }
    }

    await Future.wait([for (var i = 0; i < parallelTransfers && i < items.length; i++) worker()]);
  }

  /// La biblioteca di questo dispositivo in forma di sincronizzazione, con
  /// gli id locali di ogni uid e quale volume ha ciascuna copertina.
  Future<_LocalState> _localState() async {
    final cacheJson = await library.syncValue(_covers);
    final cache = cacheJson == null ? <String, Object?>{} : (jsonDecode(cacheJson) as Map).cast<String, Object?>();
    final newCache = <String, Object?>{};
    final raw = await library.rawCovers();
    final locUid = {for (final l in library.locations) l.id: l.uid};
    final state = _LocalState()..snapshot.people = [...library.people];
    for (final l in library.locations) {
      if (l.uid == null) continue;
      state.snapshot.locations[l.uid!] = locationRecord(l, parentUid: locUid[l.parentId]);
      state.locationIds[l.uid!] = l.id!;
    }
    for (final i in library.items) {
      if (i.uid == null) continue;
      String? hash;
      final b64 = raw[i.id];
      if (b64 != null) {
        final fp = _fingerprint(b64);
        final cached = cache[i.uid];
        if (cached is List && cached.length == 2 && cached[0] == fp) {
          hash = cached[1] as String;
        } else {
          hash = coverHash(base64Decode(b64));
        }
        newCache[i.uid!] = [fp, hash];
        state.coverItem[hash] = i.id!;
      }
      state.snapshot.items[i.uid!] = itemRecord(i, locationUid: locUid[i.locationId], cover: hash);
      state.itemIds[i.uid!] = i.id!;
    }
    await library.setSyncValue(_covers, jsonEncode(newCache));
    return state;
  }

  /// Impronta veloce del testo di una copertina, per non ricalcolare ogni
  /// volta quella vera (molto più lenta, soprattutto nel browser).
  static String _fingerprint(String b64) {
    var h1 = 0, h2 = 0;
    for (var i = 0; i < b64.length; i++) {
      final c = b64.codeUnitAt(i);
      h1 = (h1 * 31 + c) % 1000000007;
      h2 = (h2 * 131 + c) % 998244353;
    }
    return '${b64.length}:$h1:$h2';
  }

  Future<({int added, int updated, int removed})> _apply(
    SyncSnapshot merged,
    _LocalState local,
    Future<Uint8List?> Function(String hash) coverFor,
  ) async {
    // Le copertine si leggono prima: dentro la transazione non si può aspettare la rete.
    final covers = <String, Uint8List>{};
    for (final e in merged.items.entries) {
      final hash = e.value['cover'];
      if (hash is String && local.snapshot.items[e.key]?['cover'] != hash) {
        final bytes = await coverFor(hash);
        if (bytes != null) covers[hash] = bytes;
      }
    }
    var added = 0, updated = 0, removed = 0;
    await library.applySync((w) async {
      final people = merged.people;
      if (people != null && !deepEquals(people, local.snapshot.people)) await w.putPeople(people);
      final locIds = {...local.locationIds};
      for (final uid in merged.locations.keys) {
        if (!locIds.containsKey(uid)) {
          locIds[uid] = await w.addLocation({'uid': uid, 'name': ''});
        }
      }
      for (final e in merged.locations.entries) {
        final before = local.snapshot.locations[e.key];
        final same = before != null && sameContent(before, e.value);
        if (same && !local.renamed.contains(e.key)) continue;
        await w.putLocation(locIds[e.key]!, locationFromRecord(e.key, e.value, parentId: locIds[e.value['parent']]));
        if (before == null) {
          added++;
        } else if (!same) {
          updated++;
        }
      }
      for (final e in local.locationIds.entries) {
        if (!merged.locations.containsKey(e.key)) {
          await w.deleteLocation(e.value);
          removed++;
        }
      }
      for (final e in merged.items.entries) {
        final before = local.snapshot.items[e.key];
        final same = before != null && sameContent(before, e.value);
        if (same && !local.renamed.contains(e.key)) continue;
        final map = itemFromRecord(e.key, e.value, locationId: locIds[e.value['location']]);
        final id = local.itemIds[e.key] ?? await w.addItem(map);
        await w.putItem(id, map);
        final hash = e.value['cover'];
        if (hash != before?['cover']) {
          if (hash is! String) {
            await w.deleteCover(id);
          } else if (covers[hash] != null) {
            await w.putCover(id, covers[hash]!);
          }
        }
        if (before == null) {
          added++;
        } else if (!same) {
          updated++;
        }
      }
      for (final e in local.itemIds.entries) {
        if (!merged.items.containsKey(e.key)) {
          await w.deleteItem(e.value);
          removed++;
        }
      }
    });
    return (added: added, updated: updated, removed: removed);
  }
}

class _LocalState {
  SyncSnapshot snapshot = SyncSnapshot();
  final itemIds = <String, int>{};
  final locationIds = <String, int>{};

  /// Per ogni impronta di copertina, un volume di qui che ce l'ha.
  final coverItem = <String, int>{};

  /// Uid presi dal cloud nell'abbinamento della prima volta: vanno riscritti
  /// qui anche se il contenuto è uguale.
  final renamed = <String>{};

  /// Dopo l'abbinamento della prima volta alcuni uid cambiano.
  void rename(SyncSnapshot renamedSnapshot, Map<String, String> renames) {
    snapshot = renamedSnapshot;
    for (final ids in [itemIds, locationIds]) {
      for (final e in renames.entries) {
        final id = ids.remove(e.key);
        if (id != null) ids[e.value] = id;
        renamed.add(e.value);
      }
    }
  }
}
