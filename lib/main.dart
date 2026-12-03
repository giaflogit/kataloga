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
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'data/db_factory.dart';
import 'data/library.dart';
import 'data/persistent_storage.dart';
import 'l10n/l10n.dart';
import 'sync/sync_controller.dart';
import 'ui/cover_color.dart';
import 'ui/home_page.dart';
import 'ui/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerLicenses();
  // Non si aspetta la risposta: il browser può metterci un po'.
  requestPersistentStorage();
  final library = Library(await openLibraryDatabase())
    // Il colore dei dorsi si ricava dalle copertine.
    ..coverColorOf = extractCoverColor;
  await library.load();
  // Lingua giusta subito, anche per i messaggi della sincronizzazione che
  // partono prima che l'app sia sullo schermo.
  setCurrentLocale(resolveAppLocale(library.language.value, WidgetsBinding.instance.platformDispatcher.locales));
  final sync = SyncController(library);
  runApp(KatalogaApp(library: library, sync: sync));
  // Dopo il primo disegno: la sincronizzazione parte in sottofondo.
  await sync.start();
}

class KatalogaApp extends StatelessWidget {
  const KatalogaApp({super.key, required this.library, this.sync});

  final Library library;
  final SyncController? sync;

  @override
  Widget build(BuildContext context) {
    // La lingua scelta in ⋮ › Lingua; se non c'è, quella del dispositivo.
    return ValueListenableBuilder<String?>(
      valueListenable: library.language,
      builder: (context, choice, _) => MaterialApp(
        title: 'Katáloga',
        debugShowCheckedModeBanner: false,
        locale: choice == null ? null : Locale(choice),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: appLocalizationsDelegates,
        localeListResolutionCallback: (preferred, _) => resolveAppLocale(null, preferred),
        // I testi usati fuori dalle schermate (sincronizzazione, import...)
        // seguono la lingua dell'app.
        builder: (context, child) {
          setCurrentLocale(Localizations.localeOf(context));
          return child!;
        },
        // Le file che scorrono di lato si trascinano anche con mouse e touchpad.
        scrollBehavior: const MaterialScrollBehavior().copyWith(dragDevices: PointerDeviceKind.values.toSet()),
        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.dark),
        home: HomePage(library: library, sync: sync),
      ),
    );
  }
}

/// La licenza di Katáloga (GPLv3, il file LICENSE) e quelle dei caratteri
/// compaiono, con quelle dei pacchetti usati, nell'elenco delle licenze di
/// ⋮ › Informazioni e versione.
void registerLicenses() {
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(['Katáloga'], await rootBundle.loadString('LICENSE'));
    for (final (font, file) in [('Literata', 'OFL-Literata.txt'), ('Source Sans 3', 'OFL-SourceSans3.txt')]) {
      yield LicenseEntryWithLineBreaks([font], await rootBundle.loadString('assets/fonts/$file'));
    }
  });
}
