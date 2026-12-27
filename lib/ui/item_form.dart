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

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../data/library.dart';
import '../l10n/l10n.dart';
import '../lookup/book_lookup.dart';
import '../lookup/cover_image.dart';
import '../lookup/isbn.dart';
import '../lookup/online_lookup.dart';
import '../models/book_size.dart';
import '../models/duplicate.dart';
import '../models/item.dart';
import '../models/purchase.dart';
import 'bookcase_view.dart';
import 'item_cover.dart';
import 'item_status.dart';
import 'online_consent.dart';
import 'people_page.dart';
import 'place_picker.dart';
import 'purchase_fields.dart';
import 'scan_code.dart';
import 'spine_style.dart';
import 'tag_editor.dart';

/// Apre il modulo per aggiungere ([item] null) o modificare un libro o una
/// rivista. Restituisce l'oggetto salvato, o null se l'utente annulla.
///
/// Per un oggetto nuovo [draft] porta i dati già noti (es. l'ISBN letto con
/// la fotocamera); con [search] il modulo cerca subito l'ISBN nei cataloghi
/// online e compila i campi; con [focusIsbn] il cursore parte dall'ISBN.
/// Con [copyOf] il nuovo oggetto parte come copia di quello (vedi
/// [duplicateOf]), per aggiungere gli altri volumi di una collana.
Future<Item?> editItem(BuildContext context, Library library, Item? item,
    {Item? draft, Item? copyOf, bool search = false, bool focusIsbn = false}) {
  final wide = MediaQuery.sizeOf(context).width >= 700;
  final form = ItemForm(
      library: library, item: item, draft: draft, copyOf: copyOf, searchOnOpen: search, focusIsbn: focusIsbn);
  return showDialog<Item>(
    context: context,
    builder: (_) => wide
        ? Dialog(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 640, maxHeight: 800), child: form))
        : Dialog.fullscreen(child: form),
  );
}

enum _F {
  title, subtitle, authors, publisher, isbn, published, pages, language, format, series, genre, issueNumber, issn,
  loanedTo, description, notes, position, height, thickness, price, store, borrowedFrom, goneTo,
}

class ItemForm extends StatefulWidget {
  const ItemForm({
    super.key,
    required this.library,
    this.item,
    this.draft,
    this.copyOf,
    this.searchOnOpen = false,
    this.focusIsbn = false,
    this.lookup,
  });

  final Library library;
  final Item? item;
  final Item? draft;

  /// L'oggetto di cui il nuovo è una copia (pulsante «Duplica»).
  final Item? copyOf;
  final bool searchOnOpen;
  final bool focusIsbn;

  /// La ricerca nei cataloghi; null usa quella dell'app (serve alle prove).
  final BookLookup? lookup;

  @override
  State<ItemForm> createState() => _ItemFormState();
}

class _ItemFormState extends State<ItemForm> {
  final _formKey = GlobalKey<FormState>();
  late final Item _item = widget.item?.copy() ??
      widget.draft ??
      (widget.copyOf == null ? Item(title: '') : _duplicate(widget.copyOf!));

  /// In una copia, i campi che l'ISBN del nuovo volume può ancora cambiare,
  /// con il testo copiato dall'originale: se l'utente non li tocca, i dati
  /// trovati nei cataloghi prendono il loro posto.
  final Map<_F, String> _copied = {};
  late final Map<_F, TextEditingController> _c;
  late ItemKind _kind = _item.kind;
  late int? _locationId = _item.locationId;
  late List<String> _tags = [..._item.tags];
  late int? _spineColor = _item.spineColor;
  late String _currency = _item.purchaseCurrency ??
      defaultCurrency(widget.library.items.where((i) => i.purchasePrice != null).map((i) => i.purchaseCurrency),
          deviceLocale: View.of(context).platformDispatcher.locale);
  late DateTime? _purchaseDate = _item.purchaseDate;
  late DateTime? _loanDue = _item.loanDue;
  late List<String> _owners = [..._item.owners];
  late List<String> _readBy = [..._item.readBy];
  late final Map<String, DateTime> _readOn = {..._item.readOn};
  late ItemStatus _status = _item.status;
  late GoneHow? _goneHow = _item.goneHow;
  late DateTime? _goneOn = _item.goneOn;
  final _storeFocus = FocusNode();
  final _borrowedFocus = FocusNode();
  final _goneToFocus = FocusNode();
  Uint8List? _newCover;

  /// L'utente ha tolto la copertina: si toglie davvero quando salva.
  bool _removeCover = false;
  bool _saving = false;

  /// Si è premuto «Salva» con un campo da correggere: il modulo lo segnala.
  bool _corrections = false;

