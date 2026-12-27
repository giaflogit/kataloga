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
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../data/catalog_pdf.dart';
import '../data/library.dart';
import '../l10n/l10n.dart';
import '../models/item.dart';
import '../models/plain_text.dart';
import '../models/purchase.dart';
import 'book_list_page.dart' show BottomAction;
import 'share_file.dart';
import 'share_picture.dart';
import 'spine_style.dart';
import 'view_settings.dart';

/// ⋮ › Condividi la biblioteca: un'immagine o un catalogo in PDF da mandare a
/// chi si vuole. Con [chosen] parte dai volumi scelti in «Seleziona».
Future<void> openShare(BuildContext context, Library library, {List<Item>? chosen}) async {
  if (library.items.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.shareEmpty)));
    return;
  }
  await Navigator.of(context).push<void>(
    MaterialPageRoute(builder: (_) => SharePage(library: library, chosen: chosen)),
  );
}

/// Un file pronto da condividere o da salvare.
typedef ShareableFile = ({Uint8List bytes, String name, String mimeType});

/// Apre la finestra «Condividi» del dispositivo.
Future<void> shareFile(ShareableFile file) => SharePlus.instance.share(
  ShareParams(
    files: [XFile.fromData(file.bytes, name: file.name, mimeType: file.mimeType)],
    fileNameOverrides: [file.name],
    // Se il browser rinuncia, c'è già «Salva»: niente download a sorpresa.
    downloadFallbackEnabled: false,
  ),
);

/// Salva il file dove sceglie l'utente (sul sito lo scarica); false se rinuncia.
Future<bool> _saveFile(ShareableFile file) async {
  final saved = await FilePicker.saveFile(fileName: file.name, bytes: file.bytes, mimeType: file.mimeType);
  // Sul sito il browser scarica da solo e non dice dove.
  return saved != null || kIsWeb;
}

/// Il nome del file, dal titolo scritto dall'utente.
@visibleForTesting
String shareFileName(String title, String extension) {
  final name = foldLetters(title).replaceAll(RegExp('[^A-Za-z0-9]+'), '-').replaceAll(RegExp(r'^-+|-+$'), '');
  return ['Kataloga', if (name.isNotEmpty) name].join('-') + extension;
}

enum _Kind { shelves, covers, catalog }

/// I gruppi di libri tra cui scegliere.
enum ShareBooks {
  home,
  read,
  favourites,
  wished,
  chosen;

  bool matches(Item i) => switch (this) {
    home => i.status == ItemStatus.have,
    read => i.read && !i.wishlist,
    favourites => (i.rating ?? 0) >= 4 && !i.wishlist,
    wished => i.wishlist,
    chosen => false,
  };

  String label(AppLocalizations t, int count) => switch (this) {
    home => t.shareHome(count),
    read => t.shareRead(count),
    favourites => t.shareFavourites(count),
    wished => t.shareWished(count),
    chosen => t.shareChosen(count),
  };

  String title(AppLocalizations t) => switch (this) {
    home => t.shareNameHome,
    read => t.shareNameRead,
    favourites => t.shareNameFavourites,
    wished => t.shareNameWished,
    chosen => t.shareNameChosen,
  };
}

enum _Order { author, title, color }

/// Quello che nel catalogo si può aggiungere: all'inizio è tutto spento,
/// perché riguarda la casa e altre persone.
enum _More { rating, place, notes, loans, prices }

class SharePage extends StatefulWidget {
  const SharePage({super.key, required this.library, this.chosen, this.canShare = canShareFile, this.share, this.save});

  final Library library;
  final List<Item>? chosen;

  /// Per le prove.
  final bool Function(String name, String mimeType) canShare;
  final Future<void> Function(ShareableFile file)? share;
  final Future<bool> Function(ShareableFile file)? save;

  @override
  State<SharePage> createState() => SharePageState();
}

class SharePageState extends State<SharePage> {
  Library get library => widget.library;

