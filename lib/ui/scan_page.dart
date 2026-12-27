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

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/library.dart';
import '../l10n/l10n.dart';
import '../lookup/book_lookup.dart';
import '../lookup/isbn.dart';
import '../lookup/online_lookup.dart';
import '../models/item.dart';
import 'item_cover.dart';
import 'item_form.dart';
import 'linked_text.dart';
import 'online_consent.dart';
import 'place_picker.dart';

/// Com'è andata la lettura di un codice.
enum ShotState {
  /// Salvato, e si stanno cercando i dati nei cataloghi.
  searching,
  saved,

  /// Salvato con il solo codice: i cataloghi non lo conoscono, non
  /// rispondono, o la ricerca online è spenta.
  notFound,
  offline,
  off,

  /// Una rivista: il codice a barre non dice il numero.
  magazine,

  /// Non salvato: c'era già, o non è il codice di un libro.
  already,
  wrong;

  bool get toComplete => this == notFound || this == offline || this == off || this == magazine;
}

/// Un codice letto con la pistola.
class Shot {
  Shot(this.code, this.state, {this.itemId});
  final String code;
  ShotState state;

  /// Il volume salvato (o quello che c'era già).
  int? itemId;
}

/// Una serie di letture in «Spara e continua». Ogni libro si salva subito,
/// anche prima che i cataloghi rispondano, così non se ne perde nessuno se
/// si chiude la pagina o manca la rete; i dati arrivano dopo. Le ricerche
/// vanno avanti anche a pagina chiusa.
class ScanSession extends ChangeNotifier {
  ScanSession(this.library, {BookLookup? lookup, this.interval = const Duration(seconds: 1)})
    : _lookup = lookup ?? bookLookup;

  final Library library;
  final BookLookup _lookup;

  /// Il tempo minimo tra due ricerche: i cataloghi chiedono di non mandarne
  /// più di una al secondo.
  final Duration interval;

  /// Le letture, dalla più recente.
  final shots = <Shot>[];

  /// Dove vanno i libri, uno accanto all'altro da sinistra; null: nessun posto.
  int? place;

  final _queue = <Shot>[];
  bool _busy = false, _closed = false;

  // Un salvataggio alla volta, nell'ordine delle letture.
  Future<void> _saving = Future.value();

  int count(bool Function(ShotState) test) => shots.where((s) => test(s.state)).length;

  void _tell() {
    if (!_closed) notifyListeners();
  }

  @override
  void dispose() {
    _closed = true;
    super.dispose();
  }

  /// Registra un codice. Con [copy] lo salva anche se c'è già.
  Future<Shot> add(String code, {bool copy = false}) {
    final done = _saving.then((_) => _add(code, copy: copy));
    _saving = done.then((_) {}, onError: (_) {});
    return done;
  }

  Future<Shot> _add(String code, {required bool copy}) async {
    final parsed = BookCode.parse(code);
    final shot = switch (parsed) {
      null => Shot(cleanCode(code).isEmpty ? code.trim() : cleanCode(code), ShotState.wrong),
      IsbnCode(:final isbn) => await _book(isbn, copy: copy),
      IssnCode(:final issn) => await _magazine(issn),
    };
    shots.insert(0, shot);
    if (shot.state == ShotState.searching) {
      _queue.add(shot);
      unawaited(_search());
    }
    _tell();
    return shot;
  }

  Future<Shot> _book(String isbn, {required bool copy}) async {
    final known = library.items.where((i) => sameIsbn(i.isbn, isbn)).firstOrNull;
    if (known != null && !copy) return Shot(isbn, ShotState.already, itemId: known.id);
    final item = await _save(Item(title: tr.gunPlaceholder(isbn), isbn: isbn));
    return Shot(isbn, onlineLookup.value ? ShotState.searching : ShotState.off, itemId: item.id);
  }