  /// Ricerca nei cataloghi online: in corso, ultimo ISBN cercato e risultato.
  bool _searching = false;
  String? _searchedIsbn;
  LookupResult? _result;
  int _filled = 0;
  final _isbnFocus = FocusNode();
  String? _isbnError;

  /// Il contenuto del modulo appena aperto (vedi [_contents]).
  late final String _opened = _contents();

  bool get _isNew => widget.item == null;

  /// Tutto quello che c'è nel modulo, per accorgersi se è cambiato qualcosa.
  String _contents() => [
        for (final f in _F.values) _c[f]!.text.trim(),
        _kind,
        _status,
        _locationId,
        _tags,
        _spineColor,
        _currency,
        _purchaseDate,
        _loanDue,
        _owners,
        _readBy,
        _readOn,
        _goneHow,
        _goneOn,
        _newCover?.length,
        _removeCover,
      ].join('\u0000');

  /// Uscendo adesso si perderebbe qualcosa: un campo compilato (dall'utente o
  /// dai cataloghi) o un codice appena letto con la fotocamera.
  bool get _unsaved => widget.draft != null || _contents() != _opened;

  /// La X, il tasto Indietro o un clic fuori dalla finestra: se c'è qualcosa
  /// di non salvato si chiede prima che cosa fare, altrimenti si esce.
  Future<void> _leave() async {
    if (_saving || !_unsaved) return Navigator.pop(context);
    final t = context.l10n;
    final save = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.unsavedTitle),
        content: Text(_isNew ? t.unsavedNew : t.unsavedChanges),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t.leaveWithoutSaving)),
          TextButton(onPressed: () => Navigator.pop(context), child: Text(t.keepEditing)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(t.save)),
        ],
      ),
    );
    if (save == null || !mounted) return;
    if (save) {
      await _save();
    } else {
      Navigator.pop(context);
    }
  }

  /// La copia di [original]: sullo stesso ripiano, subito alla sua destra,
  /// e con il dorso dello stesso colore.
  Item _duplicate(Item original) {
    final loc = original.locationId;
    final at = loc == null ? -1 : widget.library.itemsAt(loc).indexWhere((i) => i.id == original.id);
    return duplicateOf(original,
        shelfPosition: at < 0 ? null : at + 2, spineColor: spineColorOf(original).toARGB32());
  }

  /// Il titolo l'ha scritto l'utente (non è vuoto e non è quello copiato).
  bool get _hasOwnTitle {
    final title = _c[_F.title]!.text.trim();
    return title.isNotEmpty && title != _copied[_F.title];
  }

  @override
  void initState() {
    super.initState();
    final b = _item;
    String? text(_F f) => switch (f) {
          // Un libro salvato con il solo codice: il titolo è ancora da scrivere.
          _F.title => b.needsTitle ? null : b.title,
          _F.subtitle => b.subtitle,
          _F.authors => b.authors.join(', '),
          _F.publisher => b.publisher,
          _F.isbn => b.isbn,
          _F.published => b.published,
          _F.pages => b.pages?.toString(),
          _F.language => b.language,
          _F.format => b.format,
          _F.series => b.series,
          _F.genre => b.genre,
          _F.issueNumber => b.issueNumber,
          _F.issn => b.issn,
          _F.loanedTo => b.loanedTo,
          _F.description => b.description,
          _F.notes => b.notes,
          _F.position => b.shelfPosition?.toString(),
          _F.height => b.heightCm == null ? null : tr.cm(b.heightCm!),
          _F.thickness => b.thicknessCm == null ? null : tr.cm(b.thicknessCm!),
          _F.price => b.purchasePrice == null ? null : priceInput(b.purchasePrice!, tr.localeName),
          _F.store => b.purchaseStore,
          _F.borrowedFrom => b.borrowedFrom,
          _F.goneTo => b.goneTo,
        };
    _c = {for (final f in _F.values) f: TextEditingController(text: text(f))};
    if (widget.copyOf != null) {
      for (final f in [_F.title, _F.authors, _F.published]) {
        final copied = _c[f]!.text.trim();
        if (copied.isNotEmpty) _copied[f] = copied;
      }
    }
    _c[_F.isbn]!.addListener(_onIsbnChanged);
    if (widget.searchOnOpen) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _searchCatalogs());
    } else if (widget.focusIsbn) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _isbnFocus.requestFocus());
    }
  }

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    _isbnFocus.dispose();
    _storeFocus.dispose();
    _borrowedFocus.dispose();
    _goneToFocus.dispose();
    super.dispose();
  }

  /// Appena in un libro nuovo, ancora senza titolo, si finisce di scrivere un
  /// ISBN valido, lo si cerca da soli nei cataloghi.
  void _onIsbnChanged() {
    final digits = cleanCode(_c[_F.isbn]!.text);
    final error = issnFromEan(digits) != null
        ? context.l10n.isbnIsMagazine
        : digits.length > 13 || ((digits.length == 10 || digits.length == 13) && toIsbn13(digits) == null)
            ? context.l10n.isbnInvalidDigits
            : null;
    if (error != _isbnError) setState(() => _isbnError = error);
    if (!_isNew || _kind != ItemKind.book || _hasOwnTitle) return;
    final isbn = toIsbn13(_c[_F.isbn]!.text);
    if (isbn != null && isbn != _searchedIsbn) _searchCatalogs();
  }

  /// Cerca l'ISBN scritto nei cataloghi online e compila i campi ancora
  /// vuoti (quelli già scritti non si toccano, tranne in una copia quelli
  /// copiati e lasciati com'erano: titolo, autori e anno).
  Future<void> _searchCatalogs() async {
    final isbn = toIsbn13(_c[_F.isbn]!.text);
    if (isbn == null) {
      _snack(context.l10n.isbnInvalid);
      return;
    }
    if (_searching && isbn == _searchedIsbn) return;
    setState(() {
      _searching = true;
      _searchedIsbn = isbn;
    });
    // La prima volta si chiede il consenso; se l'utente dice di no, la
    // ricerca non parte e il modulo lo dice.
    if (!onlineLookup.value) {
      await askOnlineLookup(context, widget.library);
      if (!mounted || isbn != _searchedIsbn) return;
    }
    final result = await (widget.lookup ?? bookLookup).lookup(isbn);
    if (!mounted || isbn != _searchedIsbn) return;
    setState(() {
      _searching = false;
      _result = result;
      _filled = _apply(result);
    });
    // Se si era premuto «Salva» durante la ricerca: il titolo trovato non è
    // più un campo da compilare, e quello non trovato va scritto a mano.
    if (_corrections) _formKey.currentState?.validate();
    if (!_isNew && result.disabled) {
      _snack(context.l10n.onlineLookupOffNotice);
    } else if (!_isNew && result.found) {
      _snack(_filled == 0 ? context.l10n.catalogsNothingToAdd : context.l10n.filledFields(_filled));
    }
  }

  int _apply(LookupResult result) {
    final book = result.book;
    if (book == null) return 0;
    var n = 0;
    void put(_F f, String? value) {
      if (value == null || value.trim().isEmpty) return;
      final current = _c[f]!.text.trim();
      if (current.isNotEmpty && current != _copied[f]) return;
      if (current == value.trim()) return;
      _c[f]!.text = value.trim();
      n++;
    }

    put(_F.title, book.title);
    put(_F.subtitle, book.subtitle);
    put(_F.authors, book.authors.join(', '));
    put(_F.publisher, book.publisher);
    put(_F.published, book.year);
    put(_F.pages, book.pages?.toString());
    put(_F.language, book.language);
    put(_F.series, book.series);
    put(_F.description, book.description);
    put(_F.height, book.heightCm == null ? null : context.l10n.cm(book.heightCm!));
    put(_F.thickness, book.thicknessCm == null ? null : context.l10n.cm(book.thicknessCm!));
    if (result.cover != null && _newCover == null && !_item.hasCover) {
      _newCover = result.cover;
      n++;
    }
    return n;
  }

  Future<void> _scan() async {
    final magazine = _kind == ItemKind.magazine;
    final code = await scanBookCode(context, books: !magazine, magazines: magazine);
    if (!mounted) return;
    switch (code) {
      case IsbnCode(:final isbn):
        _c[_F.isbn]!.text = isbn;
        await _searchCatalogs();
      case IssnCode(:final issn):
        setState(() => _c[_F.issn]!.text = issn);
      case null:
        break;
    }
  }

  void _snack(String message) =>
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(message)));

  String? _v(_F f) {
    final s = _c[f]!.text.trim();
    return s.isEmpty ? null : s;
  }

  String? _validateCm(String? s) =>
      (s ?? '').trim().isEmpty || parseCm(s) != null ? null : context.l10n.invalidCm;

  Future<void> _pickCover() async {
    final files = await FilePicker.pickFiles(type: FileType.image);
    if (files.isEmpty) return;
    // Una foto del telefono pesa megabyte: si salva in piccolo, come le altre.
    final bytes = await prepareCover(await files.first.readAsBytes());
    if (!mounted) return;
    if (bytes == null) {
      _snack(context.l10n.notAnImage);
      return;
    }
    setState(() {
      _newCover = bytes;
      _removeCover = false;
    });
  }

  /// Il volume ha una copertina (quella salvata o una nuova appena scelta).
  bool get _showsCover => _newCover != null || (_item.hasCover && !_removeCover);

  void _deleteCover() => setState(() {
        _newCover = null;
        _removeCover = _item.hasCover;
      });

  String? _validatePrice(String? s) =>
      (s ?? '').trim().isEmpty || parsePrice(s) != null ? null : context.l10n.invalidPrice;

  Future<void> _pickPurchaseDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final initial = _purchaseDate ?? today;
    final picked = await showDatePicker(
      context: context,
      // Una data salvata nel futuro (per esempio da un altro dispositivo) non blocca il calendario.
      initialDate: initial.isAfter(today) ? today : initial,
      firstDate: initial.year < 1800 ? DateTime(initial.year) : DateTime(1800),
      lastDate: today,
      helpText: context.l10n.fieldPurchaseDate,
    );
    if (picked != null) setState(() => _purchaseDate = picked);
  }

  /// Entro quando deve tornare un volume prestato: di solito un giorno che
  /// deve ancora venire, ma anche uno passato.
  Future<void> _pickLoanDue() async {
    final now = DateTime.now();
    final initial = _loanDue ?? now.add(const Duration(days: 30));
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(initial.year < 1990 ? initial.year : 1990),
      lastDate: DateTime((initial.year > now.year ? initial.year : now.year) + 20),
      helpText: context.l10n.fieldLoanDue,
    );
    if (picked != null) setState(() => _loanDue = picked);
  }

  Future<void> _save() async {
    final wrong = _formKey.currentState!.validateGranularly();
    _corrections = wrong.isNotEmpty;
    if (_corrections) {
      // Il campo da correggere può essere fuori dallo schermo: ci si va.
      double top(FormFieldState<Object?> f) => (f.context.findRenderObject()! as RenderBox).localToGlobal(Offset.zero).dy;
      final first = wrong.reduce((a, b) => top(b) < top(a) ? b : a);
      await Scrollable.ensureVisible(first.context, alignment: 0.2, duration: const Duration(milliseconds: 250));
      return;
    }
    setState(() => _saving = true);
    try {
      final saved = await _store();
      if (mounted) Navigator.pop(context, saved);
    } catch (e) {
      // Il modulo resta aperto con quello che c'è scritto: si può riprovare.
      debugPrint('Volume non salvato: $e');
      if (!mounted) return;
      setState(() => _saving = false);
      _snack(context.l10n.saveFailed('$e'));
    }
  }

  /// Mette nel volume quello che c'è nel modulo e lo salva in biblioteca.
  Future<Item> _store() async {
    final magazine = _kind == ItemKind.magazine;
    _item
      ..kind = _kind
      ..title = _v(_F.title)!
      ..subtitle = _v(_F.subtitle)
      ..authors = (_v(_F.authors) ?? '').split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList()
      ..publisher = _v(_F.publisher)
      ..isbn = magazine ? null : _v(_F.isbn)
      ..issueNumber = magazine ? _v(_F.issueNumber) : null
      ..issn = magazine ? _v(_F.issn) : null
      ..published = _v(_F.published)
      ..pages = int.tryParse(_v(_F.pages) ?? '')
      ..language = _v(_F.language)
      ..format = _v(_F.format)
      ..series = _v(_F.series)
      ..genre = _v(_F.genre)
      ..tags = _tags
      ..loanedTo = _v(_F.loanedTo)
      ..loanDue = _v(_F.loanedTo) == null ? null : _loanDue
      ..description = _v(_F.description)
      ..notes = _v(_F.notes)
      ..heightCm = parseCm(_v(_F.height))
      ..thicknessCm = parseCm(_v(_F.thickness))
      ..spineColor = _spineColor
      ..purchasePrice = parsePrice(_v(_F.price))
      ..purchaseCurrency = parsePrice(_v(_F.price)) == null ? null : _currency
      ..purchaseDate = _purchaseDate
      ..purchaseStore = _v(_F.store)
      ..owners = _owners;
    if (!_sameList(_readBy, _item.readBy) || !_sameDates(_readOn, _item.readOn)) {
      _item
        ..readBy = _readBy
        ..readOn = {for (final n in _readBy) n: ?_readOn[n]}
        ..read = _readBy.isNotEmpty;
    }
    // Per ultimo: «Letto in prestito» e «Ceduto» tolgono il posto e il prestito.
    applyStatus(_item, _status, (
      borrowedFrom: _v(_F.borrowedFrom),
      goneHow: _goneHow,
      goneOn: _goneOn,
      goneTo: _v(_F.goneTo),
    ));
    if (!_status.atHome) _locationId = null;
    final library = widget.library;
    final saved = await library.save(_item, cover: _newCover, removeCover: _removeCover && _newCover == null);
    var position = int.tryParse(_v(_F.position) ?? '');
    // Su un ripiano nuovo, senza un posto indicato, il volume va in fondo a destra.
    if (position == null && _locationId != null && _locationId != widget.item?.locationId) {
      position = library.itemsAt(_locationId!).where((i) => i.id != saved.id).length + 1;
    }
    final samePlace = widget.item != null &&
        widget.item!.locationId == _locationId &&
        widget.item!.shelfPosition == position;
    if (!samePlace) await library.placeItem(saved, _locationId, position);
    return saved;
  }

  /// Sotto «Libro» e «Rivista»: lo stato del volume e, per «Letto in prestito» e
  /// «Ceduto», i loro dettagli.
  List<Widget> _statusSection(BuildContext context) {
    final t = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final place = widget.library.pathLabel(_locationId);
    return [
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (final s in ItemStatus.values)
          ChoiceChip(
            avatar: Icon(statusIcon(s), size: 18),
            label: Text(s.label),
            selected: _status == s,
            showCheckmark: false,
            onSelected: (_) => setState(() => _status = s),
          ),
      ]),
      Padding(
        padding: const EdgeInsets.only(top: 6, left: 4),
        child: Text(statusHint(t, _status), style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
      ),
      if (!_status.atHome && place.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 2, left: 4),
          child: Text(t.statusLeavesShelf(place), style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
        ),
      if (_status == ItemStatus.notMine) ...[
        const SizedBox(height: 12),
        StoreField(
          controller: _c[_F.borrowedFrom]!,
          focusNode: _borrowedFocus,
          stores: widget.library.borrowedFromSuggestions,
          label: t.fieldBorrowedFrom,
          helper: t.borrowedFromHelper,
        ),
      ],
      if (_status == ItemStatus.gone) ...[
        const SizedBox(height: 12),
        GoneFields(
          how: _goneHow,
          on: _goneOn,
          to: _c[_F.goneTo]!,
          toFocus: _goneToFocus,
          suggestions: widget.library.goneToSuggestions,
          onHow: (h) => setState(() => _goneHow = h),
          onDate: (d) => setState(() => _goneOn = d),
        ),
      ],
    ];
  }

  Widget _field(_F f, String label,
      {int lines = 1,
      TextInputType? keyboard,
      bool required = false,
      String? helper,
      String? error,
      Widget? suffix,
      FocusNode? focus,
      FormFieldValidator<String>? validator}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: _c[f],
        focusNode: focus,
        decoration: InputDecoration(
            labelText: required ? '$label *' : label,
            helperText: helper,
            helperMaxLines: 2,
            errorText: error,
            errorMaxLines: 2,
            suffixIcon: suffix),
        minLines: lines,
        maxLines: lines == 1 ? 1 : null,
        keyboardType: keyboard,
        textInputAction: lines == 1 ? TextInputAction.next : TextInputAction.newline,
        validator: required
            ? (v) => (v ?? '').trim().isNotEmpty
                ? null
                : _searching
                    ? context.l10n.titleStillSearching
                    : context.l10n.requiredField
            : validator,
      ),
    );
  }

  Widget _pair(Widget a, Widget b) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(child: a),
        const SizedBox(width: 12),
        Expanded(child: b),
      ]);

  /// Gli altri volumi della biblioteca con lo stesso ISBN.
  List<Item> _duplicates() {
    final isbn = toIsbn13(_c[_F.isbn]!.text);
    if (isbn == null) return const [];
    return widget.library.items.where((i) => i.id != _item.id && sameIsbn(i.isbn, isbn)).toList();
  }

  @override
  Widget build(BuildContext context) {
    _opened; // Si ricorda com'è il modulo la prima volta che si disegna.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: _page(context),
    );
  }

  Widget _page(BuildContext context) {
    final t = context.l10n;
    final magazine = _kind == ItemKind.magazine;
    final shelf = widget.library.location(_locationId);
    final parent = widget.library.location(shelf?.parentId);
    final shelfBookcase = shelf != null && shelf.isBookcaseShelf && parent != null && parent.isBookcase ? parent : null;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.close), tooltip: t.cancel, onPressed: _leave),
        title: Text(switch ((widget.item == null, magazine)) {
          (true, true) => t.newMagazine,
          (true, false) => t.newBook,
          (false, true) => t.editMagazine,
          (false, false) => t.editBook,
        }),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilledButton(onPressed: _saving ? null : _save, child: Text(t.save)),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        // Tutti i campi insieme, non una ListView: quella toglie i campi fuori
        // dallo schermo, e un errore in uno di quelli non si vedrebbe.
        child: SingleChildScrollView(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SegmentedButton<ItemKind>(
            segments: [
              for (final k in ItemKind.values) ButtonSegment(value: k, label: Text(k.label)),
            ],
            selected: {_kind},
            onSelectionChanged: (s) => setState(() => _kind = s.first),
          ),
          const SizedBox(height: 12),
          ..._statusSection(context),
          const SizedBox(height: 16),
          if (widget.copyOf case final original?)
            _CopyNotice(magazine ? t.copyNoticeMagazine(original.displayTitle) : t.copyNoticeBook(original.displayTitle)),
          if (magazine) ...[
            _field(_F.title, t.fieldMagazineTitle, required: true),
            _pair(_field(_F.issueNumber, t.fieldIssueNumber), _field(_F.published, t.fieldIssueDate)),
            _field(_F.issn, 'ISSN',
                suffix: IconButton(
                  tooltip: t.scanBarcode,
                  icon: const Icon(Icons.barcode_reader),
                  onPressed: _scan,
                )),
            _field(_F.subtitle, t.fieldCoverTitle),
            _field(_F.publisher, t.fieldPublisher),
          ] else ...[
            _field(
              _F.isbn,
              'ISBN',
              keyboard: TextInputType.number,
              focus: _isbnFocus,
              error: _isbnError,
              helper: !_isNew
                  ? null
                  : onlineLookup.value || !onlineLookupAsked.value
                      ? t.isbnHelper
                      : t.isbnHelperOff,
              suffix: Row(mainAxisSize: MainAxisSize.min, children: [
                IconButton(
                  tooltip: t.scanBarcode,
                  icon: const Icon(Icons.barcode_reader),
                  onPressed: _searching ? null : _scan,
                ),
                _searching
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 2.5)),
                      )
                    : IconButton(
                        tooltip: t.searchCatalogsTooltip,
                        icon: const Icon(Icons.manage_search),
                        onPressed: _searchCatalogs,
                      ),
              ]),
            ),
            _LookupNotice(
              searching: _searching,
              result: _result,
              isNew: _isNew,
              duplicates: _duplicates(),
              onRetry: _searchCatalogs,
            ),
            _field(_F.title, t.fieldTitle, required: true),
            _field(_F.subtitle, t.fieldSubtitle),
            _field(_F.authors, t.fieldAuthors, helper: t.authorsHelper),
            _pair(_field(_F.publisher, t.fieldPublisher), _field(_F.published, t.fieldYear)),
          ],
          _pair(_field(_F.pages, t.fieldPages, keyboard: TextInputType.number), _field(_F.language, t.fieldLanguage)),
          _pair(_field(_F.format, t.fieldFormat), _field(_F.genre, t.fieldGenre)),
          if (!magazine) _field(_F.series, t.fieldSeries),
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: TagEditor(
              tags: _tags,
              suggestions: widget.library.tags.keys.toList(),
              onChanged: (t) => setState(() => _tags = t),
            ),
          ),
          // Un volume «Letto in prestito» o «Ceduto» non ha un posto negli scaffali.
          if (_status.atHome) ...[
            const SizedBox(height: 8),
            Text(t.whereItIs, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: Icon(Icons.shelves, color: Theme.of(context).colorScheme.primary),
                title: Text(_locationId == null ? t.placeNotSet : widget.library.pathLabel(_locationId)),
                subtitle: _locationId == null ? Text(t.placeNotSetHint) : null,
                trailing: Text(_locationId == null ? t.choose : t.change),
                onTap: () async {
                  final picked = await pickPlace(context, widget.library, _locationId);
                  if (picked != null) setState(() => _locationId = picked.id);
                },
              ),
            ),
            if (shelfBookcase != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: BookcaseView(
                  library: widget.library,
                  bookcase: shelfBookcase,
                  highlightShelfId: _locationId,
                  maxHeight: 180,
                ),
              ),
            if (_locationId != null)
              _field(_F.position, t.fieldPosition, keyboard: TextInputType.number, helper: t.positionHelper),
          ],
          const SizedBox(height: 8),
          Text(t.onTheShelf, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          _pair(
            _field(_F.height, t.fieldHeightCm,
                keyboard: const TextInputType.numberWithOptions(decimal: true),
                helper: t.sizeHelper,
                validator: _validateCm),
            _field(_F.thickness, t.fieldThicknessCm,
                keyboard: const TextInputType.numberWithOptions(decimal: true), validator: _validateCm),
          ),
          SpineColorPicker(
            value: _spineColor,
            automatic: Color(_item.hasCover && !_removeCover && _newCover == null && _item.coverColor != null
                ? _item.coverColor!
                : spineColorOf(Item(title: _c[_F.title]!.text)).toARGB32()),
            onChanged: (c) => setState(() => _spineColor = c),
          ),
          const SizedBox(height: 16),
          Text(t.purchaseSection, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          _pair(
            _field(_F.price, t.fieldPurchasePrice,
                keyboard: const TextInputType.numberWithOptions(decimal: true),
                validator: _validatePrice,
                suffix: CurrencyButton(
                  value: _currency,
                  onChanged: (c) => setState(() => _currency = c),
                )),
            PurchaseDateField(
              date: _purchaseDate,
              onTap: _pickPurchaseDate,
              onClear: () => setState(() => _purchaseDate = null),
            ),
          ),
          StoreField(
            controller: _c[_F.store]!,
            focusNode: _storeFocus,
            stores: widget.library.purchaseStores,
          ),
          if (widget.library.shared) ...[
            const SizedBox(height: 8),
            Text(t.householdSection, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            _PeopleChoice(
              label: t.fieldOwners,
              helper: t.ownersHelper,
              people: widget.library.people,
              chosen: _owners,
              onChanged: (v) => setState(() => _owners = v),
            ),
            _PeopleChoice(
              label: t.fieldReadBy,
              helper: t.readByHelper,
              people: widget.library.people,
              chosen: _readBy,
              onChanged: (v) => setState(() => _readBy = v),
            ),
            for (final name in widget.library.inPeopleOrder(_readBy))
              _ReadDateField(
                name: name,
                people: widget.library.people,
                date: _readOn[name],
                onChanged: (d) => setState(() => d == null ? _readOn.remove(name) : _readOn[name] = d),
              ),
          ],
          const SizedBox(height: 8),
          if (_status.atHome)
            _pair(
              _field(
                _F.loanedTo,
                t.fieldLentTo,
                validator: (v) => _loanDue != null && (v ?? '').trim().isEmpty ? t.loanDueNeedsName : null,
              ),
              PurchaseDateField(
                label: t.fieldLoanDue,
                date: _loanDue,
                onTap: _pickLoanDue,
                onClear: () => setState(() => _loanDue = null),
              ),
            ),
          _field(_F.description, t.fieldDescription, lines: 3),
          _field(_F.notes, t.fieldNotes, lines: 3),
          Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
            if (_newCover != null)
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: Image.memory(_newCover!, width: 56, height: 83, fit: BoxFit.cover),
                ),
              )
            else if (_showsCover && _item.id != null)
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: ItemCover(library: widget.library, item: _item, width: 56),
              ),
            OutlinedButton.icon(
              onPressed: _pickCover,
              icon: const Icon(Icons.image_outlined),
              label: Text(_showsCover ? t.changeCover : t.addCover),
            ),
            if (_showsCover)
              TextButton.icon(
                onPressed: _deleteCover,
                icon: const Icon(Icons.hide_image_outlined),
                label: Text(t.deleteCover),
              )
            else if (_removeCover)
              TextButton.icon(
                onPressed: () => setState(() => _removeCover = false),
                icon: const Icon(Icons.undo),
                label: Text(t.restoreCover),
              ),
          ]),
          if (_removeCover && _newCover == null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(t.coverDeletedOnSave, style: Theme.of(context).textTheme.bodySmall),
            ),
        ])),
      ),
    );
  }
}