  var _kind = _Kind.shelves;
  late var _books = widget.chosen != null
      ? ShareBooks.chosen
      : ShareBooks.values.firstWhere((b) => library.items.any(b.matches), orElse: () => ShareBooks.chosen);
  late var _chosen = {for (final i in widget.chosen ?? const <Item>[]) i.id!};
  var _order = _Order.author;
  var _shape = PictureShape.portrait;
  var _showCount = true;
  final _more = <_More>{};
  final _title = TextEditingController();

  /// Il titolo proposto: se l'utente non l'ha cambiato, segue i libri scelti.
  String _proposed = '';

  ui.Image? _preview, _mark;
  final _covers = <int, ui.Image>{};
  int _coversHeight = 0, _hidden = 0, _drawing = 0;
  bool _busy = false;
  Timer? _typing;

  @override
  void initState() {
    super.initState();
    // I caratteri di scritture che l'app non ha (cinese, arabo…) sul sito
    // arrivano dopo: allora si ridisegna.
    PaintingBinding.instance.systemFonts.addListener(_draw);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _proposeTitle();
    if (_drawing == 0) _draw();
  }

  @override
  void dispose() {
    PaintingBinding.instance.systemFonts.removeListener(_draw);
    _typing?.cancel();
    _title.dispose();
    _preview?.dispose();
    _mark?.dispose();
    for (final c in _covers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _proposeTitle() {
    final proposed = _books.title(context.l10n);
    if (_title.text == _proposed) _title.text = proposed;
    _proposed = proposed;
  }

  void _set(VoidCallback change) {
    setState(change);
    _proposeTitle();
    _draw();
  }

  List<Item> get _items {
    final items = library.items
        .where((i) => _books == ShareBooks.chosen ? _chosen.contains(i.id) : _books.matches(i))
        .toList();
    return switch (_order) {
      _Order.author => sortItems(items, const ViewSettings(sort: SortBy.author)),
      _Order.title => sortItems(items, const ViewSettings(sort: SortBy.title)),
      _Order.color => sortByColor(items),
    };
  }

  String _howMany(List<Item> items) {
    final t = context.l10n;
    return items.every((i) => !i.isMagazine) ? t.photoGroup(items.length) : t.volumes(items.length);
  }

  SharePicture _picture(List<Item> items) => SharePicture(
    items: items,
    style: _kind == _Kind.covers ? PictureStyle.covers : PictureStyle.shelves,
    shape: _kind == _Kind.catalog ? PictureShape.sheet : _shape,
    title: _title.text.trim(),
    subtitle: _showCount ? _howMany(items) : '',
    covers: _covers,
    mark: _mark,
  );

  /// Ridisegna l'immagine: quella che si vede è proprio quella che si manda.
  Future<void> _draw() async {
    final turn = ++_drawing;
    final items = _items;
    if (items.isEmpty) {
      setState(() {
        _preview?.dispose();
        _preview = null;
        _hidden = 0;
      });
      return;
    }
    _mark ??= await decodeAt(
      (await rootBundle.load('assets/logo/3.0x/marchio.png')).buffer.asUint8List(),
      160,
    );
    if (_kind == _Kind.covers) await _loadCovers(_picture(items), turn);
    if (!mounted || turn != _drawing) return;
    final picture = _picture(items);
    final image = await picture.render();
    if (!mounted || turn != _drawing) return image.dispose();
    setState(() {
      _preview?.dispose();
      _preview = image;
      _hidden = _kind == _Kind.catalog ? 0 : picture.hidden;
    });
  }

  /// Legge le copertine che si vedono, grandi quanto serve.
  Future<void> _loadCovers(SharePicture picture, int turn) async {
    final height = picture.coverHeight;
    if (height > _coversHeight) {
      for (final c in _covers.values) {
        c.dispose();
      }
      _covers.clear();
      _coversHeight = height;
    }
    for (final item in picture.shownCovers.toList()) {
      if (_covers.containsKey(item.id)) continue;
      final bytes = await library.cover(item.id!);
      final image = bytes == null ? null : await decodeAt(bytes, _coversHeight);
      if (!mounted || turn != _drawing || image == null || _covers.containsKey(item.id)) {
        image?.dispose();
        if (!mounted || turn != _drawing) return;
        continue;
      }
      _covers[item.id!] = image;
    }
  }

  Future<void> _choose() async {
    final chosen = await Navigator.of(context).push<Set<int>>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => ChooseBooksPage(library: library, chosen: _chosen),
      ),
    );
    if (chosen == null || !mounted) return;
    _set(() {
      _chosen = chosen;
      _books = ShareBooks.chosen;
    });
  }

