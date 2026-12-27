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
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:sembast/sembast.dart';

import '../l10n/l10n.dart';
import '../lookup/online_lookup.dart';
import '../models/book_size.dart';
import '../models/furniture.dart';
import '../models/item.dart';
import '../models/location.dart';
import '../version.dart';
import 'uid.dart';

/// Biblioteca locale: tiene libri, riviste e luoghi in memoria e li salva
/// su sembast (un file su Android, IndexedDB sul web).
class Library extends ChangeNotifier {
  Library(this._db);

  final Database _db;

  @visibleForTesting
  Database get dbForTests => _db;
  final _itemsStore = intMapStoreFactory.store('items');
  final _covers = StoreRef<int, String>('covers');
  final _locationsStore = intMapStoreFactory.store('locations');
  final _meta = StoreRef<String, String>('meta');

  DateTime? _lastBackup, _lastChange;
  int _legalNotesAccepted = 0;

  /// La versione delle note legali che l'utente ha accettato su questo
  /// dispositivo (0 se non le ha ancora accettate).
  int get legalNotesAccepted => _legalNotesAccepted;

  /// Quando è stato salvato l'ultimo backup e quando è cambiato qualcosa.
  DateTime? get lastBackup => _lastBackup;
  DateTime? get lastChange => _lastChange;

  /// Vero se ci sono modifiche non ancora salvate in un backup da più di
  /// qualche giorno (o mai salvate).
  bool get backupDue {
    if (_items.isEmpty || _lastChange == null) return false;
    final last = _lastBackup;
    if (last == null) return true;
    return _lastChange!.isAfter(last) && DateTime.now().difference(last).inDays >= 7;
  }

  List<Item> _items = [];
  List<Location> _locations = [];

  List<Item> get items => List.unmodifiable(_items);
  List<Location> get locations => List.unmodifiable(_locations);

  Future<void> load() async {
    _lastBackup = DateTime.tryParse(await _meta.record('lastBackup').get(_db) ?? '');
    _lastChange = DateTime.tryParse(await _meta.record('lastChange').get(_db) ?? '');
    _legalNotesAccepted = int.tryParse(await _meta.record('legalNotesAccepted').get(_db) ?? '') ?? 0;
    _people = _cleanNames([
      for (final n in (jsonDecode(await _meta.record('people').get(_db) ?? '[]') as List))
        if (n is String) n,
    ]);
    final records = await _itemsStore.find(_db);
    _items = [for (final r in records) Item.fromMap(r.value, id: r.key)];
    final locs = await _locationsStore.find(_db);
    _locations = [for (final r in locs) Location.fromMap(r.value, id: r.key)];
    await _assignMissingUids();
    language.value = await _meta.record('language').get(_db);
    _viewSettings = await _meta.record('view').get(_db);
    _shelvesView = await _meta.record('shelvesView').get(_db);
    // La ricerca online è accesa solo con il consenso, dato con la domanda
    // alla prima ricerca o con l'interruttore in ⋮ › Privacy.
    _onlineLookupConsent = OnlineLookupConsent.decode(await _meta.record('onlineLookupConsent').get(_db));
    onlineLookup.value = _onlineLookupConsent?.granted ?? false;
    onlineLookupAsked.value = _onlineLookupConsent != null;
    _sort();
    // Librerie i cui ripiani non hanno ancora il loro luogo (o ne hanno uno
    // che non corrisponde a nessun ripiano): si allineano.
    // Anche quelle con un nome automatico che non è più giusto: le mensole a
    // parete, fino alla 1.1.3, si chiamavano «Ripiano» come quelle dei mobili.
    for (final b in _locations.where((l) => l.isBookcase).toList()) {
      final children = childrenOf(b.id);
      final auto = autoShelfNames(b);
      if (b.allShelves.any((s) => !children.any((c) => c.shelfKey == s.key)) ||
          children.any((c) => c.shelfKey == -1) ||
          children.any((c) => isAutoShelfName(c.name, b) && auto[c.shelfKey] != null && auto[c.shelfKey] != c.name)) {
        await saveBookcase(b);
      }
    }
    notifyListeners();
    unawaited(fillCoverColors());
  }

  /// Segna che i dati sono cambiati (per il promemoria del backup) e avvisa le schermate.
  void _changed() {
    _lastChange = DateTime.now();
    _meta.record('lastChange').put(_db, _lastChange!.toIso8601String());
    notifyListeners();
    unawaited(fillCoverColors());
  }

  @override
  void notifyListeners() {
    _calibration = null;
    super.notifyListeners();
  }

  /// Da chiamare dopo aver salvato un backup.
  Future<void> markBackedUp() async {
    _lastBackup = DateTime.now();
    await _meta.record('lastBackup').put(_db, _lastBackup!.toIso8601String());
    notifyListeners();
  }

  /// Segna che l'utente ha accettato le note legali nella [version] indicata.
  Future<void> acceptLegalNotes(int version) async {
    _legalNotesAccepted = version;
    await _meta.record('legalNotesAccepted').put(_db, '$version');
    await _meta.record('legalNotesAcceptedAt').put(_db, DateTime.now().toIso8601String());
    notifyListeners();
  }

  // ------------------------------------------------------------------ backup

  /// Tutti i dati, pronti per un file di backup: oggetti e luoghi con i loro
  /// identificativi, più le copertine.
  Future<({List<Map<String, Object?>> items, List<Map<String, Object?>> locations, Map<int, Uint8List> covers})>
      exportData() async {
    final covers = <int, Uint8List>{};
    for (final r in await _covers.find(_db)) {
      covers[r.key] = base64Decode(r.value);
    }
    return (
      items: [for (final i in _items) {'id': i.id, ...i.toMap()}],
      locations: [for (final l in _locations) {'id': l.id, ...l.toMap()}],
      covers: covers,
    );
  }

  /// Sostituisce tutta la biblioteca con quella di un backup.
  Future<void> replaceAll({
    required List<Map<String, Object?>> items,
    required List<Map<String, Object?>> locations,
    required Map<int, Uint8List> covers,
    List<String> people = const [],
  }) async {
    await _meta.record('people').put(_db, jsonEncode(_cleanNames(people)));
    await _db.transaction((txn) async {
      await _itemsStore.delete(txn);
      await _covers.delete(txn);
      await _locationsStore.delete(txn);
      for (final m in locations) {
        await _locationsStore.record((m['id'] as num).toInt()).put(txn, {...m}..remove('id'));
      }
      for (final m in items) {
        await _itemsStore.record((m['id'] as num).toInt()).put(txn, {...m}..remove('id'));
      }
      for (final e in covers.entries) {
        await _covers.record(e.key).put(txn, base64Encode(e.value));
      }
    });
    await load();
    _changed();
  }

