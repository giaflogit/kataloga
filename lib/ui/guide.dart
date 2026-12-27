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

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import 'feedback.dart';
import 'guide_search.dart';
import 'guide_words.dart';
import 'linked_text.dart';
import 'readers_icon.dart';

/// Un argomento della guida: un nome fisso (per i test e per ricordare quali
/// argomenti sono aperti), l'icona, il titolo e il testo.
typedef GuideSection = ({String id, Widget icon, String title, String body});

/// Gli argomenti della guida, nell'ordine in cui si leggono. I testi sono nei
/// file delle traduzioni (lib/l10n, chiavi `guide…`); lo stesso testo, in
/// italiano e in inglese, è in GUIDE.md, che si rigenera con
/// `UPDATE_GUIDE=1 flutter test test/guide_test.dart`.
List<GuideSection> guideSections(AppLocalizations t) => [
  (id: 'start', icon: const Icon(Icons.waving_hand_outlined), title: t.guideStartTitle, body: t.guideStart),
  (id: 'add', icon: const Icon(Icons.add_circle_outline), title: t.guideAddTitle, body: t.guideAdd),
  (id: 'gun', icon: const Icon(Icons.bolt), title: t.guideGunTitle, body: t.guideGun),
  (id: 'online', icon: const Icon(Icons.travel_explore), title: t.guideOnlineTitle, body: t.guideOnline),
  (id: 'covers', icon: const Icon(Icons.image_search), title: t.guideCoversTitle, body: t.guideCovers),
  (id: 'magazines', icon: const Icon(Icons.newspaper), title: t.guideMagazinesTitle, body: t.guideMagazines),
  (id: 'item', icon: const Icon(Icons.menu_book_outlined), title: t.guideItemTitle, body: t.guideItem),
  (id: 'edit', icon: const Icon(Icons.edit_outlined), title: t.guideEditTitle, body: t.guideEdit),
  (id: 'duplicate', icon: const Icon(Icons.content_copy), title: t.guideDuplicateTitle, body: t.guideDuplicate),
  (id: 'status', icon: const Icon(Icons.local_library_outlined), title: t.guideStatusTitle, body: t.guideStatus),
  (id: 'loans', icon: const Icon(Icons.handshake_outlined), title: t.guideLoansTitle, body: t.guideLoans),
  (id: 'search', icon: const Icon(Icons.search), title: t.guideSearchTitle, body: t.guideSearch),
  (id: 'view', icon: const Icon(Icons.view_quilt_outlined), title: t.guideViewTitle, body: t.guideView),
  (id: 'bulk', icon: const Icon(Icons.checklist), title: t.guideBulkTitle, body: t.guideBulk),
  (id: 'stats', icon: const Icon(Icons.bar_chart), title: t.guideStatsTitle, body: t.guideStats),
  (id: 'people', icon: const ReadersIcon(), title: t.guidePeopleTitle, body: t.guidePeople),
  (id: 'places', icon: const Icon(Icons.meeting_room_outlined), title: t.guidePlacesTitle, body: t.guidePlaces),
  (id: 'bookcase', icon: const Icon(Icons.shelves), title: t.guideBookcaseTitle, body: t.guideBookcase),
  (id: 'move', icon: const Icon(Icons.open_with), title: t.guideMoveTitle, body: t.guideMove),
  (id: 'photo', icon: const Icon(Icons.photo_camera_outlined), title: t.guidePhotoTitle, body: t.guidePhoto),
  (id: 'spines', icon: const Icon(Icons.straighten), title: t.guideSpinesTitle, body: t.guideSpines),
  (id: 'backup', icon: const Icon(Icons.save_outlined), title: t.guideBackupTitle, body: t.guideBackup),
  (id: 'export', icon: const Icon(Icons.table_chart_outlined), title: t.guideExportTitle, body: t.guideExport),
  (id: 'share', icon: const Icon(Icons.share), title: t.guideShareTitle, body: t.guideShare),
  (id: 'sync', icon: const Icon(Icons.cloud_outlined), title: t.guideSyncTitle, body: t.guideSync),
  (id: 'import', icon: const Icon(Icons.upload_file), title: t.guideImportTitle, body: t.guideImport),
  (
    id: 'handylib',
    icon: const Icon(Icons.table_view_outlined),
    title: t.guideHandyLibTitle,
    // Le stesse regole che si leggono nella finestra prima dell'importazione.
    body: '${t.guideHandyLib}\n${t.handylibRules}',
  ),
  (id: 'language', icon: const Icon(Icons.translate), title: t.guideLanguageTitle, body: t.guideLanguage),
  (id: 'devices', icon: const Icon(Icons.devices), title: t.guideDevicesTitle, body: t.guideDevices),
  (id: 'info', icon: const Icon(Icons.info_outline), title: t.guideInfoTitle, body: t.guideInfo),
];