  Future<void> _send(ShareableFile file, {required bool share}) async {
    final t = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    try {
      if (share) {
        await (widget.share ?? shareFile)(file);
      } else if (await (widget.save ?? _saveFile)(file)) {
        messenger.showSnackBar(
          SnackBar(content: Text(kIsWeb ? t.shareDownloaded(file.name) : t.shareSaved(file.name))),
        );
      }
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(t.shareFailed('$e'))));
    }
  }

  Future<void> _sendPicture({required bool share}) async {
    final image = _preview;
    if (image == null || _busy) return;
    setState(() => _busy = true);
    try {
      final file = (
        bytes: await pngOf(image.clone()),
        name: shareFileName(_title.text, '.png'),
        mimeType: 'image/png',
      );
      if (mounted) await _send(file, share: share);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Quello che il catalogo dice di un volume. Lettori, proprietario e date di
  /// lettura non ci sono mai: riguardano altre persone.
  @visibleForTesting
  CatalogEntry entryOf(Item i) {
    final t = context.l10n;
    final color = spineColorOf(i);
    return CatalogEntry(
      title: i.displayTitle,
      authors: i.authorsLabel,
      details: [?i.publisher, ?i.published].where((s) => s.isNotEmpty).join(' · '),
      stars: _more.contains(_More.rating) ? i.rating ?? 0 : 0,
      more: [
        if (_more.contains(_More.place) && i.locationId != null) library.pathLabel(i.locationId),
        if (_more.contains(_More.loans) && i.isLoaned) t.lentTo(i.loanedTo!),
        if (_more.contains(_More.prices) && i.purchasePrice != null)
          formatPrice(i.purchasePrice!, i.purchaseCurrency, t.localeName),
      ],
      notes: _more.contains(_More.notes) ? i.notes ?? '' : '',
      color: color,
      ink: spineInkOn(color),
    );
  }

  /// Sul sito i caratteri delle scritture che l'app non ha (giapponese, arabo…)
  /// si scaricano dal sito stesso quando servono: qui si chiedono tutti, e si
  /// aspettano un momento, così nel catalogo non mancano.
  Future<void> _otherScripts(List<CatalogEntry> entries) async {
    final other = RegExp(r'[^\u0000-\u04FF\u1E00-\u22FF]');
    final text = [
      for (final e in entries) ...[e.title, e.authors, e.details, ...e.more, e.notes],
    ].where(other.hasMatch).join(' ');
    if (text.isEmpty) return;
    final arrived = Completer<void>();
    void done() => arrived.isCompleted ? null : arrived.complete();
    final fonts = PaintingBinding.instance.systemFonts..addListener(done);
    (TextPainter(text: TextSpan(text: text), textDirection: TextDirection.ltr)..layout()).dispose();
    // Se c'erano già non arriva nessun avviso.
    await arrived.future.timeout(const Duration(seconds: 2), onTimeout: () {});
    fonts.removeListener(done);
  }

  Future<void> _createCatalog() async {
    if (_busy) return;
    final t = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final items = _items, title = _title.text.trim();
    setState(() => _busy = true);
    final done = ValueNotifier(0);
    var cancelled = false, open = true;
    unawaited(
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (context) => PopScope(
          canPop: false,
          child: AlertDialog(
            content: ValueListenableBuilder(
              valueListenable: done,
              builder: (_, n, _) => Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t.shareCreating(n, items.length)),
                  const SizedBox(height: 16),
                  LinearProgressIndicator(value: n / items.length),
                ],
              ),
            ),
            actions: [TextButton(onPressed: () => cancelled = true, child: Text(t.cancel))],
          ),
        ),
      ).whenComplete(() => open = false),
    );
    Uint8List? bytes;
    try {
      final entries = [for (final i in items) entryOf(i)];
      if (kIsWeb) await _otherScripts(entries);
      final front = await _picture(items).render();
      final page = await jpegOf(front, quality: 88);
      front.dispose();
      bytes = await buildCatalogPdf(
        title: title,
        front: page!,
        entries: entries,
        cover: (n) async {
          final item = items[n];
          final stored = item.hasCover ? await library.cover(item.id!) : null;
          final image = stored == null ? null : await decodeAt(stored, 300);
          if (image == null) return null;
          try {
            return await jpegOf(image);
          } finally {
            image.dispose();
          }
        },
        fonts: (
          title: await rootBundle.load('assets/fonts/Literata.ttf'),
          text: await rootBundle.load('assets/fonts/SourceSans3.ttf'),
        ),
        onProgress: (n) => done.value = n,
        cancelled: () => cancelled,
      );
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(t.shareFailed('$e'))));
    }
    if (open) navigator.pop();
    if (!mounted) return;
    setState(() => _busy = false);
    if (bytes == null) return;
    final file = (bytes: bytes, name: shareFileName(title, '.pdf'), mimeType: 'application/pdf');
    // Un tocco in più, ma il browser apre «Condividi» solo subito dopo un tocco.
    final share = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.shareReady),
        content: Text(t.shareReadyText(_howMany(items), fileSizeLabel(file.bytes.length, t.localeName))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(t.cancel)),
          if (widget.canShare(file.name, file.mimeType)) ...[
            TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t.save)),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(t.shareAction)),
          ] else
            FilledButton(onPressed: () => Navigator.pop(context, false), child: Text(t.save)),
        ],
      ),
    );
    if (share != null && mounted) await _send(file, share: share);
  }

  // ------------------------------------------------------------- Schermo

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final some = _items.isNotEmpty;
    return Scaffold(
      appBar: AppBar(title: Text(t.shareTitle)),
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, box) {
            final preview = _previewBox(context, some);
            if (box.maxWidth >= 840) {
              final side = math.max(24.0, (box.maxWidth - 1100) / 2);
              return Padding(
                padding: EdgeInsets.symmetric(horizontal: side),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: Padding(padding: const EdgeInsets.symmetric(vertical: 16), child: preview)),
                    const SizedBox(width: 32),
                    Expanded(
                      child: ListView(padding: const EdgeInsets.symmetric(vertical: 16), children: _options(context)),
                    ),
                  ],
                ),
              );
            }
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                _kinds(context),
                const SizedBox(height: 12),
                SizedBox(height: math.max(260, box.maxHeight * 0.52), child: preview),
                ..._options(context, kinds: false),
              ],
            );
          },
        ),
      ),
      bottomNavigationBar: _bottom(context, some),
    );
  }

  Widget _previewBox(BuildContext context, bool some) {
    final t = context.l10n;
    if (!some) return Center(child: Text(t.shareNobody, textAlign: TextAlign.center));
    final image = _preview;
    if (image == null) return const Center(child: CircularProgressIndicator());
    return Center(
      child: AspectRatio(
        aspectRatio: image.width / image.height,
        child: DecoratedBox(
          decoration: const BoxDecoration(boxShadow: [BoxShadow(color: Color(0x40000000), blurRadius: 12, offset: Offset(0, 4))]),
          child: Semantics(
            image: true,
            label: '${_title.text}, ${_howMany(_items)}',
            child: RawImage(image: image, fit: BoxFit.contain, filterQuality: FilterQuality.medium),
          ),
        ),
      ),
    );
  }

  Widget _kinds(BuildContext context) {
    final t = context.l10n;
    return SegmentedButton<_Kind>(
      showSelectedIcon: false,
      segments: [
        ButtonSegment(value: _Kind.shelves, icon: const Icon(Icons.shelves), label: Text(t.shareShelves)),
        ButtonSegment(value: _Kind.covers, icon: const Icon(Icons.grid_view), label: Text(t.shareCovers)),
        ButtonSegment(value: _Kind.catalog, icon: const Icon(Icons.picture_as_pdf_outlined), label: Text(t.shareCatalog)),
      ],
      selected: {_kind},
      onSelectionChanged: (s) => _set(() {
        _kind = s.single;
        if (_kind == _Kind.catalog && _order == _Order.color) _order = _Order.author;
      }),
    );
  }

  List<Widget> _options(BuildContext context, {bool kinds = true}) {
    final t = context.l10n;
    final text = Theme.of(context).textTheme;
    final quiet = text.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant);
    final catalog = _kind == _Kind.catalog;
    Widget heading(String s) => Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 8),
      child: Text(s, style: text.titleMedium),
    );
    Widget note(String s) => Padding(padding: const EdgeInsets.only(top: 8), child: Text(s, style: quiet));
    Widget chips(List<Widget> children) => Wrap(spacing: 8, runSpacing: 8, children: children);
    return [
      if (kinds) _kinds(context),
      if (catalog) note(t.shareCatalogHint),
      if (_hidden > 0) note(t.shareHidden(_hidden)),
      heading(t.shareWhich),
      chips([
        for (final b in ShareBooks.values)
          if (b != ShareBooks.chosen)
            if (library.items.where(b.matches).length case final count when count > 0)
              ChoiceChip(label: Text(b.label(t, count)), selected: _books == b, onSelected: (_) => _set(() => _books = b)),
        if (_chosen.isNotEmpty)
          ChoiceChip(
            label: Text(ShareBooks.chosen.label(t, _chosen.length)),
            selected: _books == ShareBooks.chosen,
            onSelected: (_) => _set(() => _books = ShareBooks.chosen),
          ),
        ActionChip(avatar: const Icon(Icons.checklist), label: Text(t.shareChoose), onPressed: _choose),
      ]),
      const SizedBox(height: 20),
      TextField(
        controller: _title,
        maxLength: 60,
        decoration: InputDecoration(labelText: t.shareNameLabel, counterText: ''),
        onChanged: (_) {
          _typing?.cancel();
          _typing = Timer(const Duration(milliseconds: 300), _draw);
        },
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(t.shareCount),
        value: _showCount,
        onChanged: (v) => _set(() => _showCount = v),
      ),
      heading(t.shareOrder),
      chips([
        for (final (order, label) in [
          (_Order.author, t.shareByAuthor),
          (_Order.title, t.shareByTitle),
          if (!catalog) (_Order.color, t.shareByColor),
        ])
          ChoiceChip(label: Text(label), selected: _order == order, onSelected: (_) => _set(() => _order = order)),
      ]),
      if (catalog) ...[
        heading(t.shareMore),
        chips([
          for (final (more, label) in [
            (_More.rating, t.shareMoreRating),
            (_More.place, t.shareMorePlace),
            (_More.notes, t.shareMoreNotes),
            (_More.loans, t.shareMoreLoans),
            (_More.prices, t.shareMorePrices),
          ])
            FilterChip(
              label: Text(label),
              labelStyle: _more.contains(more) ? Theme.of(context).chipTheme.secondaryLabelStyle : null,
              selected: _more.contains(more),
              onSelected: (v) => setState(() => v ? _more.add(more) : _more.remove(more)),
            ),
        ]),
        note(_more.isEmpty ? t.shareMoreOff : t.shareMoreOn),
      ] else ...[
        heading(t.shareShape),
        chips([
          for (final (shape, label) in [(PictureShape.portrait, t.sharePortrait), (PictureShape.story, t.shareStory)])
            ChoiceChip(label: Text(label), selected: _shape == shape, onSelected: (_) => _set(() => _shape = shape)),
        ]),
      ],
      const SizedBox(height: 16),
      note(t.sharePrivacy),
      if (_kind != _Kind.shelves) note(t.shareRights),
    ];
  }

  Widget _bottom(BuildContext context, bool some) {
    final t = context.l10n;
    final ready = some && !_busy && _preview != null;
    final share = widget.canShare('a.png', 'image/png');
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainer,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: _kind == _Kind.catalog
                ? [
                    FilledButton.icon(
                      onPressed: ready ? _createCatalog : null,
                      icon: const Icon(Icons.picture_as_pdf_outlined),
                      label: Text(t.shareCreate),
                    ),
                  ]
                : [
                    if (share)
                      OutlinedButton.icon(
                        onPressed: ready ? () => _sendPicture(share: false) : null,
                        icon: const Icon(Icons.download),
                        label: Text(t.save),
                      ),
                    FilledButton.icon(
                      onPressed: ready ? () => _sendPicture(share: share) : null,
                      icon: Icon(share ? Icons.share : Icons.download),
                      label: Text(share ? t.shareAction : t.save),
                    ),
                  ],
          ),
        ),
      ),
    );
  }
}