  void _sort() => _items.sort((a, b) => a.displayTitle.toLowerCase().compareTo(b.displayTitle.toLowerCase()));

  /// Tutti i tag usati, in ordine alfabetico, con quanti volumi li hanno.
  Map<String, int> get tags {
    final counts = <String, int>{};
    for (final i in _items) {
      for (final t in i.tags) {
        counts[t] = (counts[t] ?? 0) + 1;
      }
    }
    final keys = counts.keys.toList()..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return {for (final k in keys) k: counts[k]!};
  }

  /// I negozi già scritti nei dati di acquisto, in ordine alfabetico (per i
  /// suggerimenti nel modulo). Uno scritto con maiuscole diverse conta una
  /// volta, come lo si è scritto più spesso.
  List<String> get purchaseStores => _suggestions((i) => i.purchaseStore);

  /// Da chi o da dove sono stati presi i volumi «Letti in prestito», e a chi sono
  /// stati ceduti gli altri: i suggerimenti per i campi del modulo.
  List<String> get borrowedFromSuggestions => _suggestions((i) => i.borrowedFrom);
  List<String> get goneToSuggestions => _suggestions((i) => i.goneTo);

  /// I valori già scritti in un campo, senza ripetizioni (maiuscole e
  /// minuscole contano come uguali: vince la grafia più usata), in ordine.
  List<String> _suggestions(String? Function(Item) field) {
    final counts = <String, Map<String, int>>{};
    for (final i in _items) {
      final s = field(i)?.trim();
      if (s == null || s.isEmpty) continue;
      final spellings = counts.putIfAbsent(s.toLowerCase(), () => {});
      spellings[s] = (spellings[s] ?? 0) + 1;
    }
    return [
      for (final spellings in counts.values) spellings.entries.reduce((a, b) => b.value > a.value ? b : a).key,
    ]..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
  }

  Item? byId(int id) => _items.where((b) => b.id == id).firstOrNull;

  // ----------------------------------------------------------------- vista

  String? _viewSettings;

  /// Come si vedono i volumi in «Libri» su questo dispositivo (vedi
  /// ViewSettings in lib/ui/view_settings.dart). Non si sincronizza.
  String? get viewSettings => _viewSettings;

  Future<void> setViewSettings(String value) async {
    _viewSettings = value;
    await _meta.record('view').put(_db, value);
  }

  String? _shelvesView;

  /// Come si vedono stanze e mobili in «Librerie» su questo dispositivo:
  /// 'list' (elenco, il modo di partenza) o 'drawings' (tutta la casa, o la
  /// stanza, con i mobili disegnati). Non si sincronizza.
  String? get shelvesView => _shelvesView;

  Future<void> setShelvesView(String value) async {
    _shelvesView = value;
    await _meta.record('shelvesView').put(_db, value);
  }

  // ---------------------------------------------------------------- lettori

  List<String> _people = [];

  /// I lettori (scheda «Lettori»), nell'ordine scelto. Vuoto: la biblioteca
  /// è di una persona sola e i campi «Di chi è» e «Letto da» non compaiono.
  /// Si sincronizzano con il resto della biblioteca.
  List<String> get people => List.unmodifiable(_people);
  bool get shared => _people.isNotEmpty;

  /// [names] senza spazi in più, nomi vuoti o ripetuti.
  static List<String> _cleanNames(Iterable<String> names) => {
        for (final n in names)
          if (n.trim().isNotEmpty) n.trim(),
      }.toList();

  Future<void> setPeople(List<String> names) async {
    _people = _cleanNames(names);
    await _meta.record('people').put(_db, jsonEncode(_people));
    _changed();
  }

  Future<void> addPerson(String name) => setPeople([..._people, name]);

  /// Cambia il nome di una persona, anche in tutti i volumi.
  Future<void> renamePerson(String from, String to) async {
    to = to.trim();
    if (to.isEmpty || to == from) return;
    List<String> swap(List<String> l) => {for (final n in l) n == from ? to : n}.toList();
    await saveAll([
      for (final i in _items)
        if (i.owners.contains(from) || i.readBy.contains(from))
          i.copy()
            ..owners = swap(i.owners)
            ..readBy = swap(i.readBy)
            ..readOn = {for (final e in i.readOn.entries) e.key == from ? to : e.key: e.value},
    ]);
    await setPeople([for (final n in _people) n == from ? to : n]);
  }

  /// Toglie una persona dall'elenco e da tutti i volumi (i volumi restano).
  Future<void> removePerson(String name) async {
    await saveAll([
      for (final i in _items)
        if (i.owners.contains(name) || i.readBy.contains(name))
          i.copy()
            ..owners = ([...i.owners]..remove(name))
            ..setReadBy(name, false),
    ]);
    await setPeople([..._people]..remove(name));
  }

  /// [names] nell'ordine dell'elenco dei lettori (chi non c'è va in fondo).
  List<String> inPeopleOrder(List<String> names) {
    int pos(String n) => _people.contains(n) ? _people.indexOf(n) : _people.length;
    return [...names]..sort((a, b) => pos(a).compareTo(pos(b)));
  }

  /// Quanti volumi ha (o ha letto) [name].
  int ownedBy(String name) => _items.where((i) => !i.wishlist && i.owners.contains(name)).length;
  int readByCount(String name) => _items.where((i) => !i.wishlist && i.readBy.contains(name)).length;

  /// Quanti volumi ci sono, compresi quelli letti in prestito e ceduti:
  /// tutti tranne la lista desideri (come il filtro «Tutti»).
  int get volumeCount => _items.where((i) => !i.wishlist).length;

  // ---------------------------------------------------------------- oggetti

  /// Salva [item]; con [cover] gli mette quella copertina, con
  /// [removeCover] gli toglie quella che ha (anche nel cloud, alla prossima
  /// sincronizzazione).
  Future<Item> save(Item item, {Uint8List? cover, bool removeCover = false}) async {
    if (cover != null) {
      item.coverColor = await _colorOf(cover);
    } else if (removeCover) {
      item
        ..hasCover = false
        ..coverColor = null;
    }
    await _db.transaction((txn) async {
      await _put(txn, item, cover);
      if (cover == null && removeCover) await _covers.record(item.id!).delete(txn);
    });
    _items.removeWhere((b) => b.id == item.id);
    _items.add(item);
    _sort();
    _changed();
    return item;
  }

