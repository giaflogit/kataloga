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
import '../models/purchase.dart';

/// Accanto al prezzo: la valuta, che si cambia da un elenco.
class CurrencyButton extends StatelessWidget {
  const CurrencyButton({super.key, required this.value, required this.onChanged});

  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final locale = context.l10n.localeName;
    final codes = [...commonCurrencies, if (!commonCurrencies.contains(value)) value];
    return PopupMenuButton<String>(
      tooltip: context.l10n.currency,
      initialValue: value,
      onSelected: onChanged,
      itemBuilder: (_) => [
        for (final c in codes)
          PopupMenuItem(
            value: c,
            child: Text(currencySymbol(c, locale) == c ? c : '${currencySymbol(c, locale)}  $c'),
          ),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Text(currencySymbol(value, locale), style: Theme.of(context).textTheme.bodyLarge),
          const Icon(Icons.arrow_drop_down),
        ]),
      ),
    );
  }
}

/// La data di acquisto: si sceglie dal calendario e si può togliere.
/// Con [label] serve anche per altre date (per esempio «Ceduto il»).
class PurchaseDateField extends StatelessWidget {
  const PurchaseDateField({super.key, required this.date, required this.onTap, required this.onClear, this.label});

  final DateTime? date;
  final VoidCallback onTap;
  final VoidCallback onClear;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(4),
        child: InputDecorator(
          isEmpty: date == null,
          decoration: InputDecoration(
            labelText: label ?? t.fieldPurchaseDate,
            suffixIcon: date == null
                ? const Icon(Icons.calendar_today_outlined)
                : IconButton(tooltip: t.clear, icon: const Icon(Icons.close), onPressed: onClear),
          ),
          child: Text(date == null ? '' : context.formatDate(date!)),
        ),
      ),
    );
  }
}

/// Il negozio, con i suggerimenti dei negozi già scritti in biblioteca.
/// Con [label] e [helper] serve anche per altri campi con suggerimenti
/// (per esempio «Preso da» o «A chi»).
class StoreField extends StatelessWidget {
  const StoreField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.stores,
    this.label,
    this.helper,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final List<String> stores;
  final String? label;
  final String? helper;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Autocomplete<String>(
        textEditingController: controller,
        focusNode: focusNode,
        optionsBuilder: (value) {
          final q = value.text.trim().toLowerCase();
          if (q.isEmpty) return const [];
          return stores.where((s) => s.toLowerCase().contains(q) && s.toLowerCase() != q);
        },
        fieldViewBuilder: (context, controller, focus, onSubmit) => TextFormField(
          controller: controller,
          focusNode: focus,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            labelText: label ?? t.fieldPurchaseStore,
            helperText: label == null ? t.purchaseStoreHelper : helper,
            helperMaxLines: 2,
          ),
        ),
      ),
    );
  }
}
