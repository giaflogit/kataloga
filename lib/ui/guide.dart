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

import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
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
  (id: 'online', icon: const Icon(Icons.travel_explore), title: t.guideOnlineTitle, body: t.guideOnline),
  (id: 'covers', icon: const Icon(Icons.image_search), title: t.guideCoversTitle, body: t.guideCovers),
  (id: 'magazines', icon: const Icon(Icons.newspaper), title: t.guideMagazinesTitle, body: t.guideMagazines),
  (id: 'item', icon: const Icon(Icons.menu_book_outlined), title: t.guideItemTitle, body: t.guideItem),
  (id: 'edit', icon: const Icon(Icons.edit_outlined), title: t.guideEditTitle, body: t.guideEdit),
  (id: 'duplicate', icon: const Icon(Icons.content_copy), title: t.guideDuplicateTitle, body: t.guideDuplicate),
  (id: 'status', icon: const Icon(Icons.local_library_outlined), title: t.guideStatusTitle, body: t.guideStatus),
  (id: 'search', icon: const Icon(Icons.search), title: t.guideSearchTitle, body: t.guideSearch),
  (id: 'view', icon: const Icon(Icons.view_quilt_outlined), title: t.guideViewTitle, body: t.guideView),
  (id: 'bulk', icon: const Icon(Icons.checklist), title: t.guideBulkTitle, body: t.guideBulk),
  (id: 'people', icon: const ReadersIcon(), title: t.guidePeopleTitle, body: t.guidePeople),
  (id: 'places', icon: const Icon(Icons.meeting_room_outlined), title: t.guidePlacesTitle, body: t.guidePlaces),
  (id: 'bookcase', icon: const Icon(Icons.shelves), title: t.guideBookcaseTitle, body: t.guideBookcase),
  (id: 'move', icon: const Icon(Icons.open_with), title: t.guideMoveTitle, body: t.guideMove),
  (id: 'spines', icon: const Icon(Icons.straighten), title: t.guideSpinesTitle, body: t.guideSpines),
  (id: 'backup', icon: const Icon(Icons.save_outlined), title: t.guideBackupTitle, body: t.guideBackup),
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
/// possono toccare.
class GuidePage extends StatelessWidget {
  const GuidePage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          // Sugli schermi larghi le righe restano di una lunghezza che si legge bene.
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              children: [
                Text(t.guideTab, style: text.headlineMedium),
                const SizedBox(height: 4),
                Text(
                  '${t.guideIntro} ${t.guideIntroHint}',
                  style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 16),
                for (final s in guideSections(t))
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
            ),
          ),
        ),
      ),
    );
  }
}
