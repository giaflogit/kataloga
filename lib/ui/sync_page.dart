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
import '../sync/merge.dart';
import '../sync/sync_controller.dart';
import '../sync/sync_engine.dart';

String _when(BuildContext context, DateTime d) {
  final t = context.l10n;
  final now = DateTime.now();
  final time = context.formatTime(d);
  if (d.year == now.year && d.month == now.month && d.day == now.day) return t.todayAt(time);
  final yesterday = now.subtract(const Duration(days: 1));
  if (d.year == yesterday.year && d.month == yesterday.month && d.day == yesterday.day) return t.yesterdayAt(time);
  return t.dateAt(context.formatDate(d), time);
}

Future<void> openSyncPage(BuildContext context, SyncController sync) {
  // Chi apre questa pagina sta per usare il Drive: lo script di Google si
  // prepara adesso, non al tocco su «Collega».
  sync.auth.warmUp();
  return Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => SyncPage(sync: sync)));
}

/// Sincronizza adesso da un tocco e dice com'è andata.
Future<void> syncFromTap(BuildContext context, SyncController sync) async {
  final messenger = ScaffoldMessenger.of(context);
  final result = await sync.syncNow(interactive: true);
  if (!context.mounted) return;
  if (sync.pendingMassDelete != null) {
    await openSyncPage(context, sync);
  } else if (result != null) {
    messenger.showSnackBar(SnackBar(content: Text(result.summary)));
  } else if (sync.message != null) {
    messenger.showSnackBar(SnackBar(content: Text(sync.message!)));
  }
}

/// Icona della sincronizzazione accanto al menu: dice com'è messa e, se
/// serve, sincronizza con un tocco.
class SyncStatusButton extends StatelessWidget {
  const SyncStatusButton({super.key, required this.sync});

  final SyncController sync;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: sync,
      builder: (context, _) {
        if (!sync.enabled) return const SizedBox.shrink();
        final t = context.l10n;
        final scheme = Theme.of(context).colorScheme;
        final (IconData icon, String tip, Color? color) = switch (sync.status) {
          SyncStatus.syncing => (Icons.sync, sync.progress ?? t.syncing, null),
          SyncStatus.needsTap => (Icons.cloud_sync_outlined, t.syncTapToSync, scheme.primary),
          SyncStatus.offline => (Icons.cloud_off_outlined, t.syncOfflineStatus, null),
          SyncStatus.error => (Icons.sync_problem, sync.message ?? t.syncFailed, scheme.error),
          _ when sync.hasPendingChanges => (Icons.cloud_upload_outlined, t.syncPending, null),
          _ => (Icons.cloud_done_outlined, t.syncDone, null),
        };
        return IconButton(
          tooltip: tip,
          icon: sync.status == SyncStatus.syncing
              ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
              : Icon(icon, color: color),
          onPressed: switch (sync.status) {
            SyncStatus.syncing => null,
            SyncStatus.needsTap || SyncStatus.offline => () => syncFromTap(context, sync),
            _ => () => openSyncPage(context, sync),
          },
        );
      },
    );
  }
}

/// Domanda della prima volta: nel Drive c'è già una biblioteca e anche qui.
Future<FirstSyncChoice?> askFirstSync(BuildContext context, FirstSyncInfo info) {
  final t = context.l10n;
  Widget option(BuildContext context, FirstSyncChoice choice, IconData icon, String title, String subtitle) => ListTile(
    leading: Icon(icon),
    title: Text(title),
    subtitle: Text(subtitle),
    onTap: () => Navigator.pop(context, choice),
  );
  return showDialog<FirstSyncChoice>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(t.firstSyncTitle),
      contentPadding: const EdgeInsets.fromLTRB(8, 16, 8, 0),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(t.firstSyncCounts(info.remoteVolumes, info.localVolumes)),
            ),
            const SizedBox(height: 8),
            option(
              context,
              FirstSyncChoice.merge,
              Icons.merge_type,
              t.firstSyncMerge,
              t.firstSyncMergeText,
            ),
            option(
              context,
              FirstSyncChoice.useRemote,
              Icons.cloud_download_outlined,
              t.firstSyncUseRemote,
              t.firstSyncUseRemoteText(info.localVolumes),
            ),
            option(
              context,
              FirstSyncChoice.useLocal,
              Icons.cloud_upload_outlined,
              t.firstSyncUseLocal,
              t.firstSyncUseLocalText(info.remoteVolumes),
            ),
          ],
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(t.cancel))],
    ),
  );
}