bool _sameList(List<String> a, List<String> b) => a.length == b.length && a.toSet().containsAll(b);

bool _sameDates(Map<String, DateTime> a, Map<String, DateTime> b) =>
    a.length == b.length && a.entries.every((e) => b[e.key] == e.value);

/// La data in cui un lettore ha letto il volume (facoltativa).
class _ReadDateField extends StatelessWidget {
  const _ReadDateField({required this.name, required this.people, required this.date, required this.onChanged});

  final String name;
  final List<String> people;
  final DateTime? date;
  final ValueChanged<DateTime?> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    Future<void> pick() async {
      final today = DateTime.now();
      final picked = await showDatePicker(
        context: context,
        initialDate: date ?? today,
        firstDate: DateTime(1900),
        lastDate: today,
        helpText: t.readByDate(name),
      );
      if (picked != null) onChanged(picked);
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: pick,
        borderRadius: BorderRadius.circular(4),
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: t.readByDate(name),
            prefixIcon: Padding(
              padding: const EdgeInsets.all(12),
              child: PersonAvatar(name: name, radius: 12, people: people),
            ),
            suffixIcon: date == null
                ? const Icon(Icons.calendar_today_outlined)
                : IconButton(tooltip: t.clear, icon: const Icon(Icons.close), onPressed: () => onChanged(null)),
          ),
          child: Text(
            date == null ? t.readByNoDate : context.formatDate(date!),
            style: date == null ? TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant) : null,
          ),
        ),
      ),
    );
  }
}

