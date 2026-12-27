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

import '../l10n/l10n.dart';
import 'purchase.dart';

/// Tipi di oggetto gestiti. Altri tipi potranno aggiungersi senza
/// cambiare il formato dei dati: un valore sconosciuto torna a [book].
enum ItemKind {
  book,
  magazine;

  /// Il nome da mostrare, nella lingua dell'app.
  String get label => switch (this) {
        book => tr.book,
        magazine => tr.magazine,
      };

  static ItemKind fromName(Object? name) =>
      ItemKind.values.where((k) => k.name == name).firstOrNull ?? ItemKind.book;
}

/// Se il volume è in casa: «Ce l'ho» (lo stato normale), «Letto in prestito»
/// (di altri, per esempio della biblioteca: letto o ancora da leggere),
/// «Ceduto» (non c'è più: regalato, venduto, perso…) o nella «Lista
/// desideri» (lo si vorrebbe avere).
enum ItemStatus {
  have,
  notMine,
  gone,
  wishlist;

  /// Il nome da mostrare, nella lingua dell'app.
  String get label => switch (this) {
        have => tr.statusHave,
        notMine => tr.statusNotMine,
        gone => tr.statusGone,
        wishlist => tr.wishlist,
      };

  /// Un volume «Letto in prestito» o «Ceduto» non sta sugli scaffali e non è prestato
  /// a nessuno: non ha un posto né un prestito.
  bool get atHome => this == have || this == wishlist;

  /// Il valore salvato in `ownership` (null: ce l'ho, o è tra i desideri).
  static ItemStatus? ownershipFromName(Object? name) =>
      name == notMine.name ? notMine : name == gone.name ? gone : null;
}

/// Come se n'è andato un volume ceduto (facoltativo).
enum GoneHow {
  gift,
  sold,
  swapped,
  donated,
  lost,
  notReturned,
  other;

  String get label => switch (this) {
        gift => tr.goneGift,
        sold => tr.goneSold,
        swapped => tr.goneSwapped,
        donated => tr.goneDonated,
        lost => tr.goneLost,
        notReturned => tr.goneNotReturned,
        other => tr.goneOther,
      };

  /// «A chi» ha senso per tutti tranne che per un volume perso.
  bool get hasRecipient => this != lost;

  static GoneHow? fromName(Object? name) => GoneHow.values.where((g) => g.name == name).firstOrNull;
}

/// Separatore tra i livelli di una posizione importata («Studio › Ripiano A»):
/// la biblioteca crea un luogo per ogni livello, uno dentro l'altro.
const placementSeparator = ' › ';

/// Un libro o una rivista della biblioteca di casa.
class Item {
  Item({
    this.id,
    this.uid,
    this.kind = ItemKind.book,
    required this.title,
    this.subtitle,
    this.authors = const [],
    this.publisher,
    this.isbn,
    this.published,
    this.pages,
    this.language,
    this.format,
    this.issueNumber,
    this.issn,
    this.read = false,
    this.wishlist = false,
    this.rating,
    this.series,
    this.genre,
    this.tags = const [],
    this.locationId,
    this.shelfPosition,
    this.notes,
    this.loanedTo,
    this.loanDue,
    this.readDate,
    DateTime? addedOn,
    this.description,
    this.hasCover = false,
    this.heightCm,
    this.thicknessCm,
    this.spineColor,
    this.coverColor,
    this.purchasePrice,
    this.purchaseCurrency,
    this.purchaseDate,
    this.purchaseStore,
    this.owners = const [],
    this.readBy = const [],
    this.readOn = const {},
    this.ownership,
    this.borrowedFrom,
    this.goneHow,
    this.goneOn,
    this.goneTo,
    this.legacyId,
    this.legacyPlacement,
  }) : addedOn = addedOn ?? DateTime.now();

  /// Chiave nel database locale; null finché l'oggetto non è salvato.
  int? id;

  /// Identificativo uguale su tutti i dispositivi, usato dalla
  /// sincronizzazione nel cloud. Lo assegna la biblioteca al primo salvataggio.
  String? uid;
  ItemKind kind;