/// I volumi come un arcobaleno: prima i colori, dal rosso al viola, poi i
/// grigi dal chiaro allo scuro.
@visibleForTesting
List<Item> sortByColor(List<Item> items) {
  (int, double, double) key(Item i) {
    final c = HSLColor.fromColor(spineColorOf(i));
    if (c.saturation < 0.14 || c.lightness < 0.1 || c.lightness > 0.93) return (1, -c.lightness, 0);
    // Fasce di colore vicine, e dentro ogni fascia dal chiaro allo scuro.
    return (0, ((c.hue + 12) % 360 / 24).floorToDouble(), -c.lightness);
  }

  final keyed = [for (final i in items) (key(i), i)];
  keyed.sort((a, b) {
    final (ga, ha, la) = a.$1;
    final (gb, hb, lb) = b.$1;
    if (ga != gb) return ga.compareTo(gb);
    if (ha != hb) return ha.compareTo(hb);
    return la.compareTo(lb);
  });
  return [for (final (_, i) in keyed) i];
}

/// «680 kB» o «3,4 MB».
@visibleForTesting
String fileSizeLabel(int bytes, String locale) => bytes < 1000 * 1000
    ? '${math.max(1, (bytes / 1000).round())} kB'
    : '${NumberFormat('0.0', locale).format(bytes / 1000000)} MB';