  Future<void> _put(Transaction txn, Item item, Uint8List? cover) async {
    item.uid ??= newUid();
    if (cover != null) item.hasCover = true;
    if (item.id == null) {
      item.id = await _itemsStore.add(txn, item.toMap());
    } else {
      await _itemsStore.record(item.id!).put(txn, item.toMap());
    }
    if (cover != null) await _covers.record(item.id!).put(txn, base64Encode(cover));
  }

  Future<void> delete(Item item) async {
    if (item.id == null) return;
    await _db.transaction((txn) async {
      await _itemsStore.record(item.id!).delete(txn);
      await _covers.record(item.id!).delete(txn);
    });
    _items.removeWhere((b) => b.id == item.id);
    _changed();
  }

  /// Aggiunge in un colpo solo le copertine trovate con «Cerca le copertine
  /// mancanti» (id del volume → immagine). Una copertina va solo a un volume
  /// che c'è ancora e non ne ha: quelle che ci sono già non si toccano mai,
  /// anche se sono arrivate nel frattempo (per esempio da un altro
  /// dispositivo). Restituisce quante copertine ha aggiunto.
  Future<int> addCovers(Map<int, Uint8List> covers) async {
    final colors = <int, int?>{};
    for (final MapEntry(key: id, value: bytes) in covers.entries) {
      if (byId(id) case final item? when !item.hasCover) colors[id] = await _colorOf(bytes);
    }
    // Si ricontrolla dopo aver ricavato i colori, sull'oggetto attuale.
    final added = [
      for (final MapEntry(key: id, value: color) in colors.entries)
        if (byId(id) case final item? when !item.hasCover) (item..coverColor = color, covers[id]!),
    ];
    if (added.isEmpty) return 0;
    await _db.transaction((txn) async {
      for (final (item, bytes) in added) {
        await _put(txn, item, bytes);
      }
    });
    _changed();
    return added.length;
  }

  Future<Uint8List?> cover(int id) async {
    final s = await _covers.record(id).get(_db);
    return s == null ? null : base64Decode(s);
  }

  /// Aggiunge in blocco gli oggetti importati, saltando quelli già presenti
  /// (stesso id del vecchio archivio, oppure stesso ISBN o titolo e autori).
  /// Più copie dello stesso libro nello stesso file vengono tenute.
  /// Una posizione testuale importata diventa un luogo di primo livello;
  /// se ha più livelli («Studio › Ripiano A») ogni livello sta dentro il
  /// precedente.
  /// Restituisce quanti oggetti sono stati aggiunti.
  Future<int> addAll(List<(Item, Uint8List?)> incoming) async {
    final legacy = {
      for (final b in _items)
        if (b.legacyId != null) b.legacyId,
    };
    final keys = {for (final b in _items) _dedupKey(b)};
    bool exists(Item b) => b.legacyId != null ? legacy.contains(b.legacyId) : keys.contains(_dedupKey(b));
    final added = await _insert([
      for (final (item, cover) in incoming)
        if (!exists(item)) (item, cover),
    ]);
    return added.length;
  }

  /// Aggiunge i volumi scelti da un elenco importato, anche quelli che ci sono
  /// già (sono altre copie). I nomi in «Di chi è» e «Letto da» che non sono
  /// ancora tra i lettori ci entrano. [undoImport] li toglie di nuovo.
  Future<ImportedVolumes> addListed(List<Item> items) async {
    final before = {for (final l in _locations) l.id};
    final added = await _insert([for (final i in items) (i, null)]);
    final names = [
      for (final i in added) ...[...i.owners, ...i.readBy],
    ];
    if (names.any((n) => !_people.contains(n))) await setPeople([..._people, ...names]);
    return ImportedVolumes(added, [
      for (final l in _locations)
        if (!before.contains(l.id)) l,
    ]);
  }

  /// Toglie i volumi di un'importazione e i luoghi creati per loro, se
  /// intanto non ci si è messo altro.
  Future<void> undoImport(ImportedVolumes imported) async {
    await deleteAll(imported.items);
    for (final place in imported.places.reversed) {
      if (location(place.id) != null && childrenOf(place.id).isEmpty && itemsAt(place.id!).isEmpty) {
        await deleteLocation(place);
      }
    }
  }

  Future<List<Item>> _insert(List<(Item, Uint8List?)> incoming) async {
    final added = <Item>[];
    await _db.transaction((txn) async {
      for (final (item, cover) in incoming) {
        item.id = null;
        final placement = item.legacyPlacement?.trim();
        if (placement != null && placement.isNotEmpty && item.locationId == null) {
          item.locationId = (await _findOrCreatePlacement(txn, placement)).id;
        }
        await _put(txn, item, cover);
        added.add(item);
      }
      // Un elenco può dire anche il posto sul ripiano: i nuovi volumi vanno
      // in quell'ordine, a destra di quelli che c'erano.
      final ordered = {
        for (final i in added)
          if (i.shelfPosition != null) i.locationId,
      };
      for (final id in ordered.nonNulls) {
        final fresh = added.where((i) => i.locationId == id).toList();
        final places = {for (final (n, i) in fresh.indexed) i: (i.shelfPosition ?? 1 << 30, n)};
        fresh.sort((a, b) {
          final (pa, na) = places[a]!;
          final (pb, nb) = places[b]!;
          return pa != pb ? pa.compareTo(pb) : na.compareTo(nb);
        });
        for (final (n, i) in [...itemsAt(id), ...fresh].indexed) {
          if (i.shelfPosition == n + 1) continue;
          i.shelfPosition = n + 1;
          await _put(txn, i, null);
        }
      }
    });
    _items.addAll(added);
    _sort();
    _changed();
    return added;
  }

  static String _dedupKey(Item b) {
    final isbn = b.isbn?.replaceAll(RegExp(r'[^0-9Xx]'), '');
    if (isbn != null && isbn.isNotEmpty) return 'isbn:$isbn';
    final issue = b.isMagazine ? b.issueNumber ?? '' : '';
    return 'title:${b.title.toLowerCase().trim()}|$issue|${b.authors.map((a) => a.toLowerCase()).join(',')}';
  }

  // ------------------------------------------------------------------ luoghi

  Location? location(int? id) => id == null ? null : _locations.where((l) => l.id == id).firstOrNull;

  /// Luoghi contenuti direttamente in [parentId] (null = primo livello), in ordine.
  List<Location> childrenOf(int? parentId) =>
      _locations.where((l) => l.parentId == parentId).toList()..sort((a, b) => a.order.compareTo(b.order));