  Future<Shot> _magazine(String issn) async {
    final known = library.items.where((i) => i.isMagazine && i.issn == issn).firstOrNull;
    final item = await _save(
      Item(
        kind: ItemKind.magazine,
        title: known?.title ?? tr.gunPlaceholderMagazine(issn),
        issn: issn,
        publisher: known?.publisher,
        language: known?.language,
      ),
    );
    return Shot(issn, ShotState.magazine, itemId: item.id);
  }

  /// Un libro che risultava tra i desideri, ceduto o preso in prestito è qui.
  Future<void> nowHave(Shot shot) async {
    final item = library.byId(shot.itemId ?? -1);
    if (item == null) return;
    await _save(item..status = ItemStatus.have);
    shot.state = ShotState.saved;
    _tell();
  }

  Future<Item> _save(Item item) {
    if (place != null && library.location(place) != null) {
      item
        ..locationId = place
        ..shelfPosition = (library.itemsAt(place!).lastOrNull?.shelfPosition ?? library.itemsAt(place!).length) + 1;
    }
    return library.save(item);
  }

  /// Rimette in coda un libro che i cataloghi non hanno dato.
  void retry(Shot shot) {
    shot.state = ShotState.searching;
    _queue.add(shot);
    unawaited(_search());
    _tell();
  }

  Future<void> remove(Shot shot) async {
    shots.remove(shot);
    _queue.remove(shot);
    if (library.byId(shot.itemId ?? -1) case final item?) await library.delete(item);
    _tell();
  }

  /// Il volume di [shot] è stato completato a mano.
  void completed(Shot shot) {
    shot.state = ShotState.saved;
    _tell();
  }

  Future<void> _search() async {
    if (_busy) return;
    _busy = true;
    while (_queue.isNotEmpty) {
      final shot = _queue.removeAt(0);
      final started = DateTime.now();
      LookupResult? result;
      try {
        result = await _lookup.lookup(shot.code);
      } catch (_) {
        // Come se i cataloghi non rispondessero.
      }
      // Preso di nuovo dalla biblioteca: intanto può essere cambiato, anche da
      // un altro dispositivo, o eliminato.
      final item = library.byId(shot.itemId ?? -1);
      if (item != null && result != null && result.found) {
        fillFromCatalogs(item, result.book!);
        await library.save(item, cover: item.hasCover ? null : result.cover);
      }
      shot.state = result == null || result.offline
          ? ShotState.offline
          : result.disabled
          ? ShotState.off
          : result.book?.title != null
          ? ShotState.saved
          : ShotState.notFound;
      _tell();
      final wait = interval - DateTime.now().difference(started);
      if (_queue.isNotEmpty && wait > Duration.zero) await Future<void>.delayed(wait);
    }
    _busy = false;
  }
}

/// Scrive in [item] i dati di un catalogo, senza toccare quelli che ha già.
void fillFromCatalogs(Item item, BookRecord book) {
  if (item.needsTitle && book.title != null) item.title = book.title!;
  item
    ..subtitle ??= book.subtitle
    ..authors = item.authors.isEmpty ? [...book.authors] : item.authors
    ..publisher ??= book.publisher
    ..published ??= book.year
    ..pages ??= book.pages
    ..language ??= book.language
    ..series ??= book.series
    ..description ??= book.description
    ..heightCm ??= book.heightCm
    ..thicknessCm ??= book.thicknessCm;
}

/// I codici scritti da una pistola in una volta sola. Molte premono Invio alla
/// fine, altre no; alcune aggiungono le cifre piccole a destra del codice a
/// barre, che non servono. Due letture attaccate diventano due codici.
List<String> splitCodes(String text) {
  final digits = cleanCode(text);
  if (digits.length <= 13) return digits.isEmpty && text.trim().isEmpty ? const [] : [text];
  final codes = <String>[];
  var rest = digits;
  while (rest.length >= 13 && isValidEan13(rest.substring(0, 13))) {
    codes.add(rest.substring(0, 13));
    rest = rest.substring(13);
  }
  return codes.isEmpty ? [text] : codes;
}

