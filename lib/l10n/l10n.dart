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

import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';

import 'app_localizations.dart';

export 'app_localizations.dart';

/// Le lingue di Katáloga, con il nome scritto nella lingua stessa (così
/// chi ha l'app nella lingua sbagliata ritrova la sua).
const appLanguages = {'it': 'Italiano', 'en': 'English'};

/// La lingua per chi usa il dispositivo in una lingua che Katáloga non ha.
const fallbackLocale = Locale('en');

/// I testi di Katáloga e quelli dei componenti Material e Cupertino
/// (pulsanti delle finestre, licenze, selezione del testo...).
///
/// Non si usa `AppLocalizations.localizationsDelegates`: quella lista prende
/// i testi Material di flutter_localizations, che i componenti di
/// material_ui non vedono.
const appLocalizationsDelegates = <LocalizationsDelegate<dynamic>>[
  AppLocalizations.delegate,
  GlobalMaterialLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
];

/// La lingua dell'app: quella scelta in ⋮ › Lingua ([choice], 'it' o 'en'),
/// altrimenti la prima delle lingue preferite del dispositivo che Katáloga
/// conosce, altrimenti l'inglese.
Locale resolveAppLocale(String? choice, Iterable<Locale>? preferred) {
  if (choice != null && appLanguages.containsKey(choice)) return Locale(choice);
  for (final l in preferred ?? const <Locale>[]) {
    if (appLanguages.containsKey(l.languageCode)) return Locale(l.languageCode);
  }
  return fallbackLocale;
}

AppLocalizations _current = lookupAppLocalizations(const Locale('it'));

/// I testi nella lingua dell'app, per il codice che non ha un BuildContext
/// (sincronizzazione, ricerca ISBN, import, backup). Nelle schermate si usa
/// `context.l10n`. Senza un'app avviata (nelle prove) è l'italiano.
AppLocalizations get tr => _current;

/// Cambia la lingua di [tr]. Lo fa l'app all'avvio e quando la lingua cambia.
void setCurrentLocale(Locale locale) => _current = lookupAppLocalizations(locale);

extension L10nContext on BuildContext {
  /// I testi nella lingua dell'app. Fuori da un'app con le traduzioni (in
  /// alcune prove) valgono quelli di [tr].
  AppLocalizations get l10n => Localizations.of<AppLocalizations>(this, AppLocalizations) ?? _current;
}

extension L10nHelpers on AppLocalizations {
  bool get isEnglish => localeName.startsWith('en');

  /// Il posto in una fila: "3°" in italiano, "3rd" in inglese.
  String ordinal(int n) {
    if (!isEnglish) return '$n°';
    final suffix = (n % 100 >= 11 && n % 100 <= 13)
        ? 'th'
        : switch (n % 10) {
            1 => 'st',
            2 => 'nd',
            3 => 'rd',
            _ => 'th',
          };
    return '$n$suffix';
  }

  /// Una misura in centimetri senza decimali inutili: "21", "2,5" / "2.5".
  String cm(double v) {
    final s = (v * 10).round() % 10 == 0 ? v.round().toString() : v.toStringAsFixed(1);
    return isEnglish ? s : s.replaceAll('.', ',');
  }

  /// "A, B e C" / "A, B and C".
  String joinAnd(List<String> items) => items.length <= 1
      ? items.join()
      : listAnd(items.sublist(0, items.length - 1).join(', '), items.last);
}

/// Date e ore nella lingua dell'app, con i formati dei componenti Material.
extension L10nDates on BuildContext {
  /// "3 dic 2026" / "Dec 3, 2026".
  String formatDate(DateTime d) => MaterialLocalizations.of(this).formatShortDate(d);

  /// "15:05" / "3:05 PM", secondo le impostazioni del dispositivo.
  String formatTime(DateTime d) => MaterialLocalizations.of(this)
      .formatTimeOfDay(TimeOfDay.fromDateTime(d), alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(this));
}