  /// Catena dal primo livello fino al luogo indicato.
  List<Location> pathOf(int? id) {
    final path = <Location>[];
    var current = location(id);
    while (current != null && path.length < 32) {
      path.insert(0, current);
      current = location(current.parentId);
    }
    return path;
  }

  String pathLabel(int? id) => pathOf(id).map((l) => l.label).join(' › ');

  /// Il luogo e tutti quelli che contiene, a ogni livello.
  Set<int> subtreeIds(int id) {
    final ids = <int>{id};
    var frontier = [id];
    while (frontier.isNotEmpty) {
      final next = [
        for (final l in _locations)
          if (frontier.contains(l.parentId) && ids.add(l.id!)) l.id!,
      ];
      frontier = next;
    }
    return ids;
  }

  /// Oggetti in questo luogo (non nei sotto-luoghi), in ordine sul ripiano.
  List<Item> itemsAt(int locationId) {
    final list = _items.where((i) => i.locationId == locationId).toList();
    list.sort((a, b) {
      final pa = a.shelfPosition ?? 1 << 30, pb = b.shelfPosition ?? 1 << 30;
      return pa != pb ? pa.compareTo(pb) : a.displayTitle.compareTo(b.displayTitle);
    });
    return list;
  }

  int countIn(int locationId) {
    final ids = subtreeIds(locationId);
    return _items.where((i) => ids.contains(i.locationId)).length;
  }

  Future<Location> saveLocation(Location loc) async {
    await _db.transaction((txn) => _putLocation(txn, loc));
    _locations.removeWhere((l) => l.id == loc.id);
    _locations.add(loc);
    _changed();
    return loc;
  }

  /// Salva una libreria disegnata e ne allinea i ripiani: crea quelli nuovi,
  /// toglie quelli eliminati (i loro volumi passano alla libreria) e aggiorna
  /// i nomi automatici. I nomi scelti dall'utente restano, salvo quelli
  /// indicati in [names] (chiave del ripiano › nome; vuoto = automatico).
  ///
  /// Con [collectLoose] i volumi che erano nel mobile ma in nessuna delle sue
  /// parti, se la parte è una sola, passano lì (vedi [placeLoose]).
  Future<Location> saveBookcase(Location bookcase, {Map<int, String>? names, bool collectLoose = false}) async {
    await saveLocation(bookcase);
    final keys = {for (final s in bookcase.allShelves) s.key};
    for (final extra in childrenOf(bookcase.id).where((l) => l.isBookcaseShelf && !keys.contains(l.shelfKey)).toList()) {
      await deleteLocation(extra);
    }
    final auto = autoShelfNames(bookcase);
    var order = 0;
    await _db.transaction((txn) async {
      for (final MapEntry(key: key, value: name) in auto.entries) {
        final chosen = names?[key]?.trim();
        var loc = shelfByKey(bookcase.id!, key);
        if (loc == null) {
          loc = Location(name: chosen == null || chosen.isEmpty ? name : chosen, parentId: bookcase.id, shelfKey: key);
          await _putLocation(txn, loc);
          loc.order = order;
          await _putLocation(txn, loc);
          _locations.add(loc);
        } else {
          final newName = chosen != null
              ? (chosen.isEmpty ? name : chosen)
              : (isAutoShelfName(loc.name, bookcase) ? name : loc.name);
          if (loc.order != order || loc.name != newName) {
            loc
              ..order = order
              ..name = newName;
            await _putLocation(txn, loc);
          }
        }
        order++;
      }
    });
    if (collectLoose && bookcase.allShelves.length == 1) await placeLoose(bookcase);
    _changed();
    return bookcase;
  }

  /// La prima parte di un mobile disegnato, nell'ordine in cui si leggono
  /// (dall'alto in basso); null se il mobile non è disegnato.
  Location? firstPart(Location furniture) {
    final key = furniture.sides?.expand((s) => s.ordered).firstOrNull?.key;
    return key == null || furniture.id == null ? null : shelfByKey(furniture.id!, key);
  }

  /// I ripiani o le parti di [furniture] nell'ordine in cui si leggono: lato
  /// per lato, dall'alto in basso e da sinistra a destra.
  List<Location> shelvesInOrder(Location furniture) => furniture.sides == null
      ? childrenOf(furniture.id)
      : [
          for (final side in furniture.sides!)
            for (final s in side.ordered) ?shelfByKey(furniture.id!, s.key),
        ];

  /// [shelf] e i ripiani che gli stanno sotto, dall'alto in basso. In un mobile
  /// a colonne si scende nella stessa colonna, senza passare a quella accanto.
  List<Location> shelvesDown(Location shelf) {
    final furniture = location(shelf.parentId);
    if (furniture == null || !shelf.isBookcaseShelf) return [shelf];
    if (furniture.sides == null) return childrenOf(furniture.id).skipWhile((l) => l.id != shelf.id).toList();
    final column = [shelf];
    for (final side in furniture.sides!) {
      var above = side.shelves.where((s) => shelfByKey(furniture.id!, s.key)?.id == shelf.id).firstOrNull;
      while (above != null) {
        final from = above;
        // Il primo più in basso che sta, almeno per metà, sotto questo.
        above = side.ordered.where((s) {
          final shared =
              min(s.xCm + s.widthCm, from.xCm + from.widthCm) - max(s.xCm, from.xCm);
          return s.yCm < from.yCm - 0.5 && shared >= min(s.widthCm, from.widthCm) / 2;
        }).firstOrNull;
        if (above != null) column.add(shelfByKey(furniture.id!, above.key)!);
      }
    }
    return column;
  }

  /// Mette nella prima parte di [furniture], in fondo a destra, i volumi che
  /// stanno nel mobile senza un ripiano: nel disegno non si vedrebbero.
  Future<void> placeLoose(Location furniture) async {
    final part = firstPart(furniture), loose = itemsAt(furniture.id!);
    if (part != null && loose.isNotEmpty) await moveAll(loose, part.id);
  }

  /// Il nome automatico di ogni ripiano di [bookcase] (chiave › nome), in
  /// ordine di lettura: lato per lato, dall'alto in basso e da sinistra.
  /// In un mobile con la sua forma dipende da che cos'è: «Sul piano»,
  /// «Cassetto 2», «Vano 1», «Tasca 1»...
  static Map<int, String> autoShelfNames(Location bookcase) {
    final sides = bookcase.sides ?? const <BookcaseSide>[];
    if (bookcase.shape case final shape?) {
      final side = sides.single, ordered = side.ordered;
      final parts = {for (final s in ordered) s.key: shape.partOf(side, s)};
      final seen = <FurniturePart, int>{};
      return {
        for (final s in ordered)
          s.key: _partName(
            shape.type,
            parts[s.key]!,
            seen[parts[s.key]!] = (seen[parts[s.key]!] ?? 0) + 1,
            alone: parts.values.where((p) => p == parts[s.key]).length == 1,
          ),
      };
    }
    return {
      for (final (si, side) in sides.indexed)
        for (final (ri, spec) in side.ordered.indexed)
          spec.key: shelfName(sides.length, si + 1, ri + 1, wall: !side.framed),
    };
  }

