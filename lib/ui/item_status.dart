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
import 'purchase_fields.dart';

/// Lo stato di un volume («Ce l'ho», «Letto in prestito», «Ceduto», «Lista
/// desideri»): icone, la riga da mostrare nell'elenco, la scelta dello stato
/// e i suoi dettagli (da chi è stato preso, come, quando e a chi è stato
/// ceduto).

IconData statusIcon(ItemStatus s) => switch (s) {
  ItemStatus.have => Icons.home_outlined,
  ItemStatus.notMine => Icons.local_library_outlined,
  ItemStatus.gone => Icons.outbox_outlined,
  ItemStatus.wishlist => Icons.favorite_border,
};

String statusHint(AppLocalizations t, ItemStatus s) => switch (s) {
  ItemStatus.have => t.statusHaveHint,
  ItemStatus.notMine => t.statusNotMineHint,
  ItemStatus.gone => t.statusGoneHint,
  ItemStatus.wishlist => t.statusWishlistHint,
};

/// Per un volume «Letto in prestito» o «Ceduto», la riga che nell'elenco prende il
/// posto della posizione: «Preso da Biblioteca civica», «Regalato · Marco ·
/// 03/03/26». Null per gli altri stati.
String? statusLine(BuildContext context, Item item) {
  final t = context.l10n;
  switch (item.status) {
    case ItemStatus.notMine:
      final from = item.borrowedFrom;
      return from == null || from.isEmpty ? t.statusNotMine : t.borrowedFromLine(from);
    case ItemStatus.gone:
      return [
        item.goneHow?.label ?? t.statusGone,
        if (item.goneTo case final to? when to.isNotEmpty) to,
        if (item.goneOn case final on?) context.formatDate(on),
      ].join(' · ');
    case ItemStatus.have || ItemStatus.wishlist:
      return null;
  }
}

/// Chiede lo stato da dare a un volume (o a più volumi). Null se l'utente
/// ci ripensa.
Future<ItemStatus?> pickStatus(BuildContext context, {ItemStatus? current}) {
  return showModalBottomSheet<ItemStatus>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) {
      final t = context.l10n;
      final scheme = Theme.of(context).colorScheme;
      return SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                child: Text(t.statusTitle, style: Theme.of(context).textTheme.titleMedium),
              ),
              for (final s in ItemStatus.values)
                ListTile(
                  leading: Icon(statusIcon(s), color: scheme.primary),
                  title: Text(s.label),
                  subtitle: Text(statusHint(t, s)),
                  trailing: s == current ? Icon(Icons.check, color: scheme.primary) : null,
                  selected: s == current,
                  onTap: () => Navigator.pop(context, s),
                ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      );
    },
  );
}

/// I dettagli facoltativi di uno stato: per «Letto in prestito» da chi o da dove
/// viene il volume, per «Ceduto» come, quando e a chi.
typedef StatusDetails = ({String? borrowedFrom, GoneHow? goneHow, DateTime? goneOn, String? goneTo});

/// Applica a [item] lo stato [status] con i suoi [details]. Un volume che
/// diventa «Letto in prestito» risulta anche letto (si può togliere dopo).
void applyStatus(Item item, ItemStatus status, StatusDetails details) {
  if (status == ItemStatus.notMine && item.status != ItemStatus.notMine) item.read = true;
  item.status = status;
  switch (status) {
    case ItemStatus.notMine:
      item.borrowedFrom = _clean(details.borrowedFrom);
    case ItemStatus.gone:
      item
        ..goneHow = details.goneHow
        ..goneOn = details.goneOn
        ..goneTo = details.goneHow?.hasRecipient == false ? null : _clean(details.goneTo);
    case ItemStatus.have || ItemStatus.wishlist:
      break;
  }
}

String? _clean(String? s) => s == null || s.trim().isEmpty ? null : s.trim();

/// Chiede i dettagli di «Letto in prestito» o «Ceduto» (tutti facoltativi). [from]
/// precompila i campi (lo stesso volume, o i dati di prima); [leaves] è il
/// posto che il volume lascerà, da far sapere prima. Null se l'utente ci
/// ripensa.
Future<StatusDetails?> askStatusDetails(
  BuildContext context,
  Library library,
  ItemStatus status, {
  StatusDetails? from,
  String? leaves,
  bool bulk = false,
}) {
  return showDialog<StatusDetails>(
    context: context,
    builder: (_) => _StatusDetailsDialog(library: library, status: status, from: from, leaves: leaves, bulk: bulk),
  );
}

/// I dettagli già scritti in [item], per precompilare i campi. Un volume
/// prestato che si segna come ceduto prende come «A chi» la persona a cui
/// era prestato.
StatusDetails statusDetailsOf(Item item) => (
  borrowedFrom: item.borrowedFrom,
  goneHow: item.goneHow,
  goneOn: item.goneOn,
  goneTo: item.goneTo ?? (item.isLoaned ? item.loanedTo : null),
);