  /// Per una rivista: la testata.
  String title;
  String? subtitle;
  List<String> authors;
  String? publisher;
  String? isbn;

  /// Data di pubblicazione così come è nota (es. "2011", "1987-01" o,
  /// per una rivista, la data di uscita del numero).
  String? published;
  int? pages;
  String? language;
  String? format;

  /// Solo riviste: numero del fascicolo e codice ISSN della testata.
  String? issueNumber;
  String? issn;

  bool read;
  bool wishlist;

  /// Valutazione da 1 a 5, null se non valutato.
  int? rating;
  String? series;
  String? genre;

  /// Etichette libere scelte dall'utente, per una catalogazione fai da te.
  List<String> tags;

  /// Posizione: il luogo più preciso noto (di solito un ripiano) e il
  /// posto sul ripiano contando da sinistra, a partire da 1.
  int? locationId;
  int? shelfPosition;

  String? notes;
  String? loanedTo;
  DateTime? loanDue;
  DateTime? readDate;
  DateTime addedOn;
  String? description;
  bool hasCover;

  /// Misure vere del volume in centimetri, se note: l'altezza e lo spessore
  /// (la larghezza del dorso). Senza, sullo scaffale si usano delle stime.
  double? heightCm;
  double? thicknessCm;

  /// Colore del dorso scelto dall'utente (ARGB); null: automatico.
  int? spineColor;

  /// Colore ricavato dalla copertina (ARGB), usato per il dorso quando
  /// l'utente non ne ha scelto uno. Lo calcola l'app da sola.
  int? coverColor;

  /// Acquisto, tutto facoltativo: quanto è costato (nella valuta
  /// [purchaseCurrency], codice ISO come «EUR»), quando e dove è stato
  /// comprato (il negozio, anche online).
  double? purchasePrice;
  String? purchaseCurrency;
  DateTime? purchaseDate;
  String? purchaseStore;

  /// Biblioteca condivisa in famiglia, tutto facoltativo: di chi è il volume
  /// (uno o più lettori; vuoto: non indicato) e chi l'ha letto.
  /// Sono nomi, gli stessi della scheda «Lettori».
  List<String> owners;
  List<String> readBy;

  /// Quando l'ha letto ciascuno di [readBy], se lo si sa (solo la data).
  Map<String, DateTime> readOn;

  /// «Letto in prestito» o «Ceduto»; null per un volume che c'è in casa o è nella
  /// lista desideri ([wishlist]). Si legge e si cambia con [status].
  ItemStatus? ownership;

  /// Solo «Letto in prestito»: da chi o da dove viene, per esempio «Biblioteca
  /// civica» o un amico (facoltativo).
  String? borrowedFrom;

  /// Solo «Ceduto», tutto facoltativo: come se n'è andato, quando e a chi.
  GoneHow? goneHow;
  DateTime? goneOn;
  String? goneTo;

  /// Id nell'archivio di un'altra app, se importato da lì.
  int? legacyId;

  /// Posizione testuale arrivata da un import; diventa un luogo al salvataggio.
  String? legacyPlacement;

  /// Segna se [name] ha letto il volume, e quando se [date] è dato. Il
  /// volume è «letto» se l'ha letto almeno una persona; togliendo l'ultima
  /// torna «da leggere». Il primo lettore di un volume già segnato come letto
  /// in una data (per esempio da un'importazione) prende quella data.
  void setReadBy(String name, bool value, {DateTime? date}) {
    final first = readBy.isEmpty && read && readDate != null;
    readBy = [...readBy.where((n) => n != name), if (value) name];
    readOn = {...readOn}..remove(name);
    final d = date ?? (first ? readDate : null);
    if (value && d != null) readOn[name] = d;
    read = readBy.isNotEmpty;
  }

  /// Lo stato del volume: «Ce l'ho», «Letto in prestito», «Ceduto» o «Lista desideri».
  ItemStatus get status => ownership ?? (wishlist ? ItemStatus.wishlist : ItemStatus.have);