  /// Dà a [bookcase] un'altra forma: quella di [plan], oppure ([plan] null) i
  /// lati [sides] di una libreria o di un gruppo di mensole. I volumi restano:
  /// i posti nuovi prendono quelli dei ripiani di prima, nello stesso ordine
  /// (prima quelli che non sono vuoti). Restituisce una copia non salvata, da
  /// passare a [saveBookcase] con gli stessi [names].
  ({Location bookcase, Map<int, String> names}) reshaped(
    Location bookcase, {
    FurniturePlan? plan,
    List<BookcaseSide>? sides,
  }) {
    final out = bookcase.copy();
    final old = [
      for (final side in bookcase.sides ?? const <BookcaseSide>[])
        for (final s in side.ordered) s.key,
    ];
    bool used(int key) {
      final shelf = bookcase.id == null ? null : shelfByKey(bookcase.id!, key);
      return shelf != null && countIn(shelf.id!) > 0;
    }

    final count = plan == null
        ? sides!.fold(0, (n, s) => n + s.shelves.length)
        : plan.build().sides.fold(0, (n, s) => n + s.shelves.length);
    // Se i posti non bastano per tutti i ripiani di prima, restano quelli con
    // dei volumi; l'ordine, dall'alto in basso, non cambia.
    final chosen = [...old.where(used), ...old.where((k) => !used(k))].take(count).toSet();
    final keep = old.where(chosen.contains).toList();
    // Le chiavi nuove non riusano mai quelle dei ripiani che spariscono.
    final next = bookcase.nextShelfKey;
    if (plan != null) {
      final built = plan.build(keys: keep, nextKey: next);
      out
        ..sides = built.sides
        ..furniture = built.furniture;
    } else {
      var i = 0, fresh = next;
      out
        ..furniture = null
        ..sides = [
          for (final side in sides!)
            BookcaseSide(widthCm: side.widthCm, heightCm: side.heightCm, framed: side.framed, shelves: [
              for (final s in side.ordered)
                ShelfSpec(
                  key: i < keep.length ? keep[i++] : fresh++,
                  xCm: s.xCm,
                  yCm: s.yCm,
                  widthCm: s.widthCm,
                  heightCm: s.heightCm,
                  autoHeight: s.autoHeight,
                ),
            ])
              ..resolveHeights(),
        ];
    }
    // I nomi automatici di prima («Ripiano 2») diventano quelli nuovi
    // («Cassetto 1»); quelli scelti dall'utente restano.
    final auto = autoShelfNames(bookcase);
    return (
      bookcase: out,
      names: {
        for (final MapEntry(:key, :value) in auto.entries)
          if (bookcase.id != null && shelfByKey(bookcase.id!, key)?.name == value) key: '',
      },
    );
  }

  /// [bookcase] disegnata come una libreria ([framed]) o come delle mensole a
  /// parete: cambia solo il disegno, i ripiani con le loro misure e i loro
  /// volumi restano dove sono. Restituisce una copia non salvata.
  static Location withFrame(Location bookcase, {required bool framed}) {
    final out = bookcase.copy()..furniture = null;
    for (final side in out.sides!) {
      side
        ..framed = framed
        ..resolveHeights();
    }
    return out;
  }

  /// Rimette il nome automatico a un ripiano di una libreria disegnata.
  Future<void> resetShelfName(Location shelf) async {
    final bookcase = location(shelf.parentId);
    final name = bookcase == null ? null : autoShelfNames(bookcase)[shelf.shelfKey];
    if (name == null || name == shelf.name) return;
    await saveLocation(shelf..name = name);
  }

  /// Nome automatico di un ripiano ([wall]: di una mensola a parete). Si
  /// salva sempre in italiano, così è uguale su tutti i dispositivi
  /// sincronizzati qualunque sia la loro lingua; sullo schermo si mostra
  /// tradotto (vedi [LocationLabel.label]).
  static String shelfName(int sides, int side, int index, {bool wall = false}) => sides == 1
      ? '${wall ? 'Mensola' : 'Ripiano'} $index'
      : 'Lato $side, ${wall ? 'mensola' : 'ripiano'} $index';

  /// Il nome automatico di un posto di un mobile con la sua forma. I ripiani
  /// di scaffali, armadi e vetrinette si chiamano come quelli di una libreria
  /// e hanno lo stesso numero; gli altri hanno un nome che le versioni
  /// dell'app fino alla 1.1.12 lasciano com'è, così due dispositivi con
  /// versioni diverse non se lo cambiano a vicenda.
  static String _partName(FurnitureType type, FurniturePart part, int index, {required bool alone}) => switch (part) {
        FurniturePart.top => alone ? 'Sul piano' : 'Sul piano $index',
        FurniturePart.drawer => alone ? 'Cassetto' : 'Cassetto $index',
        FurniturePart.pocket => alone ? 'Tasca' : 'Tasca $index',
        FurniturePart.inside => alone ? 'Interno' : 'Interno $index',
        FurniturePart.shelf when type.hasTop => alone ? 'Vano' : 'Vano $index',
        FurniturePart.shelf => 'Ripiano $index',
      };

  static final _autoName = RegExp(r'^(?:(?:Lato|Colonna) (\d+), (ripiano|mensola)|(Ripiano|Mensola)) (\d+)$');
  static final _autoPartName = RegExp(r'^(Sul piano|Cassetto|Tasca|Interno|Vano)(?: (\d+))?$');

  /// Se [name] è un nome automatico per un ripiano di [bookcase]. «Cassetto 1»
  /// e simili lo sono solo in un mobile con la sua forma: in una libreria
  /// quel nome l'ha scritto l'utente.
  static bool isAutoShelfName(String name, [Location? bookcase]) =>
      _autoName.hasMatch(name) || (bookcase?.shape != null && _autoPartName.hasMatch(name));

  /// Il ripiano di una libreria con la chiave [key], se esiste.
  Location? shelfByKey(int bookcaseId, int key) =>
      _locations.where((l) => l.parentId == bookcaseId && l.shelfKey == key).firstOrNull;