/// Scelta di uno o più lettori, con un pulsante per ognuno.
class _PeopleChoice extends StatelessWidget {
  const _PeopleChoice({
    required this.label,
    required this.helper,
    required this.people,
    required this.chosen,
    required this.onChanged,
  });

  final String label;
  final String helper;
  final List<String> people;
  final List<String> chosen;
  final ValueChanged<List<String>> onChanged;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    // Anche chi non è più nell'elenco, se il volume lo nomina.
    final all = [...people, ...chosen.where((n) => !people.contains(n))];
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
        const SizedBox(height: 6),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final name in all)
            PersonChip(
              name: name,
              people: people,
              selected: chosen.contains(name),
              onSelected: (v) => onChanged([...chosen.where((n) => n != name), if (v) name]),
            ),
        ]),
        const SizedBox(height: 4),
        Text(helper, style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
      ]),
    );
  }
}

/// In cima a una copia: di chi è copia e cosa resta da fare.
class _CopyNotice extends StatelessWidget {
  const _CopyNotice(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      color: scheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        child: Row(children: [
          Icon(Icons.content_copy, size: 20, color: scheme.onSecondaryContainer),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: TextStyle(color: scheme.onSecondaryContainer))),
        ]),
      ),
    );
  }
}

/// Sotto l'ISBN: la ricerca in corso, cosa si è trovato e dove, e un avviso
/// se il libro è già in biblioteca.
class _LookupNotice extends StatelessWidget {
  const _LookupNotice({
    required this.searching,
    required this.result,
    required this.isNew,
    required this.duplicates,
    required this.onRetry,
  });