  /// Cambia lo stato e toglie i dati che con quello nuovo non valgono più:
  /// i dettagli degli altri stati e, per un volume «Letto in prestito» o «Ceduto»,
  /// il posto sullo scaffale e il prestito.
  set status(ItemStatus value) {
    wishlist = value == ItemStatus.wishlist;
    ownership = value.atHome ? null : value;
    _fixStatus();
  }

  void _fixStatus() {
    final s = status;
    if (ownership != null) wishlist = false;
    if (s != ItemStatus.notMine) borrowedFrom = null;
    if (s != ItemStatus.gone) {
      goneHow = null;
      goneOn = null;
      goneTo = null;
    } else if (goneHow != null && !goneHow!.hasRecipient) {
      goneTo = null;
    }
    if (!s.atHome) {
      locationId = null;
      shelfPosition = null;
      loanedTo = null;
      loanDue = null;
    }
  }

  /// Rimette in ordine lo stato dopo un'unione di modifiche fatte su
  /// dispositivi diversi (per esempio «Ceduto» su uno e messo su un ripiano
  /// sull'altro): «Letto in prestito» e «Ceduto» vincono, e il volume perde il posto.
  void fixStatus() => _fixStatus();

  bool get isMagazine => kind == ItemKind.magazine;
  String get authorsLabel => authors.join(', ');
  bool get isLoaned => loanedTo != null && loanedTo!.isNotEmpty;

  /// Il giorno entro cui un volume prestato deve tornare, senza l'ora.
  DateTime? get loanDueDay {
    if (!isLoaned || loanDue == null) return null;
    final d = loanDue!.toLocal();
    return DateTime(d.year, d.month, d.day);
  }

  /// Quanti giorni mancano a [loanDueDay], contando da [now] (oggi): meno di
  /// zero se è passato, null se il volume non è prestato o non c'è una data.
  int? loanDaysLeft([DateTime? now]) {
    final due = loanDueDay, n = now ?? DateTime.now();
    if (due == null) return null;
    // In UTC, dove ogni giorno dura 24 ore anche quando cambia l'ora legale.
    return DateTime.utc(due.year, due.month, due.day).difference(DateTime.utc(n.year, n.month, n.day)).inDays;
  }

  /// Un volume prestato che doveva già essere tornato.
  bool isOverdue([DateTime? now]) => (loanDaysLeft(now) ?? 0) < 0;

  /// «Spara e continua» salva subito un libro di cui si sa solo il codice,
  /// con questo al posto del titolo: va ancora completato.
  bool get needsTitle => _placeholderTitle.hasMatch(title);

  static final _placeholderTitle = RegExp(
    r'^(Da completare|To be completed|Rivista da completare|Magazine to be completed) \((ISBN|ISSN) [\dX-]+\)$',
  );

  /// Titolo da mostrare: per una rivista include il numero ("n. 42", "no. 42").
  String get displayTitle =>
      isMagazine && issueNumber != null && issueNumber!.isNotEmpty ? tr.issueTitle(title, issueNumber!) : title;

  /// Testo in minuscolo usato dalla ricerca.
  String get searchText => [title, subtitle, issueNumber, ...authors, publisher, isbn, issn, series, genre, ...tags, notes, purchaseStore, borrowedFrom, goneTo]
      .whereType<String>()
      .join(' ')
      .toLowerCase();

