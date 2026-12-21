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
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';

/// Una riga che scorre di lato (per esempio i filtri sotto la ricerca).
///
/// Che si possa scorrere si vede: sul lato dove c'è altro, il bordo sfuma e
/// compare una freccia. La freccia si tocca o si clicca per andare avanti,
/// così con il mouse si raggiunge tutto anche senza trascinare; la riga si
/// trascina anche con il mouse e scorre con la rotella.
class ScrollRow extends StatefulWidget {
  const ScrollRow({super.key, required this.children, this.padding = EdgeInsets.zero});

  final List<Widget> children;
  final EdgeInsets padding;

  /// Larghezza del bordo sfumato con la freccia.
  static const edge = 64.0;

  /// Fa scorrere la riga finché l'elemento di [context] si vede tutto, fuori
  /// dalla sfumatura: per esempio il filtro appena scelto, anche se era in
  /// fondo e coperto dalla freccia.
  static void reveal(BuildContext context) {
    final row = context.findAncestorStateOfType<_ScrollRowState>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) row?._reveal(context);
    });
  }

  @override
  State<ScrollRow> createState() => _ScrollRowState();
}

class _ScrollRowState extends State<ScrollRow> {
  final _controller = ScrollController();
  bool _left = false, _right = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_update);
    WidgetsBinding.instance.addPostFrameCallback((_) => _update());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _update() {
    if (!mounted || !_controller.hasClients) return;
    final p = _controller.position;
    final left = p.pixels > p.minScrollExtent + 1;
    final right = p.pixels < p.maxScrollExtent - 1;
    if (left == _left && right == _right) return;
    setState(() {
      _left = left;
      _right = right;
    });
  }

  void _reveal(BuildContext child) {
    final box = child.findRenderObject() as RenderBox?;
    final row = context.findRenderObject() as RenderBox?;
    if (!mounted || box == null || row == null || !box.attached || !_controller.hasClients) return;
    final left = box.localToGlobal(Offset.zero, ancestor: row).dx;
    final right = left + box.size.width;
    final p = _controller.position;
    double delta = 0;
    if (left < ScrollRow.edge && p.pixels > p.minScrollExtent) {
      delta = left - ScrollRow.edge;
    } else if (right > row.size.width - ScrollRow.edge && p.pixels < p.maxScrollExtent) {
      delta = right - (row.size.width - ScrollRow.edge);
    }
    if (delta == 0) return;
    final target = (p.pixels + delta).clamp(p.minScrollExtent, p.maxScrollExtent);
    _controller.animateTo(target, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
  }

  void _step(int direction) {
    final p = _controller.position;
    final target = (p.pixels + direction * p.viewportDimension * 0.7).clamp(p.minScrollExtent, p.maxScrollExtent);
    _controller.animateTo(target, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
  }

  /// La rotella del mouse, che di solito va su e giù, qui fa scorrere di lato.
  void _wheel(PointerSignalEvent event) {
    if (event is! PointerScrollEvent || !_controller.hasClients) return;
    GestureBinding.instance.pointerSignalResolver.register(event, (e) {
      final s = e as PointerScrollEvent;
      final p = _controller.position;
      final delta = s.scrollDelta.dx != 0 ? s.scrollDelta.dx : s.scrollDelta.dy;
      _controller.jumpTo((p.pixels + delta).clamp(p.minScrollExtent, p.maxScrollExtent));
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (_) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _update());
        return false;
      },
      child: Stack(alignment: Alignment.center, children: [
        Listener(
          onPointerSignal: _wheel,
          child: ScrollConfiguration(
            behavior: ScrollConfiguration.of(context).copyWith(
              dragDevices: {...PointerDeviceKind.values},
              scrollbars: false,
            ),
            child: SingleChildScrollView(
              controller: _controller,
              scrollDirection: Axis.horizontal,
              padding: widget.padding,
              child: Row(children: widget.children),
            ),
          ),
        ),
        if (_left) _Edge(left: true, tooltip: t.scrollLeft, onTap: () => _step(-1)),
        if (_right) _Edge(left: false, tooltip: t.scrollRight, onTap: () => _step(1)),
      ]),
    );
  }
}

/// Il bordo sfumato con la freccia, sul lato dove la riga continua.
class _Edge extends StatelessWidget {
  const _Edge({required this.left, required this.tooltip, required this.onTap});

  final bool left;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final background = Theme.of(context).scaffoldBackgroundColor;
    final scheme = Theme.of(context).colorScheme;
    return Positioned(
      left: left ? 0 : null,
      right: left ? null : 0,
      top: 0,
      bottom: 0,
      width: ScrollRow.edge,
      child: Stack(fit: StackFit.expand, children: [
        // La sfumatura non ferma i tocchi: il filtro che c'è sotto si sceglie lo stesso.
        IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: left ? Alignment.centerLeft : Alignment.centerRight,
                end: left ? Alignment.centerRight : Alignment.centerLeft,
                colors: [background, background, background.withValues(alpha: 0)],
                stops: const [0, 0.45, 1],
              ),
            ),
          ),
        ),
        Align(
          alignment: left ? Alignment.centerLeft : Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            // Piena, nel verde dell'app: si distingue dai filtri e si vede subito.
            child: Material(
              color: scheme.primary,
              shape: const CircleBorder(),
              elevation: 2,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onTap,
                child: Tooltip(
                  message: tooltip,
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Icon(left ? Icons.chevron_left : Icons.chevron_right, size: 24, color: scheme.onPrimary),
                  ),
                ),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}