  /// Quanti volumi stanno sui ripiani che sparirebbero dando a [bookcase] i lati [sides].
  int volumesOnRemovedShelves(Location bookcase, List<BookcaseSide> sides) {
    final keys = {for (final s in sides.expand((s) => s.shelves)) s.key};
    return childrenOf(bookcase.id)
        .where((l) => l.isBookcaseShelf && !keys.contains(l.shelfKey))
        .fold(0, (n, l) => n + countIn(l.id!));
  }

  Future<void> _putLocation(DatabaseClient txn, Location loc) async {
    loc.uid ??= newUid();
    if (loc.id == null) {
      loc.order = childrenOf(loc.parentId).length;
      loc.id = await _locationsStore.add(txn, loc.toMap());
    } else {
      await _locationsStore.record(loc.id!).put(txn, loc.toMap());
    }
  }

  Future<Location> _findOrCreateLocation(Transaction txn, String name, {int? parentId}) async {
    // Un elenco salvato da Katáloga in inglese dice «Shelf 1» per «Ripiano 1».
    final wanted = name.toLowerCase();
    final found = _locations
        .where((l) => l.parentId == parentId && (l.name.toLowerCase() == wanted || l.label.toLowerCase() == wanted))
        .firstOrNull;
    if (found != null) return found;
    final loc = Location(name: name, parentId: parentId);
    await _putLocation(txn, loc);
    _locations.add(loc);
    return loc;
  }

  /// Il luogo indicato da una posizione importata, anche su più livelli
  /// separati da [placementSeparator]; i luoghi che mancano vengono creati.
  Future<Location> _findOrCreatePlacement(Transaction txn, String placement) async {
    Location? loc;
    for (final name in placement.split(placementSeparator)) {
      if (name.trim().isEmpty) continue;
      loc = await _findOrCreateLocation(txn, name.trim(), parentId: loc?.id);
    }
    return loc ?? await _findOrCreateLocation(txn, placement);
  }

  /// Elimina un luogo con tutto ciò che contiene. Gli oggetti che si
  /// trovavano lì risalgono al luogo superiore (o restano senza posizione).
  Future<void> deleteLocation(Location loc) async {
    final ids = subtreeIds(loc.id!);
    final moved = <Item>[];
    await _db.transaction((txn) async {
      for (final item in _items.where((i) => ids.contains(i.locationId))) {
        item
          ..locationId = loc.parentId
          ..shelfPosition = null;
        await _itemsStore.record(item.id!).put(txn, item.toMap());
        moved.add(item);
      }
      for (final id in ids) {
        await _locationsStore.record(id).delete(txn);
      }
    });
    _locations.removeWhere((l) => ids.contains(l.id));
    _changed();
  }

  /// Sposta [item] al posto [index] (da 0, contando da sinistra) del ripiano
  /// dove già si trova, come quando lo si trascina tra altri due volumi: gli
  /// altri scorrono per fargli spazio e vengono rinumerati.
  ///
  /// I nuovi posti valgono subito, prima ancora che il salvataggio finisca:
  /// chi ridisegna il ripiano appena dopo la chiamata lo vede già in ordine.
  Future<void> moveOnShelf(Item item, int index) async {
    final shelf = item.locationId;
    if (shelf == null) return;
    final row = itemsAt(shelf);
    final from = row.indexWhere((i) => i.id == item.id);
    if (from < 0) return;
    final to = index.clamp(0, row.length - 1);
    // Già al suo posto, e con i posti tutti indicati: non c'è niente da salvare.
    if (to == from && row.every((i) => i.shelfPosition != null)) return;
    await placeItem(row[from], shelf, to + 1);
  }

  /// Mette [item] in [locationId] al posto [position] (da 1, contando da
  /// sinistra) e rinumera gli altri oggetti dello stesso ripiano.
  /// Un volume «Letto in prestito» o «Ceduto» messo in un luogo torna «Ce l'ho».
  Future<void> placeItem(Item item, int? locationId, int? position) async {
    if (locationId != null && !item.status.atHome) item.status = ItemStatus.have;
    item.locationId = locationId;
    final changed = <Item>{item};
    if (locationId == null || position == null) {
      item.shelfPosition = null;
    } else {
      final row = itemsAt(locationId)
          .where((i) => !identical(i, item) && (item.id == null || i.id != item.id))
          .toList();
      row.insert(position.clamp(1, row.length + 1) - 1, item);
      for (var n = 0; n < row.length; n++) {
        if (row[n].shelfPosition != n + 1) {
          row[n].shelfPosition = n + 1;
          changed.add(row[n]);
        }
      }
    }
    await _db.transaction((txn) async {
      for (final i in changed) {
        await _put(txn, i, null);
      }
    });
    _items.removeWhere((b) => b.id == item.id && !identical(b, item));
    if (!_items.contains(item)) _items.add(item);
    _sort();
    _changed();
  }

  // ------------------------------------------------------ dorsi e ripiani

  /// Ricava il colore di una copertina (ARGB). Lo imposta l'app all'avvio;
  /// senza (nelle prove) i dorsi usano i colori di riserva.
  Future<int?> Function(Uint8List cover)? coverColorOf;

  /// Quanto si aspetta il colore di una copertina: di solito bastano pochi
  /// millesimi di secondo, e un volume non deve restare non salvato perché il
  /// dispositivo tarda a leggere l'immagine.
  static const _colorTimeout = Duration(seconds: 2);

  Future<int?> _colorOf(Uint8List cover) async {
    try {
      return await coverColorOf?.call(cover).timeout(_colorTimeout);
    } catch (e) {
      debugPrint('Colore della copertina non ricavato: $e');
      return null;
    }
  }

  Future<void>? _colorJob;

  /// Copertine da cui non si è riusciti a ricavare un colore: non si riprova.
  final _colorless = <int>{};

  /// Ricava in sottofondo il colore delle copertine che non ce l'hanno ancora:
  /// arrivate da un backup, da un import o da un altro dispositivo, o salvate
  /// da una versione dell'app che non lo calcolava.
  ///
  /// Se il lavoro è già in corso restituisce quello: nuove copertine arrivate
  /// nel frattempo le trova da solo, perché ricontrolla a ogni giro.
  Future<void> fillCoverColors() {
    if (coverColorOf == null) return Future.value();
    return _colorJob ??= _fillCoverColors().whenComplete(() => _colorJob = null);
  }