/// L'elenco in cui segnare i volumi da condividere.
class ChooseBooksPage extends StatefulWidget {
  const ChooseBooksPage({super.key, required this.library, required this.chosen});

  final Library library;
  final Set<int> chosen;

  @override
  State<ChooseBooksPage> createState() => _ChooseBooksPageState();
}

class _ChooseBooksPageState extends State<ChooseBooksPage> {
  late final _chosen = {...widget.chosen};
  late final _all = sortItems(widget.library.items, const ViewSettings(sort: SortBy.title));
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final words = plainWords(_query).split(' ');
    final found = [
      for (final i in _all)
        if (words.every(plainWords(i.searchText).contains)) i,
    ];
    return Scaffold(
      appBar: AppBar(title: Text(t.shareChooseTitle)),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                  child: TextField(
                    decoration: InputDecoration(labelText: t.photoChooseSearch, prefixIcon: const Icon(Icons.search)),
                    onChanged: (v) => setState(() => _query = v),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: found.length,
                    itemBuilder: (_, n) {
                      final item = found[n];
                      return CheckboxListTile(
                        controlAffinity: ListTileControlAffinity.leading,
                        title: Text(item.displayTitle),
                        subtitle: item.authorsLabel.isEmpty ? null : Text(item.authorsLabel),
                        value: _chosen.contains(item.id),
                        onChanged: (v) => setState(() => v! ? _chosen.add(item.id!) : _chosen.remove(item.id)),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: BottomAction(
        label: t.shareChooseDone(_chosen.length),
        onPressed: _chosen.isEmpty ? null : () => Navigator.pop(context, _chosen),
      ),
    );
  }
}
