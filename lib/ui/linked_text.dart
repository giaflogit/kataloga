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

/// Apre un link: nel browser una nuova scheda, nell'app Android il browser o
/// l'app della posta. Si può sostituire nei test.
@visibleForTesting
Future<bool> Function(Uri uri) openLink = (uri) => launchUrl(uri, mode: LaunchMode.externalApplication);

/// Un testo in cui gli indirizzi web ed email si possono toccare, e le parti
/// tra **due asterischi** sono in grassetto.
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
    final link = TextStyle(color: Theme.of(context).colorScheme.primary, decoration: TextDecoration.underline);
    final parts = widget.text.split('**');
    final spans = <InlineSpan>[];
    for (var i = 0; i < parts.length; i++) {
      final part = parts[i];
      final bold = i.isOdd ? const TextStyle(fontWeight: FontWeight.bold) : null;
      var at = 0;
      for (final l in findLinks(part)) {
        if (l.start > at) spans.add(TextSpan(text: part.substring(at, l.start), style: bold));
        final shown = part.substring(l.start, l.end);
        final recognizer = TapGestureRecognizer()..onTap = () => _open(l.uri, shown);
        _recognizers.add(recognizer);
        spans.add(TextSpan(text: shown, style: link.merge(bold), recognizer: recognizer));
        at = l.end;
      }
      if (at < part.length) spans.add(TextSpan(text: part.substring(at), style: bold));
    }
    return TextSpan(children: spans);
  }

  @override
  Widget build(BuildContext context) => Text.rich(_span, style: widget.style);
}