  Future<void> _fillCoverColors() async {
    while (true) {
      final todo = _items
          .where((i) => i.hasCover && i.coverColor == null && i.id != null && !_colorless.contains(i.id))
          .take(20)
          .map((i) => i.id!)
          .toList();
      if (todo.isEmpty) break;
      final colors = <int, int>{};
      for (final id in todo) {
        final bytes = await cover(id);
        final color = bytes == null ? null : await _colorOf(bytes);
        if (color == null) {
          _colorless.add(id);
        } else {
          colors[id] = color;
        }
      }
      // Si scrive sull'oggetto attuale: nel frattempo l'utente può averlo modificato.
      final changed = [
        for (final MapEntry(key: id, value: color) in colors.entries)
          if (byId(id) case final item? when item.hasCover && item.coverColor == null) item..coverColor = color,
      ];
      if (changed.isEmpty) continue;
      await _db.transaction((txn) async {
        for (final i in changed) {
          await _itemsStore.record(i.id!).put(txn, i.toMap());
        }
      });
      _changed();
    }
  }

  double? _calibration;

  /// Quanto correggere gli spessori stimati dei libri, imparato dai ripiani
  /// segnati come pieni (1 = nessuna correzione). Vedi [thicknessCalibration].
  double get thicknessFactor => _calibration ??= thicknessCalibration(fullShelves());

  /// I ripiani segnati come pieni, con la loro larghezza e i loro volumi.
  Iterable<FullShelf> fullShelves() sync* {
    for (final shelf in _locations) {
      if (!shelf.full) continue;
      final spec = shelfSpec(shelf);
      // Nelle tasche di un portariviste i volumi si vedono di fronte: quanto
      // sono spessi non si può ricavare.
      if (location(shelf.parentId)?.shape?.type == FurnitureType.magazineRack) continue;
      if (spec != null) yield (widthCm: spec.widthCm, items: itemsAt(shelf.id!));
    }
  }

  /// Le misure di un ripiano di una libreria disegnata.
  ShelfSpec? shelfSpec(Location shelf) {
    if (shelf.shelfKey == null) return null;
    return location(shelf.parentId)?.allShelves.where((s) => s.key == shelf.shelfKey).firstOrNull;
  }

  /// Mette [item] sul ripiano [locationId] nel punto [slot] tra i volumi che
  /// ci sono adesso (da 0: 0 = prima del primo, il loro numero = in fondo),
  /// come quando lo si lascia cadere lì trascinandolo. Se è già su quel
  /// ripiano cambia solo posto; se viene da un altro, ci si sposta.
  Future<void> dropItem(Item item, int locationId, int slot) {
    final row = itemsAt(locationId);
    final from = row.indexWhere((i) => i.id == item.id);
    if (from >= 0) return moveOnShelf(row[from], slot > from ? slot - 1 : slot);
    return placeItem(item, locationId, slot + 1);
  }

  // ---------------------------------------------------- modifiche in blocco

  /// Salva in un colpo solo più oggetti già modificati.
  Future<void> saveAll(Iterable<Item> items) async {
    final list = items.toList();
    if (list.isEmpty) return;
    await _db.transaction((txn) async {
      for (final i in list) {
        await _put(txn, i, null);
      }
    });
    final ids = {for (final i in list) i.id};
    _items
      ..removeWhere((b) => ids.contains(b.id))
      ..addAll(list);
    _sort();
    _changed();
  }

  /// Sposta più oggetti in [locationId] (null: senza posto). Su un ripiano
  /// vanno in fondo a destra, uno dopo l'altro nell'ordine dato. I volumi
  /// «Letti in prestito» o «Ceduti» messi in un luogo tornano «Ce l'ho».
  Future<void> moveAll(List<Item> items, int? locationId) async {
    final ids = {for (final i in items) i.id};
    final row = locationId == null ? <Item>[] : itemsAt(locationId).where((i) => !ids.contains(i.id)).toList();
    for (final item in items) {
      if (locationId != null && !item.status.atHome) item.status = ItemStatus.have;
      item
        ..locationId = locationId
        ..shelfPosition = null;
    }
    final changed = <Item>{...items};
    if (locationId != null) {
      for (final (n, item) in [...row, ...items].indexed) {
        if (item.shelfPosition != n + 1) {
          item.shelfPosition = n + 1;
          changed.add(item);
        }
      }
    }
    await saveAll(changed);
  }

  /// Mette i volumi sui ripiani nell'ordine dato: [shelves] ha, per ogni
  /// ripiano, i volumi da sinistra a destra. Quelli che erano già lì e non
  /// sono nominati restano, a destra degli altri. Un volume senza [Item.id] è
  /// nuovo e si aggiunge; uno «Ceduto», «Letto in prestito» o tra i desideri
  /// torna «Ce l'ho», perché è lì. Degli altri cambia solo il posto.
  Future<ArrangedVolumes> arrange(Map<int, List<Item>> shelves) async {
    Item current(Item i) => i.id == null ? i : byId(i.id!) ?? i;
    final wanted = {
      for (final e in shelves.entries) e.key: [for (final i in e.value) current(i)],
    };
    final placed = {for (final list in wanted.values) ...list};
    final rows = {
      for (final e in wanted.entries) e.key: [...e.value, ...itemsAt(e.key).where((i) => !placed.contains(i))],
    };
    final changed = <Item>[], before = <Item>[], added = <Item>[];
    for (final e in rows.entries) {
      for (final (n, item) in e.value.indexed) {
        final backOnShelf = placed.contains(item) && item.status != ItemStatus.have;
        if (item.id != null && !backOnShelf && item.locationId == e.key && item.shelfPosition == n + 1) continue;
        if (item.id == null) {
          added.add(item);
        } else {
          before.add(Item.fromMap(item.toMap(), id: item.id));
        }
        if (backOnShelf) item.status = ItemStatus.have;
        item
          ..locationId = e.key
          ..shelfPosition = n + 1;
        changed.add(item);
      }
    }
    await saveAll(changed);
    return ArrangedVolumes._(before, added);
  }

  /// Annulla [arrange]: ogni volume torna dov'era e quelli nuovi spariscono.
  Future<void> undoArrange(ArrangedVolumes arranged) async {
    await deleteAll(arranged._added);
    await saveAll(arranged._before.where((i) => byId(i.id!) != null));
  }

  /// Elimina più oggetti, con le loro copertine.
  Future<void> deleteAll(List<Item> items) async {
    final ids = {for (final i in items) if (i.id != null) i.id!};
    if (ids.isEmpty) return;
    await _db.transaction((txn) async {
      for (final id in ids) {
        await _itemsStore.record(id).delete(txn);
        await _covers.record(id).delete(txn);
      }
    });
    _items.removeWhere((b) => ids.contains(b.id));
    _changed();
  }

