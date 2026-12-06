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

import 'package:flutter_zxing/scanner.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../lookup/isbn.dart';
import 'brand.dart';

/// Apre la fotocamera e legge il codice a barre di un libro (ISBN) o, se
/// [magazines] è vero, di una rivista (ISSN). Restituisce null se l'utente
/// chiude la fotocamera.
///
/// La lettura avviene tutta sul dispositivo (zxing-cpp, anche nel browser):
/// le immagini della fotocamera non vengono salvate né inviate.
Future<BookCode?> scanBookCode(BuildContext context, {bool books = true, bool magazines = true}) async {
  final t = context.l10n;
  final barcode = await scanBarcode(
    context,
    template: const ScannerTemplate.product(),
    formats: {BarcodeFormat.ean13},
    hint: books ? t.scanHintBook : t.scanHintMagazine,
    theme: const ScannerTheme(accent: brandGold, fontFamily: 'SourceSans3'),
    // In inglese (e nelle altre lingue di flutter_zxing) bastano i suoi testi.
    texts: t.isEnglish ? null : ScannerTextsIt(),
    check: (barcode) {
      final code = BookCode.parse(barcode.text);
      return switch (code) {
        IsbnCode() when books => null,
        IssnCode() when magazines => null,
        IssnCode() => ScanVerdict.reject(title: t.scanMagazineCodeTitle, message: t.scanMagazineCodeText),
        IsbnCode() => ScanVerdict.reject(title: t.scanBookCodeTitle, message: t.scanBookCodeText),
        null => ScanVerdict.reject(title: t.scanNotIsbnTitle, message: t.scanNotIsbnText),
      };
    },
  );
  return barcode == null ? null : BookCode.parse(barcode.text);
}

/// I testi della fotocamera in italiano (flutter_zxing ha l'inglese e altre
/// lingue, ma non l'italiano).
/// Sono tradotti quelli che compaiono quando si legge un codice a barre.
class ScannerTextsIt extends ScannerLocalizationsEn {
  ScannerTextsIt() : super('it');

  @override
  String get close => 'Chiudi la fotocamera';
  @override
  String get torchOn => 'Accendi la torcia';
  @override
  String get torchOff => 'Spegni la torcia';
  @override
  String get switchCamera => 'Cambia fotocamera';
  @override
  String get pickImage => 'Leggi il codice da una foto';
  @override
  String get zoom => 'Zoom';
  @override
  String get autoZoom => 'Auto';
  @override
  String get autoZoomOn => 'Attiva lo zoom automatico';
  @override
  String get autoZoomOff => 'Disattiva lo zoom automatico';
  @override
  String get starting => 'Avvio della fotocamera…';
  @override
  String get permissionTitle => 'La fotocamera non è permessa';
  @override
  String get permissionMessage =>
      "Per leggere i codici a barre consenti a Katáloga di usare la fotocamera nelle impostazioni.";
  @override
  String get unavailableTitle => 'La fotocamera non è disponibile';
  @override
  String get unavailableMessage => "Forse la sta usando un'altra app, oppure questo dispositivo non ne ha una.";
  @override
  String get inUseMessage => "Un'altra app sta usando la fotocamera: chiudila e riprova.";
  @override
  String get unsupportedMessage => 'Qui la fotocamera non si può usare. Nel browser la pagina deve essere aperta in https.';
  @override
  String get photoFallback => 'Puoi comunque leggere il codice da una foto.';
  @override
  String get openSettings => 'Apri le impostazioni';
  @override
  String get tryAgain => 'Riprova';
  @override
  String get choosePhoto => 'Scegli una foto';
  @override
  String get noCodeInPhoto => 'In questa foto non trovo un codice a barre';
  @override
  String get backToCamera => 'Torna alla fotocamera';
  @override
  String get backToCodes => 'Torna ai codici';
  @override
  String get copy => 'Copia';
  @override
  String get copied => 'Copiato';
  @override
  String get scanAgain => 'Leggi di nuovo';
  @override
  String get done => 'Fatto';
  @override
  String get scanned => 'Letto';
  @override
  String get emptyList => 'Qui compaiono i codici letti';
  @override
  String get product => 'Prodotto';
  @override
  String get book => 'Libro';
  @override
  String get accepted => 'Accettato';
  @override
  String get needsAttention => 'Controlla questo codice';
  @override
  String get rejected => 'Non accettato';
  @override
  String codesInView(int count) => count == 1 ? '1 codice' : '$count codici';
  @override
  String get pickCode => 'Scegli questo codice';
  @override
  String get scanCode => 'Leggi un codice';
  @override
  String get hintCode => 'Inquadra un codice';
  @override
  String get hintBarcode => 'Inquadra il codice a barre';
  @override
  String get hintCloser => 'Avvicinati';
  @override
  String get hintField => 'Inquadra il codice';
}