/// La sezione «Guida», accanto a Libri, Librerie e Lettori: come si usa ogni
/// funzione, un argomento alla volta. Gli argomenti si aprono con un tocco;
/// nei testi le voci del menu citate come «⋮ › Privacy» e gli indirizzi si
/// possono toccare. La casella in cima propone il paragrafo che risponde a
/// quello che si scrive (guide_search.dart).
class GuidePage extends StatefulWidget {
  const GuidePage({super.key, this.active = true});

  /// Se è la sezione che si sta guardando: allora Ctrl+F cerca qui.
  final bool active;

  @override
  State<GuidePage> createState() => _GuidePageState();
}

class _GuidePageState extends State<GuidePage> {
  final _query = TextEditingController();
  final _queryFocus = FocusNode();
  final _pageFocus = FocusNode(debugLabel: 'Guida', skipTraversal: true);

  FocusNode? _focusBefore;

  AppLocalizations? _language;
  late List<GuideSection> _sections;
  late GuideSearch _search;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final t = context.l10n;
    if (t == _language) return;
    _language = t;
    _sections = guideSections(t);
    _search = GuideSearch([for (final s in _sections) (title: s.title, body: s.body)], guideWords(t.localeName));
  }

  @override
  void didUpdateWidget(GuidePage old) {
    super.didUpdateWidget(old);
    if (widget.active == old.active) return;
    if (widget.active) {
      _focusBefore = FocusManager.instance.primaryFocus;
      _pageFocus.requestFocus();
    } else if (_pageFocus.hasFocus) {
      // La tastiera torna alla sezione da cui si era arrivati.
      _pageFocus.unfocus();
      if (_focusBefore?.context?.mounted ?? false) _focusBefore!.requestFocus();
    }
  }

  @override
  void dispose() {
    _query.dispose();
    _queryFocus.dispose();
    _pageFocus.dispose();
    super.dispose();
  }

  void _clear() => setState(_query.clear);

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final text = Theme.of(context).textTheme;
    final searching = _search.canSearch(_query.text);
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyF, control: true): _queryFocus.requestFocus,
        const SingleActivator(LogicalKeyboardKey.escape): _clear,
      },
      child: Focus(
        focusNode: _pageFocus,
        child: Scaffold(
          body: SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              // Sugli schermi larghi le righe restano di una lunghezza che si legge bene.
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                      child: Row(
                        children: [
                          Expanded(child: Text(t.guideTab, style: text.headlineMedium)),
                          OutlinedButton.icon(
                            onPressed: () => openFeedback(context),
                            icon: const Icon(Icons.rate_review_outlined),
                            label: Text(t.feedbackMenu),
                          ),
                        ],
                      ),
                    ),
                    // La casella resta in vista anche scorrendo.
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: TextField(
                        controller: _query,
                        focusNode: _queryFocus,
                        textInputAction: TextInputAction.search,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          hintText: t.guideSearchHint,
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: _query.text.isEmpty
                              ? null
                              : IconButton(tooltip: t.clear, icon: const Icon(Icons.close), onPressed: _clear),
                        ),
                      ),
                    ),
                    Expanded(child: searching ? _results(context) : _topics(context)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Tutti gli argomenti, da aprire con un tocco.
  Widget _topics(BuildContext context) {
    final t = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return ListView(
      key: const PageStorageKey('guide-topics'),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      children: [
        Text(
          '${t.guideIntro} ${t.guideIntroHint}',
          style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 16),
        for (final s in _sections)
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            clipBehavior: Clip.antiAlias,
            child: ExpansionTile(
              key: PageStorageKey('guide-${s.id}'),
              leading: IconTheme.merge(data: IconThemeData(color: scheme.primary), child: s.icon),
              title: Text(s.title, style: text.titleMedium),
              initiallyExpanded: s.id == 'start',
              shape: const Border(),
              collapsedShape: const Border(),
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              // Il testo si può selezionare e copiare (per esempio
              // l'indirizzo del sito), e i link si aprono con un tocco.
              children: [SelectionArea(child: LinkedText(s.body))],
            ),
          ),
      ],
    );
  }

  /// I paragrafi che rispondono a quello che è scritto nella casella.
  Widget _results(BuildContext context) {
    final t = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final query = _query.text.trim();
    final hits = _search.find(_query.text);
    Widget heading(String s) => Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 8),
      child: Semantics(
        header: true,
        child: Text(s, style: text.labelLarge?.copyWith(color: scheme.onSurfaceVariant)),
      ),
    );
    return ListView(
      // A ogni nuova ricerca si riparte dall'alto.
      key: ValueKey(query),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: [
        if (hits.isEmpty) ...[
          const SizedBox(height: 8),
          Text(t.guideSearchNothing(query), style: text.titleMedium),
          const SizedBox(height: 8),
          Text(t.guideSearchNothingHint, style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
          const SizedBox(height: 12),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: FilledButton.tonalIcon(
              onPressed: () => openFeedback(context),
              icon: const Icon(Icons.rate_review_outlined),
              label: Text(t.feedbackMenu),
            ),
          ),
        ],
        for (final (i, h) in hits.indexed) ...[
          if (i == 0) heading(t.guideSearchBest),
          if (i == 1) heading(t.guideSearchOthers),
          _Result(
            key: ValueKey((h.section, h.passage)),
            section: _sections[h.section],
            hit: h,
            search: _search,
          ),
        ],
      ],
    );
  }
}

