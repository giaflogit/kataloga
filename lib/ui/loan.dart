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

import '../data/library.dart';
import '../l10n/l10n.dart';
import '../models/item.dart';
import 'item_form.dart';

/// I volumi prestati a qualcuno: la riga nell'elenco, il riquadro nella
/// scheda e l'avviso per quelli che dovevano già essere tornati.

/// «In prestito a Marco · entro il 10 gen 2027», o «in ritardo» se la data è
/// passata.
String loanLine(BuildContext context, Item item) {
  final t = context.l10n;
  final who = t.lentTo(item.loanedTo!), day = item.loanDueDay;
  if (day == null) return who;
  final date = context.formatDate(day);
  return item.isOverdue() ? t.loanLate(who, date) : t.loanUntil(who, date);
}

/// Il segno di un prestito in ritardo, per gli elenchi senza la riga del
/// prestito (compatto, tabella e copertine).
class OverdueMark extends StatelessWidget {
  const OverdueMark({super.key, required this.item});

  final Item item;

  @override
  Widget build(BuildContext context) => Tooltip(
        message: loanLine(context, item),
        child: Icon(Icons.running_with_errors, size: 18, color: Theme.of(context).colorScheme.error),
      );
}

/// Nella scheda di un volume prestato: a chi, entro quando deve tornare e il
/// pulsante per quando torna.
class LoanCard extends StatelessWidget {
  const LoanCard({super.key, required this.library, required this.item});

  final Library library;
  final Item item;

  Future<void> _returned(BuildContext context) async {
    final t = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final (who, due) = (item.loanedTo, item.loanDue);
    await library.save(item.copy()
      ..loanedTo = null
      ..loanDue = null);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(t.loanReturnedDone(item.displayTitle)),
        persist: false,
        action: SnackBarAction(
          label: t.undo,
          onPressed: () {
            final latest = library.byId(item.id!);
            if (latest == null) return;
            library.save(latest.copy()
              ..loanedTo = who
              ..loanDue = due);
          },
        ),
      ));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final day = item.loanDueDay, late = item.isOverdue();
    final ink = late ? scheme.onErrorContainer : null;
    final left = item.loanDaysLeft();
    return Card(
      color: late ? scheme.errorContainer : null,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(late ? Icons.running_with_errors : Icons.swap_horiz, color: ink ?? scheme.primary),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(t.lentTo(item.loanedTo!), style: text.titleMedium?.copyWith(color: ink)),
                const SizedBox(height: 2),
                Text(
                  day == null
                      ? t.loanNoDue
                      : [
                          t.loanDueOn(context.formatDate(day)),
                          late ? t.loanLateDays(-left!) : t.loanDueDays(left!),
                        ].join(' · '),
                  style: text.bodyMedium?.copyWith(color: ink ?? scheme.onSurfaceVariant),
                ),
              ]),
            ),
          ]),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Wrap(spacing: 4, children: [
              TextButton(
                style: ink == null ? null : TextButton.styleFrom(foregroundColor: ink),
                onPressed: () => editItem(context, library, item),
                child: Text(t.edit),
              ),
              TextButton.icon(
                style: ink == null ? null : TextButton.styleFrom(foregroundColor: ink),
                onPressed: () => _returned(context),
                icon: const Icon(Icons.assignment_turned_in_outlined, size: 18),
                label: Text(t.loanReturned),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// In cima a «Libri», finché c'è un prestito in ritardo: quanti sono e il
/// pulsante per vederli.
class OverdueReminder extends StatelessWidget {
  const OverdueReminder({super.key, required this.library, required this.onShow});

  final Library library;
  final VoidCallback onShow;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final count = library.items.where((i) => i.isOverdue()).length;
    if (count == 0) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    return Card(
      color: scheme.errorContainer,
      margin: const EdgeInsets.fromLTRB(20, 4, 20, 8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
        child: Row(children: [
          Icon(Icons.running_with_errors, color: scheme.onErrorContainer),
          const SizedBox(width: 12),
          Expanded(child: Text(t.overdueLoans(count), style: TextStyle(color: scheme.onErrorContainer))),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: scheme.onErrorContainer),
            onPressed: onShow,
            child: Text(t.overdueShow),
          ),
        ]),
      ),
    );
  }
}
