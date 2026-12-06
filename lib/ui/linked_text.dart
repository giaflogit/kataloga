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

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/l10n.dart';

/// Un indirizzo trovato in un testo: dove sta e dove porta.
class TextLink {
  const TextLink(this.start, this.end, this.uri);
  final int start, end;
  final Uri uri;
}

// Indirizzi email, oppure indirizzi web scritti come «github.com/...» o
// «https://...». Solo i domini che compaiono nei testi dell'app, perché parole
// come «art. 6.1.b» non diventino link.
final _links = RegExp(
  r'[\w.+-]+@[\w-]+(?:\.[\w-]+)+'
  r'|(?:https?://)?(?:[a-z0-9-]+\.)+(?:com|org|net|it|eu|io|dev)\b(?:/[^\s()«»"]*)?',
  caseSensitive: false,
);

/// Gli indirizzi web ed email in [text], senza il punto o la virgola che li
/// segue nella frase.
List<TextLink> findLinks(String text) => [
  for (final m in _links.allMatches(text))
    if (m[0]!.replaceFirst(RegExp(r'[.,;:!?]+$'), '') case final s)
      TextLink(
        m.start,
        m.start + s.length,
        s.contains('@') && !s.contains('/')
            ? Uri(scheme: 'mailto', path: s)
            : Uri.parse(s.startsWith(RegExp('https?://')) ? s : 'https://$s'),
      ),
];

/// Le voci del menu ⋮ che i testi citano come «⋮ › Privacy»: con un tocco si
/// aprono. Le registra la pagina principale, con le chiavi di [menuLabels];
/// finché una voce non c'è, il suo nome resta testo semplice.
final menuLinks = <String, VoidCallback>{};

/// Le voci del menu che i testi possono citare, con il nome che hanno nella
/// lingua dell'app.
Map<String, String> menuLabels(AppLocalizations t) => {
  t.syncTitle: 'sync',
  t.saveBackup: 'backup',
  t.restoreBackup: 'restore',
  t.importFromOtherApp: 'import',
  t.findMissingCovers: 'covers',
  t.languageMenu: 'language',
  t.aboutMenu: 'about',
  t.privacy: 'privacy',
  t.legalNotes: 'legal',
};

/// Dove [text] cita una voce del menu, come «⋮ › Note legali».
Iterable<({int start, int end, String item})> findMenuLinks(String text, AppLocalizations t) {
  final labels = menuLabels(t);
  final names = labels.keys.toList()..sort((a, b) => b.length.compareTo(a.length));
  final pattern = RegExp('⋮ › (${names.map(RegExp.escape).join('|')})');
  return pattern.allMatches(text).map((m) => (start: m.start, end: m.end, item: labels[m[1]]!));
}

/// Apre un link: nel browser una nuova scheda, nell'app Android il browser o
/// l'app della posta. Si può sostituire nei test.
@visibleForTesting
Future<bool> Function(Uri uri) openLink = (uri) => launchUrl(uri, mode: LaunchMode.externalApplication);

/// Un testo in cui gli indirizzi web ed email e le voci del menu citate come
/// «⋮ › Privacy» si possono toccare, e le parti tra **due asterischi** sono in
/// grassetto.
class LinkedText extends StatefulWidget {
  const LinkedText(this.text, {super.key, this.style});

  final String text;
  final TextStyle? style;

  @override
  State<LinkedText> createState() => _LinkedTextState();
}

class _LinkedTextState extends State<LinkedText> {
  final _recognizers = <TapGestureRecognizer>[];
  late TextSpan _span;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _span = _build();
  }

  @override
  void didUpdateWidget(LinkedText old) {
    super.didUpdateWidget(old);
    if (old.text != widget.text) _span = _build();
  }

  @override
  void dispose() {
    _clear();
    super.dispose();
  }

  void _clear() {
    for (final r in _recognizers) {
      r.dispose();
    }
    _recognizers.clear();
  }

  Future<void> _open(Uri uri, String shown) async {
    var opened = false;
    try {
      opened = await openLink(uri);
    } catch (_) {}
    if (opened || !mounted) return;
    // Per esempio un link email su un computer senza programma di posta:
    // almeno l'indirizzo resta da incollare.
    final messenger = ScaffoldMessenger.maybeOf(context);
    final message = context.l10n.linkCopied(shown);
    await Clipboard.setData(ClipboardData(text: shown));
    messenger?.showSnackBar(SnackBar(content: Text(message)));
  }

  TextSpan _build() {
    _clear();
    final t = context.l10n;
    final link = TextStyle(color: Theme.of(context).colorScheme.primary, decoration: TextDecoration.underline);
    final parts = widget.text.split('**');
    final spans = <InlineSpan>[];
    for (var i = 0; i < parts.length; i++) {
      final part = parts[i];
      final bold = i.isOdd ? const TextStyle(fontWeight: FontWeight.bold) : null;
      final targets = <({int start, int end, VoidCallback onTap})>[
        for (final l in findLinks(part))
          (start: l.start, end: l.end, onTap: () => _open(l.uri, part.substring(l.start, l.end))),
        for (final m in findMenuLinks(part, t))
          if (menuLinks[m.item] case final open?) (start: m.start, end: m.end, onTap: open),
      ]..sort((a, b) => a.start.compareTo(b.start));
      var at = 0;
      for (final l in targets) {
        if (l.start < at) continue;
        if (l.start > at) spans.add(TextSpan(text: part.substring(at, l.start), style: bold));
        final recognizer = TapGestureRecognizer()..onTap = l.onTap;
        _recognizers.add(recognizer);
        spans.add(TextSpan(text: part.substring(l.start, l.end), style: link.merge(bold), recognizer: recognizer));
        at = l.end;
      }
      if (at < part.length) spans.add(TextSpan(text: part.substring(at), style: bold));
    }
    return TextSpan(children: spans);
  }

  @override
  Widget build(BuildContext context) => Text.rich(_span, style: widget.style);
}