  // -------------------------------------------------------- sincronizzazione

  /// Dà un identificativo stabile ai volumi e ai luoghi che non ce l'hanno
  /// (per esempio arrivati da un backup senza identificativi).
  Future<void> _assignMissingUids() async {
    final items = _items.where((i) => i.uid == null).toList();
    final locs = _locations.where((l) => l.uid == null).toList();
    if (items.isEmpty && locs.isEmpty) return;
    await _db.transaction((txn) async {
      for (final i in items) {
        i.uid = newUid();
        await _itemsStore.record(i.id!).put(txn, i.toMap());
      }
      for (final l in locs) {
        l.uid = newUid();
        await _locationsStore.record(l.id!).put(txn, l.toMap());
      }
    });
  }

  /// Le copertine così come sono salvate (base64), per oggetto.
  Future<Map<int, String>> rawCovers() async => {for (final r in await _covers.find(_db)) r.key: r.value};

  /// Scrive in un colpo solo le modifiche arrivate dalla sincronizzazione e
  /// ricarica la biblioteca. Non conta come modifica fatta qui: non fa
  /// ripartire la sincronizzazione e non chiede un nuovo backup.
  Future<void> applySync(Future<void> Function(SyncWriter writer) body) async {
    await _db.transaction((txn) => body(SyncWriter._(txn, this)));
    await load();
  }

  /// Valori interni della sincronizzazione (stato dell'ultimo allineamento,
  /// impostazioni), salvati accanto ai dati.
  Future<String?> syncValue(String key) => _syncStore.record(key).get(_db);
  Future<void> setSyncValue(String key, String? value) async {
    if (value == null) {
      await _syncStore.record(key).delete(_db);
    } else {
      await _syncStore.record(key).put(_db, value);
    }
  }

  static final _syncStore = StoreRef<String, String>('sync');

  // ------------------------------------------------------------------ lingua

  /// La lingua scelta per l'app su questo dispositivo ('it', 'en'); null
  /// segue quella del dispositivo. Non si sincronizza.
  final language = ValueNotifier<String?>(null);

  Future<void> setLanguage(String? code) async {
    if (code == null) {
      await _meta.record('language').delete(_db);
    } else {
      await _meta.record('language').put(_db, code);
    }
    language.value = code;
  }

  // ------------------------------------------------- ricerca online nei cataloghi

  OnlineLookupConsent? _onlineLookupConsent;

  /// L'ultima scelta sulla ricerca online, o null se non è mai stata chiesta.
  OnlineLookupConsent? get onlineLookupConsent => _onlineLookupConsent;

  /// Dà ([on] vero) o revoca il consenso alla ricerca online nei cataloghi su
  /// questo dispositivo (vedi [onlineLookup]), salvando la scelta con data e
  /// ora, versione dell'informativa e dell'app ([via]: 'dialog' o 'switch').
  /// Resta solo qui: non si sincronizza e non va nei backup.
  Future<void> setOnlineLookup(bool on, {String via = 'switch'}) async {
    final consent = OnlineLookupConsent(
      granted: on,
      at: DateTime.now().toUtc(),
      notice: privacyNoticeVersion,
      app: appVersion,
      via: via,
    );
    await _meta.record('onlineLookupConsent').put(_db, consent.encode());
    _onlineLookupConsent = consent;
    onlineLookupAsked.value = true;
    onlineLookup.value = on;
  }
}

/// Quello che serve per annullare [Library.arrange].
class ArrangedVolumes {
  ArrangedVolumes._(this._before, this._added);
  final List<Item> _before, _added;
}

/// Quello che un'importazione ha aggiunto alla biblioteca.
class ImportedVolumes {
  ImportedVolumes(this.items, this.places);
  final List<Item> items;
  final List<Location> places;
}

/// Il nome di un luogo come si mostra sullo schermo.
extension LocationLabel on Location {
  /// I nomi automatici dei ripiani ("Ripiano 2", "Lato 1, ripiano 3") sono
  /// salvati in italiano e si mostrano nella lingua dell'app; gli altri nomi
  /// li sceglie l'utente e restano come sono.
  String get label {
    final m = Library._autoName.firstMatch(name);
    if (m == null) return isBookcaseShelf ? _partLabel : name;
    final side = m.group(1), index = m.group(4)!;
    final kind = m.group(2) ?? m.group(3);
    final wall = kind == 'mensola' || kind == 'Mensola';
    if (side == null) return wall ? tr.wallShelfName(index) : tr.shelfName(index);
    return wall ? tr.sideWallShelfName(side, index) : tr.sideShelfName(side, index);
  }

  /// Come [label], per i posti di un mobile con la sua forma («Cassetto 2»).
  String get _partLabel {
    final m = Library._autoPartName.firstMatch(name);
    if (m == null) return name;
    final part = switch (m.group(1)) {
      'Sul piano' => tr.partTop,
      'Cassetto' => tr.partDrawer,
      'Tasca' => tr.partPocket,
      'Interno' => tr.partInside,
      _ => tr.partCompartment,
    };
    final index = m.group(2);
    return index == null ? part : '$part $index';
  }
}

/// Scritture grezze usate dalla sincronizzazione dentro una sola transazione.
class SyncWriter {
  SyncWriter._(this._txn, this._library);

  final Transaction _txn;
  final Library _library;

  Future<int> addLocation(Map<String, Object?> map) => _library._locationsStore.add(_txn, map);
  Future<void> putLocation(int id, Map<String, Object?> map) => _library._locationsStore.record(id).put(_txn, map);
  Future<void> deleteLocation(int id) => _library._locationsStore.record(id).delete(_txn);

  Future<int> addItem(Map<String, Object?> map) => _library._itemsStore.add(_txn, map);
  Future<void> putItem(int id, Map<String, Object?> map) => _library._itemsStore.record(id).put(_txn, map);
  Future<void> deleteItem(int id) async {
    await _library._itemsStore.record(id).delete(_txn);
    await _library._covers.record(id).delete(_txn);
  }

  /// I lettori arrivati dal cloud (vedi [Library.people]).
  Future<void> putPeople(List<String> names) =>
      _library._meta.record('people').put(_txn, jsonEncode(Library._cleanNames(names)));

  Future<void> putCover(int itemId, Uint8List bytes) => _library._covers.record(itemId).put(_txn, base64Encode(bytes));
  Future<void> deleteCover(int itemId) => _library._covers.record(itemId).delete(_txn);
}