/// Cambia lo stato di [item] dalla sua scheda: sceglie lo stato e, per
/// «Letto in prestito» e «Ceduto», i dettagli.
Future<void> changeStatus(BuildContext context, Library library, Item item) async {
  final status = await pickStatus(context, current: item.status);
  if (status == null || !context.mounted) return;
  StatusDetails details = (borrowedFrom: null, goneHow: null, goneOn: null, goneTo: null);
  if (!status.atHome) {
    final place = library.pathLabel(item.locationId);
    final asked = await askStatusDetails(
      context,
      library,
      status,
      from: statusDetailsOf(item),
      leaves: place.isEmpty ? null : place,
    );
    if (asked == null) return;
    details = asked;
  } else if (status == item.status) {
    return;
  }
  final updated = item.copy();
  applyStatus(updated, status, details);
  await library.save(updated);
}

class _StatusDetailsDialog extends StatefulWidget {
  const _StatusDetailsDialog({
    required this.library,
    required this.status,
    required this.from,
    required this.leaves,
    required this.bulk,
  });

  final Library library;
  final ItemStatus status;
  final StatusDetails? from;
  final String? leaves;
  final bool bulk;

  @override
  State<_StatusDetailsDialog> createState() => _StatusDetailsDialogState();
}

class _StatusDetailsDialogState extends State<_StatusDetailsDialog> {
  late final _borrowedFrom = TextEditingController(text: widget.from?.borrowedFrom);
  late final _goneTo = TextEditingController(text: widget.from?.goneTo);
  final _borrowedFocus = FocusNode();
  final _goneToFocus = FocusNode();
  late GoneHow? _how = widget.from?.goneHow;
  late DateTime? _on = widget.from?.goneOn;

  @override
  void dispose() {
    _borrowedFrom.dispose();
    _goneTo.dispose();
    _borrowedFocus.dispose();
    _goneToFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return AlertDialog(
      icon: Icon(statusIcon(widget.status)),
      title: Text(widget.status.label),
      content: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(statusHint(t, widget.status), style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
              const SizedBox(height: 16),
              if (widget.status == ItemStatus.notMine)
                StoreField(
                  controller: _borrowedFrom,
                  focusNode: _borrowedFocus,
                  stores: widget.library.borrowedFromSuggestions,
                  label: t.fieldBorrowedFrom,
                  helper: t.borrowedFromHelper,
                )
              else
                GoneFields(
                  how: _how,
                  on: _on,
                  to: _goneTo,
                  toFocus: _goneToFocus,
                  suggestions: widget.library.goneToSuggestions,
                  onHow: (h) => setState(() => _how = h),
                  onDate: (d) => setState(() => _on = d),
                ),
              if (widget.bulk)
                Text(t.bulkStatusDetails, style: text.bodySmall)
              else if (widget.leaves != null)
                Text(t.statusLeavesShelf(widget.leaves!), style: text.bodySmall),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(t.cancel)),
        FilledButton(
          onPressed: () => Navigator.pop<StatusDetails>(context, (
            borrowedFrom: _borrowedFrom.text,
            goneHow: _how,
            goneOn: _on,
            goneTo: _goneTo.text,
          )),
          child: Text(t.save),
        ),
      ],
    );
  }
}

/// I campi di «Ceduto»: come (da un elenco), quando (dal calendario) e a
/// chi (con i suggerimenti dei nomi già scritti). «A chi» non c'è per un
/// volume perso.
class GoneFields extends StatelessWidget {
  const GoneFields({
    super.key,
    required this.how,
    required this.on,
    required this.to,
    required this.toFocus,
    required this.suggestions,
    required this.onHow,
    required this.onDate,
  });

  final GoneHow? how;
  final DateTime? on;
  final TextEditingController to;
  final FocusNode toFocus;
  final List<String> suggestions;
  final ValueChanged<GoneHow?> onHow;
  final ValueChanged<DateTime?> onDate;

  Future<void> _pickDate(BuildContext context) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final initial = on ?? today;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isAfter(today) ? today : initial,
      firstDate: initial.year < 1800 ? DateTime(initial.year) : DateTime(1800),
      lastDate: today,
      helpText: context.l10n.fieldGoneOn,
    );
    if (picked != null) onDate(picked);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: DropdownButtonFormField<GoneHow?>(
            initialValue: how,
            isExpanded: true,
            decoration: InputDecoration(labelText: t.fieldGoneHow),
            items: [
              DropdownMenuItem(value: null, child: Text(t.goneHowNotSaid)),
              for (final h in GoneHow.values) DropdownMenuItem(value: h, child: Text(h.label)),
            ],
            onChanged: onHow,
          ),
        ),
        PurchaseDateField(label: t.fieldGoneOn, date: on, onTap: () => _pickDate(context), onClear: () => onDate(null)),
        if (how?.hasRecipient ?? true)
          StoreField(
            controller: to,
            focusNode: toFocus,
            stores: suggestions,
            label: t.fieldGoneTo,
            helper: t.goneToHelper,
          ),
      ],
    );
  }
}