/// Un paragrafo trovato, con il suo argomento: si può leggere anche tutto.
class _Result extends StatefulWidget {
  const _Result({super.key, required this.section, required this.hit, required this.search});

  final GuideSection section;
  final GuideHit hit;
  final GuideSearch search;

  @override
  State<_Result> createState() => _ResultState();
}

class _ResultState extends State<_Result> {
  bool _whole = false;
  final _found = GlobalKey();

  /// Quante voci di un elenco si mostrano, prima di «Leggi tutto l'argomento».
  static const _maxBullets = 4;

  void _toggle() {
    setState(() => _whole = !_whole);
    // Il paragrafo trovato resta sotto gli occhi, anche in un argomento lungo.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_found.currentContext case final c? when c.mounted) {
        Scrollable.ensureVisible(c, alignment: 0.2, duration: const Duration(milliseconds: 250));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final all = guidePassages(widget.section.body);
    final at = widget.hit.passage;
    final found = all[at];

    Widget passage(int i, {bool alone = false}) {
      final p = all[i];
      // Da sola, una voce di un elenco non finisce con il punto e virgola.
      final s = alone && p.text.endsWith(';') ? p.text.substring(0, p.text.length - 1) : p.text;
      final body = LinkedText(s, marks: widget.search.marks(widget.hit, s));
      return Padding(
        padding: EdgeInsets.only(top: p.gap && _whole ? 12 : 2),
        child: p.bullet
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [const Text('•  '), Expanded(child: body)],
              )
            : body,
      );
    }

    final List<Widget> shown;
    var more = false;
    if (_whole) {
      shown = [
        for (var i = 0; i < all.length; i++)
          i == at
              ? Container(
                  key: _found,
                  margin: const EdgeInsets.only(top: 8, bottom: 4),
                  padding: const EdgeInsets.fromLTRB(12, 4, 8, 6),
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer.withValues(alpha: 0.5),
                    border: BorderDirectional(start: BorderSide(color: scheme.primary, width: 3)),
                  ),
                  child: passage(i),
                )
              : passage(i),
      ];
    } else {
      // Con la frase che introduce l'elenco si vedono anche le prime voci, e
      // con una voce la frase che la introduce.
      final bullets = [
        for (var i = 0; i < all.length; i++)
          if (all[i].lead == at) i,
      ];
      more = bullets.length > _maxBullets;
      shown = [
        if (found.lead case final lead?)
          Text(all[lead].text, style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
        KeyedSubtree(key: _found, child: passage(at, alone: true)),
        for (final i in bullets.take(_maxBullets)) passage(i),
        if (more) const Text('…'),
      ];
    }
    // Se l'argomento è tutto qui, non c'è altro da leggere.
    final complete = !more && all.length == (found.lead == null ? 1 + all.where((p) => p.lead == at).length : 2);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 14, 16, complete ? 16 : 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IconTheme.merge(data: IconThemeData(color: scheme.primary, size: 22), child: widget.section.icon),
                const SizedBox(width: 12),
                Expanded(child: Text(widget.section.title, style: theme.textTheme.titleMedium)),
              ],
            ),
            const SizedBox(height: 8),
            SelectionArea(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: shown),
            ),
            if (!complete)
              Transform.translate(
                // Il testo del pulsante resta allineato al paragrafo.
                offset: const Offset(-12, 0),
                child: TextButton.icon(
                  onPressed: _toggle,
                  icon: Icon(_whole ? Icons.unfold_less : Icons.unfold_more, size: 20),
                  label: Text(_whole ? t.guideSearchLess : t.guideSearchWhole),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