  Map<String, Object?> toMap() => {
        'uid': uid,
        'kind': kind.name,
        'title': title,
        'subtitle': subtitle,
        'authors': authors,
        'publisher': publisher,
        'isbn': isbn,
        'published': published,
        'pages': pages,
        'language': language,
        'format': format,
        'issueNumber': issueNumber,
        'issn': issn,
        'read': read,
        'wishlist': wishlist,
        'rating': rating,
        'series': series,
        'genre': genre,
        'tags': tags.isEmpty ? null : tags,
        'locationId': locationId,
        'shelfPosition': shelfPosition,
        'notes': notes,
        'loanedTo': loanedTo,
        'loanDue': loanDue?.toIso8601String(),
        'readDate': readDate?.toIso8601String(),
        'addedOn': addedOn.toIso8601String(),
        'description': description,
        'hasCover': hasCover,
        'heightCm': heightCm,
        'thicknessCm': thicknessCm,
        'spineColor': spineColor,
        'coverColor': coverColor,
        'purchasePrice': purchasePrice,
        'purchaseCurrency': purchasePrice == null ? null : purchaseCurrency,
        'purchaseDate': purchaseDate == null ? null : isoDate(purchaseDate!),
        'purchaseStore': purchaseStore,
        'owners': owners.isEmpty ? null : owners,
        'readBy': readBy.isEmpty ? null : readBy,
        'readOn': readOn.isEmpty ? null : {for (final e in readOn.entries) e.key: isoDate(e.value)},
        'ownership': ownership?.name,
        'borrowedFrom': borrowedFrom,
        'goneHow': goneHow?.name,
        'goneOn': goneOn == null ? null : isoDate(goneOn!),
        'goneTo': goneTo,
        'legacyId': legacyId,
      }..removeWhere((_, v) => v == null);

  factory Item.fromMap(Map<String, Object?> m, {int? id}) => Item(
        id: id,
        uid: m['uid'] as String?,
        kind: ItemKind.fromName(m['kind']),
        title: m['title'] as String? ?? '',
        subtitle: m['subtitle'] as String?,
        authors: (m['authors'] as List?)?.cast<String>().toList() ?? [],
        publisher: m['publisher'] as String?,
        isbn: m['isbn'] as String?,
        published: m['published'] as String?,
        pages: (m['pages'] as num?)?.toInt(),
        language: m['language'] as String?,
        format: m['format'] as String?,
        issueNumber: m['issueNumber'] as String?,
        issn: m['issn'] as String?,
        read: m['read'] as bool? ?? false,
        wishlist: m['wishlist'] as bool? ?? false,
        rating: (m['rating'] as num?)?.toInt(),
        series: m['series'] as String?,
        genre: m['genre'] as String?,
        tags: (m['tags'] as List?)?.cast<String>().toList() ?? [],
        locationId: (m['locationId'] as num?)?.toInt(),
        shelfPosition: (m['shelfPosition'] as num?)?.toInt(),
        notes: m['notes'] as String?,
        loanedTo: m['loanedTo'] as String?,
        loanDue: _date(m['loanDue']),
        readDate: _date(m['readDate']),
        addedOn: _date(m['addedOn']),
        description: m['description'] as String?,
        hasCover: m['hasCover'] as bool? ?? false,
        heightCm: _cm(m['heightCm']),
        thicknessCm: _cm(m['thicknessCm']),
        spineColor: (m['spineColor'] as num?)?.toInt(),
        coverColor: (m['coverColor'] as num?)?.toInt(),
        purchasePrice: validPrice(m['purchasePrice']),
        purchaseCurrency: normalizeCurrency(m['purchaseCurrency']),
        purchaseDate: _date(m['purchaseDate']),
        purchaseStore: m['purchaseStore'] as String?,
        owners: (m['owners'] as List?)?.cast<String>().toList() ?? [],
        readBy: (m['readBy'] as List?)?.cast<String>().toList() ?? [],
        readOn: {
          for (final e in ((m['readOn'] as Map?) ?? const {}).entries)
            e.key as String: ?_date(e.value),
        },
        ownership: ItemStatus.ownershipFromName(m['ownership']),
        borrowedFrom: m['borrowedFrom'] as String?,
        goneHow: GoneHow.fromName(m['goneHow']),
        goneOn: _date(m['goneOn']),
        goneTo: m['goneTo'] as String?,
        legacyId: (m['legacyId'] as num?)?.toInt(),
      ).._fixStatus();

  Item copy() => Item.fromMap(toMap(), id: id);

  static DateTime? _date(Object? v) => v is String ? DateTime.tryParse(v) : null;

  /// Una misura plausibile in centimetri, o null.
  static double? _cm(Object? v) {
    final d = (v as num?)?.toDouble();
    return d == null || d <= 0 || d > 200 ? null : d;
  }
}