  final bool searching;
  final LookupResult? result;
  final bool isNew;
  final List<Item> duplicates;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final r = result;
    final lines = <Widget>[];
    if (duplicates.isNotEmpty) {
      final d = duplicates.first;
      lines.add(_line(
        context,
        Icons.warning_amber_rounded,
        scheme.error,
        duplicates.length == 1 ? t.alreadyHaveBook(d.displayTitle) : t.alreadyHaveCopies(duplicates.length),
      ));
    }
    if (searching) {
      lines.add(_line(context, Icons.travel_explore, scheme.primary, t.searchingCatalogs));
    } else if (r != null && isNew) {
      if (r.disabled) {
        lines.add(_line(context, Icons.public_off, scheme.onSurfaceVariant, t.onlineLookupOffNotice));
      } else if (r.found) {
        lines.add(_line(
          context,
          Icons.check_circle_outline,
          scheme.primary,
          t.dataFoundIn(t.joinAnd(r.book!.sources.map((s) => s.label).toList())),
        ));
      } else if (r.offline) {
        lines.add(_line(context, Icons.cloud_off, scheme.error,
            t.catalogsOffline,
            action: TextButton(onPressed: onRetry, child: Text(t.tryAgain))));
      } else if (r.unreachable.isNotEmpty) {
        // Il libro potrebbe essere proprio nel catalogo che non ha risposto.
        lines.add(_line(context, Icons.cloud_off, scheme.onSurfaceVariant,
            t.isbnNotFoundSomeOffline(r.unreachable.length, t.joinAnd(r.unreachable.map((s) => s.label).toList())),
            action: TextButton(onPressed: onRetry, child: Text(t.tryAgain))));
      } else {
        lines.add(_line(context, Icons.info_outline, scheme.onSurfaceVariant,
            t.isbnNotFound));
      }
      // Dal sito SBN non si può interrogare: per un libro italiano è il
      // catalogo che più spesso lo conosce, quindi lo si dice.
      if (!r.disabled && !r.found && !r.offline && !r.searched.contains(CatalogSource.sbn) && isItalianIsbn(r.isbn)) {
        lines.add(_line(context, Icons.phone_android, scheme.onSurfaceVariant, t.sbnOnlyInApp));
      }
    }
    if (lines.isEmpty) return const SizedBox.shrink();
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      color: scheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (searching) const Padding(padding: EdgeInsets.only(bottom: 8), child: LinearProgressIndicator()),
          ...lines,
        ]),
      ),
    );
  }

  Widget _line(BuildContext context, IconData icon, Color color, String text, {Widget? action}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 10),
        Expanded(child: Text(text)),
        ?action,
      ]),
    );
  }
}
