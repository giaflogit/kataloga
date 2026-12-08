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

import 'dart:ui' show Locale, PlatformDispatcher;


import 'package:intl/intl.dart';

/// Le valute che si possono scegliere per il prezzo di acquisto (codici ISO
/// 4217). Quella di un volume già salvato con un'altra valuta resta valida.
const commonCurrencies = [
  'EUR', 'USD', 'GBP', 'CHF', 'CAD', 'AUD', 'JPY', 'CNY', 'INR', 'BRL', 'MXN', //
  'SEK', 'NOK', 'DKK', 'PLN', 'CZK', 'HUF', 'RON',
];

/// Un codice di valuta valido (tre lettere maiuscole), o null.
String? normalizeCurrency(Object? code) {
  if (code is! String) return null;
  final c = code.trim().toUpperCase();
  return RegExp(r'^[A-Z]{3}$').hasMatch(c) ? c : null;
}

/// Un prezzo plausibile, o null.
double? validPrice(Object? v) {
  final d = (v as num?)?.toDouble();
  return d == null || d.isNaN || d < 0 || d >= 10000000 ? null : d;
}

/// Legge un prezzo scritto a mano: «12,50», «12.50», «€ 12,50», «1.234,50»,
/// «1,234.50». Una sola virgola o un solo punto seguiti da tre cifre
/// separano le migliaia («1.200» = 1200); altrimenti sono i decimali.
/// Restituisce null se il testo non è un prezzo.
double? parsePrice(String? text) {
  final s = (text ?? '').replaceAll(RegExp(r'[\s  €$£¥]|[A-Za-z]'), '');
  if (s.isEmpty || !RegExp(r'^\d[\d.,]*$').hasMatch(s) || RegExp(r'[.,]$').hasMatch(s)) return null;
  final lastDot = s.lastIndexOf('.'), lastComma = s.lastIndexOf(',');
  String digits;
  if (lastDot >= 0 && lastComma >= 0) {
    // Tutti e due: l'ultimo separa i decimali, l'altro le migliaia.
    final decimal = lastDot > lastComma ? '.' : ',';
    final thousands = decimal == '.' ? ',' : '.';
    if (s.indexOf(decimal) != s.lastIndexOf(decimal)) return null;
    digits = s.replaceAll(thousands, '').replaceAll(decimal, '.');
  } else if (lastDot >= 0 || lastComma >= 0) {
    final sep = lastDot >= 0 ? '.' : ',';
    final parts = s.split(sep);
    final groups = parts.length > 2 || (parts.last.length == 3 && parts.first.length <= 3);
    if (groups) {
      if (parts.skip(1).any((p) => p.length != 3)) return null;
      digits = parts.join();
    } else {
      digits = parts.join('.');
    }
  } else {
    digits = s;
  }
  return validPrice(double.tryParse(digits));
}

/// Il prezzo da scrivere nel campo del modulo, senza valuta: «12,50» in
/// italiano, «12.50» in inglese; senza decimali se è un numero intero.
String priceInput(double amount, String locale) {
  final whole = amount == amount.roundToDouble();
  return _format(() => NumberFormat(whole ? '0' : '0.00', locale), locale).format(amount);
}

/// Il prezzo da mostrare, con la valuta: «12,50 €» in italiano, «€12.50» in
/// inglese. Senza valuta solo il numero.
String formatPrice(double amount, String? currency, String locale) {
  if (currency == null) return _format(() => NumberFormat('#,##0.00', locale), locale).format(amount);
  return _format(() => NumberFormat.simpleCurrency(locale: locale, name: currency), locale).format(amount);
}

/// Il simbolo della valuta, per il pulsante accanto al prezzo («€», «$», «CHF»).
String currencySymbol(String currency, String locale) =>
    _format(() => NumberFormat.simpleCurrency(locale: locale, name: currency), locale).currencySymbol;

NumberFormat _format(NumberFormat Function() make, String locale) {
  try {
    return make();
  } catch (_) {
    // Lingua che intl non conosce: si ripiega sull'inglese.
    return Intl.withLocale('en', make);
  }
}

/// La valuta proposta per un prezzo nuovo: quella usata più spesso nella
/// biblioteca ([used]); se non ce n'è, quella del paese del dispositivo
/// (euro per l'Italia); se non si sa, l'euro.
String defaultCurrency(Iterable<String?> used, {Locale? deviceLocale}) {
  final counts = <String, int>{};
  for (final c in used) {
    if (c != null) counts[c] = (counts[c] ?? 0) + 1;
  }
  if (counts.isNotEmpty) {
    return counts.entries.reduce((a, b) => b.value > a.value ? b : a).key;
  }
  final locale = deviceLocale ?? PlatformDispatcher.instance.locale;
  final country = locale.countryCode;
  if (country == null || country.isEmpty) return locale.languageCode == 'en' ? 'USD' : 'EUR';
  try {
    return normalizeCurrency(NumberFormat.simpleCurrency(locale: '${locale.languageCode}_$country').currencyName) ??
        'EUR';
  } catch (_) {
    return 'EUR';
  }
}

/// Una data senza ora, come si salva («2026-12-08»).
String isoDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
