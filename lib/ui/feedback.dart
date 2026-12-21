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

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../version.dart';
import 'linked_text.dart';

/// Dove arrivano i suggerimenti: lo stesso indirizzo dei contatti.
const feedbackAddress = 'giaflogit@gmail.com';

/// Oltre questa lunghezza alcune app di posta tagliano il messaggio che
/// ricevono già scritto.
const feedbackMaxLength = 1500;

/// Di che cosa si scrive.
enum FeedbackKind {
  idea(Icons.lightbulb_outline),
  problem(Icons.report_problem_outlined),
  import(Icons.upload_file);

  const FeedbackKind(this.icon);
  final IconData icon;

  String label(AppLocalizations t) => switch (this) {
    idea => t.feedbackIdea,
    problem => t.feedbackProblem,
    import => t.feedbackImport,
  };

  String hint(AppLocalizations t) => switch (this) {
    idea => t.feedbackIdeaHint,
    problem => t.feedbackProblemHint,
    import => t.feedbackImportHint,
  };
}

/// Il messaggio pronto da spedire: solo quello che si vede nella pagina.
typedef FeedbackMail = ({String subject, String body});

/// L'ultima riga del messaggio, mostrata anche nella pagina: la versione di
/// Katáloga e se è l'app o il sito. Nient'altro si aggiunge da solo.
String feedbackVersionLine(AppLocalizations t) =>
    'Katáloga ${appVersionLabelIn(t)} (${kIsWeb ? t.feedbackFromSite : t.feedbackFromApp})';

FeedbackMail composeFeedback(AppLocalizations t, FeedbackKind kind, String text, {String appName = ''}) {
  final name = appName.trim();
  return (
    subject: 'Katáloga: ${kind.label(t)}${kind == FeedbackKind.import && name.isNotEmpty ? ' ($name)' : ''}',
    body: [
      if (kind == FeedbackKind.import && name.isNotEmpty) '${t.feedbackAppName}: $name',
      if (text.trim().isNotEmpty) text.trim(),
      feedbackVersionLine(t),
    ].join('\n\n'),
  );
}

/// L'indirizzo che apre l'app di posta con il messaggio già scritto. Gli spazi
/// diventano %20: con il «+» di [Uri.queryParameters] le app di posta
/// mostrerebbero i «+» nel testo.
Uri feedbackUri(FeedbackMail mail) => Uri(
  scheme: 'mailto',
  path: feedbackAddress,
  query:
      'subject=${Uri.encodeComponent(mail.subject)}'
      '&body=${Uri.encodeComponent(mail.body.replaceAll('\n', '\r\n'))}',
);

Future<void> openFeedback(BuildContext context, {FeedbackKind kind = FeedbackKind.idea}) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => FeedbackPage(kind: kind)));

/// ⋮ › Suggerimenti: si scrive qui un'idea, un problema o il nome di un'altra
/// app da cui importare, e il messaggio passa già pronto all'app di posta.
/// Katáloga non invia niente da sola: lo spedisce chi scrive, dalla sua email.
class FeedbackPage extends StatefulWidget {
  const FeedbackPage({super.key, this.kind = FeedbackKind.idea});

  final FeedbackKind kind;

  @override
  State<FeedbackPage> createState() => _FeedbackPageState();
}

class _FeedbackPageState extends State<FeedbackPage> {
  late var _kind = widget.kind;
  final _text = TextEditingController();
  final _appName = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    _appName.dispose();
    super.dispose();
  }

  bool get _ready =>
      _text.text.trim().isNotEmpty || (_kind == FeedbackKind.import && _appName.text.trim().isNotEmpty);

  FeedbackMail get _mail => composeFeedback(context.l10n, _kind, _text.text, appName: _appName.text);

  void _say(String message) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));

  Future<void> _openMail() async {
    final failed = context.l10n.feedbackNoMailApp;
    var opened = false;
    try {
      opened = await openLink(feedbackUri(_mail));
    } catch (_) {
      // Nessuna app di posta: si può sempre copiare il messaggio.
    }
    if (!opened && mounted) _say(failed);
  }

  Future<void> _copy() async {
    final copied = context.l10n.feedbackCopied;
    final mail = _mail;
    await Clipboard.setData(ClipboardData(text: '$feedbackAddress\n${mail.subject}\n\n${mail.body}'));
    if (mounted) _say(copied);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final quiet = text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant);
    return Scaffold(
      appBar: AppBar(title: Text(t.feedbackMenu)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                Text(t.feedbackIntro, style: text.bodyLarge),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final kind in FeedbackKind.values)
                      ChoiceChip(
                        avatar: Icon(
                          kind.icon,
                          size: 18,
                          color: kind == _kind ? scheme.onPrimary : scheme.onSurfaceVariant,
                        ),
                        label: Text(kind.label(t)),
                        selected: kind == _kind,
                        showCheckmark: false,
                        onSelected: (_) => setState(() => _kind = kind),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                if (_kind == FeedbackKind.import) ...[
                  TextField(
                    controller: _appName,
                    maxLength: 80,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(labelText: t.feedbackAppName, counterText: ''),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 12),
                ],
                TextField(
                  controller: _text,
                  minLines: 6,
                  maxLines: 12,
                  maxLength: feedbackMaxLength,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(hintText: _kind.hint(t), hintMaxLines: 4),
                  onChanged: (_) => setState(() {}),
                ),
                Text(t.feedbackAdded(feedbackVersionLine(t)), style: quiet),
                const SizedBox(height: 16),
                Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.mail_outline, color: scheme.primary),
                        const SizedBox(width: 12),
                        Expanded(child: LinkedText(t.feedbackHow)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      onPressed: _ready ? _openMail : null,
                      icon: const Icon(Icons.outgoing_mail),
                      label: Text(t.feedbackOpenMail),
                    ),
                    OutlinedButton.icon(
                      onPressed: _ready ? _copy : null,
                      icon: const Icon(Icons.copy),
                      label: Text(t.feedbackCopy),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
