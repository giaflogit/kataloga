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

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_it.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('it'),
  ];

  /// No description provided for @cancel.
  ///
  /// In it, this message translates to:
  /// **'Annulla'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In it, this message translates to:
  /// **'Salva'**
  String get save;

  /// No description provided for @close.
  ///
  /// In it, this message translates to:
  /// **'Chiudi'**
  String get close;

  /// Il link non si apre (es. email senza programma di posta): l'indirizzo è copiato
  ///
  /// In it, this message translates to:
  /// **'Non riesco ad aprire il link: ho copiato {address}'**
  String linkCopied(String address);

  /// No description provided for @delete.
  ///
  /// In it, this message translates to:
  /// **'Elimina'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In it, this message translates to:
  /// **'Modifica'**
  String get edit;

  /// No description provided for @rename.
  ///
  /// In it, this message translates to:
  /// **'Rinomina'**
  String get rename;

  /// Suggerimento del pulsante ⋮
  ///
  /// In it, this message translates to:
  /// **'Altro'**
  String get more;

  /// No description provided for @back.
  ///
  /// In it, this message translates to:
  /// **'Indietro'**
  String get back;

  /// No description provided for @tryAgain.
  ///
  /// In it, this message translates to:
  /// **'Riprova'**
  String get tryAgain;

  /// No description provided for @next.
  ///
  /// In it, this message translates to:
  /// **'Avanti'**
  String get next;

  /// No description provided for @add.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi'**
  String get add;

  /// No description provided for @choose.
  ///
  /// In it, this message translates to:
  /// **'Scegli'**
  String get choose;

  /// No description provided for @change.
  ///
  /// In it, this message translates to:
  /// **'Cambia'**
  String get change;

  /// No description provided for @name.
  ///
  /// In it, this message translates to:
  /// **'Nome'**
  String get name;

  /// No description provided for @book.
  ///
  /// In it, this message translates to:
  /// **'Libro'**
  String get book;

  /// No description provided for @magazine.
  ///
  /// In it, this message translates to:
  /// **'Rivista'**
  String get magazine;

  /// Un libro già letto
  ///
  /// In it, this message translates to:
  /// **'Letto'**
  String get read;

  /// No description provided for @toRead.
  ///
  /// In it, this message translates to:
  /// **'Da leggere'**
  String get toRead;

  /// No description provided for @wishlist.
  ///
  /// In it, this message translates to:
  /// **'Lista desideri'**
  String get wishlist;

  /// Stato di un volume che c'è in casa
  ///
  /// In it, this message translates to:
  /// **'Ce l\'ho'**
  String get statusHave;

  /// Stato di un volume di altri, per esempio preso in biblioteca
  ///
  /// In it, this message translates to:
  /// **'Letto in prestito'**
  String get statusNotMine;

  /// Stato di un volume che non si ha più: regalato, venduto, perso…
  ///
  /// In it, this message translates to:
  /// **'Ceduto'**
  String get statusGone;

  /// No description provided for @fieldStatus.
  ///
  /// In it, this message translates to:
  /// **'Stato'**
  String get fieldStatus;

  /// No description provided for @statusTitle.
  ///
  /// In it, this message translates to:
  /// **'Stato del volume'**
  String get statusTitle;

  /// No description provided for @statusHaveHint.
  ///
  /// In it, this message translates to:
  /// **'È in casa e ha un posto negli scaffali'**
  String get statusHaveHint;

  /// No description provided for @statusNotMineHint.
  ///
  /// In it, this message translates to:
  /// **'Letto ma non tuo: preso in prestito da un amico o in biblioteca'**
  String get statusNotMineHint;

  /// No description provided for @statusGoneHint.
  ///
  /// In it, this message translates to:
  /// **'Non ce l\'hai più: regalato, venduto, perso…'**
  String get statusGoneHint;

  /// No description provided for @statusWishlistHint.
  ///
  /// In it, this message translates to:
  /// **'Non ce l\'hai ma lo vorresti'**
  String get statusWishlistHint;

  /// No description provided for @statusLeavesShelf.
  ///
  /// In it, this message translates to:
  /// **'Lascerà il suo posto in {place}.'**
  String statusLeavesShelf(String place);

  /// No description provided for @statusNoPlace.
  ///
  /// In it, this message translates to:
  /// **'I volumi «Letti in prestito» e «Ceduti» non hanno un posto negli scaffali.'**
  String get statusNoPlace;

  /// No description provided for @fieldBorrowedFrom.
  ///
  /// In it, this message translates to:
  /// **'Preso da'**
  String get fieldBorrowedFrom;

  /// No description provided for @borrowedFromHelper.
  ///
  /// In it, this message translates to:
  /// **'Per esempio «Biblioteca civica» o il nome di un amico'**
  String get borrowedFromHelper;

  /// Nell'elenco, al posto della posizione, per un volume «Non è mio»
  ///
  /// In it, this message translates to:
  /// **'Preso da {from}'**
  String borrowedFromLine(String from);

  /// No description provided for @fieldGoneHow.
  ///
  /// In it, this message translates to:
  /// **'Come'**
  String get fieldGoneHow;

  /// No description provided for @fieldGoneOn.
  ///
  /// In it, this message translates to:
  /// **'Ceduto il'**
  String get fieldGoneOn;

  /// No description provided for @fieldGoneTo.
  ///
  /// In it, this message translates to:
  /// **'A chi'**
  String get fieldGoneTo;

  /// No description provided for @goneToHelper.
  ///
  /// In it, this message translates to:
  /// **'La persona, il negozio o l\'associazione'**
  String get goneToHelper;

  /// No description provided for @goneHowNotSaid.
  ///
  /// In it, this message translates to:
  /// **'Non indicato'**
  String get goneHowNotSaid;

  /// No description provided for @goneGift.
  ///
  /// In it, this message translates to:
  /// **'Regalato'**
  String get goneGift;

  /// No description provided for @goneSold.
  ///
  /// In it, this message translates to:
  /// **'Venduto'**
  String get goneSold;

  /// No description provided for @goneSwapped.
  ///
  /// In it, this message translates to:
  /// **'Scambiato'**
  String get goneSwapped;

  /// No description provided for @goneDonated.
  ///
  /// In it, this message translates to:
  /// **'Donato'**
  String get goneDonated;

  /// No description provided for @goneLost.
  ///
  /// In it, this message translates to:
  /// **'Perso'**
  String get goneLost;

  /// No description provided for @goneNotReturned.
  ///
  /// In it, this message translates to:
  /// **'Prestato e mai restituito'**
  String get goneNotReturned;

  /// No description provided for @goneOther.
  ///
  /// In it, this message translates to:
  /// **'Altro'**
  String get goneOther;

  /// Libri e riviste insieme
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 volume} other{{count} volumi}}'**
  String volumes(int count);

  /// No description provided for @places.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 luogo} other{{count} luoghi}}'**
  String places(int count);

  /// No description provided for @lentTo.
  ///
  /// In it, this message translates to:
  /// **'In prestito a {name}'**
  String lentTo(String name);

  /// Posto su un ripiano; position è già un ordinale (3°, 3rd)
  ///
  /// In it, this message translates to:
  /// **'{position} da sinistra'**
  String fromLeft(String position);

  /// No description provided for @positionTitle.
  ///
  /// In it, this message translates to:
  /// **'{position} da sinistra: {title}'**
  String positionTitle(String position, String title);

  /// No description provided for @listAnd.
  ///
  /// In it, this message translates to:
  /// **'{first} e {last}'**
  String listAnd(String first, String last);

  /// No description provided for @requiredField.
  ///
  /// In it, this message translates to:
  /// **'Campo obbligatorio'**
  String get requiredField;

  /// No description provided for @titleStillSearching.
  ///
  /// In it, this message translates to:
  /// **'Sto ancora cercando i dati: aspetta, oppure scrivi tu il titolo'**
  String get titleStillSearching;

  /// No description provided for @unsavedTitle.
  ///
  /// In it, this message translates to:
  /// **'Non hai ancora salvato'**
  String get unsavedTitle;

  /// No description provided for @unsavedNew.
  ///
  /// In it, this message translates to:
  /// **'Se esci adesso, questo volume non entra in biblioteca.'**
  String get unsavedNew;

  /// No description provided for @unsavedChanges.
  ///
  /// In it, this message translates to:
  /// **'Se esci adesso, le modifiche vanno perse.'**
  String get unsavedChanges;

  /// No description provided for @leaveWithoutSaving.
  ///
  /// In it, this message translates to:
  /// **'Esci senza salvare'**
  String get leaveWithoutSaving;

  /// No description provided for @keepEditing.
  ///
  /// In it, this message translates to:
  /// **'Torna alla scheda'**
  String get keepEditing;

  /// No description provided for @saveFailed.
  ///
  /// In it, this message translates to:
  /// **'Salvataggio non riuscito: {error}'**
  String saveFailed(String error);

  /// No description provided for @rangeError.
  ///
  /// In it, this message translates to:
  /// **'Da {min} a {max}'**
  String rangeError(String min, String max);

  /// No description provided for @whereItIs.
  ///
  /// In it, this message translates to:
  /// **'Dove si trova'**
  String get whereItIs;

  /// No description provided for @scanBarcode.
  ///
  /// In it, this message translates to:
  /// **'Leggi il codice a barre'**
  String get scanBarcode;

  /// No description provided for @addBookOrMagazine.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi un libro o una rivista'**
  String get addBookOrMagazine;

  /// No description provided for @importFromOtherApp.
  ///
  /// In it, this message translates to:
  /// **'Importa libri'**
  String get importFromOtherApp;

  /// No description provided for @findMissingCovers.
  ///
  /// In it, this message translates to:
  /// **'Cerca le copertine mancanti'**
  String get findMissingCovers;

  /// No description provided for @statsTitle.
  ///
  /// In it, this message translates to:
  /// **'Statistiche'**
  String get statsTitle;

  /// No description provided for @statsEmpty.
  ///
  /// In it, this message translates to:
  /// **'Quando avrai aggiunto qualche libro, qui vedrai quanti ne hai, quanti ne hai letti e quali autori, generi e lingue ci sono di più.'**
  String get statsEmpty;

  /// No description provided for @statsHome.
  ///
  /// In it, this message translates to:
  /// **'In casa'**
  String get statsHome;

  /// No description provided for @statsBooks.
  ///
  /// In it, this message translates to:
  /// **'Libri'**
  String get statsBooks;

  /// No description provided for @statsMagazines.
  ///
  /// In it, this message translates to:
  /// **'Riviste'**
  String get statsMagazines;

  /// No description provided for @statsRead.
  ///
  /// In it, this message translates to:
  /// **'Letti'**
  String get statsRead;

  /// No description provided for @statsToRead.
  ///
  /// In it, this message translates to:
  /// **'Da leggere'**
  String get statsToRead;

  /// No description provided for @statsPages.
  ///
  /// In it, this message translates to:
  /// **'Pagine lette'**
  String get statsPages;

  /// No description provided for @statsLoaned.
  ///
  /// In it, this message translates to:
  /// **'Prestati'**
  String get statsLoaned;

  /// No description provided for @statsOverdue.
  ///
  /// In it, this message translates to:
  /// **'{count} in ritardo'**
  String statsOverdue(int count);

  /// No description provided for @statsEveryone.
  ///
  /// In it, this message translates to:
  /// **'Tutti'**
  String get statsEveryone;

  /// No description provided for @statsReading.
  ///
  /// In it, this message translates to:
  /// **'Letture'**
  String get statsReading;

  /// No description provided for @statsPerYear.
  ///
  /// In it, this message translates to:
  /// **'Letti per anno'**
  String get statsPerYear;

  /// No description provided for @statsNoDate.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 è segnato come letto senza una data.} other{{count} sono segnati come letti senza una data.}}'**
  String statsNoDate(int count);

  /// No description provided for @statsRatings.
  ///
  /// In it, this message translates to:
  /// **'Voti'**
  String get statsRatings;

  /// No description provided for @statsStars.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 stella} other{{count} stelle}}'**
  String statsStars(int count);

  /// No description provided for @statsAverage.
  ///
  /// In it, this message translates to:
  /// **'Voto medio: {value}'**
  String statsAverage(String value);

  /// No description provided for @statsCollection.
  ///
  /// In it, this message translates to:
  /// **'I volumi che hai in casa'**
  String get statsCollection;

  /// No description provided for @statsAuthors.
  ///
  /// In it, this message translates to:
  /// **'Autori più presenti'**
  String get statsAuthors;

  /// No description provided for @statsGenres.
  ///
  /// In it, this message translates to:
  /// **'Generi'**
  String get statsGenres;

  /// No description provided for @statsLanguages.
  ///
  /// In it, this message translates to:
  /// **'Lingue'**
  String get statsLanguages;

  /// No description provided for @statsPublishers.
  ///
  /// In it, this message translates to:
  /// **'Editori più presenti'**
  String get statsPublishers;

  /// No description provided for @statsDecades.
  ///
  /// In it, this message translates to:
  /// **'Anni di pubblicazione'**
  String get statsDecades;

  /// No description provided for @statsDecade.
  ///
  /// In it, this message translates to:
  /// **'{from}-{to}'**
  String statsDecade(String from, String to);

  /// No description provided for @statsBefore.
  ///
  /// In it, this message translates to:
  /// **'Prima del {year}'**
  String statsBefore(String year);

  /// No description provided for @statsPlaces.
  ///
  /// In it, this message translates to:
  /// **'Dove sono'**
  String get statsPlaces;

  /// No description provided for @statsNotSaid.
  ///
  /// In it, this message translates to:
  /// **'Non indicato'**
  String get statsNotSaid;

  /// No description provided for @statsOthers.
  ///
  /// In it, this message translates to:
  /// **'Altri'**
  String get statsOthers;

  /// No description provided for @statsSpent.
  ///
  /// In it, this message translates to:
  /// **'Spesa per gli acquisti'**
  String get statsSpent;

  /// No description provided for @statsSpentNote.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Da 1 volume con il prezzo scritto.} other{Da {count} volumi con il prezzo scritto.}}'**
  String statsSpentNote(int count);

  /// No description provided for @statsBar.
  ///
  /// In it, this message translates to:
  /// **'{label}: {count} ({percent}%)'**
  String statsBar(String label, int count, int percent);

  /// No description provided for @photoTitle.
  ///
  /// In it, this message translates to:
  /// **'Sistema i libri da una foto'**
  String get photoTitle;

  /// No description provided for @photoIntro.
  ///
  /// In it, this message translates to:
  /// **'Per dare un posto ai libri senza spostarli uno per uno: fotografi uno scaffale, un assistente AI scrive l\'elenco dei libri che vede, e Katáloga li ritrova tra i tuoi e li mette in quell\'ordine.'**
  String get photoIntro;

  /// No description provided for @photoStep1.
  ///
  /// In it, this message translates to:
  /// **'Fotografa lo scaffale'**
  String get photoStep1;

  /// No description provided for @photoStep1Text.
  ///
  /// In it, this message translates to:
  /// **'Da vicino e dritto, con i dorsi leggibili. Meglio pochi ripiani per volta.'**
  String get photoStep1Text;

  /// No description provided for @photoStep2.
  ///
  /// In it, this message translates to:
  /// **'Dai la foto a un assistente AI, con questa richiesta'**
  String get photoStep2;

  /// No description provided for @photoStep2Text.
  ///
  /// In it, this message translates to:
  /// **'Usa quello che preferisci: basta che sappia leggere le immagini.'**
  String get photoStep2Text;

  /// No description provided for @photoPrivacy.
  ///
  /// In it, this message translates to:
  /// **'La foto la mandi tu a quel servizio, secondo le sue condizioni: Katáloga non la riceve e non la invia. Controlla che non si vedano persone, documenti o altre cose personali.'**
  String get photoPrivacy;

  /// No description provided for @photoCopyPrompt.
  ///
  /// In it, this message translates to:
  /// **'Copia la richiesta'**
  String get photoCopyPrompt;

  /// No description provided for @photoPromptCopied.
  ///
  /// In it, this message translates to:
  /// **'Richiesta copiata: incollala nell\'assistente AI insieme alla foto.'**
  String get photoPromptCopied;

  /// No description provided for @photoShowPrompt.
  ///
  /// In it, this message translates to:
  /// **'Leggi la richiesta'**
  String get photoShowPrompt;

  /// No description provided for @photoStep3.
  ///
  /// In it, this message translates to:
  /// **'Riporta qui l\'elenco'**
  String get photoStep3;

  /// No description provided for @photoStep3Text.
  ///
  /// In it, this message translates to:
  /// **'Il file che ti ha preparato (.csv o .xlsx), oppure il testo della risposta.'**
  String get photoStep3Text;

  /// No description provided for @photoPrompt.
  ///
  /// In it, this message translates to:
  /// **'Ti mando la foto di uno scaffale. Scrivi l\'elenco dei libri che vedi in un file CSV o Excel da scaricare; se non puoi creare file, scrivi il CSV in un blocco di testo.\n\nUna riga per ogni libro, con queste colonne:\nripiano,posizione,titolo,autore,editore,collana,isbn,affidabilita_isbn,note\n\n- ripiano: 1 è quello più in alto nella foto, poi 2, 3 e così via.\n- posizione: 1 è il primo libro a sinistra; ricomincia da 1 a ogni ripiano.\n- autore: nome e cognome; se sono più di uno, separali con un punto e virgola.\n- Scrivi solo quello che leggi nella foto. Quello che non si legge lascialo vuoto e scrivilo nelle note: non indovinare e non aggiungere libri che non vedi.\n- isbn: solo se lo trovi adesso in un catalogo online, mai a memoria. In affidabilita_isbn scrivi Alta se titolo, autore ed editore corrispondono, altrimenti Da verificare.\n- Nel CSV separa le colonne con una virgola e metti i testi tra virgolette doppie.'**
  String get photoPrompt;

  /// No description provided for @photoReviewTitle.
  ///
  /// In it, this message translates to:
  /// **'Libri nella foto'**
  String get photoReviewTitle;

  /// No description provided for @photoWhere.
  ///
  /// In it, this message translates to:
  /// **'Dove sono questi libri?'**
  String get photoWhere;

  /// No description provided for @photoGroup.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 libro} other{{count} libri}}'**
  String photoGroup(int count);

  /// No description provided for @photoShelfNumber.
  ///
  /// In it, this message translates to:
  /// **'Ripiano {number} della foto'**
  String photoShelfNumber(String number);

  /// No description provided for @photoShelfOther.
  ///
  /// In it, this message translates to:
  /// **'Nella foto: {name}'**
  String photoShelfOther(String name);

  /// No description provided for @photoShelfOnly.
  ///
  /// In it, this message translates to:
  /// **'I libri della foto'**
  String get photoShelfOnly;

  /// No description provided for @photoChoosePlace.
  ///
  /// In it, this message translates to:
  /// **'Scegli il ripiano'**
  String get photoChoosePlace;

  /// No description provided for @photoSure.
  ///
  /// In it, this message translates to:
  /// **'Riconosciuti'**
  String get photoSure;

  /// No description provided for @photoUnsure.
  ///
  /// In it, this message translates to:
  /// **'Da controllare'**
  String get photoUnsure;

  /// No description provided for @photoUnsureText.
  ///
  /// In it, this message translates to:
  /// **'Somigliano a un tuo libro, ma non ne sono sicuro. Tocca una riga per scegliere quello giusto.'**
  String get photoUnsureText;

  /// No description provided for @photoMissing.
  ///
  /// In it, this message translates to:
  /// **'Non sono nella tua biblioteca'**
  String get photoMissing;

  /// No description provided for @photoMissingText.
  ///
  /// In it, this message translates to:
  /// **'Se li scegli, li aggiungo con i dati dell\'elenco. Se invece un libro ce l\'hai già, tocca la riga e indicalo.'**
  String get photoMissingText;

  /// No description provided for @photoInList.
  ///
  /// In it, this message translates to:
  /// **'Nella foto: {title}'**
  String photoInList(String title);

  /// No description provided for @photoInListAt.
  ///
  /// In it, this message translates to:
  /// **'Nella foto: {title} ({where})'**
  String photoInListAt(String title, String where);

  /// No description provided for @photoPosition.
  ///
  /// In it, this message translates to:
  /// **'ripiano {shelf}, posto {position}'**
  String photoPosition(String shelf, int position);

  /// No description provided for @photoPositionNamed.
  ///
  /// In it, this message translates to:
  /// **'{shelf}, posto {position}'**
  String photoPositionNamed(String shelf, int position);

  /// No description provided for @photoNowIn.
  ///
  /// In it, this message translates to:
  /// **'Ora è in: {place}'**
  String photoNowIn(String place);

  /// No description provided for @photoHere.
  ///
  /// In it, this message translates to:
  /// **'È già al suo posto'**
  String get photoHere;

  /// No description provided for @photoReorder.
  ///
  /// In it, this message translates to:
  /// **'Su questo ripiano, dal posto {from} al posto {to}'**
  String photoReorder(int from, int to);

  /// No description provided for @photoReorders.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 cambia posto sul suo ripiano.} other{{count} cambiano posto sul loro ripiano.}}'**
  String photoReorders(int count);

  /// No description provided for @photoLeft.
  ///
  /// In it, this message translates to:
  /// **'Sul ripiano, ma non nella foto'**
  String get photoLeft;

  /// No description provided for @photoLeftText.
  ///
  /// In it, this message translates to:
  /// **'Restano dove sono, a destra degli altri. Se il dorso non si leggeva, dopo li sposti tu trascinandoli.'**
  String get photoLeftText;

  /// No description provided for @photoUnreadable.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Un libro della foto non ha il titolo: non si leggeva.} other{{count} libri della foto non hanno il titolo: non si leggevano.}}'**
  String photoUnreadable(int count);

  /// No description provided for @photoNoPlace.
  ///
  /// In it, this message translates to:
  /// **'Non ha ancora un posto'**
  String get photoNoPlace;

  /// No description provided for @photoNew.
  ///
  /// In it, this message translates to:
  /// **'Da aggiungere'**
  String get photoNew;

  /// No description provided for @photoStatusNow.
  ///
  /// In it, this message translates to:
  /// **'Ora è «{status}»: diventa «Ce l\'ho»'**
  String photoStatusNow(String status);

  /// No description provided for @photoChoose.
  ///
  /// In it, this message translates to:
  /// **'Quale libro è?'**
  String get photoChoose;

  /// No description provided for @photoChooseSearch.
  ///
  /// In it, this message translates to:
  /// **'Cerca tra i tuoi libri'**
  String get photoChooseSearch;

  /// No description provided for @photoNotMine.
  ///
  /// In it, this message translates to:
  /// **'Non è nella mia biblioteca'**
  String get photoNotMine;

  /// No description provided for @photoNothing.
  ///
  /// In it, this message translates to:
  /// **'Nessun libro trovato.'**
  String get photoNothing;

  /// No description provided for @photoArrange.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =0{Scegli i libri da sistemare} =1{Sistema 1 libro} other{Sistema {count} libri}}'**
  String photoArrange(int count);

  /// No description provided for @photoMoves.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 è ora in un altro posto e si sposta.} other{{count} sono ora in un altro posto e si spostano.}}'**
  String photoMoves(int count);

  /// No description provided for @photoAdds.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 è nuovo e si aggiunge.} other{{count} sono nuovi e si aggiungono.}}'**
  String photoAdds(int count);

  /// No description provided for @photoDone.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 libro è al suo posto.} other{{count} libri sono al loro posto.}}'**
  String photoDone(int count);

  /// No description provided for @photoOnlyPosition.
  ///
  /// In it, this message translates to:
  /// **'Dei libri che hai già cambia solo il posto.'**
  String get photoOnlyPosition;

  /// No description provided for @privacy.
  ///
  /// In it, this message translates to:
  /// **'Privacy'**
  String get privacy;

  /// No description provided for @syncTitle.
  ///
  /// In it, this message translates to:
  /// **'Sincronizzazione nel cloud'**
  String get syncTitle;

  /// No description provided for @saveBackup.
  ///
  /// In it, this message translates to:
  /// **'Salva un backup'**
  String get saveBackup;

  /// No description provided for @restoreBackup.
  ///
  /// In it, this message translates to:
  /// **'Ripristina da un backup'**
  String get restoreBackup;

  /// No description provided for @libraryTab.
  ///
  /// In it, this message translates to:
  /// **'Libri'**
  String get libraryTab;

  /// No description provided for @shelvesTab.
  ///
  /// In it, this message translates to:
  /// **'Librerie'**
  String get shelvesTab;

  /// Titolo di una rivista con il numero del fascicolo
  ///
  /// In it, this message translates to:
  /// **'{title} n. {number}'**
  String issueTitle(String title, String number);

  /// Nome automatico di un ripiano (salvato sempre in italiano, mostrato tradotto)
  ///
  /// In it, this message translates to:
  /// **'Ripiano {index}'**
  String shelfName(String index);

  /// No description provided for @sideShelfName.
  ///
  /// In it, this message translates to:
  /// **'Lato {side}, ripiano {index}'**
  String sideShelfName(String side, String index);

  /// No description provided for @untitled.
  ///
  /// In it, this message translates to:
  /// **'(senza titolo)'**
  String get untitled;

  /// No description provided for @filterAll.
  ///
  /// In it, this message translates to:
  /// **'Tutti'**
  String get filterAll;

  /// No description provided for @filterBooks.
  ///
  /// In it, this message translates to:
  /// **'Libri'**
  String get filterBooks;

  /// No description provided for @filterMagazines.
  ///
  /// In it, this message translates to:
  /// **'Riviste'**
  String get filterMagazines;

  /// No description provided for @filterLoaned.
  ///
  /// In it, this message translates to:
  /// **'In prestito'**
  String get filterLoaned;

  /// No description provided for @filterWishlist.
  ///
  /// In it, this message translates to:
  /// **'Desideri'**
  String get filterWishlist;

  /// Filtro: tutti i volumi letti, anche non propri o ceduti
  ///
  /// In it, this message translates to:
  /// **'Letti'**
  String get filterRead;

  /// No description provided for @filterNotMine.
  ///
  /// In it, this message translates to:
  /// **'Letti in prestito'**
  String get filterNotMine;

  /// No description provided for @filterGone.
  ///
  /// In it, this message translates to:
  /// **'Ceduti'**
  String get filterGone;

  /// No description provided for @scrollLeft.
  ///
  /// In it, this message translates to:
  /// **'Altri filtri a sinistra'**
  String get scrollLeft;

  /// No description provided for @scrollRight.
  ///
  /// In it, this message translates to:
  /// **'Altri filtri a destra'**
  String get scrollRight;

  /// No description provided for @addedToLibrary.
  ///
  /// In it, this message translates to:
  /// **'«{title}» è in biblioteca'**
  String addedToLibrary(String title);

  /// No description provided for @scanAnother.
  ///
  /// In it, this message translates to:
  /// **'Leggi un altro'**
  String get scanAnother;

  /// No description provided for @tagFilterTitle.
  ///
  /// In it, this message translates to:
  /// **'Mostra solo i volumi con il tag'**
  String get tagFilterTitle;

  /// No description provided for @addTooltip.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi (Ctrl+N)'**
  String get addTooltip;

  /// No description provided for @selectItem.
  ///
  /// In it, this message translates to:
  /// **'Seleziona un libro o una rivista'**
  String get selectItem;

  /// No description provided for @myLibrary.
  ///
  /// In it, this message translates to:
  /// **'La mia biblioteca'**
  String get myLibrary;

  /// No description provided for @aboutVersion.
  ///
  /// In it, this message translates to:
  /// **'Versione {version}'**
  String aboutVersion(String version);

  /// Al posto del numero di versione, nelle build di prova locali
  ///
  /// In it, this message translates to:
  /// **'sviluppo'**
  String get versionDevelopment;

  /// Dopo il numero delle versioni di prova: 1.1.0 (prova)
  ///
  /// In it, this message translates to:
  /// **'prova'**
  String get versionTestChannel;

  /// No description provided for @aboutLegalese.
  ///
  /// In it, this message translates to:
  /// **'Un progetto di Gianmarco Florio.\nSuggerimenti e segnalazioni: giaflogit@gmail.com\n\nCopyright © 2026 Gianmarco Florio.\nSoftware libero, licenza GNU GPL versione 3, fornito senza alcuna garanzia: vedi ⋮ › Note legali.\nCodice sorgente: github.com/giaflogit/kataloga'**
  String get aboutLegalese;

  /// No description provided for @aboutMenu.
  ///
  /// In it, this message translates to:
  /// **'Informazioni e versione'**
  String get aboutMenu;

  /// No description provided for @feedbackMenu.
  ///
  /// In it, this message translates to:
  /// **'Suggerimenti'**
  String get feedbackMenu;

  /// No description provided for @feedbackIntro.
  ///
  /// In it, this message translates to:
  /// **'Hai un\'idea, qualcosa non funziona o vorresti importare i libri da un\'altra app? Scrivilo qui.'**
  String get feedbackIntro;

  /// No description provided for @feedbackIdea.
  ///
  /// In it, this message translates to:
  /// **'Un\'idea'**
  String get feedbackIdea;

  /// No description provided for @feedbackProblem.
  ///
  /// In it, this message translates to:
  /// **'Un problema'**
  String get feedbackProblem;

  /// No description provided for @feedbackImport.
  ///
  /// In it, this message translates to:
  /// **'Importare da un\'altra app'**
  String get feedbackImport;

  /// No description provided for @feedbackIdeaHint.
  ///
  /// In it, this message translates to:
  /// **'Che cosa ti piacerebbe trovare in Katáloga?'**
  String get feedbackIdeaHint;

  /// No description provided for @feedbackProblemHint.
  ///
  /// In it, this message translates to:
  /// **'Che cosa stavi facendo, e che cosa è successo?'**
  String get feedbackProblemHint;

  /// No description provided for @feedbackImportHint.
  ///
  /// In it, this message translates to:
  /// **'Che tipo di file esporta l\'app (per esempio CSV)? Non serve allegarlo: se occorre, te lo chiede l\'autore.'**
  String get feedbackImportHint;

  /// No description provided for @feedbackAppName.
  ///
  /// In it, this message translates to:
  /// **'Nome dell\'app'**
  String get feedbackAppName;

  /// No description provided for @feedbackFromApp.
  ///
  /// In it, this message translates to:
  /// **'app Android'**
  String get feedbackFromApp;

  /// No description provided for @feedbackFromSite.
  ///
  /// In it, this message translates to:
  /// **'sito'**
  String get feedbackFromSite;

  /// No description provided for @feedbackAdded.
  ///
  /// In it, this message translates to:
  /// **'In fondo al messaggio Katáloga aggiunge solo: «{line}».'**
  String feedbackAdded(String line);

  /// No description provided for @feedbackHow.
  ///
  /// In it, this message translates to:
  /// **'Si apre la tua app di posta con il messaggio già scritto: lo rileggi e lo invii tu. L\'autore di Katáloga vede il tuo indirizzo email, e così può risponderti. La tua biblioteca non viene inviata. Vedi ⋮ › Privacy.'**
  String get feedbackHow;

  /// No description provided for @feedbackOpenMail.
  ///
  /// In it, this message translates to:
  /// **'Apri la posta'**
  String get feedbackOpenMail;

  /// No description provided for @feedbackCopy.
  ///
  /// In it, this message translates to:
  /// **'Copia il messaggio'**
  String get feedbackCopy;

  /// No description provided for @feedbackCopied.
  ///
  /// In it, this message translates to:
  /// **'Messaggio e indirizzo copiati: incollali in una nuova email.'**
  String get feedbackCopied;

  /// No description provided for @feedbackNoMailApp.
  ///
  /// In it, this message translates to:
  /// **'Non trovo un\'app di posta: copia il messaggio e incollalo in una nuova email.'**
  String get feedbackNoMailApp;

  /// No description provided for @feedbackReport.
  ///
  /// In it, this message translates to:
  /// **'Segnala'**
  String get feedbackReport;

  /// No description provided for @languageMenu.
  ///
  /// In it, this message translates to:
  /// **'Lingua'**
  String get languageMenu;

  /// No description provided for @itemsAndVersion.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 volume} other{{count} volumi}} · versione {version}'**
  String itemsAndVersion(int count, String version);

  /// No description provided for @searchHint.
  ///
  /// In it, this message translates to:
  /// **'Cerca titolo, autore, ISBN (Ctrl+F)'**
  String get searchHint;

  /// No description provided for @clear.
  ///
  /// In it, this message translates to:
  /// **'Cancella'**
  String get clear;

  /// No description provided for @removeFilter.
  ///
  /// In it, this message translates to:
  /// **'Togli il filtro'**
  String get removeFilter;

  /// No description provided for @tags.
  ///
  /// In it, this message translates to:
  /// **'Tag'**
  String get tags;

  /// No description provided for @noResults.
  ///
  /// In it, this message translates to:
  /// **'Nessun risultato'**
  String get noResults;

  /// No description provided for @noLocation.
  ///
  /// In it, this message translates to:
  /// **'Posizione non indicata'**
  String get noLocation;

  /// No description provided for @emptyLibraryTitle.
  ///
  /// In it, this message translates to:
  /// **'La tua biblioteca è vuota'**
  String get emptyLibraryTitle;

  /// No description provided for @emptyLibraryText.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi un libro o una rivista, oppure importa i dati da un\'altra app.'**
  String get emptyLibraryText;

  /// No description provided for @languageTitle.
  ///
  /// In it, this message translates to:
  /// **'Lingua dell\'app'**
  String get languageTitle;

  /// No description provided for @languageDevice.
  ///
  /// In it, this message translates to:
  /// **'Come il dispositivo'**
  String get languageDevice;

  /// No description provided for @languageDeviceNow.
  ///
  /// In it, this message translates to:
  /// **'Ora: {language}'**
  String languageDeviceNow(String language);

  /// No description provided for @scanBarcodeSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Con la fotocamera: i dati li cerco io nei cataloghi online'**
  String get scanBarcodeSubtitle;

  /// No description provided for @typeIsbn.
  ///
  /// In it, this message translates to:
  /// **'Scrivi il codice ISBN'**
  String get typeIsbn;

  /// No description provided for @typeIsbnSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Le cifre sotto il codice a barre, o nelle prime pagine'**
  String get typeIsbnSubtitle;

  /// No description provided for @gunTitle.
  ///
  /// In it, this message translates to:
  /// **'Spara e continua'**
  String get gunTitle;

  /// No description provided for @gunSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Con un lettore di codici a barre USB o Bluetooth: un libro dopo l\'altro, senza toccare lo schermo'**
  String get gunSubtitle;

  /// No description provided for @gunIntro.
  ///
  /// In it, this message translates to:
  /// **'Leggi i codici a barre uno dopo l\'altro: ogni libro si salva da solo e i dati arrivano dai cataloghi intanto che passi al successivo.'**
  String get gunIntro;

  /// No description provided for @gunIntroOff.
  ///
  /// In it, this message translates to:
  /// **'Leggi i codici a barre uno dopo l\'altro: ogni libro si salva da solo. La ricerca online nei cataloghi è spenta, quindi si salva il solo ISBN e il resto lo completi tu. Per accenderla: ⋮ › Privacy.'**
  String get gunIntroOff;

  /// No description provided for @gunField.
  ///
  /// In it, this message translates to:
  /// **'Codice ISBN'**
  String get gunField;

  /// No description provided for @gunFieldHelper.
  ///
  /// In it, this message translates to:
  /// **'Il lettore scrive qui. Puoi anche scriverlo tu e premere Invio.'**
  String get gunFieldHelper;

  /// No description provided for @gunPlace.
  ///
  /// In it, this message translates to:
  /// **'Metti i libri in'**
  String get gunPlace;

  /// No description provided for @gunPlaceNone.
  ///
  /// In it, this message translates to:
  /// **'Nessun posto: lo scegli dopo'**
  String get gunPlaceNone;

  /// No description provided for @gunSaved.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 salvato} other{{count} salvati}}'**
  String gunSaved(int count);

  /// No description provided for @gunToComplete.
  ///
  /// In it, this message translates to:
  /// **'{count} da completare'**
  String gunToComplete(int count);

  /// No description provided for @gunSearching.
  ///
  /// In it, this message translates to:
  /// **'Lo cerco nei cataloghi…'**
  String get gunSearching;

  /// No description provided for @gunNotFound.
  ///
  /// In it, this message translates to:
  /// **'Non è nei cataloghi: completalo tu'**
  String get gunNotFound;

  /// No description provided for @gunOffline.
  ///
  /// In it, this message translates to:
  /// **'I cataloghi non rispondono: riprova più tardi'**
  String get gunOffline;

  /// No description provided for @gunOff.
  ///
  /// In it, this message translates to:
  /// **'Salvato il solo ISBN: completalo tu'**
  String get gunOff;

  /// No description provided for @gunMagazine.
  ///
  /// In it, this message translates to:
  /// **'È una rivista: aggiungi il numero'**
  String get gunMagazine;

  /// No description provided for @gunAlready.
  ///
  /// In it, this message translates to:
  /// **'Ce l\'hai già: non l\'ho aggiunto'**
  String get gunAlready;

  /// No description provided for @gunOther.
  ///
  /// In it, this message translates to:
  /// **'È già qui, ma come «{status}»'**
  String gunOther(String status);

  /// No description provided for @gunNowHave.
  ///
  /// In it, this message translates to:
  /// **'Ora ce l\'ho'**
  String get gunNowHave;

  /// No description provided for @gunWrong.
  ///
  /// In it, this message translates to:
  /// **'Non è il codice di un libro'**
  String get gunWrong;

  /// No description provided for @gunAddCopy.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi un\'altra copia'**
  String get gunAddCopy;

  /// No description provided for @gunComplete.
  ///
  /// In it, this message translates to:
  /// **'Completa'**
  String get gunComplete;

  /// No description provided for @gunRetry.
  ///
  /// In it, this message translates to:
  /// **'Cerca di nuovo'**
  String get gunRetry;

  /// No description provided for @gunRemove.
  ///
  /// In it, this message translates to:
  /// **'Togli dalla biblioteca'**
  String get gunRemove;

  /// No description provided for @gunRemoved.
  ///
  /// In it, this message translates to:
  /// **'«{title}» non è più in biblioteca.'**
  String gunRemoved(String title);

  /// No description provided for @gunPlaceholder.
  ///
  /// In it, this message translates to:
  /// **'Da completare (ISBN {isbn})'**
  String gunPlaceholder(String isbn);

  /// No description provided for @gunPlaceholderMagazine.
  ///
  /// In it, this message translates to:
  /// **'Rivista da completare (ISSN {issn})'**
  String gunPlaceholderMagazine(String issn);

  /// No description provided for @fillByHand.
  ///
  /// In it, this message translates to:
  /// **'Compila a mano'**
  String get fillByHand;

  /// No description provided for @addPrivacyNote.
  ///
  /// In it, this message translates to:
  /// **'Nella richiesta ai cataloghi (SBN, Google Books, Open Library) metto solo il codice ISBN, mai la tua biblioteca, e la mando attraverso il proxy di Katáloga, così i cataloghi non vedono il tuo indirizzo IP. Dettagli in'**
  String get addPrivacyNote;

  /// No description provided for @onlineLookupSwitch.
  ///
  /// In it, this message translates to:
  /// **'Ricerca online nei cataloghi'**
  String get onlineLookupSwitch;

  /// No description provided for @onlineLookupOnHint.
  ///
  /// In it, this message translates to:
  /// **'Accesa: con l\'ISBN cerco i dati del libro nei cataloghi, attraverso il proxy di Katáloga. Spegnendola revochi il consenso.'**
  String get onlineLookupOnHint;

  /// No description provided for @onlineLookupOffHint.
  ///
  /// In it, this message translates to:
  /// **'Spenta: Katáloga non contatta né il proxy né i cataloghi. Il codice a barre riempie solo l\'ISBN, il resto lo scrivi tu. Accendendola dai il consenso alla ricerca online descritta qui sotto.'**
  String get onlineLookupOffHint;

  /// No description provided for @onlineLookupOffNotice.
  ///
  /// In it, this message translates to:
  /// **'La ricerca online nei cataloghi è spenta (⋮ › Privacy): compila i campi a mano.'**
  String get onlineLookupOffNotice;

  /// No description provided for @scanBarcodeSubtitleOff.
  ///
  /// In it, this message translates to:
  /// **'Con la fotocamera: legge solo l\'ISBN, perché la ricerca online è spenta'**
  String get scanBarcodeSubtitleOff;

  /// No description provided for @addPrivacyNoteOff.
  ///
  /// In it, this message translates to:
  /// **'La ricerca online nei cataloghi è spenta. Per accenderla:'**
  String get addPrivacyNoteOff;

  /// No description provided for @consentTitle.
  ///
  /// In it, this message translates to:
  /// **'Cercare i dati del libro online?'**
  String get consentTitle;

  /// No description provided for @consentText.
  ///
  /// In it, this message translates to:
  /// **'Con la ricerca online Katáloga compila la scheda da sola, cercando il libro nel catalogo SBN, in Google Books e in Open Library, attraverso il proxy di Katáloga.\n• Nella richiesta mette solo il codice ISBN, mai la tua biblioteca.\n• I cataloghi vedono solo il proxy, non il tuo indirizzo IP.\n• Il proxy non salva le richieste.\nLa ricerca resta spenta finché non la attivi tu. Puoi cambiare idea quando vuoi con l\'interruttore in ⋮ › Privacy.'**
  String get consentText;

  /// No description provided for @consentDetails.
  ///
  /// In it, this message translates to:
  /// **'Leggi l\'informativa privacy'**
  String get consentDetails;

  /// No description provided for @consentNo.
  ///
  /// In it, this message translates to:
  /// **'No, compilo a mano'**
  String get consentNo;

  /// No description provided for @consentYes.
  ///
  /// In it, this message translates to:
  /// **'Attiva la ricerca online'**
  String get consentYes;

  /// Sopra i pulsanti della domanda sul consenso: premere «Attiva» vale come consenso
  ///
  /// In it, this message translates to:
  /// **'Premendo «{button}» acconsenti al trattamento dei dati descritto nell\'informativa privacy.'**
  String consentNotice(String button);

  /// No description provided for @backupWhere.
  ///
  /// In it, this message translates to:
  /// **'Dove salvare il backup'**
  String get backupWhere;

  /// No description provided for @backupSaved.
  ///
  /// In it, this message translates to:
  /// **'Backup salvato: {count, plural, =1{1 volume} other{{count} volumi}}. Tienine una copia anche fuori da questo dispositivo.'**
  String backupSaved(int count);

  /// No description provided for @backupDownloaded.
  ///
  /// In it, this message translates to:
  /// **'Backup scaricato: {count, plural, =1{1 volume} other{{count} volumi}}. Lo trovi tra i download del browser (di solito nella cartella Download): tienine una copia anche fuori da questo dispositivo.'**
  String backupDownloaded(int count);

  /// No description provided for @backupFailed.
  ///
  /// In it, this message translates to:
  /// **'Backup non riuscito: {error}'**
  String backupFailed(String error);

  /// No description provided for @restoreChoose.
  ///
  /// In it, this message translates to:
  /// **'Scegli il backup di Katáloga'**
  String get restoreChoose;

  /// No description provided for @restoreTitle.
  ///
  /// In it, this message translates to:
  /// **'Ripristinare questo backup?'**
  String get restoreTitle;

  /// items e places sono già con il numero, es. «12 volumi»
  ///
  /// In it, this message translates to:
  /// **'Il backup contiene {items} e {places}.'**
  String restoreContains(String items, String places);

  /// No description provided for @restoreContainsDated.
  ///
  /// In it, this message translates to:
  /// **'Il backup del {date} contiene {items} e {places}.'**
  String restoreContainsDated(String date, String items, String places);

  /// No description provided for @restoreReplaces.
  ///
  /// In it, this message translates to:
  /// **'Quello che c\'è ora in Katáloga ({items}) verrà sostituito.'**
  String restoreReplaces(String items);

  /// No description provided for @restore.
  ///
  /// In it, this message translates to:
  /// **'Ripristina'**
  String get restore;

  /// No description provided for @restored.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Ripristinato 1 volume.} other{Ripristinati {count} volumi.}}'**
  String restored(int count);

  /// No description provided for @restoreFailed.
  ///
  /// In it, this message translates to:
  /// **'Ripristino non riuscito: {error}'**
  String restoreFailed(String error);

  /// No description provided for @backupNever.
  ///
  /// In it, this message translates to:
  /// **'Non hai ancora salvato un backup.'**
  String get backupNever;

  /// Sotto il promemoria del backup, solo sul sito: dove sta la biblioteca e quando si perde
  ///
  /// In it, this message translates to:
  /// **'Sul sito, anche se lo installi come app, la biblioteca sta solo nella memoria di questo browser: se cancelli i dati di navigazione, usi una finestra anonima o cambi browser o computer, non la ritrovi.'**
  String get backupWebOnly;

  /// No description provided for @backupLast.
  ///
  /// In it, this message translates to:
  /// **'Ultimo backup il {date}: ci sono modifiche nuove.'**
  String backupLast(String date);

  /// No description provided for @saveBackupShort.
  ///
  /// In it, this message translates to:
  /// **'Salva backup'**
  String get saveBackupShort;

  /// No description provided for @backupNotKataloga.
  ///
  /// In it, this message translates to:
  /// **'Questo file non è un backup di Katáloga.'**
  String get backupNotKataloga;

  /// No description provided for @backupDamaged.
  ///
  /// In it, this message translates to:
  /// **'Il backup è danneggiato e non si può leggere.'**
  String get backupDamaged;

  /// No description provided for @backupTooNew.
  ///
  /// In it, this message translates to:
  /// **'Questo backup viene da una versione più nuova di Katáloga: aggiorna l\'app e riprova.'**
  String get backupTooNew;

  /// No description provided for @importChoose.
  ///
  /// In it, this message translates to:
  /// **'Scegli il file da importare'**
  String get importChoose;

  /// No description provided for @importRunning.
  ///
  /// In it, this message translates to:
  /// **'Importazione in corso…'**
  String get importRunning;

  /// No description provided for @importIsBackup.
  ///
  /// In it, this message translates to:
  /// **'Questo è un backup di Katáloga: usa \"Ripristina da un backup\".'**
  String get importIsBackup;

  /// No description provided for @importDone.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Importato 1 volume.} other{Importati {count} volumi.}}'**
  String importDone(int count);

  /// No description provided for @importDoneSkipped.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Importato 1 volume} other{Importati {count} volumi}} ({skipped, plural, =1{1 era già presente} other{{skipped} erano già presenti}}).'**
  String importDoneSkipped(int count, int skipped);

  /// No description provided for @importFailed.
  ///
  /// In it, this message translates to:
  /// **'Importazione non riuscita: {error}'**
  String importFailed(String error);

  /// No description provided for @importNoDatabase.
  ///
  /// In it, this message translates to:
  /// **'Nel file .zip non c\'è un database da importare.'**
  String get importNoDatabase;

  /// No description provided for @importUnknownDatabase.
  ///
  /// In it, this message translates to:
  /// **'Questo database non è un backup che Katáloga sa leggere.'**
  String get importUnknownDatabase;

  /// No description provided for @importWebUnsupported.
  ///
  /// In it, this message translates to:
  /// **'Questo backup è in un formato che la versione web non sa leggere. Importalo dall\'app Android.'**
  String get importWebUnsupported;

  /// No description provided for @importDatabaseError.
  ///
  /// In it, this message translates to:
  /// **'Impossibile leggere il database: {error}'**
  String importDatabaseError(String error);

  /// No description provided for @importJsonInvalid.
  ///
  /// In it, this message translates to:
  /// **'Il file JSON non è valido.'**
  String get importJsonInvalid;

  /// No description provided for @importJsonEmpty.
  ///
  /// In it, this message translates to:
  /// **'Nel file JSON non ci sono libri.'**
  String get importJsonEmpty;

  /// No description provided for @importCsvUnknown.
  ///
  /// In it, this message translates to:
  /// **'In questo file non trovo un elenco di libri: serve almeno una colonna che si chiama «Titolo».'**
  String get importCsvUnknown;

  /// No description provided for @importCsvEmpty.
  ///
  /// In it, this message translates to:
  /// **'In questo file non ci sono libri.'**
  String get importCsvEmpty;

  /// No description provided for @importOldExcel.
  ///
  /// In it, this message translates to:
  /// **'Katáloga non legge i vecchi file Excel .xls né quelli protetti da una password. Aprilo con Excel o LibreOffice e salvalo come .xlsx o .csv.'**
  String get importOldExcel;

  /// No description provided for @importExcelDamaged.
  ///
  /// In it, this message translates to:
  /// **'Questo file Excel è danneggiato e non si può leggere.'**
  String get importExcelDamaged;

  /// No description provided for @importUnknownFile.
  ///
  /// In it, this message translates to:
  /// **'Questo file non è un elenco di libri che Katáloga sa leggere.'**
  String get importUnknownFile;

  /// No description provided for @importReadingTag.
  ///
  /// In it, this message translates to:
  /// **'in lettura'**
  String get importReadingTag;

  /// No description provided for @csvYes.
  ///
  /// In it, this message translates to:
  /// **'sì'**
  String get csvYes;

  /// No description provided for @csvNo.
  ///
  /// In it, this message translates to:
  /// **'no'**
  String get csvNo;

  /// No description provided for @csvFileWord.
  ///
  /// In it, this message translates to:
  /// **'elenco'**
  String get csvFileWord;

  /// No description provided for @handylibConfirmTitle.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Importare 1 libro da HandyLib?} other{Importare {count} libri da HandyLib?}}'**
  String handylibConfirmTitle(int count);

  /// No description provided for @handylibConfirmIntro.
  ///
  /// In it, this message translates to:
  /// **'Ecco come Katáloga tratta i dati di HandyLib. Trovi queste spiegazioni anche nella Guida, alla voce «Importare da HandyLib».'**
  String get handylibConfirmIntro;

  /// Come si importa il CSV di HandyLib: nella finestra prima dell'import e nella Guida
  ///
  /// In it, this message translates to:
  /// **'• Ogni riga del file diventa un libro. Titolo, sottotitolo, editore, formato, pagine, lingua, ISBN, trama e genere vanno nei campi con lo stesso nome.\n• Autori: HandyLib li scrive «Cognome, Nome», separati da «;». Katáloga li scrive «Nome Cognome»: «Rossi, Anna; Bianchi, Marco» diventano due autori, «Anna Rossi» e «Marco Bianchi».\n• Collana e volume diventano una sola collana, con il numero dopo la virgola, per esempio «Collana, 12». Così «Duplica» sa passare al volume successivo.\n• Data di pubblicazione: una data completa diventa anno-mese-giorno, per esempio «2019-05-02»; un anno da solo resta com\'è.\n• Le altre date (aggiunta, lettura, prestito) vengono lette nel formato scelto in HandyLib, che è scritto nel file stesso (per esempio mese/giorno/anno).\n• Valutazione: HandyLib usa i decimali, Katáloga le stelle intere, quindi il voto si arrotonda: 4,1 diventa 4 stelle, 4,5 diventa 5.\n• Etichette: «#saggistica #giardini» diventano le etichette «saggistica» e «giardini», senza il «#».\n• Letto: il libro risulta letto se in HandyLib è segnato come letto o ha una data di fine lettura, che diventa la data di lettura.\n• Posizione: il luogo (colonna «Location») e lo scaffale (colonna «BookShelf») diventano luoghi in «Librerie», uno dentro l\'altro, per esempio «Studio › Ripiano A»; se ce n\'è solo uno, diventa un luogo a sé. Poi puoi spostarli dentro la stanza o il mobile giusto.\n• Prestiti: un libro che avevi prestato risulta prestato, alla stessa persona e con la stessa data di restituzione; un libro che avevi preso in prestito risulta «Letto in prestito», con il nome della persona in «Preso da»; la data di restituzione e la posizione che aveva in HandyLib vanno nelle note.\n• Quello che in Katáloga non ha un campo apposito finisce nelle note del libro, una cosa per riga: commenti, pagina a cui eri arrivato, inizio della lettura, preferito, prezzo, edizione, collaboratori, classificazione Dewey, codice interno.\n• Non si importano le copertine (nel file ci sono solo i link ai siti da cui HandyLib le aveva prese, e le foto restano nel dispositivo), i link ai negozi online e le impostazioni di HandyLib. Le copertine puoi cercarle dopo con ⋮ › Cerca le copertine mancanti.\n• I libri che hai già (stesso ISBN, oppure stesso titolo e autori) non vengono aggiunti una seconda volta: puoi importare di nuovo lo stesso file senza creare doppioni.'**
  String get handylibRules;

  /// No description provided for @importConfirm.
  ///
  /// In it, this message translates to:
  /// **'Importa'**
  String get importConfirm;

  /// No description provided for @exportCsv.
  ///
  /// In it, this message translates to:
  /// **'Esporta un elenco'**
  String get exportCsv;

  /// No description provided for @exportText.
  ///
  /// In it, this message translates to:
  /// **'Salvo un file CSV con i dati scritti di tutti i volumi: titolo, autori, ISBN, posizione, letture, prestiti, acquisti, note. Lo apri con Excel, LibreOffice o Fogli Google, e lo puoi importare di nuovo.\n\nLe copertine, i colori e i mobili non ci stanno: per avere una copia di tutto usa ⋮ › Salva un backup.\n\nIl file ha dentro anche i nomi delle persone (lettori, proprietari, prestiti), la posizione in casa, i prezzi e le tue note: pensaci prima di darlo ad altri. Per mostrare i tuoi libri a qualcuno c\'è ⋮ › Condividi la biblioteca.'**
  String get exportText;

  /// No description provided for @exportSave.
  ///
  /// In it, this message translates to:
  /// **'Salva l\'elenco'**
  String get exportSave;

  /// No description provided for @exportWhere.
  ///
  /// In it, this message translates to:
  /// **'Dove salvare l\'elenco'**
  String get exportWhere;

  /// No description provided for @exportSaved.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Elenco salvato: 1 volume.} other{Elenco salvato: {count} volumi.}}'**
  String exportSaved(int count);

  /// No description provided for @exportDownloaded.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Elenco scaricato: 1 volume. Lo trovi tra i download del browser.} other{Elenco scaricato: {count} volumi. Lo trovi tra i download del browser.}}'**
  String exportDownloaded(int count);

  /// No description provided for @exportFailed.
  ///
  /// In it, this message translates to:
  /// **'Esportazione non riuscita: {error}'**
  String exportFailed(String error);

  /// No description provided for @exportEmpty.
  ///
  /// In it, this message translates to:
  /// **'Non ci sono ancora volumi da esportare.'**
  String get exportEmpty;

  /// No description provided for @shareTitle.
  ///
  /// In it, this message translates to:
  /// **'Condividi la biblioteca'**
  String get shareTitle;

  /// No description provided for @shareShelves.
  ///
  /// In it, this message translates to:
  /// **'Scaffale'**
  String get shareShelves;

  /// No description provided for @shareCovers.
  ///
  /// In it, this message translates to:
  /// **'Copertine'**
  String get shareCovers;

  /// No description provided for @shareCatalog.
  ///
  /// In it, this message translates to:
  /// **'Catalogo'**
  String get shareCatalog;

  /// No description provided for @shareCatalogHint.
  ///
  /// In it, this message translates to:
  /// **'Dopo questa pagina, i libri con copertina, titolo, autore, editore e anno.'**
  String get shareCatalogHint;

  /// No description provided for @shareWhich.
  ///
  /// In it, this message translates to:
  /// **'Quali libri'**
  String get shareWhich;

  /// No description provided for @shareHome.
  ///
  /// In it, this message translates to:
  /// **'In casa ({count})'**
  String shareHome(int count);

  /// No description provided for @shareRead.
  ///
  /// In it, this message translates to:
  /// **'Letti ({count})'**
  String shareRead(int count);

  /// No description provided for @shareFavourites.
  ///
  /// In it, this message translates to:
  /// **'Preferiti, 4 o 5 stelle ({count})'**
  String shareFavourites(int count);

  /// No description provided for @shareWished.
  ///
  /// In it, this message translates to:
  /// **'Lista desideri ({count})'**
  String shareWished(int count);

  /// No description provided for @shareChosen.
  ///
  /// In it, this message translates to:
  /// **'Scelti da me ({count})'**
  String shareChosen(int count);

  /// No description provided for @shareChoose.
  ///
  /// In it, this message translates to:
  /// **'Li scelgo io…'**
  String get shareChoose;

  /// No description provided for @shareChooseTitle.
  ///
  /// In it, this message translates to:
  /// **'Scegli i libri'**
  String get shareChooseTitle;

  /// No description provided for @shareChooseDone.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =0{Scegli almeno un libro} =1{Usa 1 libro} other{Usa {count} libri}}'**
  String shareChooseDone(int count);

  /// No description provided for @shareNameLabel.
  ///
  /// In it, this message translates to:
  /// **'Titolo'**
  String get shareNameLabel;

  /// No description provided for @shareNameHome.
  ///
  /// In it, this message translates to:
  /// **'La mia biblioteca'**
  String get shareNameHome;

  /// No description provided for @shareNameRead.
  ///
  /// In it, this message translates to:
  /// **'I libri che ho letto'**
  String get shareNameRead;

  /// No description provided for @shareNameFavourites.
  ///
  /// In it, this message translates to:
  /// **'I miei libri preferiti'**
  String get shareNameFavourites;

  /// No description provided for @shareNameWished.
  ///
  /// In it, this message translates to:
  /// **'La mia lista dei desideri'**
  String get shareNameWished;

  /// No description provided for @shareNameChosen.
  ///
  /// In it, this message translates to:
  /// **'I miei libri'**
  String get shareNameChosen;

  /// No description provided for @shareCount.
  ///
  /// In it, this message translates to:
  /// **'Scrivi quanti sono'**
  String get shareCount;

  /// No description provided for @shareOrder.
  ///
  /// In it, this message translates to:
  /// **'In ordine di'**
  String get shareOrder;

  /// No description provided for @shareByAuthor.
  ///
  /// In it, this message translates to:
  /// **'Autore'**
  String get shareByAuthor;

  /// No description provided for @shareByTitle.
  ///
  /// In it, this message translates to:
  /// **'Titolo'**
  String get shareByTitle;

  /// No description provided for @shareByColor.
  ///
  /// In it, this message translates to:
  /// **'Colore'**
  String get shareByColor;

  /// No description provided for @shareShape.
  ///
  /// In it, this message translates to:
  /// **'Formato'**
  String get shareShape;

  /// No description provided for @sharePortrait.
  ///
  /// In it, this message translates to:
  /// **'Verticale'**
  String get sharePortrait;

  /// No description provided for @shareStory.
  ///
  /// In it, this message translates to:
  /// **'Storia, a tutto schermo'**
  String get shareStory;

  /// No description provided for @shareMore.
  ///
  /// In it, this message translates to:
  /// **'Nel catalogo mostra anche'**
  String get shareMore;

  /// No description provided for @shareMoreRating.
  ///
  /// In it, this message translates to:
  /// **'Voto'**
  String get shareMoreRating;

  /// No description provided for @shareMorePlace.
  ///
  /// In it, this message translates to:
  /// **'Posizione in casa'**
  String get shareMorePlace;

  /// No description provided for @shareMoreNotes.
  ///
  /// In it, this message translates to:
  /// **'Note'**
  String get shareMoreNotes;

  /// No description provided for @shareMoreLoans.
  ///
  /// In it, this message translates to:
  /// **'Prestiti'**
  String get shareMoreLoans;

  /// No description provided for @shareMorePrices.
  ///
  /// In it, this message translates to:
  /// **'Prezzi'**
  String get shareMorePrices;

  /// No description provided for @shareMoreOff.
  ///
  /// In it, this message translates to:
  /// **'Restano fuori se non le scegli tu.'**
  String get shareMoreOff;

  /// No description provided for @shareMoreOn.
  ///
  /// In it, this message translates to:
  /// **'Chi riceve il catalogo le vedrà.'**
  String get shareMoreOn;

  /// No description provided for @shareHidden.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Un libro non ci sta. Scegline meno, o usa il catalogo PDF.} other{{count} libri non ci stanno. Scegline meno, o usa il catalogo PDF.}}'**
  String shareHidden(int count);

  /// No description provided for @shareNobody.
  ///
  /// In it, this message translates to:
  /// **'Nessun libro da mostrare: scegline almeno uno.'**
  String get shareNobody;

  /// No description provided for @shareEmpty.
  ///
  /// In it, this message translates to:
  /// **'Non ci sono ancora volumi da condividere.'**
  String get shareEmpty;

  /// No description provided for @sharePrivacy.
  ///
  /// In it, this message translates to:
  /// **'Si crea su questo dispositivo e Katáloga non lo riceve. A chi mandarlo lo decidi tu.'**
  String get sharePrivacy;

  /// No description provided for @shareRights.
  ///
  /// In it, this message translates to:
  /// **'Le copertine sono di editori e autori: usale per parlare dei tuoi libri, non per vendere.'**
  String get shareRights;

  /// No description provided for @shareAction.
  ///
  /// In it, this message translates to:
  /// **'Condividi'**
  String get shareAction;

  /// No description provided for @shareCreate.
  ///
  /// In it, this message translates to:
  /// **'Crea il catalogo'**
  String get shareCreate;

  /// No description provided for @shareCreating.
  ///
  /// In it, this message translates to:
  /// **'Preparo il catalogo: {done} di {total}'**
  String shareCreating(int done, int total);

  /// No description provided for @shareReady.
  ///
  /// In it, this message translates to:
  /// **'Il catalogo è pronto'**
  String get shareReady;

  /// No description provided for @shareReadyText.
  ///
  /// In it, this message translates to:
  /// **'{books}, in un file PDF di {size}.'**
  String shareReadyText(String books, String size);

  /// No description provided for @shareSaved.
  ///
  /// In it, this message translates to:
  /// **'Salvato: {name}'**
  String shareSaved(String name);

  /// No description provided for @shareDownloaded.
  ///
  /// In it, this message translates to:
  /// **'Scaricato: {name}. Lo trovi tra i download del browser.'**
  String shareDownloaded(String name);

  /// No description provided for @shareFailed.
  ///
  /// In it, this message translates to:
  /// **'Non sono riuscito a creare il file: {error}'**
  String shareFailed(String error);

  /// No description provided for @bulkShare.
  ///
  /// In it, this message translates to:
  /// **'Condividi'**
  String get bulkShare;

  /// No description provided for @bulkShareHint.
  ///
  /// In it, this message translates to:
  /// **'Un\'immagine o un catalogo PDF di questi volumi'**
  String get bulkShareHint;

  /// No description provided for @importIntro.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi alla tua biblioteca i libri che hai già in un\'altra app, in un foglio Excel o in un elenco. Prima di salvarli li controlli.'**
  String get importIntro;

  /// No description provided for @importFileTitle.
  ///
  /// In it, this message translates to:
  /// **'Scegli un file'**
  String get importFileTitle;

  /// No description provided for @importFileFormats.
  ///
  /// In it, this message translates to:
  /// **'Le esportazioni di Goodreads, LibraryThing e HandyLib (.csv), gli elenchi Excel (.xlsx) o .csv con almeno la colonna «Titolo», l\'elenco CSV di Katáloga e i backup di alcune altre app (.zip, .sqlite, .json).'**
  String get importFileFormats;

  /// No description provided for @importPasteTitle.
  ///
  /// In it, this message translates to:
  /// **'Incolla un elenco'**
  String get importPasteTitle;

  /// No description provided for @importPasteText.
  ///
  /// In it, this message translates to:
  /// **'Per esempio copiato da un foglio di calcolo o dalla risposta di un assistente AI. La prima riga deve avere i nomi delle colonne.'**
  String get importPasteText;

  /// No description provided for @importPasteHint.
  ///
  /// In it, this message translates to:
  /// **'Incolla qui l\'elenco'**
  String get importPasteHint;

  /// No description provided for @importPhotoTitle.
  ///
  /// In it, this message translates to:
  /// **'Parti da una foto dello scaffale'**
  String get importPhotoTitle;

  /// No description provided for @importPhotoText.
  ///
  /// In it, this message translates to:
  /// **'Un assistente AI a tua scelta legge i dorsi e scrive l\'elenco; tu lo riporti qui.'**
  String get importPhotoText;

  /// No description provided for @importContinue.
  ///
  /// In it, this message translates to:
  /// **'Continua'**
  String get importContinue;

  /// No description provided for @listTitle.
  ///
  /// In it, this message translates to:
  /// **'Controlla l\'elenco'**
  String get listTitle;

  /// No description provided for @listFound.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 libro nell\'elenco} other{{count} libri nell\'elenco}}'**
  String listFound(int count);

  /// No description provided for @listGoodreads.
  ///
  /// In it, this message translates to:
  /// **'Arrivano anche letture, voti, recensioni (nelle note) e scaffali di Goodreads (come tag). Goodreads non dice quali libri hai davvero in casa: i libri letti entrano come «Ce l\'ho». Se di alcuni non hai una copia, dopo puoi cambiare lo stato anche a molti insieme.'**
  String get listGoodreads;

  /// No description provided for @listLibraryThing.
  ///
  /// In it, this message translates to:
  /// **'Arrivano anche letture, voti, tag, acquisti e prestiti. I libri della raccolta «Wishlist» vanno nella lista desideri, quelli in «Read but unowned» entrano come «Letto in prestito».'**
  String get listLibraryThing;

  /// No description provided for @listOwn.
  ///
  /// In it, this message translates to:
  /// **'È un elenco salvato da Katáloga. Qui si aggiungono libri: quelli che ci sono già non cambiano. Per riavere tutto com\'era, con le copertine e i mobili, usa ⋮ › Ripristina da un backup.'**
  String get listOwn;

  /// No description provided for @listOther.
  ///
  /// In it, this message translates to:
  /// **'Ho riconosciuto le colonne dal nome. Controlla che titoli e autori siano al posto giusto.'**
  String get listOther;

  /// No description provided for @listUnknownColumns.
  ///
  /// In it, this message translates to:
  /// **'Colonne che non conosco e che non importo: {names}.'**
  String listUnknownColumns(String names);

  /// No description provided for @listUntitled.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 riga senza titolo è stata saltata.} other{{count} righe senza titolo sono state saltate.}}'**
  String listUntitled(int count);

  /// No description provided for @listWrongIsbns.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 ISBN non è valido} other{{count} ISBN non sono validi}} e non {count, plural, =1{viene importato} other{vengono importati}}: il libro sì.'**
  String listWrongIsbns(int count);

  /// No description provided for @listWanted.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Il libro che su Goodreads è «to-read» (da leggere)} other{I {count} libri che su Goodreads sono «to-read» (da leggere)}}'**
  String listWanted(int count);

  /// No description provided for @listIsbnToCheck.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Usa anche l\'ISBN da verificare} other{Usa anche i {count} ISBN da verificare}}'**
  String listIsbnToCheck(int count);

  /// No description provided for @listIsbnToCheckText.
  ///
  /// In it, this message translates to:
  /// **'L\'elenco stesso dice che non sono sicuri. Se lasci spento, li trovi scritti nelle note del libro.'**
  String get listIsbnToCheckText;

  /// No description provided for @listIsbnNote.
  ///
  /// In it, this message translates to:
  /// **'ISBN da verificare: {isbn}'**
  String listIsbnNote(String isbn);

  /// No description provided for @listPlace.
  ///
  /// In it, this message translates to:
  /// **'Dove metterli'**
  String get listPlace;

  /// No description provided for @listPlaceAsListed.
  ///
  /// In it, this message translates to:
  /// **'Come scritto nell\'elenco'**
  String get listPlaceAsListed;

  /// No description provided for @listAll.
  ///
  /// In it, this message translates to:
  /// **'Tutti'**
  String get listAll;

  /// No description provided for @listAlready.
  ///
  /// In it, this message translates to:
  /// **'Già in biblioteca'**
  String get listAlready;

  /// No description provided for @listTwice.
  ///
  /// In it, this message translates to:
  /// **'Ripetuto nell\'elenco'**
  String get listTwice;

  /// No description provided for @listAdd.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =0{Scegli i libri da aggiungere} =1{Aggiungi 1 libro} other{Aggiungi {count} libri}}'**
  String listAdd(int count);

  /// No description provided for @listAdded.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Aggiunto 1 libro.} other{Aggiunti {count} libri.}}'**
  String listAdded(int count);

  /// Nelle note di un libro importato da HandyLib: il numero di volume, se non c'è una collana a cui aggiungerlo
  ///
  /// In it, this message translates to:
  /// **'Volume {number}'**
  String handylibVolume(String number);

  /// Nelle note di un libro importato da HandyLib
  ///
  /// In it, this message translates to:
  /// **'Letto fino a pagina {page}'**
  String handylibPageRead(int page);

  /// Nelle note di un libro importato da HandyLib
  ///
  /// In it, this message translates to:
  /// **'Iniziato a leggere il {date}'**
  String handylibStarted(DateTime date);

  /// Nelle note di un libro importato da HandyLib, se era tra i preferiti
  ///
  /// In it, this message translates to:
  /// **'Tra i preferiti'**
  String get handylibFavorite;

  /// No description provided for @handylibPrice.
  ///
  /// In it, this message translates to:
  /// **'Prezzo: {price}'**
  String handylibPrice(String price);

  /// No description provided for @handylibEdition.
  ///
  /// In it, this message translates to:
  /// **'Edizione: {edition}'**
  String handylibEdition(String edition);

  /// No description provided for @handylibContributors.
  ///
  /// In it, this message translates to:
  /// **'Collaboratori: {names}'**
  String handylibContributors(String names);

  /// No description provided for @handylibDdc.
  ///
  /// In it, this message translates to:
  /// **'Classificazione Dewey: {code}'**
  String handylibDdc(String code);

  /// No description provided for @handylibBarcode.
  ///
  /// In it, this message translates to:
  /// **'Codice interno: {code}'**
  String handylibBarcode(String code);

  /// Nelle note di un libro preso in prestito importato da HandyLib: il posto che aveva lì
  ///
  /// In it, this message translates to:
  /// **'Posizione in HandyLib: {place}'**
  String handylibPlace(String place);

  /// No description provided for @handylibReturnBy.
  ///
  /// In it, this message translates to:
  /// **'Da restituire entro il {date}'**
  String handylibReturnBy(DateTime date);

  /// Prima frase dell'informativa privacy nell'app (⋮ › Privacy), in evidenza in cima
  ///
  /// In it, this message translates to:
  /// **'Per Katáloga la tua privacy è fondamentale!'**
  String get privacyOpening;

  /// Subito dopo la frase d'apertura dell'informativa privacy: l'impegno del titolare (privacy by design, minimizzazione)
  ///
  /// In it, this message translates to:
  /// **'Il titolare si è impegnato a mettere a disposizione un servizio pensato fin dall\'inizio per proteggere la tua privacy («privacy by design» e «by default») e per trattare solo i dati strettamente necessari (minimizzazione dei dati): non servono account; la tua biblioteca resta sul tuo dispositivo; la ricerca online resta spenta finché non la attivi tu; le ricerche passano dal proxy di Katáloga, necessario per motivi tecnici, che è stato configurato per non conservare il contenuto delle ricerche e per non far vedere il tuo indirizzo IP ai cataloghi; Google Drive si usa solo se lo colleghi tu; e il codice di Katáloga e del proxy è pubblico, così chiunque può controllare come funziona.'**
  String get privacyCommitment;

  /// No description provided for @privacyIntro.
  ///
  /// In it, this message translates to:
  /// **'Katáloga non richiede registrazione né account, non propone pubblicità e non raccoglie statistiche su chi la usa. Il titolare del trattamento (Gianmarco Florio, autore di Katáloga) non conserva i dati di chi la usa, a parte un registro tecnico che Cloudflare tiene per 31 giorni (vedi «Il proxy di Katáloga»), e non li usa per profilare nessuno. Da parte sua ci sono solo due eventuali trattamenti: il transito tecnico delle ricerche per ISBN attraverso il proxy, **soltanto nel caso venissero attivate** (vedi «Il proxy di Katáloga»), e i messaggi che eventualmente gli scrivi. La tua biblioteca resta su questo dispositivo, nei file di backup, negli elenchi CSV, nelle immagini e nei cataloghi PDF che salvi o condividi tu e, se lo colleghi, nel tuo Google Drive. L\'app Android è esclusa dal backup automatico di Android sul tuo account Google.'**
  String get privacyIntro;

  /// No description provided for @privacyIsbnTitle.
  ///
  /// In it, this message translates to:
  /// **'Ricerca per ISBN'**
  String get privacyIsbnTitle;

  /// No description provided for @privacyIsbn.
  ///
  /// In it, this message translates to:
  /// **'La ricerca per ISBN è facoltativa e resta spenta finché non dai il consenso: la prima volta che servirebbe, Katáloga te lo chiede, e puoi accenderla o spegnerla quando vuoi con l\'interruttore in cima a questa pagina. Da spenta, scrivi tu i dati del libro. Da accesa, solo quando cerchi un libro, Katáloga ne cerca i dati (titolo, autori, editore, copertina…) in tre cataloghi pubblici: il catalogo SBN delle biblioteche italiane (ICCU, in Italia), Google Books (Google, Stati Uniti) e Open Library (Internet Archive, Stati Uniti). Nella richiesta mette solo il codice ISBN, mai la tua biblioteca.\nDall\'app Android e dal sito, **tutte le richieste ai cataloghi passano dal proxy**, comprese quelle per le copertine: i cataloghi vedono la richiesta arrivare dal proxy e **non vedono il tuo indirizzo IP** né altri dati che permettano di identificarti. Ognuno tratta le richieste secondo la propria informativa. Se il proxy non risponde, l\'app non chiede mai direttamente ai cataloghi.\nKatáloga non è rivolta ai minori di 14 anni, e chi ha meno di 14 anni non può dare da solo il consenso alla ricerca online.'**
  String get privacyIsbn;

  /// No description provided for @privacyBridgeTitle.
  ///
  /// In it, this message translates to:
  /// **'Il proxy di Katáloga'**
  String get privacyBridgeTitle;

  /// No description provided for @privacyBridge.
  ///
  /// In it, this message translates to:
  /// **'Il proxy è un piccolo servizio su Cloudflare gestito dal titolare, e si usa **a ogni ricerca tramite ISBN, e solo per quella**. Gli arrivano solo la ricerca (l\'ISBN o dati che ne derivano, come l\'indirizzo della copertina), il tuo indirizzo IP e pochi dati tecnici della richiesta (per esempio la versione dell\'app o del browser). I dati **non vengono salvati** dal proxy e non sono usati per altri scopi. Cloudflare però tiene in automatico un registro tecnico di ogni richiesta (data e ora, indirizzo IP, paese, catalogo interrogato e alcuni dati tecnici della connessione), ma **non il libro cercato**: secondo Cloudflare si cancella da solo dopo 31 giorni e non si può disattivare. Il titolare lo consulta solo per problemi tecnici o abusi del proxy.\nBase giuridica: per la ricerca, il tuo consenso (art. 6.1.a GDPR), che puoi revocare in ogni momento spegnendo l\'interruttore in cima a questa pagina, senza effetto sulle ricerche fatte prima; per la sicurezza del proxy, compreso il registro tecnico, il legittimo interesse del titolare (art. 6.1.f), a cui puoi opporti (art. 21): poiché fa parte del funzionamento del proxy, in pratica opporsi vuol dire lasciare spenta la ricerca online e compilare a mano. La tua scelta è salvata solo sul tuo dispositivo, con data e ora, e puoi cambiarla quando vuoi in ⋮ › Privacy.\nCloudflare tratta i dati per conto del titolare, come responsabile del trattamento, e per la sicurezza della propria rete come titolare autonomo (cloudflare.com/privacypolicy), anche fuori dall\'Unione europea. Il codice del proxy è pubblico: github.com/giaflogit/kataloga/tree/main/tools/catalog-bridge'**
  String get privacyBridge;

  /// No description provided for @privacyDrive.
  ///
  /// In it, this message translates to:
  /// **'Se colleghi Google Drive, la biblioteca viene copiata nel tuo Drive, in una cartella «Katáloga», e Katáloga può vedere solo i file che crea lei. I dati vanno direttamente dal dispositivo al tuo Drive e li tratta Google, secondo la sua informativa (policies.google.com/privacy): il titolare non li riceve né li vede. Puoi scollegare il Drive quando vuoi. Sul sito, lo script di accesso di Google si scarica solo se apri la pagina della sincronizzazione o se la sincronizzazione è attiva.'**
  String get privacyDrive;

  /// No description provided for @privacySiteTitle.
  ///
  /// In it, this message translates to:
  /// **'Sito, browser e fotocamera'**
  String get privacySiteTitle;

  /// No description provided for @privacySite.
  ///
  /// In it, this message translates to:
  /// **'Il sito e i file dell\'app sono ospitati da GitHub, che vede l\'indirizzo IP di chi li apre e lo registra per la sicurezza del proprio servizio, come titolare autonomo. Aprendo il sito, il browser contatta solo GitHub.\nSul sito, Katáloga usa la memoria del browser solo per funzionare (la biblioteca, le impostazioni e l\'accesso al Drive): è strettamente necessaria, e per questo non serve un consenso. Non usa cookie propri né strumenti di tracciamento; gli unici cookie possono essere quelli dell\'accesso a Google, se usi la sincronizzazione.\nLa fotocamera serve solo a leggere il codice a barre, direttamente sul dispositivo: le immagini non vengono salvate né inviate a nessuno.'**
  String get privacySite;

  /// No description provided for @privacyEmailTitle.
  ///
  /// In it, this message translates to:
  /// **'Se scrivi al titolare'**
  String get privacyEmailTitle;

  /// No description provided for @privacyEmail.
  ///
  /// In it, this message translates to:
  /// **'Il tuo indirizzo email e il messaggio servono solo a risponderti e, se mandi un suggerimento o una segnalazione, a migliorare Katáloga; indicare il nome è facoltativo. Base giuridica: per le richieste sui tuoi diritti, l\'obbligo di legge di rispondere (art. 6.1.c GDPR); per le altre domande, i suggerimenti e le segnalazioni, il legittimo interesse a rispondere e a migliorare Katáloga (art. 6.1.f). I messaggi restano nella casella Gmail del titolare (Google li tratta come fornitore del servizio di posta) e vengono cancellati entro 2 anni dalla chiusura della richiesta, per poter dimostrare di aver risposto in caso di contestazioni.'**
  String get privacyEmail;

  /// No description provided for @privacyRightsTitle.
  ///
  /// In it, this message translates to:
  /// **'I tuoi diritti'**
  String get privacyRightsTitle;

  /// No description provided for @privacyRights.
  ///
  /// In it, this message translates to:
  /// **'La tua biblioteca la gestisci tu: puoi consultarla, modificarla, esportarla o cancellarla quando vuoi dall\'app. Il titolare non la riceve, quindi non può farlo al posto tuo. Per esercitare i diritti previsti dal GDPR (accesso, rettifica, cancellazione, limitazione, portabilità e opposizione: articoli 15-21) o per domande sulla privacy, scrivi a giaflogit@gmail.com: il titolare risponde entro un mese (prorogabile nei casi previsti dalla legge). Poiché non conserva dati che ti identificano, potrebbe non riuscire a riconoscerti tra chi ha fatto una ricerca: in quel caso i diritti degli articoli 15-20 si applicano solo se gli dai informazioni che permettano di identificarti, per esempio il tuo indirizzo IP e il giorno della ricerca (art. 11). Puoi anche proporre reclamo al Garante per la protezione dei dati personali (garanteprivacy.it) o all\'autorità di controllo del paese in cui vivi.\nInformativa completa, con la data dell\'ultimo aggiornamento e tutte le versioni precedenti: github.com/giaflogit/kataloga/blob/main/PRIVACY.md'**
  String get privacyRights;

  /// No description provided for @notFound.
  ///
  /// In it, this message translates to:
  /// **'Non trovato'**
  String get notFound;

  /// No description provided for @fieldIssue.
  ///
  /// In it, this message translates to:
  /// **'Numero'**
  String get fieldIssue;

  /// No description provided for @fieldPublisher.
  ///
  /// In it, this message translates to:
  /// **'Editore'**
  String get fieldPublisher;

  /// No description provided for @fieldIssueDateShort.
  ///
  /// In it, this message translates to:
  /// **'Uscita'**
  String get fieldIssueDateShort;

  /// No description provided for @fieldPublishedShort.
  ///
  /// In it, this message translates to:
  /// **'Pubblicazione'**
  String get fieldPublishedShort;

  /// No description provided for @fieldPages.
  ///
  /// In it, this message translates to:
  /// **'Pagine'**
  String get fieldPages;

  /// No description provided for @fieldLanguage.
  ///
  /// In it, this message translates to:
  /// **'Lingua'**
  String get fieldLanguage;

  /// No description provided for @fieldFormat.
  ///
  /// In it, this message translates to:
  /// **'Formato'**
  String get fieldFormat;

  /// No description provided for @fieldSeries.
  ///
  /// In it, this message translates to:
  /// **'Collana o serie'**
  String get fieldSeries;

  /// No description provided for @fieldGenre.
  ///
  /// In it, this message translates to:
  /// **'Genere'**
  String get fieldGenre;

  /// No description provided for @fieldReadOn.
  ///
  /// In it, this message translates to:
  /// **'Letto il'**
  String get fieldReadOn;

  /// No description provided for @fieldAddedOn.
  ///
  /// In it, this message translates to:
  /// **'Aggiunto il'**
  String get fieldAddedOn;

  /// No description provided for @fieldDescription.
  ///
  /// In it, this message translates to:
  /// **'Descrizione'**
  String get fieldDescription;

  /// No description provided for @fieldNotes.
  ///
  /// In it, this message translates to:
  /// **'Note'**
  String get fieldNotes;

  /// No description provided for @deleteItemTitle.
  ///
  /// In it, this message translates to:
  /// **'Eliminare?'**
  String get deleteItemTitle;

  /// No description provided for @deleteItemText.
  ///
  /// In it, this message translates to:
  /// **'\"{title}\" verrà tolto dalla biblioteca.'**
  String deleteItemText(String title);

  /// No description provided for @placeSet.
  ///
  /// In it, this message translates to:
  /// **'Indica'**
  String get placeSet;

  /// No description provided for @placeMove.
  ///
  /// In it, this message translates to:
  /// **'Sposta'**
  String get placeMove;

  /// No description provided for @noLocationYet.
  ///
  /// In it, this message translates to:
  /// **'Posizione non ancora indicata.'**
  String get noLocationYet;

  /// No description provided for @ratingOf.
  ///
  /// In it, this message translates to:
  /// **'{n} su 5'**
  String ratingOf(int n);

  /// No description provided for @removeTag.
  ///
  /// In it, this message translates to:
  /// **'Togli \"{tag}\"'**
  String removeTag(String tag);

  /// No description provided for @addTag.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi un tag'**
  String get addTag;

  /// No description provided for @addTagHelper.
  ///
  /// In it, this message translates to:
  /// **'Es. \"da regalare\", \"cucina\", \"autografato\". Invio per confermare'**
  String get addTagHelper;

  /// No description provided for @newMagazine.
  ///
  /// In it, this message translates to:
  /// **'Nuova rivista'**
  String get newMagazine;

  /// No description provided for @newBook.
  ///
  /// In it, this message translates to:
  /// **'Nuovo libro'**
  String get newBook;

  /// No description provided for @editMagazine.
  ///
  /// In it, this message translates to:
  /// **'Modifica rivista'**
  String get editMagazine;

  /// No description provided for @editBook.
  ///
  /// In it, this message translates to:
  /// **'Modifica libro'**
  String get editBook;

  /// No description provided for @fieldMagazineTitle.
  ///
  /// In it, this message translates to:
  /// **'Testata'**
  String get fieldMagazineTitle;

  /// No description provided for @fieldIssueNumber.
  ///
  /// In it, this message translates to:
  /// **'Numero'**
  String get fieldIssueNumber;

  /// No description provided for @fieldIssueDate.
  ///
  /// In it, this message translates to:
  /// **'Data di uscita'**
  String get fieldIssueDate;

  /// No description provided for @fieldCoverTitle.
  ///
  /// In it, this message translates to:
  /// **'Titolo di copertina o tema'**
  String get fieldCoverTitle;

  /// No description provided for @isbnHelper.
  ///
  /// In it, this message translates to:
  /// **'Scrivilo o leggi il codice a barre: i dati li cerco io nei cataloghi online'**
  String get isbnHelper;

  /// No description provided for @isbnHelperOff.
  ///
  /// In it, this message translates to:
  /// **'Scrivilo o leggi il codice a barre (la ricerca online è spenta)'**
  String get isbnHelperOff;

  /// No description provided for @searchCatalogsTooltip.
  ///
  /// In it, this message translates to:
  /// **'Cerca nei cataloghi online e compila i campi vuoti'**
  String get searchCatalogsTooltip;

  /// No description provided for @fieldTitle.
  ///
  /// In it, this message translates to:
  /// **'Titolo'**
  String get fieldTitle;

  /// No description provided for @fieldSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Sottotitolo'**
  String get fieldSubtitle;

  /// No description provided for @fieldAuthors.
  ///
  /// In it, this message translates to:
  /// **'Autori'**
  String get fieldAuthors;

  /// No description provided for @authorsHelper.
  ///
  /// In it, this message translates to:
  /// **'Più autori separati da virgola'**
  String get authorsHelper;

  /// No description provided for @fieldYear.
  ///
  /// In it, this message translates to:
  /// **'Anno di pubblicazione'**
  String get fieldYear;

  /// No description provided for @placeNotSet.
  ///
  /// In it, this message translates to:
  /// **'Non indicato'**
  String get placeNotSet;

  /// No description provided for @placeNotSetHint.
  ///
  /// In it, this message translates to:
  /// **'Scegli la stanza, il mobile e il ripiano, o creali qui'**
  String get placeNotSetHint;

  /// No description provided for @fieldPosition.
  ///
  /// In it, this message translates to:
  /// **'Posto sul ripiano'**
  String get fieldPosition;

  /// No description provided for @positionHelper.
  ///
  /// In it, this message translates to:
  /// **'Contando da sinistra; se lo lasci vuoto va in fondo'**
  String get positionHelper;

  /// No description provided for @fieldLentTo.
  ///
  /// In it, this message translates to:
  /// **'Prestato a'**
  String get fieldLentTo;

  /// No description provided for @fieldLoanDue.
  ///
  /// In it, this message translates to:
  /// **'Da restituire entro'**
  String get fieldLoanDue;

  /// No description provided for @loanDueNeedsName.
  ///
  /// In it, this message translates to:
  /// **'Scrivi a chi l\'hai prestato, o togli la data.'**
  String get loanDueNeedsName;

  /// No description provided for @loanUntil.
  ///
  /// In it, this message translates to:
  /// **'{who} · entro il {date}'**
  String loanUntil(String who, String date);

  /// No description provided for @loanLate.
  ///
  /// In it, this message translates to:
  /// **'{who} · in ritardo ({date})'**
  String loanLate(String who, String date);

  /// No description provided for @loanDueOn.
  ///
  /// In it, this message translates to:
  /// **'Da restituire entro il {date}'**
  String loanDueOn(String date);

  /// No description provided for @loanLateDays.
  ///
  /// In it, this message translates to:
  /// **'{days, plural, =1{Doveva tornare ieri} other{In ritardo di {days} giorni}}'**
  String loanLateDays(int days);

  /// No description provided for @loanDueDays.
  ///
  /// In it, this message translates to:
  /// **'{days, plural, =0{Da restituire oggi} =1{Da restituire entro domani} other{Mancano {days} giorni}}'**
  String loanDueDays(int days);

  /// No description provided for @loanNoDue.
  ///
  /// In it, this message translates to:
  /// **'Senza una data di restituzione: la puoi aggiungere con «Modifica».'**
  String get loanNoDue;

  /// No description provided for @loanReturned.
  ///
  /// In it, this message translates to:
  /// **'Restituito'**
  String get loanReturned;

  /// No description provided for @loanReturnedDone.
  ///
  /// In it, this message translates to:
  /// **'\"{title}\" non è più in prestito.'**
  String loanReturnedDone(String title);

  /// No description provided for @overdueLoans.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Un libro prestato doveva già essere tornato.} other{{count} libri prestati dovevano già essere tornati.}}'**
  String overdueLoans(int count);

  /// No description provided for @overdueShow.
  ///
  /// In it, this message translates to:
  /// **'Mostra'**
  String get overdueShow;

  /// No description provided for @filterOverdue.
  ///
  /// In it, this message translates to:
  /// **'In ritardo'**
  String get filterOverdue;

  /// No description provided for @changeCover.
  ///
  /// In it, this message translates to:
  /// **'Cambia copertina'**
  String get changeCover;

  /// No description provided for @addCover.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi copertina'**
  String get addCover;

  /// No description provided for @deleteCover.
  ///
  /// In it, this message translates to:
  /// **'Elimina copertina'**
  String get deleteCover;

  /// No description provided for @restoreCover.
  ///
  /// In it, this message translates to:
  /// **'Rimetti la copertina'**
  String get restoreCover;

  /// No description provided for @coverDeletedOnSave.
  ///
  /// In it, this message translates to:
  /// **'La copertina viene eliminata quando salvi. Puoi aggiungerne un\'altra quando vuoi.'**
  String get coverDeletedOnSave;

  /// No description provided for @purchaseSection.
  ///
  /// In it, this message translates to:
  /// **'Acquisto'**
  String get purchaseSection;

  /// No description provided for @fieldPurchasePrice.
  ///
  /// In it, this message translates to:
  /// **'Prezzo di acquisto'**
  String get fieldPurchasePrice;

  /// No description provided for @fieldPurchaseDate.
  ///
  /// In it, this message translates to:
  /// **'Data di acquisto'**
  String get fieldPurchaseDate;

  /// No description provided for @fieldPurchaseStore.
  ///
  /// In it, this message translates to:
  /// **'Negozio'**
  String get fieldPurchaseStore;

  /// No description provided for @purchaseStoreHelper.
  ///
  /// In it, this message translates to:
  /// **'Dove l\'hai comprato, anche online'**
  String get purchaseStoreHelper;

  /// No description provided for @invalidPrice.
  ///
  /// In it, this message translates to:
  /// **'Scrivi un importo, per esempio 12,50'**
  String get invalidPrice;

  /// No description provided for @currency.
  ///
  /// In it, this message translates to:
  /// **'Valuta'**
  String get currency;

  /// No description provided for @isbnIsMagazine.
  ///
  /// In it, this message translates to:
  /// **'È il codice di una rivista: scegli «Rivista» qui sopra'**
  String get isbnIsMagazine;

  /// No description provided for @isbnInvalidDigits.
  ///
  /// In it, this message translates to:
  /// **'Codice non valido: controlla le cifre'**
  String get isbnInvalidDigits;

  /// No description provided for @isbnInvalid.
  ///
  /// In it, this message translates to:
  /// **'Il codice ISBN non è valido: controlla le cifre (sono 13, o 10 nei libri più vecchi).'**
  String get isbnInvalid;

  /// No description provided for @catalogsNothingToAdd.
  ///
  /// In it, this message translates to:
  /// **'Nei cataloghi non c\'è niente da aggiungere'**
  String get catalogsNothingToAdd;

  /// No description provided for @filledFields.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Compilato 1 campo vuoto} other{Compilati {count} campi vuoti}}: controlla e salva'**
  String filledFields(int count);

  /// No description provided for @notAnImage.
  ///
  /// In it, this message translates to:
  /// **'Questo file non sembra un\'immagine'**
  String get notAnImage;

  /// No description provided for @alreadyHaveBook.
  ///
  /// In it, this message translates to:
  /// **'Hai già questo libro: «{title}».'**
  String alreadyHaveBook(String title);

  /// No description provided for @alreadyHaveCopies.
  ///
  /// In it, this message translates to:
  /// **'Hai già {count} copie di questo libro.'**
  String alreadyHaveCopies(int count);

  /// No description provided for @searchingCatalogs.
  ///
  /// In it, this message translates to:
  /// **'Cerco nei cataloghi online…'**
  String get searchingCatalogs;

  /// No description provided for @dataFoundIn.
  ///
  /// In it, this message translates to:
  /// **'Dati trovati su {sources}. Controllali e premi Salva.'**
  String dataFoundIn(String sources);

  /// No description provided for @catalogsOffline.
  ///
  /// In it, this message translates to:
  /// **'Non riesco a raggiungere i cataloghi online: sei senza connessione? Puoi riprovare o compilare a mano.'**
  String get catalogsOffline;

  /// No description provided for @isbnNotFound.
  ///
  /// In it, this message translates to:
  /// **'Questo ISBN non è nei cataloghi online: compila tu i campi.'**
  String get isbnNotFound;

  /// No description provided for @isbnNotFoundSomeOffline.
  ///
  /// In it, this message translates to:
  /// **'Non l\'ho trovato negli altri cataloghi. {count, plural, =1{Non ha risposto} other{Non hanno risposto}}: {catalogs}. Puoi riprovare o compilare tu i campi.'**
  String isbnNotFoundSomeOffline(int count, String catalogs);

  /// No description provided for @catalogSbn.
  ///
  /// In it, this message translates to:
  /// **'catalogo SBN delle biblioteche italiane'**
  String get catalogSbn;

  /// No description provided for @sbnOnlyInApp.
  ///
  /// In it, this message translates to:
  /// **'Dal sito non posso consultare il catalogo SBN delle biblioteche italiane: l\'app Android cerca anche lì.'**
  String get sbnOnlyInApp;

  /// No description provided for @scanHintBook.
  ///
  /// In it, this message translates to:
  /// **'Inquadra il codice a barre del libro'**
  String get scanHintBook;

  /// No description provided for @scanHintMagazine.
  ///
  /// In it, this message translates to:
  /// **'Inquadra il codice a barre della rivista'**
  String get scanHintMagazine;

  /// No description provided for @scanMagazineCodeTitle.
  ///
  /// In it, this message translates to:
  /// **'È il codice di una rivista'**
  String get scanMagazineCodeTitle;

  /// No description provided for @scanMagazineCodeText.
  ///
  /// In it, this message translates to:
  /// **'Per un libro serve il codice ISBN, che comincia con 978 o 979.'**
  String get scanMagazineCodeText;

  /// No description provided for @scanBookCodeTitle.
  ///
  /// In it, this message translates to:
  /// **'È il codice di un libro'**
  String get scanBookCodeTitle;

  /// No description provided for @scanBookCodeText.
  ///
  /// In it, this message translates to:
  /// **'Per una rivista serve il codice che comincia con 977.'**
  String get scanBookCodeText;

  /// No description provided for @scanNotIsbnTitle.
  ///
  /// In it, this message translates to:
  /// **'Non è un codice ISBN'**
  String get scanNotIsbnTitle;

  /// No description provided for @scanNotIsbnText.
  ///
  /// In it, this message translates to:
  /// **'Cerca il codice a barre con scritto ISBN sopra, di solito sul retro.'**
  String get scanNotIsbnText;

  /// Il primo livello dei luoghi, sopra le stanze
  ///
  /// In it, this message translates to:
  /// **'Casa'**
  String get home;

  /// No description provided for @tapShelfWhere.
  ///
  /// In it, this message translates to:
  /// **'Tocca il ripiano dove si trova.'**
  String get tapShelfWhere;

  /// No description provided for @putIn.
  ///
  /// In it, this message translates to:
  /// **'Metti in \"{name}\"'**
  String putIn(String name);

  /// level: room, furniture, shelf o other
  ///
  /// In it, this message translates to:
  /// **'{level, select, room{Nuova stanza} furniture{Nuovo mobile} shelf{Nuovo ripiano} other{Nuovo luogo}}'**
  String newPlaceLevel(String level);

  /// No description provided for @addPlaceLevel.
  ///
  /// In it, this message translates to:
  /// **'{level, select, room{Aggiungi stanza} furniture{Aggiungi mobile} shelf{Aggiungi ripiano} other{Aggiungi luogo}}'**
  String addPlaceLevel(String level);

  /// No description provided for @placeNameHint.
  ///
  /// In it, this message translates to:
  /// **'{level, select, room{Es. Soggiorno} furniture{Es. Libreria grande} shelf{Es. Ripiano 3} other{Es. Scatola blu}}'**
  String placeNameHint(String level);

  /// No description provided for @newFurnitureHint.
  ///
  /// In it, this message translates to:
  /// **'Per esempio una libreria, con le sue misure'**
  String get newFurnitureHint;

  /// No description provided for @noPosition.
  ///
  /// In it, this message translates to:
  /// **'Nessuna posizione'**
  String get noPosition;

  /// No description provided for @enterName.
  ///
  /// In it, this message translates to:
  /// **'Scrivi un nome'**
  String get enterName;

  /// No description provided for @kindBookcase.
  ///
  /// In it, this message translates to:
  /// **'Libreria'**
  String get kindBookcase;

  /// No description provided for @kindWall.
  ///
  /// In it, this message translates to:
  /// **'Mensole'**
  String get kindWall;

  /// No description provided for @kindOther.
  ///
  /// In it, this message translates to:
  /// **'Altro'**
  String get kindOther;

  /// No description provided for @columns.
  ///
  /// In it, this message translates to:
  /// **'Colonne'**
  String get columns;

  /// No description provided for @shelvesCountField.
  ///
  /// In it, this message translates to:
  /// **'Ripiani'**
  String get shelvesCountField;

  /// No description provided for @wallShelvesCountField.
  ///
  /// In it, this message translates to:
  /// **'Mensole'**
  String get wallShelvesCountField;

  /// No description provided for @width.
  ///
  /// In it, this message translates to:
  /// **'Larghezza'**
  String get width;

  /// No description provided for @height.
  ///
  /// In it, this message translates to:
  /// **'Altezza'**
  String get height;

  /// No description provided for @bookcaseRoughHelp.
  ///
  /// In it, this message translates to:
  /// **'Misure di massima del mobile. Subito dopo potrai dare a ogni ripiano la sua larghezza, altezza e posizione, e aggiungere un lato ad angolo.'**
  String get bookcaseRoughHelp;

  /// No description provided for @wallRoughHelp.
  ///
  /// In it, this message translates to:
  /// **'Mensole appese a una parete, senza un mobile intorno. Subito dopo potrai dare a ognuna la sua larghezza e la sua posizione.'**
  String get wallRoughHelp;

  /// No description provided for @plainPlaceHelp.
  ///
  /// In it, this message translates to:
  /// **'Un mobile, una scatola o un altro luogo, senza disegno.'**
  String get plainPlaceHelp;

  /// No description provided for @deletePlaceTitle.
  ///
  /// In it, this message translates to:
  /// **'Eliminare \"{name}\"?'**
  String deletePlaceTitle(String name);

  /// No description provided for @deletePlaceChildren.
  ///
  /// In it, this message translates to:
  /// **'Verranno eliminati anche i luoghi che contiene.'**
  String get deletePlaceChildren;

  /// No description provided for @deletePlaceItemsNoPlace.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Il volume che si trova qui resterà senza posizione.} other{I {count} volumi che si trovano qui resteranno senza posizione.}}'**
  String deletePlaceItemsNoPlace(int count);

  /// No description provided for @deletePlaceItemsMove.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Il volume che si trova qui passerà in \"{parent}\".} other{I {count} volumi che si trovano qui passeranno in \"{parent}\".}}'**
  String deletePlaceItemsMove(int count, String parent);

  /// No description provided for @bookcaseMeasures.
  ///
  /// In it, this message translates to:
  /// **'Misure della libreria'**
  String get bookcaseMeasures;

  /// No description provided for @describeHomeTitle.
  ///
  /// In it, this message translates to:
  /// **'Descrivi la tua casa'**
  String get describeHomeTitle;

  /// No description provided for @describeHomeText.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi le stanze, poi in ogni stanza i mobili e in ogni mobile i ripiani. Così di ogni libro saprai esattamente dove si trova.'**
  String get describeHomeText;

  /// No description provided for @tapShelfCloseUp.
  ///
  /// In it, this message translates to:
  /// **'Tocca un ripiano per vederlo da vicino.'**
  String get tapShelfCloseUp;

  /// No description provided for @shelfMeasuresButton.
  ///
  /// In it, this message translates to:
  /// **'Misure e posizione dei ripiani'**
  String get shelfMeasuresButton;

  /// No description provided for @shelfMeasures.
  ///
  /// In it, this message translates to:
  /// **'{name}: larghezza {width} cm, altezza libera {height} cm'**
  String shelfMeasures(String name, String width, String height);

  /// No description provided for @shelfMeasuresWidth.
  ///
  /// In it, this message translates to:
  /// **'{name}: larghezza {width} cm'**
  String shelfMeasuresWidth(String name, String width);

  /// No description provided for @leftToRight.
  ///
  /// In it, this message translates to:
  /// **'Da sinistra a destra'**
  String get leftToRight;

  /// No description provided for @reorderHelp.
  ///
  /// In it, this message translates to:
  /// **'Per cambiare l\'ordine trascina un libro dove vuoi: col dito tienilo premuto un attimo, col mouse prendilo e spostalo.'**
  String get reorderHelp;

  /// No description provided for @reorderHandleHelp.
  ///
  /// In it, this message translates to:
  /// **'Trascina un libro dai puntini a destra per cambiargli posto'**
  String get reorderHandleHelp;

  /// No description provided for @dragToMove.
  ///
  /// In it, this message translates to:
  /// **'Trascina per cambiare posto'**
  String get dragToMove;

  /// Per chi usa la lettura dello schermo, sul dorso di un libro
  ///
  /// In it, this message translates to:
  /// **'Tieni premuto e trascina per spostarlo'**
  String get dragSpineHint;

  /// No description provided for @positionNotSet.
  ///
  /// In it, this message translates to:
  /// **'Posto non indicato'**
  String get positionNotSet;

  /// No description provided for @placesInside.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 luogo dentro} other{{count} luoghi dentro}}'**
  String placesInside(int count);

  /// No description provided for @shelvesSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Stanze, mobili e ripiani della tua casa'**
  String get shelvesSubtitle;

  /// No description provided for @shelvesViewList.
  ///
  /// In it, this message translates to:
  /// **'Elenco'**
  String get shelvesViewList;

  /// No description provided for @shelvesViewHouse.
  ///
  /// In it, this message translates to:
  /// **'Tutta la casa'**
  String get shelvesViewHouse;

  /// No description provided for @shelvesViewRoom.
  ///
  /// In it, this message translates to:
  /// **'Tutta la stanza'**
  String get shelvesViewRoom;

  /// No description provided for @shelvesViewHelp.
  ///
  /// In it, this message translates to:
  /// **'Tutti i mobili disegnati alla stessa scala. Tocca un ripiano o un cassetto per vederlo da vicino, o il nome di un mobile per aprirlo.'**
  String get shelvesViewHelp;

  /// No description provided for @notDrawn.
  ///
  /// In it, this message translates to:
  /// **'Non disegnato'**
  String get notDrawn;

  /// No description provided for @emptyShelf.
  ///
  /// In it, this message translates to:
  /// **'Ancora vuoto'**
  String get emptyShelf;

  /// No description provided for @shelvesCount.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 ripiano} other{{count} ripiani}}'**
  String shelvesCount(int count);

  /// No description provided for @cornerSides.
  ///
  /// In it, this message translates to:
  /// **'{count} lati ad angolo'**
  String cornerSides(int count);

  /// No description provided for @sidesOpenNote.
  ///
  /// In it, this message translates to:
  /// **'lati affiancati come se l\'angolo fosse aperto'**
  String get sidesOpenNote;

  /// No description provided for @viewSidesOpen.
  ///
  /// In it, this message translates to:
  /// **'Vedi i lati aperti, uno accanto all\'altro'**
  String get viewSidesOpen;

  /// No description provided for @viewCorner.
  ///
  /// In it, this message translates to:
  /// **'Vedi l\'angolo com\'è'**
  String get viewCorner;

  /// No description provided for @shelfFull.
  ///
  /// In it, this message translates to:
  /// **'pieno al {percent} per cento'**
  String shelfFull(int percent);

  /// No description provided for @removeShelvesTitle.
  ///
  /// In it, this message translates to:
  /// **'Togliere dei ripiani?'**
  String get removeShelvesTitle;

  /// No description provided for @removeShelvesText.
  ///
  /// In it, this message translates to:
  /// **'Sui ripiani che hai tolto ci sono {items}: resteranno nel mobile, ma senza un ripiano preciso.'**
  String removeShelvesText(String items);

  /// No description provided for @continueAction.
  ///
  /// In it, this message translates to:
  /// **'Continua'**
  String get continueAction;

  /// No description provided for @freeHeight.
  ///
  /// In it, this message translates to:
  /// **'Altezza libera'**
  String get freeHeight;

  /// No description provided for @freeHeightAuto.
  ///
  /// In it, this message translates to:
  /// **'Facoltativa · ora {value}'**
  String freeHeightAuto(String value);

  /// No description provided for @freeHeightHelp.
  ///
  /// In it, this message translates to:
  /// **'Spazio sopra i libri'**
  String get freeHeightHelp;

  /// No description provided for @freeHeightError.
  ///
  /// In it, this message translates to:
  /// **'Da 5 a 300, o vuota'**
  String get freeHeightError;

  /// No description provided for @wallShelfName.
  ///
  /// In it, this message translates to:
  /// **'Mensola {index}'**
  String wallShelfName(String index);

  /// No description provided for @removeShelf.
  ///
  /// In it, this message translates to:
  /// **'Togli il ripiano {index}'**
  String removeShelf(String index);

  /// No description provided for @removeWallShelf.
  ///
  /// In it, this message translates to:
  /// **'Togli la mensola {index}'**
  String removeWallShelf(String index);

  /// No description provided for @fromLeftField.
  ///
  /// In it, this message translates to:
  /// **'Da sinistra'**
  String get fromLeftField;

  /// No description provided for @fromRightField.
  ///
  /// In it, this message translates to:
  /// **'Da destra'**
  String get fromRightField;

  /// No description provided for @fromFloorField.
  ///
  /// In it, this message translates to:
  /// **'Da terra'**
  String get fromFloorField;

  /// No description provided for @sideName.
  ///
  /// In it, this message translates to:
  /// **'Lato {index}'**
  String sideName(String index);

  /// No description provided for @overallMeasures.
  ///
  /// In it, this message translates to:
  /// **'Misure generali'**
  String get overallMeasures;

  /// No description provided for @removeSide.
  ///
  /// In it, this message translates to:
  /// **'Togli il lato {index}'**
  String removeSide(String index);

  /// No description provided for @kindWallLong.
  ///
  /// In it, this message translates to:
  /// **'Mensole a parete'**
  String get kindWallLong;

  /// No description provided for @bookcaseWidth.
  ///
  /// In it, this message translates to:
  /// **'Larghezza mobile'**
  String get bookcaseWidth;

  /// No description provided for @wallWidth.
  ///
  /// In it, this message translates to:
  /// **'Larghezza parete'**
  String get wallWidth;

  /// No description provided for @bookcaseHeight.
  ///
  /// In it, this message translates to:
  /// **'Altezza mobile'**
  String get bookcaseHeight;

  /// No description provided for @wallHeight.
  ///
  /// In it, this message translates to:
  /// **'Altezza parete'**
  String get wallHeight;

  /// No description provided for @addShelf.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi un ripiano'**
  String get addShelf;

  /// No description provided for @addWallShelf.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi una mensola'**
  String get addWallShelf;

  /// No description provided for @measuresOf.
  ///
  /// In it, this message translates to:
  /// **'Misure di \"{name}\"'**
  String measuresOf(String name);

  /// No description provided for @bookcaseEditorHelp.
  ///
  /// In it, this message translates to:
  /// **'Ogni ripiano ha le sue misure, in centimetri: la larghezza, l\'altezza libera sopra il piano e la posizione (da sinistra o da destra, e da terra). Il ripiano su cui stai scrivendo è evidenziato nel disegno.'**
  String get bookcaseEditorHelp;

  /// No description provided for @addCornerSide.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi un lato ad angolo'**
  String get addCornerSide;

  /// No description provided for @cornerHelp.
  ///
  /// In it, this message translates to:
  /// **'Per una libreria o delle mensole ad angolo: ogni lato ha le sue misure e i suoi ripiani, e nel disegno i lati compaiono uno accanto all\'altro.'**
  String get cornerHelp;

  /// No description provided for @todayAt.
  ///
  /// In it, this message translates to:
  /// **'oggi alle {time}'**
  String todayAt(String time);

  /// No description provided for @yesterdayAt.
  ///
  /// In it, this message translates to:
  /// **'ieri alle {time}'**
  String yesterdayAt(String time);

  /// No description provided for @dateAt.
  ///
  /// In it, this message translates to:
  /// **'il {date} alle {time}'**
  String dateAt(String date, String time);

  /// No description provided for @syncing.
  ///
  /// In it, this message translates to:
  /// **'Sincronizzazione in corso…'**
  String get syncing;

  /// No description provided for @syncTapToSync.
  ///
  /// In it, this message translates to:
  /// **'Tocca per sincronizzare con Google Drive'**
  String get syncTapToSync;

  /// No description provided for @syncOfflineStatus.
  ///
  /// In it, this message translates to:
  /// **'Senza connessione: sincronizzo appena torna'**
  String get syncOfflineStatus;

  /// No description provided for @syncFailed.
  ///
  /// In it, this message translates to:
  /// **'Sincronizzazione non riuscita'**
  String get syncFailed;

  /// No description provided for @syncPending.
  ///
  /// In it, this message translates to:
  /// **'Modifiche da sincronizzare'**
  String get syncPending;

  /// No description provided for @syncDone.
  ///
  /// In it, this message translates to:
  /// **'Sincronizzata con Google Drive'**
  String get syncDone;

  /// No description provided for @firstSyncTitle.
  ///
  /// In it, this message translates to:
  /// **'Nel tuo Drive c\'è già una biblioteca'**
  String get firstSyncTitle;

  /// No description provided for @firstSyncCounts.
  ///
  /// In it, this message translates to:
  /// **'{remote, plural, =1{Nel Drive c\'è 1 volume} other{Nel Drive ci sono {remote} volumi}}, su questo dispositivo {local}. Cosa vuoi fare?'**
  String firstSyncCounts(int remote, int local);

  /// No description provided for @firstSyncMerge.
  ///
  /// In it, this message translates to:
  /// **'Unisci le due (consigliato)'**
  String get firstSyncMerge;

  /// No description provided for @firstSyncMergeText.
  ///
  /// In it, this message translates to:
  /// **'Lo stesso libro presente in tutte e due resta uno solo. Se ci sono differenze, vale il Drive.'**
  String get firstSyncMergeText;

  /// No description provided for @firstSyncUseRemote.
  ///
  /// In it, this message translates to:
  /// **'Usa quella del Drive'**
  String get firstSyncUseRemote;

  /// No description provided for @firstSyncUseRemoteText.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Il volume di questo dispositivo viene sostituito da quelli del Drive.} other{I {count} volumi di questo dispositivo vengono sostituiti da quelli del Drive.}}'**
  String firstSyncUseRemoteText(int count);

  /// No description provided for @firstSyncUseLocal.
  ///
  /// In it, this message translates to:
  /// **'Usa quella di questo dispositivo'**
  String get firstSyncUseLocal;

  /// No description provided for @firstSyncUseLocalText.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Il volume del Drive viene sostituito da quelli di qui.} other{I {count} volumi del Drive vengono sostituiti da quelli di qui.}}'**
  String firstSyncUseLocalText(int count);

  /// No description provided for @driveConnected.
  ///
  /// In it, this message translates to:
  /// **'Google Drive collegato: la biblioteca ora si sincronizza da sola.'**
  String get driveConnected;

  /// No description provided for @disconnectTitle.
  ///
  /// In it, this message translates to:
  /// **'Scollegare Google Drive?'**
  String get disconnectTitle;

  /// No description provided for @disconnectText.
  ///
  /// In it, this message translates to:
  /// **'La biblioteca smette di sincronizzarsi. I libri restano su questo dispositivo e anche nel tuo Drive, nella cartella «Katáloga».'**
  String get disconnectText;

  /// No description provided for @disconnect.
  ///
  /// In it, this message translates to:
  /// **'Scollega'**
  String get disconnect;

  /// No description provided for @syncIntro.
  ///
  /// In it, this message translates to:
  /// **'Tieni la stessa biblioteca su tutti i tuoi dispositivi (smartphone, tablet, computer…), al sicuro nel tuo Google Drive. I dati vanno solo nel tuo Drive, in una cartella «Katáloga»: Katáloga non vede gli altri tuoi file, e l\'autore non riceve né vede i tuoi libri.'**
  String get syncIntro;

  /// No description provided for @syncNotAvailable.
  ///
  /// In it, this message translates to:
  /// **'In questa versione la sincronizzazione con Google Drive non è ancora attiva. Arriverà con un aggiornamento.'**
  String get syncNotAvailable;

  /// No description provided for @connectDrive.
  ///
  /// In it, this message translates to:
  /// **'Collega Google Drive'**
  String get connectDrive;

  /// No description provided for @connectHelp.
  ///
  /// In it, this message translates to:
  /// **'Si apre una finestra di Google: scegli il tuo account e consenti l\'accesso ai file creati da Katáloga.'**
  String get connectHelp;

  /// No description provided for @connectedAccount.
  ///
  /// In it, this message translates to:
  /// **'Account collegato'**
  String get connectedAccount;

  /// No description provided for @lastSync.
  ///
  /// In it, this message translates to:
  /// **'Ultima sincronizzazione {when}'**
  String lastSync(String when);

  /// No description provided for @notSyncedYet.
  ///
  /// In it, this message translates to:
  /// **'Non ancora sincronizzata'**
  String get notSyncedYet;

  /// No description provided for @syncKeepOpen.
  ///
  /// In it, this message translates to:
  /// **'Lascia aperta Katáloga finché non ha finito.'**
  String get syncKeepOpen;

  /// No description provided for @syncNow.
  ///
  /// In it, this message translates to:
  /// **'Sincronizza ora'**
  String get syncNow;

  /// No description provided for @syncAutoHelp.
  ///
  /// In it, this message translates to:
  /// **'Si sincronizza da sola: all\'apertura, pochi secondi dopo ogni modifica e quando torni nell\'app. Se cambi lo stesso libro su due dispositivi, le modifiche si uniscono.'**
  String get syncAutoHelp;

  /// No description provided for @syncBrowserHelp.
  ///
  /// In it, this message translates to:
  /// **'Nel browser Google chiede conferma una volta ogni ora: quando serve, in alto compare l\'icona della nuvola da toccare.'**
  String get syncBrowserHelp;

  /// No description provided for @massDeleteTitle.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Nel Drive manca 1 volume che su questo dispositivo c\'è.} other{Nel Drive mancano {count} volumi che su questo dispositivo ci sono.}}'**
  String massDeleteTitle(int count);

  /// No description provided for @massDeleteText.
  ///
  /// In it, this message translates to:
  /// **'Forse sono stati eliminati da un altro dispositivo, oppure qualcuno ha cancellato la cartella nel Drive. Prima di toglierli anche da qui, scegli tu.'**
  String get massDeleteText;

  /// No description provided for @massDeleteKeep.
  ///
  /// In it, this message translates to:
  /// **'Tienili e rimettili nel Drive'**
  String get massDeleteKeep;

  /// No description provided for @massDeleteDelete.
  ///
  /// In it, this message translates to:
  /// **'Eliminali anche qui'**
  String get massDeleteDelete;

  /// No description provided for @syncMassDelete.
  ///
  /// In it, this message translates to:
  /// **'Il cloud eliminerebbe {count} volumi da questo dispositivo: serve una tua conferma.'**
  String syncMassDelete(int count);

  /// No description provided for @syncCancelled.
  ///
  /// In it, this message translates to:
  /// **'Sincronizzazione annullata.'**
  String get syncCancelled;

  /// No description provided for @syncNewCount.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 nuovo} other{{count} nuovi}}'**
  String syncNewCount(int count);

  /// No description provided for @syncUpdatedCount.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 aggiornato} other{{count} aggiornati}}'**
  String syncUpdatedCount(int count);

  /// No description provided for @syncRemovedCount.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 tolto} other{{count} tolti}}'**
  String syncRemovedCount(int count);

  /// No description provided for @syncUploaded.
  ///
  /// In it, this message translates to:
  /// **'Modifiche salvate nel cloud.'**
  String get syncUploaded;

  /// No description provided for @syncUpToDate.
  ///
  /// In it, this message translates to:
  /// **'Tutto già aggiornato.'**
  String get syncUpToDate;

  /// No description provided for @syncFromCloud.
  ///
  /// In it, this message translates to:
  /// **'Dal cloud: {changes}.'**
  String syncFromCloud(String changes);

  /// No description provided for @progressPreparing.
  ///
  /// In it, this message translates to:
  /// **'Preparo i dati di questo dispositivo…'**
  String get progressPreparing;

  /// No description provided for @progressReading.
  ///
  /// In it, this message translates to:
  /// **'Leggo la biblioteca nel {service}…'**
  String progressReading(String service);

  /// No description provided for @progressDownloadingCovers.
  ///
  /// In it, this message translates to:
  /// **'Scarico le copertine: {done} di {total}'**
  String progressDownloadingCovers(int done, int total);

  /// No description provided for @progressUpdatingLocal.
  ///
  /// In it, this message translates to:
  /// **'Aggiorno la biblioteca su questo dispositivo…'**
  String get progressUpdatingLocal;

  /// No description provided for @progressUploadingCovers.
  ///
  /// In it, this message translates to:
  /// **'Carico le copertine nel {service}: {done} di {total}'**
  String progressUploadingCovers(String service, int done, int total);

  /// No description provided for @progressSaving.
  ///
  /// In it, this message translates to:
  /// **'Salvo la biblioteca nel {service}…'**
  String progressSaving(String service);

  /// No description provided for @syncChooseFirst.
  ///
  /// In it, this message translates to:
  /// **'Nel cloud c\'è già una biblioteca: apri la sincronizzazione per scegliere cosa fare.'**
  String get syncChooseFirst;

  /// No description provided for @syncConnectFailed.
  ///
  /// In it, this message translates to:
  /// **'Collegamento non riuscito: {error}'**
  String syncConnectFailed(String error);

  /// No description provided for @syncFailedError.
  ///
  /// In it, this message translates to:
  /// **'Sincronizzazione non riuscita: {error}'**
  String syncFailedError(String error);

  /// No description provided for @authNotActive.
  ///
  /// In it, this message translates to:
  /// **'La sincronizzazione con Google Drive non è attiva in questa versione.'**
  String get authNotActive;

  /// No description provided for @authCancelled.
  ///
  /// In it, this message translates to:
  /// **'Accesso a Google annullato.'**
  String get authCancelled;

  /// No description provided for @authFailed.
  ///
  /// In it, this message translates to:
  /// **'Accesso a Google non riuscito: {error}'**
  String authFailed(String error);

  /// No description provided for @authTapToSync.
  ///
  /// In it, this message translates to:
  /// **'Tocca per sincronizzare con Google Drive.'**
  String get authTapToSync;

  /// No description provided for @driveOffline.
  ///
  /// In it, this message translates to:
  /// **'Nessuna connessione a Internet: sincronizzo appena torna.'**
  String get driveOffline;

  /// No description provided for @driveAuthAgain.
  ///
  /// In it, this message translates to:
  /// **'Google chiede di nuovo il permesso per il tuo Drive.'**
  String get driveAuthAgain;

  /// No description provided for @driveFull.
  ///
  /// In it, this message translates to:
  /// **'Il tuo Google Drive è pieno: libera spazio e riprova.'**
  String get driveFull;

  /// No description provided for @driveNotEnabled.
  ///
  /// In it, this message translates to:
  /// **'Google Drive non è ancora attivato per Katáloga nel progetto Google Cloud.'**
  String get driveNotEnabled;

  /// No description provided for @driveError.
  ///
  /// In it, this message translates to:
  /// **'Google Drive ha risposto con un errore ({code}). Riprova più tardi.'**
  String driveError(int code);

  /// No description provided for @driveFileMissing.
  ///
  /// In it, this message translates to:
  /// **'Un file di Katáloga nel Drive non si trova più: riprova.'**
  String get driveFileMissing;

  /// Nome della cartella delle copertine nel Drive
  ///
  /// In it, this message translates to:
  /// **'copertine'**
  String get driveCoversFolder;

  /// No description provided for @cloudDamaged.
  ///
  /// In it, this message translates to:
  /// **'Il file della biblioteca nel cloud è danneggiato.'**
  String get cloudDamaged;

  /// No description provided for @cloudNotKataloga.
  ///
  /// In it, this message translates to:
  /// **'Il file nel cloud non è una biblioteca di Katáloga.'**
  String get cloudNotKataloga;

  /// No description provided for @cloudTooNew.
  ///
  /// In it, this message translates to:
  /// **'La biblioteca nel cloud viene da una versione più nuova di Katáloga: aggiorna l\'app e riprova.'**
  String get cloudTooNew;

  /// Titolo della finestra e voce del menu ⋮
  ///
  /// In it, this message translates to:
  /// **'Note legali'**
  String get legalNotes;

  /// Titolo delle note legali al primo avvio
  ///
  /// In it, this message translates to:
  /// **'Prima di iniziare'**
  String get legalFirstTitle;

  /// No description provided for @legalAccept.
  ///
  /// In it, this message translates to:
  /// **'Ho letto e accetto'**
  String get legalAccept;

  /// No description provided for @legalIntro.
  ///
  /// In it, this message translates to:
  /// **'Katáloga è software libero, distribuito gratuitamente con licenza GNU GPL versione 3.'**
  String get legalIntro;

  /// No description provided for @legalNoWarrantyTitle.
  ///
  /// In it, this message translates to:
  /// **'Nessuna garanzia'**
  String get legalNoWarrantyTitle;

  /// No description provided for @legalNoWarranty.
  ///
  /// In it, this message translates to:
  /// **'L\'app è fornita «così com\'è», senza garanzie di alcun tipo, espresse o implicite: non si garantisce che funzioni senza errori o interruzioni, né che sia adatta a uno scopo particolare. Può contenere errori e malfunzionamenti.'**
  String get legalNoWarranty;

  /// No description provided for @legalDataTitle.
  ///
  /// In it, this message translates to:
  /// **'I tuoi dati'**
  String get legalDataTitle;

  /// No description provided for @legalData.
  ///
  /// In it, this message translates to:
  /// **'I dati restano sul tuo dispositivo e la loro custodia è affidata a te. Possono andare persi o rovinarsi, ad esempio per un errore dell\'app, un aggiornamento, la cancellazione dei dati del browser, la disinstallazione, un guasto o lo smarrimento del dispositivo, o un problema della sincronizzazione. Salva spesso un backup (⋮ › Salva un backup) e tienine una copia fuori dal dispositivo.'**
  String get legalData;

  /// No description provided for @legalDriveTitle.
  ///
  /// In it, this message translates to:
  /// **'Google Drive'**
  String get legalDriveTitle;

  /// No description provided for @legalDrive.
  ///
  /// In it, this message translates to:
  /// **'Se attivi la sincronizzazione, Katáloga legge e scrive nel tuo Google Drive solo la sua cartella «Katáloga», con il file della biblioteca e le copertine, e non può vedere gli altri tuoi file. I dati passano direttamente dal tuo dispositivo al tuo Drive: l\'autore non li riceve, non li raccoglie e non li gestisce, perché non passano da server dell\'autore. Per Google Drive valgono le condizioni e l\'informativa privacy di Google. Altri dettagli in ⋮ › Privacy.'**
  String get legalDrive;

  /// No description provided for @legalOthersTitle.
  ///
  /// In it, this message translates to:
  /// **'Servizi di altri'**
  String get legalOthersTitle;

  /// No description provided for @legalOthers.
  ///
  /// In it, this message translates to:
  /// **'I dati trovati con la ricerca per ISBN vengono da cataloghi pubblici di terzi e possono essere incompleti o sbagliati: controllali prima di salvare. Questi cataloghi e Google Drive non dipendono da Katáloga e possono cambiare, interrompersi o smettere di funzionare in qualsiasi momento.'**
  String get legalOthers;

  /// No description provided for @legalLiabilityTitle.
  ///
  /// In it, this message translates to:
  /// **'Limitazione di responsabilità'**
  String get legalLiabilityTitle;

  /// No description provided for @legalLiability.
  ///
  /// In it, this message translates to:
  /// **'Nei limiti massimi consentiti dalla legge, l\'autore e chi contribuisce a Katáloga non rispondono di alcun danno, diretto o indiretto, derivante dall\'uso dell\'app o dall\'impossibilità di usarla, compresi la perdita o il danneggiamento di dati, i dati inesatti e i malfunzionamenti. Restano salvi i casi in cui la legge non consente di escludere la responsabilità.'**
  String get legalLiability;

  /// No description provided for @legalLicenseTitle.
  ///
  /// In it, this message translates to:
  /// **'Licenza'**
  String get legalLicenseTitle;

  /// No description provided for @legalLicense.
  ///
  /// In it, this message translates to:
  /// **'Valgono anche l\'esclusione di garanzia (sezione 15) e la limitazione di responsabilità (sezione 16) della licenza GPLv3, interpretate secondo la sezione 17. Il testo completo della licenza è nell\'app, in ⋮ › Informazioni e versione, nell\'elenco delle licenze alla voce «Katáloga». Il codice sorgente, con la storia di tutte le modifiche, e queste note, anche in inglese, sono su github.com/giaflogit/kataloga.'**
  String get legalLicense;

  /// No description provided for @legalContactTitle.
  ///
  /// In it, this message translates to:
  /// **'Autore e contatti'**
  String get legalContactTitle;

  /// No description provided for @legalContact.
  ///
  /// In it, this message translates to:
  /// **'Katáloga è un progetto di Gianmarco Florio. Per suggerimenti e segnalazioni scrivi a giaflogit@gmail.com.'**
  String get legalContact;

  /// No description provided for @shelfFullSwitch.
  ///
  /// In it, this message translates to:
  /// **'Ripiano pieno'**
  String get shelfFullSwitch;

  /// No description provided for @shelfFullHelp.
  ///
  /// In it, this message translates to:
  /// **'I libri registrati occupano tutta la larghezza: nel disegno i dorsi si allargano fino a riempirla, e l\'app impara quanto sono spessi i tuoi libri.'**
  String get shelfFullHelp;

  /// No description provided for @shelfAlignLabel.
  ///
  /// In it, this message translates to:
  /// **'Libri allineati'**
  String get shelfAlignLabel;

  /// No description provided for @alignLeft.
  ///
  /// In it, this message translates to:
  /// **'A sinistra'**
  String get alignLeft;

  /// No description provided for @alignCenter.
  ///
  /// In it, this message translates to:
  /// **'Al centro'**
  String get alignCenter;

  /// No description provided for @alignRight.
  ///
  /// In it, this message translates to:
  /// **'A destra'**
  String get alignRight;

  /// No description provided for @calibrationThicker.
  ///
  /// In it, this message translates to:
  /// **'Taratura dai ripiani pieni: i tuoi libri sono in media il {percent}% più spessi della stima, e il disegno ne tiene conto su tutti i ripiani.'**
  String calibrationThicker(int percent);

  /// No description provided for @calibrationThinner.
  ///
  /// In it, this message translates to:
  /// **'Taratura dai ripiani pieni: i tuoi libri sono in media il {percent}% più sottili della stima, e il disegno ne tiene conto su tutti i ripiani.'**
  String calibrationThinner(int percent);

  /// No description provided for @calibrationExact.
  ///
  /// In it, this message translates to:
  /// **'Taratura dai ripiani pieni: i tuoi libri corrispondono alla stima.'**
  String get calibrationExact;

  /// No description provided for @shelfNotCalibrated.
  ///
  /// In it, this message translates to:
  /// **'Questo ripiano non serve alla taratura: per la sua larghezza i libri registrati sembrano troppo pochi o troppi.'**
  String get shelfNotCalibrated;

  /// No description provided for @onTheShelf.
  ///
  /// In it, this message translates to:
  /// **'Sullo scaffale'**
  String get onTheShelf;

  /// No description provided for @fieldHeightCm.
  ///
  /// In it, this message translates to:
  /// **'Altezza (cm)'**
  String get fieldHeightCm;

  /// No description provided for @fieldThicknessCm.
  ///
  /// In it, this message translates to:
  /// **'Spessore (cm)'**
  String get fieldThicknessCm;

  /// No description provided for @sizeHelper.
  ///
  /// In it, this message translates to:
  /// **'Facoltativi: senza, l\'app usa una stima'**
  String get sizeHelper;

  /// No description provided for @invalidCm.
  ///
  /// In it, this message translates to:
  /// **'Scrivi i centimetri, per esempio 21 o 2,5'**
  String get invalidCm;

  /// No description provided for @spineColorLabel.
  ///
  /// In it, this message translates to:
  /// **'Colore del dorso'**
  String get spineColorLabel;

  /// No description provided for @spineColorAuto.
  ///
  /// In it, this message translates to:
  /// **'Automatico'**
  String get spineColorAuto;

  /// No description provided for @spineColorAutoHint.
  ///
  /// In it, this message translates to:
  /// **'Automatico: preso dalla copertina, se c\'è'**
  String get spineColorAutoHint;

  /// No description provided for @fieldSize.
  ///
  /// In it, this message translates to:
  /// **'Misure'**
  String get fieldSize;

  /// No description provided for @sizeHeight.
  ///
  /// In it, this message translates to:
  /// **'{cm} cm di altezza'**
  String sizeHeight(String cm);

  /// No description provided for @sizeThickness.
  ///
  /// In it, this message translates to:
  /// **'{cm} cm di spessore'**
  String sizeThickness(String cm);

  /// No description provided for @colorWhite.
  ///
  /// In it, this message translates to:
  /// **'Bianco'**
  String get colorWhite;

  /// No description provided for @colorCream.
  ///
  /// In it, this message translates to:
  /// **'Crema'**
  String get colorCream;

  /// No description provided for @colorSand.
  ///
  /// In it, this message translates to:
  /// **'Sabbia'**
  String get colorSand;

  /// No description provided for @colorYellow.
  ///
  /// In it, this message translates to:
  /// **'Giallo'**
  String get colorYellow;

  /// No description provided for @colorOrange.
  ///
  /// In it, this message translates to:
  /// **'Arancione'**
  String get colorOrange;

  /// No description provided for @colorRed.
  ///
  /// In it, this message translates to:
  /// **'Rosso'**
  String get colorRed;

  /// No description provided for @colorBurgundy.
  ///
  /// In it, this message translates to:
  /// **'Bordeaux'**
  String get colorBurgundy;

  /// No description provided for @colorPink.
  ///
  /// In it, this message translates to:
  /// **'Rosa'**
  String get colorPink;

  /// No description provided for @colorPurple.
  ///
  /// In it, this message translates to:
  /// **'Viola'**
  String get colorPurple;

  /// No description provided for @colorNavy.
  ///
  /// In it, this message translates to:
  /// **'Blu scuro'**
  String get colorNavy;

  /// No description provided for @colorBlue.
  ///
  /// In it, this message translates to:
  /// **'Blu'**
  String get colorBlue;

  /// No description provided for @colorLightBlue.
  ///
  /// In it, this message translates to:
  /// **'Azzurro'**
  String get colorLightBlue;

  /// No description provided for @colorTeal.
  ///
  /// In it, this message translates to:
  /// **'Verde acqua'**
  String get colorTeal;

  /// No description provided for @colorGreen.
  ///
  /// In it, this message translates to:
  /// **'Verde'**
  String get colorGreen;

  /// No description provided for @colorDarkGreen.
  ///
  /// In it, this message translates to:
  /// **'Verde scuro'**
  String get colorDarkGreen;

  /// No description provided for @colorOlive.
  ///
  /// In it, this message translates to:
  /// **'Verde oliva'**
  String get colorOlive;

  /// No description provided for @colorBrown.
  ///
  /// In it, this message translates to:
  /// **'Marrone'**
  String get colorBrown;

  /// No description provided for @colorGrey.
  ///
  /// In it, this message translates to:
  /// **'Grigio'**
  String get colorGrey;

  /// No description provided for @colorCharcoal.
  ///
  /// In it, this message translates to:
  /// **'Antracite'**
  String get colorCharcoal;

  /// No description provided for @colorBlack.
  ///
  /// In it, this message translates to:
  /// **'Nero'**
  String get colorBlack;

  /// No description provided for @selectItems.
  ///
  /// In it, this message translates to:
  /// **'Seleziona'**
  String get selectItems;

  /// No description provided for @selectedCount.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =0{Nessuno selezionato} =1{1 selezionato} other{{count} selezionati}}'**
  String selectedCount(int count);

  /// No description provided for @selectAll.
  ///
  /// In it, this message translates to:
  /// **'Seleziona tutti'**
  String get selectAll;

  /// No description provided for @deselectAll.
  ///
  /// In it, this message translates to:
  /// **'Deseleziona tutti'**
  String get deselectAll;

  /// No description provided for @exitSelection.
  ///
  /// In it, this message translates to:
  /// **'Esci dalla selezione'**
  String get exitSelection;

  /// No description provided for @selectionHint.
  ///
  /// In it, this message translates to:
  /// **'Tocca i volumi da scegliere, poi «Modifica».'**
  String get selectionHint;

  /// No description provided for @bulkEdit.
  ///
  /// In it, this message translates to:
  /// **'Modifica'**
  String get bulkEdit;

  /// No description provided for @bulkTitle.
  ///
  /// In it, this message translates to:
  /// **'Cosa vuoi fare con {count, plural, =1{questo volume} other{questi {count} volumi}}?'**
  String bulkTitle(int count);

  /// No description provided for @bulkMove.
  ///
  /// In it, this message translates to:
  /// **'Sposta in un ripiano o luogo'**
  String get bulkMove;

  /// No description provided for @bulkMoveHint.
  ///
  /// In it, this message translates to:
  /// **'Vanno in fondo a destra, nell\'ordine in cui li hai scelti'**
  String get bulkMoveHint;

  /// No description provided for @bulkSize.
  ///
  /// In it, this message translates to:
  /// **'Altezza e spessore'**
  String get bulkSize;

  /// No description provided for @bulkPurchase.
  ///
  /// In it, this message translates to:
  /// **'Dati di acquisto'**
  String get bulkPurchase;

  /// No description provided for @bulkPurchaseHint.
  ///
  /// In it, this message translates to:
  /// **'Stesso negozio, data o prezzo per tutti'**
  String get bulkPurchaseHint;

  /// No description provided for @bulkPurchaseHelp.
  ///
  /// In it, this message translates to:
  /// **'Scrivi solo quello che vuoi cambiare: quello che lasci vuoto resta com\'è in ogni volume.'**
  String get bulkPurchaseHelp;

  /// No description provided for @bulkPurchaseClear.
  ///
  /// In it, this message translates to:
  /// **'Cancella i dati di acquisto da tutti'**
  String get bulkPurchaseClear;

  /// No description provided for @bulkLookupSizes.
  ///
  /// In it, this message translates to:
  /// **'Cerca le misure nei cataloghi'**
  String get bulkLookupSizes;

  /// No description provided for @bulkLookupSizesHint.
  ///
  /// In it, this message translates to:
  /// **'Per i libri con ISBN di cui manca l\'altezza'**
  String get bulkLookupSizesHint;

  /// No description provided for @bulkAddTag.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi un tag'**
  String get bulkAddTag;

  /// No description provided for @bulkRemoveTag.
  ///
  /// In it, this message translates to:
  /// **'Togli un tag'**
  String get bulkRemoveTag;

  /// No description provided for @bulkMarkRead.
  ///
  /// In it, this message translates to:
  /// **'Segna come letti'**
  String get bulkMarkRead;

  /// No description provided for @bulkMarkUnread.
  ///
  /// In it, this message translates to:
  /// **'Segna come da leggere'**
  String get bulkMarkUnread;

  /// No description provided for @bulkStatus.
  ///
  /// In it, this message translates to:
  /// **'Cambia stato'**
  String get bulkStatus;

  /// No description provided for @bulkStatusHint.
  ///
  /// In it, this message translates to:
  /// **'Ce l\'ho, Letto in prestito, Ceduto o Lista desideri'**
  String get bulkStatusHint;

  /// No description provided for @bulkStatusDetails.
  ///
  /// In it, this message translates to:
  /// **'Quello che scrivi vale per tutti i volumi scelti. Quelli che hanno un posto negli scaffali lo lasciano.'**
  String get bulkStatusDetails;

  /// No description provided for @bulkDeleteTitle.
  ///
  /// In it, this message translates to:
  /// **'Eliminare {count, plural, =1{questo volume} other{questi {count} volumi}}?'**
  String bulkDeleteTitle(int count);

  /// No description provided for @bulkDeleteText.
  ///
  /// In it, this message translates to:
  /// **'Spariscono dalla biblioteca con le loro copertine. Non si può annullare.'**
  String get bulkDeleteText;

  /// No description provided for @bulkDone.
  ///
  /// In it, this message translates to:
  /// **'Fatto: {count, plural, =1{1 volume modificato} other{{count} volumi modificati}}'**
  String bulkDone(int count);

  /// No description provided for @bulkMoved.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 volume spostato} other{{count} volumi spostati}} in {place}'**
  String bulkMoved(int count, String place);

  /// No description provided for @bulkDeleted.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 volume eliminato} other{{count} volumi eliminati}}'**
  String bulkDeleted(int count);

  /// No description provided for @bulkSizeHelp.
  ///
  /// In it, this message translates to:
  /// **'Cambiano solo le misure che scrivi: lascia vuoto quello che non vuoi toccare.'**
  String get bulkSizeHelp;

  /// No description provided for @bulkSizeClear.
  ///
  /// In it, this message translates to:
  /// **'Togli le misure (torna la stima)'**
  String get bulkSizeClear;

  /// No description provided for @apply.
  ///
  /// In it, this message translates to:
  /// **'Applica'**
  String get apply;

  /// No description provided for @stop.
  ///
  /// In it, this message translates to:
  /// **'Interrompi'**
  String get stop;

  /// No description provided for @lookupSizesProgress.
  ///
  /// In it, this message translates to:
  /// **'Cerco le misure: {done} di {total}'**
  String lookupSizesProgress(int done, int total);

  /// No description provided for @lookupSizesResult.
  ///
  /// In it, this message translates to:
  /// **'{found, plural, =0{Nessuna misura trovata} =1{Misure trovate per 1 libro} other{Misure trovate per {found} libri}} (cercati: {total}).'**
  String lookupSizesResult(int found, int total);

  /// No description provided for @lookupSizesNone.
  ///
  /// In it, this message translates to:
  /// **'Nessuno dei volumi scelti è un libro con ISBN senza altezza.'**
  String get lookupSizesNone;

  /// No description provided for @coversAllPresent.
  ///
  /// In it, this message translates to:
  /// **'Tutti i volumi hanno già una copertina.'**
  String get coversAllPresent;

  /// No description provided for @coversNoIsbn.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 volume non ha la copertina} other{{count} volumi non hanno la copertina}}, ma nessuno ha un ISBN valido, che serve per cercarla online. Puoi aggiungerla a mano: apri la scheda del volume, tocca «Modifica» e poi «Aggiungi copertina».'**
  String coversNoIsbn(int count);

  /// No description provided for @coversOffNotice.
  ///
  /// In it, this message translates to:
  /// **'La ricerca online nei cataloghi è spenta: per cercare le copertine, accendila con l\'interruttore in ⋮ › Privacy.'**
  String get coversOffNotice;

  /// No description provided for @coversConfirmTitle.
  ///
  /// In it, this message translates to:
  /// **'Cercare le copertine mancanti?'**
  String get coversConfirmTitle;

  /// No description provided for @coversConfirmText.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 libro con ISBN non ha la copertina} other{{count} libri con ISBN non hanno la copertina}}: Katáloga la cercherà online, un libro alla volta, prima in Open Library e poi, se serve, in Google Books.'**
  String coversConfirmText(int count);

  /// No description provided for @coversConfirmSkipped.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Un altro volume senza copertina non ha} other{Altri {count} volumi senza copertina non hanno}} un ISBN valido: per quelli la copertina si aggiunge a mano dalla scheda.'**
  String coversConfirmSkipped(int count);

  /// No description provided for @coversConfirmRules.
  ///
  /// In it, this message translates to:
  /// **'• Le copertine che hai già non vengono mai cambiate.\n• Alla fine vedi quelle trovate e scegli quali salvare.\n• Ci vorrà {minutes, plural, =1{circa un minuto} other{circa {minutes} minuti}}: tieni Katáloga aperta. Puoi interrompere quando vuoi.'**
  String coversConfirmRules(int minutes);

  /// No description provided for @coversStart.
  ///
  /// In it, this message translates to:
  /// **'Cerca le copertine'**
  String get coversStart;

  /// No description provided for @coversProgressTitle.
  ///
  /// In it, this message translates to:
  /// **'Cerco le copertine'**
  String get coversProgressTitle;

  /// No description provided for @coversProgress.
  ///
  /// In it, this message translates to:
  /// **'Cercati: {done} di {total}'**
  String coversProgress(int done, int total);

  /// No description provided for @coversFoundSoFar.
  ///
  /// In it, this message translates to:
  /// **'Copertine trovate: {found}'**
  String coversFoundSoFar(int found);

  /// No description provided for @coversStopping.
  ///
  /// In it, this message translates to:
  /// **'Mi fermo dopo questo libro…'**
  String get coversStopping;

  /// No description provided for @coversResultTitle.
  ///
  /// In it, this message translates to:
  /// **'{found, plural, =0{Nessuna copertina trovata} =1{1 copertina trovata} other{{found} copertine trovate}}'**
  String coversResultTitle(int found);

  /// No description provided for @coversSearched.
  ///
  /// In it, this message translates to:
  /// **'{searched, plural, =1{Cercato 1 libro} other{Cercati {searched} libri}} su {total}.'**
  String coversSearched(int searched, int total);

  /// No description provided for @coversNotFound.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Per 1 libro i cataloghi non hanno ancora una copertina} other{Per {count} libri i cataloghi non hanno ancora una copertina}}: puoi riprovare più avanti.'**
  String coversNotFound(int count);

  /// No description provided for @coversUnreachable.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Per 1 libro un catalogo non ha risposto} other{Per {count} libri un catalogo non ha risposto}}: riprova più tardi.'**
  String coversUnreachable(int count);

  /// No description provided for @coversOffline.
  ///
  /// In it, this message translates to:
  /// **'La ricerca si è fermata perché la rete o il proxy di Katáloga non rispondono. Riprova più tardi.'**
  String get coversOffline;

  /// No description provided for @coversReviewHint.
  ///
  /// In it, this message translates to:
  /// **'Tocca le copertine sbagliate per scartarle: si salvano solo quelle con la spunta.'**
  String get coversReviewHint;

  /// No description provided for @coversSave.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =0{Salva} =1{Salva 1 copertina} other{Salva {count} copertine}}'**
  String coversSave(int count);

  /// No description provided for @coversDiscard.
  ///
  /// In it, this message translates to:
  /// **'Non salvare'**
  String get coversDiscard;

  /// No description provided for @coversSaved.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =0{Nessuna copertina salvata.} =1{1 copertina salvata.} other{{count} copertine salvate.}}'**
  String coversSaved(int count);

  /// No description provided for @tagToRemove.
  ///
  /// In it, this message translates to:
  /// **'Quale tag togliere?'**
  String get tagToRemove;

  /// No description provided for @dragToOtherShelfHelp.
  ///
  /// In it, this message translates to:
  /// **'Per spostarlo su un altro ripiano, trascinalo sul disegno qui sopra.'**
  String get dragToOtherShelfHelp;

  /// No description provided for @dragBetweenShelvesHelp.
  ///
  /// In it, this message translates to:
  /// **'Per spostare un libro su un altro ripiano trascinalo lì: col dito tienilo premuto un attimo, col mouse prendilo e spostalo.'**
  String get dragBetweenShelvesHelp;

  /// No description provided for @movedToShelf.
  ///
  /// In it, this message translates to:
  /// **'«{title}» spostato in {place}'**
  String movedToShelf(String title, String place);

  /// No description provided for @undo.
  ///
  /// In it, this message translates to:
  /// **'Annulla'**
  String get undo;

  /// Pulsante della scheda: crea un nuovo volume con gli stessi dati (per collane e opere in più volumi)
  ///
  /// In it, this message translates to:
  /// **'Duplica'**
  String get duplicate;

  /// No description provided for @duplicateTooltip.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi un altro volume con gli stessi dati, per esempio della stessa collana'**
  String get duplicateTooltip;

  /// No description provided for @duplicateAgain.
  ///
  /// In it, this message translates to:
  /// **'Duplica ancora'**
  String get duplicateAgain;

  /// No description provided for @copyNoticeBook.
  ///
  /// In it, this message translates to:
  /// **'Copia di «{title}»: i dati in comune ci sono già. Aggiungi l\'ISBN del nuovo volume (lo cerco nei cataloghi) e controlla titolo e numero.'**
  String copyNoticeBook(String title);

  /// No description provided for @copyNoticeMagazine.
  ///
  /// In it, this message translates to:
  /// **'Copia di «{title}»: i dati della testata ci sono già. Controlla il numero e aggiungi la data di uscita.'**
  String copyNoticeMagazine(String title);

  /// La quarta sezione, dopo Libri, Librerie e Lettori: la guida all'utilizzo.
  ///
  /// In it, this message translates to:
  /// **'Guida'**
  String get guideTab;

  /// No description provided for @guideIntro.
  ///
  /// In it, this message translates to:
  /// **'Katáloga ti aiuta a catalogare i libri e le riviste di casa e a sapere sempre dove si trovano: stanza, mobile, ripiano e posto sul ripiano.'**
  String get guideIntro;

  /// No description provided for @guideIntroHint.
  ///
  /// In it, this message translates to:
  /// **'Scrivi qui sopra cosa vuoi sapere, con parole tue, oppure tocca un argomento per leggere come funziona.'**
  String get guideIntroHint;

  /// No description provided for @guideSearchHint.
  ///
  /// In it, this message translates to:
  /// **'Cerca nella Guida'**
  String get guideSearchHint;

  /// No description provided for @guideSearchBest.
  ///
  /// In it, this message translates to:
  /// **'Il paragrafo più adatto'**
  String get guideSearchBest;

  /// No description provided for @guideSearchOthers.
  ///
  /// In it, this message translates to:
  /// **'Altri paragrafi che possono servirti'**
  String get guideSearchOthers;

  /// No description provided for @guideSearchWhole.
  ///
  /// In it, this message translates to:
  /// **'Leggi tutto l\'argomento'**
  String get guideSearchWhole;

  /// No description provided for @guideSearchLess.
  ///
  /// In it, this message translates to:
  /// **'Mostra solo il paragrafo'**
  String get guideSearchLess;

  /// No description provided for @guideSearchNothing.
  ///
  /// In it, this message translates to:
  /// **'Nella Guida non trovo un paragrafo per «{query}».'**
  String guideSearchNothing(String query);

  /// No description provided for @guideSearchNothingHint.
  ///
  /// In it, this message translates to:
  /// **'Prova con altre parole, oppure tocca la X per vedere tutti gli argomenti. Se manca una spiegazione, scrivilo all\'autore:'**
  String get guideSearchNothingHint;

  /// No description provided for @guideStartTitle.
  ///
  /// In it, this message translates to:
  /// **'Per cominciare'**
  String get guideStartTitle;

  /// No description provided for @guideStart.
  ///
  /// In it, this message translates to:
  /// **'Katáloga ha quattro sezioni, in basso (sugli schermi larghi a sinistra):\n• «Libri»: l\'elenco di tutti i tuoi libri e riviste, con la ricerca, i filtri e la scelta della vista;\n• «Librerie»: le stanze, i mobili e i ripiani della tua casa, con le librerie disegnate in scala e i libri sopra;\n• «Lettori»: facoltativa, per una biblioteca condivisa in famiglia (di chi è ogni libro e chi l\'ha letto);\n• «Guida»: questa guida. Nella casella in cima cerchi una spiegazione con parole tue; quello che scrivi resta sul dispositivo.\n\nIn alto in «Libri» ci sono le bandierine per cambiare lingua e il menu ⋮, con il backup, la sincronizzazione, l\'importazione dei libri, le statistiche, la privacy e le informazioni sulla versione. Se attivi la sincronizzazione, accanto compare anche una nuvola che ne mostra lo stato.\n\nPuoi cominciare dai libri o dalle librerie: i luoghi che mancano si possono creare anche mentre aggiungi un libro.\n\nI dati restano su questo dispositivo: salva spesso un backup (vedi «Backup e ripristino»).'**
  String get guideStart;

  /// No description provided for @guideAddTitle.
  ///
  /// In it, this message translates to:
  /// **'Aggiungere un libro o una rivista'**
  String get guideAddTitle;

  /// No description provided for @guideAdd.
  ///
  /// In it, this message translates to:
  /// **'In «Libri» tocca «Aggiungi», in basso a destra, e scegli come:\n• «Leggi il codice a barre»: inquadra con la fotocamera il codice a barre, di solito sul retro;\n• «Scrivi il codice ISBN»: scrivi le cifre che trovi sotto il codice a barre o nelle prime pagine (13, o 10 nei libri più vecchi);\n• «Spara e continua»: con un lettore di codici a barre USB o Bluetooth, per tanti libri di seguito (vedi «Tanti libri di seguito con un lettore di codici a barre»);\n• «Compila a mano»: scrivi tu i dati.\n\nCon l\'ISBN, se la ricerca online è accesa, Katáloga cerca il libro nei cataloghi appena l\'ISBN è completo e compila da sola titolo, autori, editore, anno, copertina e, quando le trova, le misure (vedi «La ricerca online nei cataloghi»). Controlla i dati e premi «Salva»: l\'unico campo obbligatorio è il titolo.\n\nDopo un libro letto con la fotocamera, tocca «Leggi un altro» per passare subito al successivo: così catalogare una pila di libri è più veloce.\n\nSe hai già lo stesso libro, Katáloga te lo segnala prima del salvataggio; se vuoi, puoi comunque registrare un\'altra copia.'**
  String get guideAdd;

  /// No description provided for @guideGunTitle.
  ///
  /// In it, this message translates to:
  /// **'Tanti libri di seguito con un lettore di codici a barre'**
  String get guideGunTitle;

  /// No description provided for @guideGun.
  ///
  /// In it, this message translates to:
  /// **'Se hai un lettore di codici a barre USB o Bluetooth, di quelli a pistola, collegalo al dispositivo. Poi in «Libri» tocca «Aggiungi» e scegli «Spara e continua».\n\nLeggi i codici uno dopo l\'altro: ogni libro si salva da solo, e mentre passi al successivo i suoi dati arrivano dai cataloghi, se la ricerca online è accesa. La casella è sempre pronta per il prossimo codice, senza toccare lo schermo.\n\nSe scegli un ripiano in «Metti i libri in», i libri ci finiscono in fila, da sinistra a destra, nell\'ordine in cui li leggi.\n• Se un libro c\'è già non viene aggiunto: con «Aggiungi un\'altra copia» lo registri lo stesso.\n• Se i cataloghi non lo conoscono, il libro resta salvato con il solo codice: tocca «Completa» e scrivi tu il resto, subito o più tardi. Nell\'elenco lo ritrovi cercando «da completare».\n• Per una rivista si salva la testata: il numero va aggiunto a mano, perché il codice a barre non lo dice.\n• Con il cestino togli un libro letto per sbaglio.'**
  String get guideGun;

  /// No description provided for @guideOnlineTitle.
  ///
  /// In it, this message translates to:
  /// **'La ricerca online nei cataloghi'**
  String get guideOnlineTitle;

  /// No description provided for @guideOnline.
  ///
  /// In it, this message translates to:
  /// **'Per compilare un libro dal suo ISBN, Katáloga lo cerca nel catalogo SBN delle biblioteche italiane, in Google Books e in Open Library. Nella richiesta mette solo il codice ISBN, mai la tua biblioteca. Quali richieste passano dal proxy di Katáloga, e chi vede il tuo indirizzo IP, è spiegato in ⋮ › Privacy.\n\nLa ricerca online resta spenta finché non dai il consenso: la prima volta che servirebbe, Katáloga te lo chiede. Se rispondi «No, compilo a mano», il codice a barre riempie solo l\'ISBN e il resto lo scrivi tu. Puoi accenderla o spegnerla quando vuoi con l\'interruttore «Ricerca online nei cataloghi», in cima a ⋮ › Privacy.\n\nSe un catalogo non risponde, Katáloga te lo dice: puoi toccare «Riprova» o compilare a mano. In un volume già salvato, la lente accanto all\'ISBN cerca di nuovo e compila solo i campi rimasti vuoti, senza toccare quelli che hai già scritto.'**
  String get guideOnline;

  /// No description provided for @guideCoversTitle.
  ///
  /// In it, this message translates to:
  /// **'Cercare le copertine mancanti'**
  String get guideCoversTitle;

  /// No description provided for @guideCovers.
  ///
  /// In it, this message translates to:
  /// **'Se hai volumi senza copertina, per esempio inseriti a mano o importati da un\'altra app, scegli ⋮ › Cerca le copertine mancanti: Katáloga cerca online la copertina di ognuno, usando il suo ISBN.\n• Cerca solo per i volumi che non hanno ancora una copertina e hanno un ISBN valido: le copertine che hai già non vengono mai cambiate. Ai volumi senza ISBN la copertina si aggiunge a mano dalla scheda (vedi «Modificare i dati di un volume»).\n• Cerca un libro alla volta, prima in Open Library e poi, se serve, in Google Books. Serve la ricerca online accesa (vedi «La ricerca online nei cataloghi»).\n• Con tanti libri ci vuole qualche minuto: tieni Katáloga aperta. Puoi toccare «Interrompi» quando vuoi.\n• Alla fine vedi le copertine trovate: tocca quelle sbagliate per scartarle, poi tocca «Salva». Sugli scaffali, il dorso prende il colore della nuova copertina, se non ne hai scelto uno tu.\n\nI cataloghi si arricchiscono col tempo: se oggi una copertina non c\'è, puoi riprovare più avanti.'**
  String get guideCovers;

  /// No description provided for @guideMagazinesTitle.
  ///
  /// In it, this message translates to:
  /// **'Le riviste'**
  String get guideMagazinesTitle;

  /// No description provided for @guideMagazines.
  ///
  /// In it, this message translates to:
  /// **'Per una rivista scegli «Rivista» in cima alla scheda: i campi diventano testata, numero, data di uscita, ISSN, titolo di copertina o tema, editore.\n\nSe leggi con la fotocamera il codice a barre di una rivista (comincia con 977), Katáloga capisce da sola che è una rivista. Se hai già un altro numero della stessa testata, ne riprende testata, editore, lingua, formato e genere: a te resta da scrivere il numero e la data di uscita. Per le riviste non c\'è ricerca nei cataloghi.\n\nPer aggiungere il numero successivo di una rivista che hai già, usa «Duplica» (vedi «Duplicare un volume, per le collane»).'**
  String get guideMagazines;

  /// No description provided for @guideItemTitle.
  ///
  /// In it, this message translates to:
  /// **'La scheda di un volume'**
  String get guideItemTitle;

  /// No description provided for @guideItem.
  ///
  /// In it, this message translates to:
  /// **'Tocca un libro o una rivista nell\'elenco per aprirne la scheda (sugli schermi larghi si apre accanto all\'elenco). Qui puoi:\n• dare un voto da 1 a 5 stelle (tocca di nuovo la stessa stella per toglierlo);\n• segnare se l\'hai letto, toccando «Da leggere» o «Letto», e quando, con «Aggiungi la data»;\n• cambiarne lo stato: «Ce l\'ho», «Letto in prestito», «Ceduto» o «Lista desideri» (vedi «Libri letti in prestito, ceduti e desiderati»);\n• vedere dove si trova: il percorso stanza › mobile › ripiano, il posto contando da sinistra, il disegno della libreria con il volume evidenziato e i dorsi del suo ripiano. Tocca un altro dorso per aprire quel volume;\n• cambiargli posto con «Sposta» (o «Indica», se il posto non c\'è ancora).\n\nVoto, lettura e stato si salvano subito. In fondo alla scheda ci sono «Modifica», «Duplica» ed «Elimina».'**
  String get guideItem;

  /// No description provided for @guideEditTitle.
  ///
  /// In it, this message translates to:
  /// **'Modificare i dati di un volume'**
  String get guideEditTitle;

  /// No description provided for @guideEdit.
  ///
  /// In it, this message translates to:
  /// **'Tocca «Modifica» nella scheda di un volume. Oltre a titolo, autori, editore e agli altri dati del libro, puoi indicare:\n• lo «Stato», subito sotto «Libro» e «Rivista»: «Ce l\'ho», «Letto in prestito» (con «Preso da»), «Ceduto» (con come, quando e a chi) o «Lista desideri»;\n• «Collana o serie» e «Genere»;\n• i tag, cioè etichette libere come «da regalare» o «autografato»: scrivi il tag e premi Invio; Katáloga ti propone quelli che hai già usato;\n• «Dove si trova»: tocca «Scegli» e scendi stanza › mobile › ripiano; se un luogo non c\'è ancora, puoi crearlo lì;\n• «Posto sul ripiano», contando da sinistra: se lo lasci vuoto, il volume va in fondo;\n• altezza, spessore e colore del dorso (vedi «Dorsi, misure e colori»);\n• «Prestato a»: il nome di chi ha il libro in prestito, che compare nell\'elenco e nel filtro «In prestito», con la data in «Da restituire entro», se vuoi (vedi «Prestare un libro e farselo restituire»);\n• «Acquisto»: prezzo di acquisto, data di acquisto e negozio (anche online), tutti facoltativi. La valuta si cambia toccando il simbolo accanto al prezzo, la data si sceglie dal calendario e per il negozio Katáloga ti propone quelli che hai già scritto;\n• descrizione, note e copertina: con «Aggiungi copertina» scegli un\'immagine dal dispositivo; con «Elimina copertina» la togli (sparisce quando premi «Salva», e fino ad allora puoi rimetterla).\n\nPremi «Salva» in alto per confermare, o la X per uscire senza salvare.'**
  String get guideEdit;

  /// No description provided for @guideDuplicateTitle.
  ///
  /// In it, this message translates to:
  /// **'Duplicare un volume, per le collane'**
  String get guideDuplicateTitle;

  /// No description provided for @guideDuplicate.
  ///
  /// In it, this message translates to:
  /// **'Per inserire in fretta i volumi di una collana o di un\'opera in più volumi, apri la scheda di un volume e tocca «Duplica». Si apre un nuovo volume già compilato con i dati in comune: titolo, autori, editore, anno, lingua, formato, collana, genere, tag, posto, misure, colore del dorso, dati di acquisto e stato (per esempio «Letto in prestito», con «Preso da»). Sullo scaffale va subito a destra dell\'originale.\n\nSe nel titolo o nella collana c\'è un numero di volume, come «vol. 3», «n. 12» o «tomo II», o un numero in fondo alla collana dopo una virgola («Classici, 12»), passa da solo al successivo; in una rivista passa al successivo il numero.\n\nRestano vuoti ISBN, sottotitolo, copertina, pagine, descrizione, note, voto, lettura, prestito e, per le riviste, la data di uscita. Scrivi o leggi l\'ISBN del nuovo volume: con la ricerca online accesa, titolo, autori e anno arrivano dal catalogo. Dopo il salvataggio, «Duplica ancora» prepara subito il volume successivo.'**
  String get guideDuplicate;

  /// No description provided for @guideStatusTitle.
  ///
  /// In it, this message translates to:
  /// **'Libri letti in prestito, ceduti e desiderati'**
  String get guideStatusTitle;

  /// No description provided for @guideStatus.
  ///
  /// In it, this message translates to:
  /// **'Ogni volume ha uno stato. Lo scegli nel modulo, subito sotto «Libro» e «Rivista», oppure nella scheda del volume, toccando il pulsante con lo stato:\n• «Ce l\'ho»: lo stato normale, per i volumi che hai in casa;\n• «Letto in prestito»: un libro che hai letto ma non è tuo, per esempio preso in biblioteca o da un amico. Sceglierlo lo segna anche come letto (se non l\'hai ancora finito, tocca «Letto» per toglierlo). In «Preso da» puoi scrivere da chi o da dove viene;\n• «Ceduto»: un volume che non hai più. Puoi indicare come se n\'è andato (regalato, venduto, scambiato, donato, perso, prestato e mai restituito, altro), quando e a chi;\n• «Lista desideri»: un volume che non hai ma che vorresti.\n\nI volumi «Letti in prestito» e «Ceduti» non stanno negli scaffali: se ne scegli uno che aveva un posto, lo lascia. Se invece sposti su un ripiano un volume letto in prestito o ceduto, torna «Ce l\'ho».\n\n«Tutti» e il numero dei volumi comprendono anche i volumi letti in prestito e ceduti (non la lista desideri); per vedere solo quelli usa i filtri «Letti in prestito» e «Ceduti». Il filtro «Letti» mostra tutto quello che hai letto, tuo, preso in prestito o ceduto: è il catalogo delle tue letture.\n\nPer aggiungere un libro preso in biblioteca, leggi il codice a barre come per gli altri, poi nel modulo tocca «Letto in prestito» prima di salvare. «Leggi un altro» prepara il libro successivo con lo stesso stato e lo stesso «Preso da»: comodo per una pila di libri della biblioteca. Se dopo lo compri, cambia lo stato in «Ce l\'ho» e indica il posto.'**
  String get guideStatus;

  /// No description provided for @guideLoansTitle.
  ///
  /// In it, this message translates to:
  /// **'Prestare un libro e farselo restituire'**
  String get guideLoansTitle;

  /// No description provided for @guideLoans.
  ///
  /// In it, this message translates to:
  /// **'Quando presti un libro, tocca «Modifica» nella sua scheda e scrivi il nome in «Prestato a». Se vuoi, scegli anche una data in «Da restituire entro».\n\nIl nome e la data si vedono nell\'elenco e nella scheda. Quando la data è passata, il libro è segnato in rosso, in cima a «Libri» compare un avviso e tra i filtri c\'è «In ritardo», che mostra solo quei libri. L\'avviso si vede quando apri Katáloga: non arrivano notifiche.\n\nQuando il libro torna, tocca «Restituito» nella scheda. Tutti i libri prestati si trovano con il filtro «In prestito».'**
  String get guideLoans;

  /// No description provided for @guideSearchTitle.
  ///
  /// In it, this message translates to:
  /// **'Cercare e filtrare'**
  String get guideSearchTitle;

  /// No description provided for @guideSearch.
  ///
  /// In it, this message translates to:
  /// **'Nella casella di ricerca, in cima a «Libri», scrivi una o più parole: Katáloga cerca in titolo, sottotitolo, numero, autori, editore, ISBN, ISSN, collana, genere, tag, note, negozio, «Preso da» e «A chi», e mostra i volumi che contengono tutte le parole. La X svuota la casella.\n\nSotto la ricerca ci sono i filtri, su una riga sola: se non ci stanno tutti, sul bordo compare una freccia; toccala, o trascina la riga di lato, per vedere gli altri.\n• «Tutti»: tutti i volumi, compresi quelli letti in prestito e ceduti, tranne quelli della lista desideri;\n• «Libri» e «Riviste»: lo stesso, solo libri o solo riviste;\n• «Da leggere»: quelli non ancora segnati come letti, tuoi o presi in prestito;\n• «Letti»: tutti quelli che hai letto, tuoi, presi in prestito o ceduti;\n• «In prestito»: quelli prestati a qualcuno; se per qualcuno la data di restituzione è passata, accanto compare «In ritardo»;\n• «Desideri»: la lista desideri;\n• «Letti in prestito» e «Ceduti»: vedi «Libri letti in prestito, ceduti e desiderati».\n\nSe usi i tag, il pulsante «Tag» mostra solo i volumi con il tag che scegli; tocca la X sul tag per togliere il filtro. Ricerca, filtri e tag si possono usare insieme.'**
  String get guideSearch;

  /// No description provided for @guideBulkTitle.
  ///
  /// In it, this message translates to:
  /// **'Modificare più volumi insieme'**
  String get guideBulkTitle;

  /// No description provided for @guideBulk.
  ///
  /// In it, this message translates to:
  /// **'In «Libri» tocca «Seleziona», oppure tieni premuto un volume, e tocca i volumi da scegliere. «Seleziona tutti» sceglie tutti quelli che vedi nell\'elenco: puoi prima cercare o filtrare. Poi tocca «Modifica» in basso e scegli cosa fare:\n• «Sposta in un ripiano o luogo»: i volumi vanno in fondo a destra, nell\'ordine in cui li hai scelti;\n• «Condividi»: un\'immagine o un catalogo PDF di quei volumi, vedi «Condividere la biblioteca: immagini e catalogo PDF»;\n• «Colore del dorso» e «Altezza e spessore»;\n• «Cerca le misure nei cataloghi», per i libri con ISBN di cui manca l\'altezza;\n• «Dati di acquisto»: lo stesso negozio, la stessa data o lo stesso prezzo per tutti (quello che lasci vuoto non cambia), oppure «Cancella i dati di acquisto da tutti»;\n• «Aggiungi un tag» o «Togli un tag»;\n• «Cambia stato»: «Ce l\'ho», «Letto in prestito», «Ceduto» o «Lista desideri», per esempio per segnare come ceduta una scatola di libri regalati;\n• «Segna come letti» o «Segna come da leggere»;\n• «Elimina», che non si può annullare.\n\nPer uscire dalla selezione tocca la X in alto (o premi Esc).'**
  String get guideBulk;

  /// No description provided for @guideStatsTitle.
  ///
  /// In it, this message translates to:
  /// **'Statistiche: quanti libri hai e quanti ne leggi'**
  String get guideStatsTitle;

  /// No description provided for @guideStats.
  ///
  /// In it, this message translates to:
  /// **'In ⋮ › Statistiche vedi quanti volumi hai in casa, quanti ne hai letti e quanti sono da leggere, prestati o desiderati. Sotto ci sono i libri letti ogni anno, i voti e, per i volumi in casa, i generi, gli autori e gli editori più presenti, le lingue, gli anni di pubblicazione, le stanze in cui stanno e la spesa per gli acquisti.\n\nUn libro conta in un anno se ha la data di lettura: la scegli nella scheda con «Aggiungi la data», o arriva con un\'importazione. Se la biblioteca è di più persone, tocca un nome per vedere le letture di quella sola.\n\nI conti si fanno sul dispositivo e non vanno da nessuna parte.'**
  String get guideStats;

  /// No description provided for @guidePlacesTitle.
  ///
  /// In it, this message translates to:
  /// **'Descrivere la casa: stanze, mobili e ripiani'**
  String get guidePlacesTitle;

  /// No description provided for @guidePlaces.
  ///
  /// In it, this message translates to:
  /// **'Nella sezione «Librerie» si scende di livello: stanza › mobile › ripiano. Il pulsante «Aggiungi» aggiunge quello che serve dove ti trovi: all\'inizio le stanze («Aggiungi stanza»), poi in ogni stanza i mobili. Su uno schermo piccolo è in basso a destra; su uno schermo grande è in alto, accanto al titolo, e c\'è anche il riquadro tratteggiato in fondo all\'elenco.\n\nIn cima a «Librerie», e dentro ogni stanza, scegli come vedere i luoghi: «Elenco», oppure «Tutta la casa» («Tutta la stanza» dentro una stanza), con i mobili di ogni stanza disegnati uno accanto all\'altro, tutti alla stessa scala. Tocca un ripiano per vederlo da vicino, o il nome di un mobile per aprirlo. La scelta resta salvata su questo dispositivo.\n\nQuando aggiungi un mobile, scegli che cos\'è toccando il suo disegno:\n• «Libreria»: un mobile con colonne e ripiani; indica quante colonne e quanti ripiani ha, e le misure di massima;\n• «Mensole»: mensole appese a una parete, senza un mobile intorno;\n• «Scaffale», «Scrivania», «Comodino», «Armadio», «Credenza», «Vetrinetta», «Cassettiera», «Baule» e «Portariviste»: ognuno ha la sua forma; indica le misure di massima e quanti ripiani, vani, cassetti o tasche ha;\n• «Altro»: una scatola o un altro luogo, senza disegno.\n\nIn questi mobili i volumi stanno dove li metti davvero: sul piano della scrivania o del comodino, in un vano, dentro il baule o in un cassetto, che nel disegno si apre quando contiene qualcosa. In un portariviste le riviste si vedono di fronte, con la copertina.\n\nUn mobile che hai già può cambiare forma: aprilo e tocca «Tipo di mobile», sotto il disegno o nel menu ⋮ accanto al nome, scegli che mobile è e tocca «Disegna così». I volumi restano: dall\'alto in basso, i ripiani di prima diventano le parti del nuovo disegno. Da lì si cambia anche quanti cassetti, ripiani o tasche ha.\n\nPer passare da mensole a libreria, o da libreria a mensole, scegli l\'altra in «Tipo di mobile», oppure in cima a «Misure e posizione dei ripiani»: i ripiani, le misure e i libri restano come sono, cambia solo il mobile disegnato intorno.\n\nSe dei volumi sono nel mobile ma in nessuna delle sue parti, nel disegno non si vedono: la pagina del mobile te lo dice, e con un tocco li metti nella prima parte.\n\nIl nome puoi scriverlo o toccarne uno pronto (Soggiorno, Studio, Camera da letto…); se c\'è già un luogo con quel nome, Katáloga aggiunge un numero. Per un mobile disegnato il nome è già scritto («Libreria», «Scrivania», «Scrivania 2»…): puoi tenerlo e andare avanti, oppure scriverci sopra.\n\nPer librerie e mensole si apre subito la schermata delle misure: per ogni ripiano la larghezza, l\'altezza libera sopra il piano e la posizione (da sinistra o da destra, e da terra), in centimetri. Il ripiano su cui stai scrivendo è evidenziato nel disegno. Puoi aggiungere o togliere ripiani e, per una libreria ad angolo, «Aggiungi un lato ad angolo». Le misure si cambiano quando vuoi con «Misure e posizione dei ripiani»; per gli altri mobili il pulsante si chiama «Misure del mobile» e, cambiando larghezza e altezza, le parti si adattano.\n\nI ripiani hanno un nome automatico: «Ripiano 1», «Ripiano 2»… dall\'alto in basso, «Mensola 1», «Mensola 2»… per le mensole a parete, e «Sul piano», «Cassetto 1», «Vano 1» o «Tasca 1» negli altri mobili. Nella stessa schermata delle misure puoi dare a ogni ripiano un nome tuo, tutti insieme, nel campo «Nome (facoltativo)»; se lo lasci vuoto resta quello automatico.\n\nPer cambiare il nome di un luogo tocca il nome in cima alla pagina, o la matita accanto. Il menu ⋮ accanto al nome serve anche a cambiarne le misure (o a disegnarlo, se è un «Altro»), a sceglierne i colori e a eliminarlo. Eliminando un luogo si eliminano anche quelli che contiene; i volumi che c\'erano passano al luogo di sopra, o restano senza posizione se elimini una stanza. Il percorso sotto il titolo ti riporta ai livelli di sopra.'**
  String get guidePlaces;

  /// No description provided for @guideBookcaseTitle.
  ///
  /// In it, this message translates to:
  /// **'La libreria disegnata e il ripiano da vicino'**
  String get guideBookcaseTitle;

  /// No description provided for @guideBookcase.
  ///
  /// In it, this message translates to:
  /// **'Aprendo una libreria o un gruppo di mensole vedi il disegno in scala, con i dorsi dei volumi sui ripiani. In una libreria ad angolo puoi passare dalla vista dell\'angolo com\'è a quella con i lati aperti, uno accanto all\'altro. Tocca un dorso per aprire il volume, oppure un ripiano per vederlo da vicino.\n\nCon «Colori», sotto il disegno, scegli i colori del mobile: la struttura (fianchi, cappello e zoccolo), i ripiani, il fondo e, per le mensole a parete, le mensole e il muro dietro. Tocca un colore e il disegno cambia subito; «Altro colore…» ne fa scegliere uno qualsiasi e «Rimetti i colori originali» torna a quelli di sempre. I colori valgono per quel mobile, si salvano con «Salva» e passano agli altri dispositivi con la sincronizzazione.\n\nNel ripiano da vicino, sotto il disegno della libreria con il ripiano evidenziato, ci sono le sue misure: larghezza e altezza libera sopra il piano (per una mensola senza niente sopra, solo la larghezza). Le stesse misure le vedi quando scegli il ripiano di un libro in «Modifica». Poi ci sono i dorsi in fila, le impostazioni del ripiano e l\'elenco «Da sinistra a destra». Le impostazioni sono:\n• «Ripiano pieno»: accendilo se i libri registrati occupano davvero tutta la larghezza del ripiano. Nel disegno i dorsi si allargano fino a riempirlo, e Katáloga impara quanto sono spessi i tuoi libri: la taratura vale poi per il disegno di tutti i ripiani;\n• «Libri allineati»: a sinistra, al centro o a destra.'**
  String get guideBookcase;

  /// No description provided for @guideMoveTitle.
  ///
  /// In it, this message translates to:
  /// **'Spostare i libri trascinandoli'**
  String get guideMoveTitle;

  /// No description provided for @guideMove.
  ///
  /// In it, this message translates to:
  /// **'Puoi cambiare l\'ordine dei libri, e spostarli da un ripiano all\'altro, trascinandoli: col dito tieni premuto il libro un attimo e poi muovilo, col mouse prendilo e spostalo.\n• Sullo stesso ripiano: nel ripiano da vicino trascina un dorso, o una riga dell\'elenco «Da sinistra a destra», nel punto in cui deve stare. Dai puntini a destra della riga si trascina subito, anche col dito.\n• Su un altro ripiano: nel disegno della libreria trascina il dorso sul nuovo ripiano; dal ripiano da vicino, trascinalo sul disegno in alto.\n\nQuando un libro cambia ripiano compare «Annulla», per rimetterlo dov\'era. Per spostare molti libri insieme vedi «Modificare più volumi insieme», e per metterli nell\'ordine di una foto vedi «Sistemare i libri da una foto dello scaffale»; per portarne uno in un altro mobile o in un\'altra stanza usa «Sposta» nella sua scheda.'**
  String get guideMove;

  /// No description provided for @guideSpinesTitle.
  ///
  /// In it, this message translates to:
  /// **'Dorsi, misure e colori'**
  String get guideSpinesTitle;

  /// No description provided for @guideSpines.
  ///
  /// In it, this message translates to:
  /// **'Nei disegni ogni dorso è alto e spesso come il libro vero. Se le misure non si conoscono, Katáloga le stima: l\'altezza è uguale per tutti i libri (21 cm, 28 per le riviste) e lo spessore dipende dal numero di pagine, se lo conosci. Le misure puoi scriverle tu in «Modifica» (altezza e spessore in centimetri), oppure arrivano dai cataloghi con la ricerca per ISBN. Per i libri che hai già, usa «Cerca le misure nei cataloghi» (vedi «Modificare più volumi insieme»).\n\nSe c\'è la copertina, il colore del dorso è preso da lì («Automatico»). Puoi sceglierne un altro in «Modifica», alla voce «Colore del dorso», oppure per più volumi insieme.'**
  String get guideSpines;

  /// No description provided for @guideBackupTitle.
  ///
  /// In it, this message translates to:
  /// **'Backup e ripristino'**
  String get guideBackupTitle;

  /// No description provided for @guideBackup.
  ///
  /// In it, this message translates to:
  /// **'I tuoi dati stanno su questo dispositivo. Per non perderli salva spesso un backup con ⋮ › Salva un backup: è un file .zip con tutti i libri, le riviste, i luoghi e le copertine. Scegli dove salvarlo (dal sito, il browser lo scarica tra i download) e tienine una copia anche fuori dal dispositivo, per esempio su una chiavetta o nel cloud. Quando ci sono modifiche non ancora salvate in un backup, in cima a «Libri» compare un promemoria con il pulsante «Salva backup»: appena il backup è salvato, sparisce.\n\nPer tornare a un backup usa ⋮ › Ripristina da un backup e scegli il file .zip. Katáloga ti mostra cosa contiene e chiede conferma, perché il ripristino sostituisce tutto quello che c\'è ora nell\'app.\n\nCon un backup puoi anche portare la biblioteca su un altro dispositivo, o dal sito all\'app Android e viceversa. Il backup automatico di Android non copia Katáloga: per passare a un nuovo dispositivo usa un backup di Katáloga o la sincronizzazione con Google Drive.'**
  String get guideBackup;

  /// No description provided for @guideExportTitle.
  ///
  /// In it, this message translates to:
  /// **'Esportare un elenco in CSV, per Excel'**
  String get guideExportTitle;

  /// No description provided for @guideExport.
  ///
  /// In it, this message translates to:
  /// **'Con ⋮ › Esporta un elenco salvi un file CSV con i dati scritti di tutti i volumi, una riga per volume: titolo, autori, editore, ISBN, posto, stato, letture, voti, prestiti, acquisti, note e gli altri campi. Lo apri con Excel, LibreOffice o Fogli Google, per stamparlo, contare o cercare a modo tuo.\n\nLo stesso file si può importare di nuovo con ⋮ › Importa libri. L\'importazione aggiunge i libri che mancano, ma non cambia quelli che ci sono già.\n\nUn elenco non è un backup: copertine, colori e mobili disegnati non ci sono. Per non perdere niente usa ⋮ › Salva un backup. Nel file ci sono anche le tue note, i prezzi, la posizione in casa e i nomi delle persone (lettori, proprietari, prestiti): tienilo presente prima di darlo ad altri. Per mostrare i tuoi libri a qualcuno c\'è ⋮ › Condividi la biblioteca.'**
  String get guideExport;

  /// No description provided for @guideShareTitle.
  ///
  /// In it, this message translates to:
  /// **'Condividere la biblioteca: immagini e catalogo PDF'**
  String get guideShareTitle;

  /// No description provided for @guideShare.
  ///
  /// In it, this message translates to:
  /// **'In ⋮ › Condividi la biblioteca prepari qualcosa di bello da mandare agli amici. In alto scegli che cosa:\n• «Scaffale»: un\'immagine con i dorsi dei tuoi libri in una libreria disegnata;\n• «Copertine»: un\'immagine con tutte le copertine, una accanto all\'altra;\n• «Catalogo»: un file PDF da sfogliare o stampare, con copertina, titolo, autore, editore e anno di ogni volume.\n\nSotto scegli quali libri mostrare: quelli in casa, i letti, i preferiti, la lista desideri, oppure «Li scelgo io…». Puoi cambiare il titolo, l\'ordine (anche per colore, nelle immagini) e il formato. L\'anteprima è proprio l\'immagine che manderai. Se i libri sono tanti, in un\'immagine non ci stanno tutti: Katáloga ti dice quanti restano fuori.\n\n«Condividi» apre le app del tuo dispositivo, per esempio messaggi o email; «Salva» tiene il file per te. Dove il browser non sa condividere i file c\'è solo «Salva».\n\nNelle immagini ci sono solo i libri. Nel catalogo voto, posizione in casa, note, prestiti e prezzi restano fuori finché non li scegli tu, e i lettori e i proprietari non ci sono mai. Tutto si crea sul dispositivo e Katáloga non lo riceve. Le copertine sono di editori e autori: usale per parlare dei tuoi libri, non per vendere.'**
  String get guideShare;

  /// No description provided for @guideSyncTitle.
  ///
  /// In it, this message translates to:
  /// **'Sincronizzazione con Google Drive'**
  String get guideSyncTitle;

  /// No description provided for @guideSync.
  ///
  /// In it, this message translates to:
  /// **'Per avere la stessa biblioteca su tutti i tuoi dispositivi, apri ⋮ › Sincronizzazione nel cloud e tocca «Collega Google Drive»: scegli il tuo account Google e consenti l\'accesso ai file creati da Katáloga. La biblioteca viene copiata nel tuo Drive, in una cartella «Katáloga»; Katáloga non vede gli altri tuoi file.\n\nDa quel momento si sincronizza da sola: all\'apertura, pochi secondi dopo ogni modifica e quando torni nell\'app. La nuvola in alto in «Libri» mostra se è tutto sincronizzato; toccandola apri la pagina della sincronizzazione. Nel browser Google chiede conferma una volta ogni ora: quando serve, la nuvola si colora e basta toccarla.\n\nSugli altri dispositivi collega lo stesso account Google. Se lì c\'è già una biblioteca diversa, Katáloga ti chiede se unire le due (consigliato), usare quella del Drive o quella del dispositivo. Se cambi lo stesso libro su due dispositivi, le modifiche si uniscono. Se nel Drive mancano molti volumi che sul dispositivo ci sono, Katáloga ti chiede cosa fare prima di toglierli.\n\nPuoi scollegare il Drive quando vuoi, dalla stessa pagina: i libri restano sia sul dispositivo sia nel Drive.'**
  String get guideSync;

  /// No description provided for @guideImportTitle.
  ///
  /// In it, this message translates to:
  /// **'Importare i libri da un\'altra app o da un elenco'**
  String get guideImportTitle;

  /// No description provided for @guideImport.
  ///
  /// In it, this message translates to:
  /// **'Se hai già un elenco dei tuoi libri, in un\'altra app o in un foglio Excel, scegli ⋮ › Importa libri (o il pulsante che compare quando la biblioteca è vuota). Puoi scegliere un file, incollare un elenco oppure partire da una foto (vedi «Sistemare i libri da una foto dello scaffale»).\n\nKatáloga sa leggere:\n• l\'esportazione di Goodreads (file .csv): arrivano anche letture, voti, recensioni e scaffali, che diventano tag. Per i libri «to-read» scegli tu se vanno nella lista desideri;\n• l\'esportazione di LibraryThing (testo separato da tabulazioni o .csv): arrivano anche raccolte, voti, tag, acquisti e prestiti;\n• l\'esportazione in CSV di HandyLib: vedi «Importare da HandyLib»;\n• un foglio Excel (.xlsx) o un file CSV fatto da te o da un\'altra app: basta una riga con i nomi delle colonne e una colonna «Titolo». Le altre colonne, come autore, editore, ISBN, anno, collana, genere, note o voto, si riconoscono dal nome;\n• l\'elenco CSV di Katáloga: vedi «Esportare un elenco in CSV, per Excel»;\n• il backup di Bibliophilia (file .zip o .sqlite) e i suoi dati recuperati (.json).\n\nPrima di aggiungere i libri di un elenco li vedi tutti e scegli quali tenere: quelli che hai già sono segnati e restano fuori, se non li scegli tu. Con «Dove metterli» finiscono subito nel posto giusto. Se hai sbagliato file, tocca «Annulla» subito dopo.\n\nUn ISBN con le cifre sbagliate non viene importato. Se l\'elenco stesso dice che qualcuno è da verificare, scegli tu se usarlo; se no, lo trovi scritto nelle note.\n\nSe Katáloga non sa leggere un file te lo dice, e con «Segnala» puoi chiedere di aggiungere quel formato. Alcuni backup si possono importare solo dall\'app Android e non dal sito. Per un backup di Katáloga usa invece ⋮ › Ripristina da un backup.'**
  String get guideImport;

  /// No description provided for @guidePhotoTitle.
  ///
  /// In it, this message translates to:
  /// **'Sistemare i libri da una foto dello scaffale'**
  String get guidePhotoTitle;

  /// No description provided for @guidePhoto.
  ///
  /// In it, this message translates to:
  /// **'Se i tuoi libri sono già in Katáloga ma non hanno un posto, o sono in un altro ordine, puoi sistemarli tutti insieme partendo da una foto. Katáloga non legge le foto da sola: lo fa un assistente AI a tua scelta, che scrive l\'elenco dei libri; tu lo riporti in Katáloga.\n• Scegli ⋮ › Sistema i libri da una foto, oppure la stessa voce nel menu ⋮ accanto al nome di un mobile o di un ripiano: così il posto è già scelto.\n• Fotografa lo scaffale, con i dorsi leggibili. Se il mobile ha più colonne, fai una foto per colonna.\n• Tocca «Copia la richiesta», incollala nell\'assistente AI insieme alla foto e aspetta l\'elenco.\n• Riporta l\'elenco con «Scegli un file» o «Incolla un elenco».\n\nPoi dici a Katáloga dove sono quei libri. Il ripiano 1 della foto è quello più in alto: scegli a quale dei tuoi corrisponde, e quelli sotto si abbinano da soli, scendendo. Se un abbinamento non va bene, toccalo e cambialo.\n\nPrima di spostare qualcosa vedi i libri riconosciuti, quelli da controllare e quelli che non sono nella tua biblioteca, che puoi aggiungere. Tocca una riga per indicare tu quale libro è. Con «Sistema» i libri vanno sui ripiani nell\'ordine della foto: di quelli che hai già cambia solo il posto. I libri del ripiano che nella foto non ci sono restano, a destra degli altri. Con «Annulla» torna tutto com\'era.\n\nLa foto la mandi tu all\'assistente AI, secondo le condizioni di quel servizio: Katáloga non la riceve e non la invia. Prima di mandarla controlla che non si vedano persone, documenti o altre cose personali. Un assistente può sbagliare: controlla i libri prima di confermare.'**
  String get guidePhoto;

  /// No description provided for @guideHandyLibTitle.
  ///
  /// In it, this message translates to:
  /// **'Importare da HandyLib'**
  String get guideHandyLibTitle;

  /// No description provided for @guideHandyLib.
  ///
  /// In it, this message translates to:
  /// **'Da HandyLib puoi portare in Katáloga tutti i tuoi libri. In HandyLib esporta la biblioteca in formato CSV (il backup di HandyLib, invece, Katáloga non lo sa leggere); poi in Katáloga scegli ⋮ › Importa libri e indica il file .csv. Prima di importare, Katáloga ti dice quanti libri ha trovato e ti ricorda come li tratta:'**
  String get guideHandyLib;

  /// No description provided for @guideLanguageTitle.
  ///
  /// In it, this message translates to:
  /// **'Lingua'**
  String get guideLanguageTitle;

  /// No description provided for @guideLanguage.
  ///
  /// In it, this message translates to:
  /// **'Katáloga è in italiano e in inglese, e di solito segue la lingua del dispositivo. Per cambiarla tocca una delle bandierine in alto in «Libri», oppure apri ⋮ › Lingua, dove puoi anche tornare a «Come il dispositivo». La scelta vale solo per il dispositivo su cui la fai.'**
  String get guideLanguage;

  /// No description provided for @guideDevicesTitle.
  ///
  /// In it, this message translates to:
  /// **'Sito, app Android e computer'**
  String get guideDevicesTitle;

  /// No description provided for @guideDevices.
  ///
  /// In it, this message translates to:
  /// **'Katáloga funziona come app Android e come sito, https://giaflogit.github.io/kataloga/, con le stesse funzioni. Dal menu del browser puoi aggiungere il sito alla schermata Home o installarlo come un\'app. Sul sito i dati stanno nella memoria del browser: se la cancelli, la biblioteca sparisce, quindi anche lì salva spesso un backup.\n\nOgni dispositivo, e ogni browser, ha la sua biblioteca: per avere la stessa dappertutto usa la sincronizzazione con Google Drive, oppure un backup e un ripristino.\n\nSugli schermi larghi (tablet, Chromebook, computer) l\'elenco e la scheda del volume stanno affiancati e le sezioni sono a sinistra. Con il mouse i libri si trascinano subito, senza tenere premuto. Dalla tastiera: Ctrl+F per cercare, Ctrl+N per aggiungere un volume, Esc per uscire dalla selezione.'**
  String get guideDevices;

  /// No description provided for @guideInfoTitle.
  ///
  /// In it, this message translates to:
  /// **'Privacy, note legali e contatti'**
  String get guideInfoTitle;

  /// No description provided for @guideInfo.
  ///
  /// In it, this message translates to:
  /// **'Nel menu ⋮ di «Libri» trovi anche:\n• ⋮ › Privacy: quali dati usa Katáloga e chi li vede, con l\'interruttore della ricerca online;\n• ⋮ › Note legali: l\'esclusione di garanzia e i limiti di responsabilità;\n• ⋮ › Suggerimenti: per mandare un\'idea, segnalare un problema o chiedere di importare i libri da un\'altra app;\n• ⋮ › Informazioni e versione: il numero di versione (utile se segnali un problema), il codice sorgente e le licenze.\n\n⋮ › Suggerimenti prepara il messaggio e lo apre nella tua app di posta: lo rileggi e lo invii tu. Se preferisci, scrivi direttamente a giaflogit@gmail.com.'**
  String get guideInfo;

  /// No description provided for @sideWallShelfName.
  ///
  /// In it, this message translates to:
  /// **'Lato {side}, mensola {index}'**
  String sideWallShelfName(String side, String index);

  /// No description provided for @colorsButton.
  ///
  /// In it, this message translates to:
  /// **'Colori'**
  String get colorsButton;

  /// No description provided for @colorsOf.
  ///
  /// In it, this message translates to:
  /// **'Colori di \"{name}\"'**
  String colorsOf(String name);

  /// No description provided for @colorsHelp.
  ///
  /// In it, this message translates to:
  /// **'Tocca un colore: il disegno cambia subito. I colori valgono per questo mobile e si salvano con «Salva».'**
  String get colorsHelp;

  /// No description provided for @colorPartFrame.
  ///
  /// In it, this message translates to:
  /// **'Struttura del mobile'**
  String get colorPartFrame;

  /// No description provided for @colorPartFrameHelp.
  ///
  /// In it, this message translates to:
  /// **'Fianchi, cappello, zoccolo e divisori tra le colonne'**
  String get colorPartFrameHelp;

  /// No description provided for @colorPartShelves.
  ///
  /// In it, this message translates to:
  /// **'Ripiani'**
  String get colorPartShelves;

  /// No description provided for @colorPartBack.
  ///
  /// In it, this message translates to:
  /// **'Fondo del mobile'**
  String get colorPartBack;

  /// No description provided for @colorPartWallShelves.
  ///
  /// In it, this message translates to:
  /// **'Mensole a parete'**
  String get colorPartWallShelves;

  /// No description provided for @colorPartWall.
  ///
  /// In it, this message translates to:
  /// **'Muro'**
  String get colorPartWall;

  /// No description provided for @colorPartWallHelp.
  ///
  /// In it, this message translates to:
  /// **'Il muro dietro le mensole'**
  String get colorPartWallHelp;

  /// No description provided for @colorOriginal.
  ///
  /// In it, this message translates to:
  /// **'Originale'**
  String get colorOriginal;

  /// No description provided for @colorSameAsFrame.
  ///
  /// In it, this message translates to:
  /// **'Come la struttura'**
  String get colorSameAsFrame;

  /// No description provided for @colorOther.
  ///
  /// In it, this message translates to:
  /// **'Altro colore…'**
  String get colorOther;

  /// No description provided for @colorsReset.
  ///
  /// In it, this message translates to:
  /// **'Rimetti i colori originali'**
  String get colorsReset;

  /// No description provided for @colorPickerTitle.
  ///
  /// In it, this message translates to:
  /// **'Scegli un colore'**
  String get colorPickerTitle;

  /// No description provided for @colorHue.
  ///
  /// In it, this message translates to:
  /// **'Tinta'**
  String get colorHue;

  /// No description provided for @colorSaturation.
  ///
  /// In it, this message translates to:
  /// **'Intensità'**
  String get colorSaturation;

  /// No description provided for @colorBrightness.
  ///
  /// In it, this message translates to:
  /// **'Luminosità'**
  String get colorBrightness;

  /// No description provided for @colorCode.
  ///
  /// In it, this message translates to:
  /// **'Codice del colore'**
  String get colorCode;

  /// No description provided for @colorCodeError.
  ///
  /// In it, this message translates to:
  /// **'Scrivi un codice come #6B4423'**
  String get colorCodeError;

  /// No description provided for @colorWalnut.
  ///
  /// In it, this message translates to:
  /// **'Noce'**
  String get colorWalnut;

  /// No description provided for @colorWenge.
  ///
  /// In it, this message translates to:
  /// **'Wengé'**
  String get colorWenge;

  /// No description provided for @colorCherry.
  ///
  /// In it, this message translates to:
  /// **'Ciliegio'**
  String get colorCherry;

  /// No description provided for @colorOak.
  ///
  /// In it, this message translates to:
  /// **'Rovere'**
  String get colorOak;

  /// No description provided for @colorLightOak.
  ///
  /// In it, this message translates to:
  /// **'Rovere chiaro'**
  String get colorLightOak;

  /// No description provided for @colorBirch.
  ///
  /// In it, this message translates to:
  /// **'Betulla'**
  String get colorBirch;

  /// No description provided for @colorLightGrey.
  ///
  /// In it, this message translates to:
  /// **'Grigio chiaro'**
  String get colorLightGrey;

  /// No description provided for @colorSage.
  ///
  /// In it, this message translates to:
  /// **'Verde salvia'**
  String get colorSage;

  /// No description provided for @colorIvory.
  ///
  /// In it, this message translates to:
  /// **'Avorio'**
  String get colorIvory;

  /// No description provided for @colorPearlGrey.
  ///
  /// In it, this message translates to:
  /// **'Grigio perla'**
  String get colorPearlGrey;

  /// No description provided for @colorDove.
  ///
  /// In it, this message translates to:
  /// **'Tortora'**
  String get colorDove;

  /// No description provided for @colorPaleYellow.
  ///
  /// In it, this message translates to:
  /// **'Giallo tenue'**
  String get colorPaleYellow;

  /// No description provided for @colorOldRose.
  ///
  /// In it, this message translates to:
  /// **'Rosa antico'**
  String get colorOldRose;

  /// No description provided for @colorTerracotta.
  ///
  /// In it, this message translates to:
  /// **'Terracotta'**
  String get colorTerracotta;

  /// No description provided for @colorNightBlue.
  ///
  /// In it, this message translates to:
  /// **'Blu notte'**
  String get colorNightBlue;

  /// No description provided for @shelfNameField.
  ///
  /// In it, this message translates to:
  /// **'Nome (facoltativo)'**
  String get shelfNameField;

  /// No description provided for @shelfNameAutoHelp.
  ///
  /// In it, this message translates to:
  /// **'Se lo lasci vuoto: «{name}»'**
  String shelfNameAutoHelp(String name);

  /// No description provided for @placeSuggestionsLabel.
  ///
  /// In it, this message translates to:
  /// **'Oppure tocca un nome:'**
  String get placeSuggestionsLabel;

  /// No description provided for @placeSuggestions.
  ///
  /// In it, this message translates to:
  /// **'{level, select, room{Soggiorno|Studio|Camera da letto|Cameretta|Camera degli ospiti|Ingresso|Corridoio|Cucina|Sala da pranzo|Mansarda|Taverna|Cantina|Garage|Ufficio} furniture{Libreria|Libreria grande|Libreria piccola|Mensole|Scaffale|Scrivania|Comodino|Armadio|Credenza|Vetrinetta|Cassettiera|Baule|Portariviste} other{Ripiano in alto|Ripiano in mezzo|Ripiano in basso|Cassetto|Anta sinistra|Anta destra|Scatola}}'**
  String placeSuggestions(String level);

  /// No description provided for @defaultBookcaseName.
  ///
  /// In it, this message translates to:
  /// **'Libreria'**
  String get defaultBookcaseName;

  /// No description provided for @defaultWallShelvesName.
  ///
  /// In it, this message translates to:
  /// **'Mensole'**
  String get defaultWallShelvesName;

  /// No description provided for @peopleMenu.
  ///
  /// In it, this message translates to:
  /// **'Lettori'**
  String get peopleMenu;

  /// No description provided for @peopleIntro.
  ///
  /// In it, this message translates to:
  /// **'Se la biblioteca è di più persone, per esempio una coppia o una famiglia, scrivi qui i nomi dei lettori. Nella scheda di ogni volume potrai indicare, se vuoi, di chi è e chi l\'ha letto, con la data.\n\nÈ tutto facoltativo: finché l\'elenco è vuoto, il resto di Katáloga resta com\'è.'**
  String get peopleIntro;

  /// No description provided for @peoplePrivacy.
  ///
  /// In it, this message translates to:
  /// **'I nomi restano nella tua biblioteca, come quelli di «Prestato a»: sul dispositivo, nei backup che salvi tu e, se la colleghi, nel tuo Google Drive. Non vanno mai ai cataloghi online.'**
  String get peoplePrivacy;

  /// No description provided for @peopleSyncHint.
  ///
  /// In it, this message translates to:
  /// **'Per avere la stessa biblioteca sui dispositivi di tutti, collegate ⋮ › Sincronizzazione nel cloud con lo stesso account Google.'**
  String get peopleSyncHint;

  /// No description provided for @peopleEmpty.
  ///
  /// In it, this message translates to:
  /// **'Nessun lettore: la biblioteca è di una persona sola.'**
  String get peopleEmpty;

  /// No description provided for @peopleAdd.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi un lettore'**
  String get peopleAdd;

  /// No description provided for @peopleName.
  ///
  /// In it, this message translates to:
  /// **'Nome'**
  String get peopleName;

  /// No description provided for @peopleNameHint.
  ///
  /// In it, this message translates to:
  /// **'Per esempio «Anna» o «Nonna Pia»'**
  String get peopleNameHint;

  /// No description provided for @peopleRename.
  ///
  /// In it, this message translates to:
  /// **'Cambia nome'**
  String get peopleRename;

  /// No description provided for @peopleRenameHint.
  ///
  /// In it, this message translates to:
  /// **'Il nome cambia anche in tutti i volumi.'**
  String get peopleRenameHint;

  /// No description provided for @peopleRemove.
  ///
  /// In it, this message translates to:
  /// **'Togli dall\'elenco'**
  String get peopleRemove;

  /// No description provided for @peopleRemoveTitle.
  ///
  /// In it, this message translates to:
  /// **'Togliere {name}?'**
  String peopleRemoveTitle(String name);

  /// No description provided for @peopleRemoveText.
  ///
  /// In it, this message translates to:
  /// **'Il nome sarà tolto dall\'elenco e da tutti i volumi («Di chi è» e «Letto da»). I volumi restano in biblioteca.'**
  String get peopleRemoveText;

  /// No description provided for @peopleExists.
  ///
  /// In it, this message translates to:
  /// **'{name} è già nell\'elenco.'**
  String peopleExists(String name);

  /// No description provided for @peopleCounts.
  ///
  /// In it, this message translates to:
  /// **'Suoi: {owned} · Letti: {read}'**
  String peopleCounts(int owned, int read);

  /// No description provided for @fieldOwners.
  ///
  /// In it, this message translates to:
  /// **'Di chi è'**
  String get fieldOwners;

  /// No description provided for @fieldReadBy.
  ///
  /// In it, this message translates to:
  /// **'Letto da'**
  String get fieldReadBy;

  /// No description provided for @householdSection.
  ///
  /// In it, this message translates to:
  /// **'Di chi è e chi l\'ha letto'**
  String get householdSection;

  /// No description provided for @ownersHelper.
  ///
  /// In it, this message translates to:
  /// **'Nessuno scelto: non indicato. Si possono scegliere anche più persone.'**
  String get ownersHelper;

  /// No description provided for @readByHelper.
  ///
  /// In it, this message translates to:
  /// **'Tocca chi l\'ha letto e, se vuoi, scegli quando. Il volume conta come «Letto» se l\'ha letto almeno una persona.'**
  String get readByHelper;

  /// No description provided for @notSpecified.
  ///
  /// In it, this message translates to:
  /// **'Non indicato'**
  String get notSpecified;

  /// No description provided for @readNobodySaid.
  ///
  /// In it, this message translates to:
  /// **'Segnato come letto, senza dire da chi.'**
  String get readNobodySaid;

  /// No description provided for @filterPeople.
  ///
  /// In it, this message translates to:
  /// **'Lettori'**
  String get filterPeople;

  /// No description provided for @peopleFilterTitle.
  ///
  /// In it, this message translates to:
  /// **'Mostra solo i volumi'**
  String get peopleFilterTitle;

  /// No description provided for @filterOwnedBy.
  ///
  /// In it, this message translates to:
  /// **'Di {name}'**
  String filterOwnedBy(String name);

  /// No description provided for @filterReadBy.
  ///
  /// In it, this message translates to:
  /// **'Letti da {name}'**
  String filterReadBy(String name);

  /// No description provided for @filterNotReadBy.
  ///
  /// In it, this message translates to:
  /// **'Non ancora letti da {name}'**
  String filterNotReadBy(String name);

  /// No description provided for @bulkOwners.
  ///
  /// In it, this message translates to:
  /// **'Di chi è'**
  String get bulkOwners;

  /// No description provided for @bulkOwnersHint.
  ///
  /// In it, this message translates to:
  /// **'La stessa persona (o le stesse) per tutti'**
  String get bulkOwnersHint;

  /// No description provided for @bulkReadBy.
  ///
  /// In it, this message translates to:
  /// **'Letto da'**
  String get bulkReadBy;

  /// No description provided for @bulkReadByHint.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi o togli una persona che li ha letti'**
  String get bulkReadByHint;

  /// No description provided for @bulkOwnersTitle.
  ///
  /// In it, this message translates to:
  /// **'Di chi sono i {count} volumi scelti?'**
  String bulkOwnersTitle(int count);

  /// No description provided for @bulkReadByTitle.
  ///
  /// In it, this message translates to:
  /// **'Chi ha letto i {count} volumi scelti?'**
  String bulkReadByTitle(int count);

  /// No description provided for @bulkReadByAdd.
  ///
  /// In it, this message translates to:
  /// **'Segna come letti da {name}'**
  String bulkReadByAdd(String name);

  /// No description provided for @bulkReadByRemove.
  ///
  /// In it, this message translates to:
  /// **'Togli {name} da «Letto da»'**
  String bulkReadByRemove(String name);

  /// No description provided for @guidePeopleTitle.
  ///
  /// In it, this message translates to:
  /// **'Biblioteca condivisa: i lettori'**
  String get guidePeopleTitle;

  /// No description provided for @guidePeople.
  ///
  /// In it, this message translates to:
  /// **'Se in casa la biblioteca è di più persone, apri la sezione «Lettori» e scrivi i loro nomi. È facoltativo: finché l\'elenco è vuoto non cambia nulla.\n\nCon almeno un lettore:\n• nella scheda di ogni volume compaiono «Di chi è» (una o più persone, oppure nessuna se non vuoi indicarlo) e «Letto da», con un pulsante per ogni lettore: toccalo per segnare che l\'ha letto, poi «Aggiungi la data» se vuoi dire quando. Il volume conta come «Letto» se l\'ha letto almeno una persona;\n• nel modulo di modifica c\'è la sezione «Di chi è e chi l\'ha letto», con la data di lettura di ciascuno;\n• in «Libri» il pulsante «Lettori» mostra solo i volumi di una persona, quelli che ha letto o quelli che non ha ancora letto;\n• in «Modificare più volumi insieme» puoi indicare di chi sono o chi li ha letti, per tutti quelli scelti.\n\nNella sezione «Lettori» puoi cambiare il nome di un lettore (cambia anche nei volumi) o toglierlo (sparisce dai volumi, che restano in biblioteca).\n\nPer avere la stessa biblioteca sui dispositivi di tutti, collegate ⋮ › Sincronizzazione nel cloud con lo stesso account Google. I nomi restano nella biblioteca: sul dispositivo, nei backup e nel tuo Google Drive, mai nei cataloghi online.'**
  String get guidePeople;

  /// No description provided for @readersTab.
  ///
  /// In it, this message translates to:
  /// **'Lettori'**
  String get readersTab;

  /// No description provided for @readByOn.
  ///
  /// In it, this message translates to:
  /// **'{name}, {date}'**
  String readByOn(String name, String date);

  /// No description provided for @readByDate.
  ///
  /// In it, this message translates to:
  /// **'Letto da {name} il'**
  String readByDate(String name);

  /// No description provided for @readByNoDate.
  ///
  /// In it, this message translates to:
  /// **'quando? (facoltativo)'**
  String get readByNoDate;

  /// No description provided for @readMarked.
  ///
  /// In it, this message translates to:
  /// **'Segnato come letto da {name}.'**
  String readMarked(String name);

  /// No description provided for @readAddDate.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi la data'**
  String get readAddDate;

  /// No description provided for @readNobodySaidOn.
  ///
  /// In it, this message translates to:
  /// **'Segnato come letto il {date}, senza dire da chi.'**
  String readNobodySaidOn(String date);

  /// No description provided for @viewButton.
  ///
  /// In it, this message translates to:
  /// **'Vista'**
  String get viewButton;

  /// No description provided for @viewTitle.
  ///
  /// In it, this message translates to:
  /// **'Come vuoi vedere i libri?'**
  String get viewTitle;

  /// No description provided for @viewList.
  ///
  /// In it, this message translates to:
  /// **'Elenco'**
  String get viewList;

  /// No description provided for @viewRows.
  ///
  /// In it, this message translates to:
  /// **'Con copertina'**
  String get viewRows;

  /// No description provided for @viewCompact.
  ///
  /// In it, this message translates to:
  /// **'Compatto'**
  String get viewCompact;

  /// No description provided for @viewTable.
  ///
  /// In it, this message translates to:
  /// **'Tabella'**
  String get viewTable;

  /// No description provided for @viewGrid.
  ///
  /// In it, this message translates to:
  /// **'Copertine'**
  String get viewGrid;

  /// No description provided for @viewSort.
  ///
  /// In it, this message translates to:
  /// **'Ordina per'**
  String get viewSort;

  /// No description provided for @sortTitle.
  ///
  /// In it, this message translates to:
  /// **'Titolo'**
  String get sortTitle;

  /// No description provided for @sortAuthor.
  ///
  /// In it, this message translates to:
  /// **'Autore'**
  String get sortAuthor;

  /// No description provided for @sortYear.
  ///
  /// In it, this message translates to:
  /// **'Anno'**
  String get sortYear;

  /// No description provided for @sortAdded.
  ///
  /// In it, this message translates to:
  /// **'Data di aggiunta'**
  String get sortAdded;

  /// No description provided for @sortReverse.
  ///
  /// In it, this message translates to:
  /// **'Ordine inverso'**
  String get sortReverse;

  /// No description provided for @viewDetail.
  ///
  /// In it, this message translates to:
  /// **'Scheda del libro'**
  String get viewDetail;

  /// No description provided for @detailRight.
  ///
  /// In it, this message translates to:
  /// **'A destra'**
  String get detailRight;

  /// No description provided for @detailBottom.
  ///
  /// In it, this message translates to:
  /// **'Sotto'**
  String get detailBottom;

  /// No description provided for @detailFull.
  ///
  /// In it, this message translates to:
  /// **'A tutto schermo'**
  String get detailFull;

  /// No description provided for @viewDetailHint.
  ///
  /// In it, this message translates to:
  /// **'Sugli schermi larghi, come il computer. Con «A destra» e «Sotto» puoi anche trascinare il bordo tra l\'elenco e la scheda per dare più spazio all\'uno o all\'altra.'**
  String get viewDetailHint;

  /// No description provided for @viewDeviceNote.
  ///
  /// In it, this message translates to:
  /// **'La scelta vale solo per questo dispositivo.'**
  String get viewDeviceNote;

  /// No description provided for @colTitle.
  ///
  /// In it, this message translates to:
  /// **'Titolo'**
  String get colTitle;

  /// No description provided for @colAuthor.
  ///
  /// In it, this message translates to:
  /// **'Autore'**
  String get colAuthor;

  /// No description provided for @colPublisher.
  ///
  /// In it, this message translates to:
  /// **'Editore'**
  String get colPublisher;

  /// No description provided for @colYear.
  ///
  /// In it, this message translates to:
  /// **'Anno'**
  String get colYear;

  /// No description provided for @colPlace.
  ///
  /// In it, this message translates to:
  /// **'Posto'**
  String get colPlace;

  /// No description provided for @resizeTooltip.
  ///
  /// In it, this message translates to:
  /// **'Trascina per allargare o stringere'**
  String get resizeTooltip;

  /// No description provided for @guideViewTitle.
  ///
  /// In it, this message translates to:
  /// **'Scegliere come vedere i libri'**
  String get guideViewTitle;

  /// No description provided for @guideView.
  ///
  /// In it, this message translates to:
  /// **'In «Libri» tocca «Vista» per scegliere:\n• l\'elenco: «Con copertina» (com\'era finora), «Compatto» (una riga per libro, per vederne di più), «Tabella» (colonne con titolo, autore, editore, anno, posto e, se ci sono i lettori, chi l\'ha letto: tocca il nome di una colonna per ordinare) o «Copertine» (una griglia di copertine);\n• l\'ordine: per titolo, autore, anno o data di aggiunta, anche al contrario;\n• dove si apre la scheda del libro sugli schermi larghi: «A destra», «Sotto» oppure «A tutto schermo», così l\'elenco usa tutta la finestra.\n\nCon la scheda a destra o sotto puoi trascinare il bordo tra l\'elenco e la scheda. Le scelte valgono solo per il dispositivo su cui le fai.'**
  String get guideView;

  /// No description provided for @furnitureName.
  ///
  /// In it, this message translates to:
  /// **'{kind, select, bookcase{Libreria} wall{Mensole} shelving{Scaffale} desk{Scrivania} nightstand{Comodino} wardrobe{Armadio} sideboard{Credenza} cabinet{Vetrinetta} drawers{Cassettiera} chest{Baule} magazineRack{Portariviste} other{Altro}}'**
  String furnitureName(String kind);

  /// No description provided for @chooseFurniture.
  ///
  /// In it, this message translates to:
  /// **'Che mobile è?'**
  String get chooseFurniture;

  /// No description provided for @furnitureTypeButton.
  ///
  /// In it, this message translates to:
  /// **'Tipo di mobile'**
  String get furnitureTypeButton;

  /// No description provided for @furnitureTypeHelp.
  ///
  /// In it, this message translates to:
  /// **'I volumi restano: dall\'alto in basso, i ripiani di prima diventano le parti del nuovo disegno. Le misure delle singole parti ripartono da quelle che scrivi qui.'**
  String get furnitureTypeHelp;

  /// No description provided for @furnitureAlready.
  ///
  /// In it, this message translates to:
  /// **'È già disegnato così. Per aggiungere o cambiare i ripiani usa «Misure e posizione dei ripiani».'**
  String get furnitureAlready;

  /// No description provided for @furnitureKeepsShelves.
  ///
  /// In it, this message translates to:
  /// **'Ripiani, misure e libri restano come sono: cambia solo il disegno, con o senza il mobile intorno.'**
  String get furnitureKeepsShelves;

  /// No description provided for @looseItems.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Questo volume è nel mobile, ma non su un ripiano o in un\'altra sua parte: nel disegno non si vede.} other{Questi {count} volumi sono nel mobile, ma non su un ripiano o in un\'altra sua parte: nel disegno non si vedono.}}'**
  String looseItems(int count);

  /// No description provided for @looseItemsPlace.
  ///
  /// In it, this message translates to:
  /// **'Metti in «{part}»'**
  String looseItemsPlace(String part);

  /// No description provided for @drawLikeThis.
  ///
  /// In it, this message translates to:
  /// **'Disegna così'**
  String get drawLikeThis;

  /// No description provided for @drawFurniture.
  ///
  /// In it, this message translates to:
  /// **'Disegna questo mobile'**
  String get drawFurniture;

  /// No description provided for @furnitureMeasures.
  ///
  /// In it, this message translates to:
  /// **'Misure del mobile'**
  String get furnitureMeasures;

  /// No description provided for @furnitureRoughHelp.
  ///
  /// In it, this message translates to:
  /// **'Misure di massima: il disegno cambia mentre scrivi. Poi, con «Misure del mobile», puoi dare a ogni parte le sue misure e il suo nome.'**
  String get furnitureRoughHelp;

  /// No description provided for @perColumnHelp.
  ///
  /// In it, this message translates to:
  /// **'Vani, ripiani e cassetti si contano per ogni colonna.'**
  String get perColumnHelp;

  /// No description provided for @drawersField.
  ///
  /// In it, this message translates to:
  /// **'Cassetti'**
  String get drawersField;

  /// No description provided for @pocketsField.
  ///
  /// In it, this message translates to:
  /// **'Tasche'**
  String get pocketsField;

  /// No description provided for @compartmentsField.
  ///
  /// In it, this message translates to:
  /// **'Vani'**
  String get compartmentsField;

  /// No description provided for @deskDrawersLeft.
  ///
  /// In it, this message translates to:
  /// **'A sinistra'**
  String get deskDrawersLeft;

  /// No description provided for @deskDrawersRight.
  ///
  /// In it, this message translates to:
  /// **'A destra'**
  String get deskDrawersRight;

  /// No description provided for @deskDrawersBoth.
  ///
  /// In it, this message translates to:
  /// **'Ai due lati'**
  String get deskDrawersBoth;

  /// No description provided for @partTop.
  ///
  /// In it, this message translates to:
  /// **'Sul piano'**
  String get partTop;

  /// No description provided for @partDrawer.
  ///
  /// In it, this message translates to:
  /// **'Cassetto'**
  String get partDrawer;

  /// No description provided for @partPocket.
  ///
  /// In it, this message translates to:
  /// **'Tasca'**
  String get partPocket;

  /// No description provided for @partInside.
  ///
  /// In it, this message translates to:
  /// **'Interno'**
  String get partInside;

  /// No description provided for @partCompartment.
  ///
  /// In it, this message translates to:
  /// **'Vano'**
  String get partCompartment;

  /// No description provided for @partsCount.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 parte} other{{count} parti}}'**
  String partsCount(int count);

  /// No description provided for @tapPartCloseUp.
  ///
  /// In it, this message translates to:
  /// **'Tocca una parte del mobile per vederla da vicino.'**
  String get tapPartCloseUp;

  /// No description provided for @tapPartWhere.
  ///
  /// In it, this message translates to:
  /// **'Tocca la parte del mobile dove si trova, nel disegno o nell\'elenco.'**
  String get tapPartWhere;

  /// No description provided for @furnitureEditorHelp.
  ///
  /// In it, this message translates to:
  /// **'Cambiando larghezza e altezza del mobile, le sue parti si adattano. Poi ogni parte può avere le sue misure, in centimetri; quella su cui stai scrivendo è evidenziata nel disegno. Per aggiungere o togliere cassetti, ripiani o tasche usa «Tipo di mobile».'**
  String get furnitureEditorHelp;

  /// No description provided for @colorPartFurnitureHelp.
  ///
  /// In it, this message translates to:
  /// **'Struttura, ante, cassetti e piano'**
  String get colorPartFurnitureHelp;

  /// No description provided for @deskDrawersLabel.
  ///
  /// In it, this message translates to:
  /// **'Dove stanno i cassetti'**
  String get deskDrawersLabel;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'it'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'it':
      return AppLocalizationsIt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