/// Apre «Spara e continua», dopo aver chiesto se si può cercare online.
Future<void> openScanAndKeepGoing(BuildContext context, Library library, {int? place}) async {
  await askOnlineLookup(context, library);
  if (!context.mounted) return;
  await Navigator.of(context).push<void>(
    MaterialPageRoute(builder: (_) => ScanPage(library: library, place: place)),
  );
}

class ScanPage extends StatefulWidget {
  const ScanPage({super.key, required this.library, this.place, this.lookup, this.interval = const Duration(seconds: 1)});

  final Library library;
  final int? place;

  /// Per le prove.
  final BookLookup? lookup;
  final Duration interval;

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  late final _session = ScanSession(widget.library, lookup: widget.lookup, interval: widget.interval)
    ..place = widget.place;
  final _code = TextEditingController();
  late final _focus = FocusNode(onKeyEvent: _onKey);
  Timer? _pause;

  @override
  void dispose() {
    _pause?.cancel();
    _code.dispose();
    _focus.dispose();
    _session.dispose();
    super.dispose();
  }

  /// Alcune pistole premono Tab invece di Invio: non deve spostarsi altrove.
  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event.logicalKey != LogicalKeyboardKey.tab || _code.text.isEmpty) return KeyEventResult.ignored;
    if (event is KeyDownEvent) _submit();
    return KeyEventResult.handled;
  }

  /// Senza Invio alla fine: il codice è completo se le cifre tornano e per un
  /// attimo non ne arrivano altre.
  void _onChanged(String text) {
    _pause?.cancel();
    final digits = cleanCode(text);
    if (digits.length < 13 || !isValidEan13(digits.substring(0, 13))) return;
    _pause = Timer(const Duration(milliseconds: 150), _submit);
  }

  Future<void> _submit() async {
    _pause?.cancel();
    final codes = splitCodes(_code.text);
    _code.clear();
    _focus.requestFocus();
    for (final code in codes) {
      _signal(await _session.add(code));
    }
  }

  /// Chi spara guarda i libri, non lo schermo: un segnale se qualcosa non va.
  void _signal(Shot shot) {
    if (shot.state != ShotState.wrong && shot.state != ShotState.already) return;
    SystemSound.play(SystemSoundType.alert);
    HapticFeedback.heavyImpact();
  }

  Future<void> _choosePlace() async {
    final place = await pickPlace(context, widget.library, _session.place);
    if (!mounted) return;
    if (place != null) setState(() => _session.place = place.id);
    _focus.requestFocus();
  }

  Future<void> _complete(Shot shot) async {
    final item = widget.library.byId(shot.itemId ?? -1);
    if (item == null) return;
    final saved = await editItem(context, widget.library, item);
    if (!mounted) return;
    if (saved != null) _session.completed(shot);
    _focus.requestFocus();
  }

  Future<void> _remove(Shot shot) async {
    final messenger = ScaffoldMessenger.of(context);
    final title = widget.library.byId(shot.itemId ?? -1)?.displayTitle ?? shot.code;
    final text = context.l10n.gunRemoved(title);
    await _session.remove(shot);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
    _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(t.gunTitle)),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListenableBuilder(
              listenable: Listenable.merge([_session, widget.library, onlineLookup]),
              builder: (context, _) {
                final shots = _session.shots;
                final saved = _session.count((s) => s != ShotState.already && s != ShotState.wrong);
                final incomplete = _session.count((s) => s.toComplete);
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (shots.isEmpty) ...[
                            LinkedText(onlineLookup.value ? t.gunIntro : t.gunIntroOff),
                            const SizedBox(height: 16),
                          ],
                          // Con una chiave: quando sopra sparisce il testo iniziale,
                          // il campo dev'essere lo stesso, o la tastiera si
                          // stacca e il codice seguente si perde.
                          TextField(
                            key: const ValueKey('codice'),
                            controller: _code,
                            focusNode: _focus,
                            autofocus: true,
                            keyboardType: TextInputType.number,
                            autocorrect: false,
                            enableSuggestions: false,
                            // Con «Fine» (done) Flutter staccherebbe e
                            // riattaccherebbe la tastiera a ogni Invio, e nel
                            // browser il codice seguente si potrebbe perdere.
                            textInputAction: TextInputAction.none,
                            style: text.titleLarge,
                            decoration: InputDecoration(
                              labelText: t.gunField,
                              helperText: t.gunFieldHelper,
                              helperMaxLines: 3,
                              prefixIcon: const Icon(Icons.barcode_reader),
                            ),
                            onChanged: _onChanged,
                            onSubmitted: (_) => _submit(),
                            // Il campo resta pronto per il prossimo codice.
                            onEditingComplete: () {},
                            onTapOutside: (_) {},
                          ),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(Icons.shelves, color: scheme.primary),
                            title: Text(t.gunPlace),
                            subtitle: Text(
                              _session.place == null ? t.gunPlaceNone : widget.library.pathLabel(_session.place),
                            ),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: _choosePlace,
                          ),
                          if (shots.isNotEmpty)
                            Text(
                              [t.gunSaved(saved), if (incomplete > 0) t.gunToComplete(incomplete)].join(' · '),
                              style: text.titleMedium,
                            ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                        itemCount: shots.length,
                        itemBuilder: (_, n) => _tile(shots[n]),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _tile(Shot shot) {
    final t = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final item = widget.library.byId(shot.itemId ?? -1);
    final line = switch (shot.state) {
      ShotState.searching => t.gunSearching,
      ShotState.saved => item?.authorsLabel ?? '',
      ShotState.notFound => t.gunNotFound,
      ShotState.offline => t.gunOffline,
      ShotState.off => t.gunOff,
      ShotState.magazine => t.gunMagazine,
      ShotState.already => item == null || item.status == ItemStatus.have ? t.gunAlready : t.gunOther(item.status.label),
      ShotState.wrong => t.gunWrong,
    };
    final problem = shot.state != ShotState.saved && shot.state != ShotState.searching;
    final buttons = [
      if (shot.state.toComplete && item != null) (t.gunComplete, () => _complete(shot)),
      if (shot.state == ShotState.offline) (t.gunRetry, () => _session.retry(shot)),
      if (shot.state == ShotState.already && item != null && item.status != ItemStatus.have)
        (t.gunNowHave, () => _session.nowHave(shot))
      else if (shot.state == ShotState.already)
        (t.gunAddCopy, () => _session.add(shot.code, copy: true)),
    ];
    return Padding(
      key: ObjectKey(shot),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 46,
            child: shot.state == ShotState.searching
                ? const Center(child: Padding(padding: EdgeInsets.all(10), child: CircularProgressIndicator(strokeWidth: 2)))
                : item == null
                ? Icon(shot.state == ShotState.wrong ? Icons.error_outline : Icons.check, color: scheme.error)
                : ItemCover(library: widget.library, item: item),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item == null || item.needsTitle ? shot.code : item.displayTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (line.isNotEmpty)
                  Text(line, style: problem ? TextStyle(color: scheme.primary, fontWeight: FontWeight.w600) : null),
                if (buttons.isNotEmpty)
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final (label, action) in buttons)
                        TextButton(
                          style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 8)),
                          onPressed: () {
                            action();
                            _focus.requestFocus();
                          },
                          child: Text(label),
                        ),
                    ],
                  ),
              ],
            ),
          ),
          if (item != null && shot.state != ShotState.already)
            IconButton(
              tooltip: t.gunRemove,
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _remove(shot),
            ),
        ],
      ),
    );
  }
}