class SyncPage extends StatelessWidget {
  const SyncPage({super.key, required this.sync});

  final SyncController sync;

  Future<void> _connect(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final connected = context.l10n.driveConnected;
    final result = await sync.connect(chooseFirst: (info) => askFirstSync(context, info));
    if (result != null && !result.cancelled) {
      messenger.showSnackBar(SnackBar(content: Text(connected)));
    }
  }

  Future<void> _disconnect(BuildContext context) async {
    final t = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.disconnectTitle),
        content: Text(t.disconnectText),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(t.disconnect)),
        ],
      ),
    );
    if (ok == true) await sync.disconnect();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(t.syncTitle)),
      body: SafeArea(
        top: false,
        child: ListenableBuilder(
          listenable: sync,
          builder: (context, _) => ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              Text(t.syncIntro, style: text.bodyLarge),
              const SizedBox(height: 24),
              if (!sync.available)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(t.syncNotAvailable, style: text.bodyMedium),
                  ),
                )
              else if (!sync.enabled) ...[
                FilledButton.icon(
                  onPressed: sync.status == SyncStatus.syncing ? null : () => _connect(context),
                  icon: sync.status == SyncStatus.syncing
                      ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.add_to_drive),
                  label: Text(t.connectDrive),
                ),
                const SizedBox(height: 12),
                Text(t.connectHelp, style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
                if (sync.message != null) ...[
                  const SizedBox(height: 12),
                  Text(sync.message!, style: text.bodyMedium?.copyWith(color: scheme.error)),
                ],
              ] else ...[
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.add_to_drive),
                  title: const Text('Google Drive'),
                  subtitle: Text(sync.account ?? t.connectedAccount),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: switch (sync.status) {
                    SyncStatus.syncing => const SizedBox.square(
                      dimension: 24,
                      child: Padding(padding: EdgeInsets.all(2), child: CircularProgressIndicator(strokeWidth: 2)),
                    ),
                    SyncStatus.error => Icon(Icons.sync_problem, color: scheme.error),
                    SyncStatus.offline => const Icon(Icons.cloud_off_outlined),
                    SyncStatus.needsTap => Icon(Icons.cloud_sync_outlined, color: scheme.primary),
                    _ => const Icon(Icons.cloud_done_outlined),
                  },
                  title: Text(switch (sync.status) {
                    SyncStatus.syncing => t.syncing,
                    _ when sync.lastSync != null => t.lastSync(_when(context, sync.lastSync!)),
                    _ => t.notSyncedYet,
                  }),
                  subtitle: sync.progress != null
                      ? Text('${sync.progress}\n${t.syncKeepOpen}')
                      : sync.message == null || sync.pendingMassDelete != null
                      ? null
                      : Text(sync.message!),
                ),
                if (sync.pendingMassDelete != null) _MassDeleteCard(sync: sync),
                const SizedBox(height: 8),
                Row(
                  children: [
                    FilledButton.icon(
                      onPressed: sync.status == SyncStatus.syncing ? null : () => syncFromTap(context, sync),
                      icon: const Icon(Icons.sync),
                      label: Text(t.syncNow),
                    ),
                    const SizedBox(width: 12),
                    TextButton(onPressed: () => _disconnect(context), child: Text(t.disconnect)),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  '${t.syncAutoHelp}${sync.auth.needsUserGesture ? '\n\n${t.syncBrowserHelp}' : ''}',
                  style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _MassDeleteCard extends StatelessWidget {
  const _MassDeleteCard({required this.sync});

  final SyncController sync;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final n = sync.pendingMassDelete!;
    return Card(
      color: scheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(t.massDeleteTitle(n), style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(t.massDeleteText),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton(
                  onPressed: () => sync.resolveMassDelete(keepLocal: true),
                  child: Text(t.massDeleteKeep),
                ),
                OutlinedButton(
                  onPressed: () => sync.resolveMassDelete(keepLocal: false),
                  child: Text(t.massDeleteDelete),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
