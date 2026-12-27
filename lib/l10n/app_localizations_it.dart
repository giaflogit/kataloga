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

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get cancel => 'Annulla';

  @override
  String get save => 'Salva';

  @override
  String get close => 'Chiudi';

  @override
  String linkCopied(String address) {
    return 'Non riesco ad aprire il link: ho copiato $address';
  }

  @override
  String get delete => 'Elimina';

  @override
  String get edit => 'Modifica';

  @override
  String get rename => 'Rinomina';

  @override
  String get more => 'Altro';

  @override
  String get back => 'Indietro';

  @override
  String get tryAgain => 'Riprova';

  @override
  String get next => 'Avanti';

  @override
  String get add => 'Aggiungi';

  @override
  String get choose => 'Scegli';

  @override
  String get change => 'Cambia';

  @override
  String get name => 'Nome';

  @override
  String get book => 'Libro';

  @override
  String get magazine => 'Rivista';

  @override
  String get read => 'Letto';

  @override
  String get toRead => 'Da leggere';

  @override
  String get wishlist => 'Lista desideri';

  @override
  String get statusHave => 'Ce l\'ho';

  @override
  String get statusNotMine => 'Letto in prestito';

  @override
  String get statusGone => 'Ceduto';

  @override
  String get fieldStatus => 'Stato';

  @override
  String get statusTitle => 'Stato del volume';

  @override
  String get statusHaveHint => 'È in casa e ha un posto negli scaffali';

  @override
  String get statusNotMineHint =>
      'Letto ma non tuo: preso in prestito da un amico o in biblioteca';

  @override
  String get statusGoneHint => 'Non ce l\'hai più: regalato, venduto, perso…';

  @override
  String get statusWishlistHint => 'Non ce l\'hai ma lo vorresti';

  @override
  String statusLeavesShelf(String place) {
    return 'Lascerà il suo posto in $place.';
  }

  @override
  String get statusNoPlace =>
      'I volumi «Letti in prestito» e «Ceduti» non hanno un posto negli scaffali.';

  @override
  String get fieldBorrowedFrom => 'Preso da';

  @override
  String get borrowedFromHelper =>
      'Per esempio «Biblioteca civica» o il nome di un amico';

  @override
  String borrowedFromLine(String from) {
    return 'Preso da $from';
  }

  @override
  String get fieldGoneHow => 'Come';

  @override
  String get fieldGoneOn => 'Ceduto il';

  @override
  String get fieldGoneTo => 'A chi';

  @override
  String get goneToHelper => 'La persona, il negozio o l\'associazione';

  @override
  String get goneHowNotSaid => 'Non indicato';

  @override
  String get goneGift => 'Regalato';

  @override
  String get goneSold => 'Venduto';

  @override
  String get goneSwapped => 'Scambiato';

  @override
  String get goneDonated => 'Donato';

  @override
  String get goneLost => 'Perso';

  @override
  String get goneNotReturned => 'Prestato e mai restituito';

  @override
  String get goneOther => 'Altro';

  @override
  String volumes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count volumi',
      one: '1 volume',
    );
    return '$_temp0';
  }

  @override
  String places(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count luoghi',
      one: '1 luogo',
    );
    return '$_temp0';
  }

  @override
  String lentTo(String name) {
    return 'In prestito a $name';
  }

  @override
  String fromLeft(String position) {
    return '$position da sinistra';
  }

  @override
  String positionTitle(String position, String title) {
    return '$position da sinistra: $title';
  }

  @override
  String listAnd(String first, String last) {
    return '$first e $last';
  }

  @override
  String get requiredField => 'Campo obbligatorio';

  @override
  String get titleStillSearching =>
      'Sto ancora cercando i dati: aspetta, oppure scrivi tu il titolo';

  @override
  String get unsavedTitle => 'Non hai ancora salvato';

  @override
  String get unsavedNew =>
      'Se esci adesso, questo volume non entra in biblioteca.';

  @override
  String get unsavedChanges => 'Se esci adesso, le modifiche vanno perse.';

  @override
  String get leaveWithoutSaving => 'Esci senza salvare';

  @override
  String get keepEditing => 'Torna alla scheda';

  @override
  String saveFailed(String error) {
    return 'Salvataggio non riuscito: $error';
  }

  @override
  String rangeError(String min, String max) {
    return 'Da $min a $max';
  }

  @override
  String get whereItIs => 'Dove si trova';

  @override
  String get scanBarcode => 'Leggi il codice a barre';

  @override
  String get addBookOrMagazine => 'Aggiungi un libro o una rivista';

  @override
  String get importFromOtherApp => 'Importa libri';

  @override
  String get findMissingCovers => 'Cerca le copertine mancanti';

  @override
  String get statsTitle => 'Statistiche';

  @override
  String get statsEmpty =>
      'Quando avrai aggiunto qualche libro, qui vedrai quanti ne hai, quanti ne hai letti e quali autori, generi e lingue ci sono di più.';

  @override
  String get statsHome => 'In casa';

  @override
  String get statsBooks => 'Libri';

  @override
  String get statsMagazines => 'Riviste';

  @override
  String get statsRead => 'Letti';

  @override
  String get statsToRead => 'Da leggere';

  @override
  String get statsPages => 'Pagine lette';

  @override
  String get statsLoaned => 'Prestati';

  @override
  String statsOverdue(int count) {
    return '$count in ritardo';
  }

  @override
  String get statsEveryone => 'Tutti';

  @override
  String get statsReading => 'Letture';

  @override
  String get statsPerYear => 'Letti per anno';

  @override
  String statsNoDate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sono segnati come letti senza una data.',
      one: '1 è segnato come letto senza una data.',
    );
    return '$_temp0';
  }

  @override
  String get statsRatings => 'Voti';

  @override
  String statsStars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stelle',
      one: '1 stella',
    );
    return '$_temp0';
  }

  @override
  String statsAverage(String value) {
    return 'Voto medio: $value';
  }

  @override
  String get statsCollection => 'I volumi che hai in casa';

  @override
  String get statsAuthors => 'Autori più presenti';

  @override
  String get statsGenres => 'Generi';

  @override
  String get statsLanguages => 'Lingue';

  @override
  String get statsPublishers => 'Editori più presenti';

  @override
  String get statsDecades => 'Anni di pubblicazione';

  @override
  String statsDecade(String from, String to) {
    return '$from-$to';
  }

  @override
  String statsBefore(String year) {
    return 'Prima del $year';
  }

  @override
  String get statsPlaces => 'Dove sono';

  @override
  String get statsNotSaid => 'Non indicato';

  @override
  String get statsOthers => 'Altri';

  @override
  String get statsSpent => 'Spesa per gli acquisti';

  @override
  String statsSpentNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Da $count volumi con il prezzo scritto.',
      one: 'Da 1 volume con il prezzo scritto.',
    );
    return '$_temp0';
  }

  @override
  String statsBar(String label, int count, int percent) {
    return '$label: $count ($percent%)';
  }

  @override
  String get photoTitle => 'Sistema i libri da una foto';

  @override
  String get photoIntro =>
      'Per dare un posto ai libri senza spostarli uno per uno: fotografi uno scaffale, un assistente AI scrive l\'elenco dei libri che vede, e Katáloga li ritrova tra i tuoi e li mette in quell\'ordine.';

  @override
  String get photoStep1 => 'Fotografa lo scaffale';

  @override
  String get photoStep1Text =>
      'Da vicino e dritto, con i dorsi leggibili. Meglio pochi ripiani per volta.';

  @override
  String get photoStep2 =>
      'Dai la foto a un assistente AI, con questa richiesta';

  @override
  String get photoStep2Text =>
      'Usa quello che preferisci: basta che sappia leggere le immagini.';

  @override
  String get photoPrivacy =>
      'La foto la mandi tu a quel servizio, secondo le sue condizioni: Katáloga non la riceve e non la invia. Controlla che non si vedano persone, documenti o altre cose personali.';

  @override
  String get photoCopyPrompt => 'Copia la richiesta';

  @override
  String get photoPromptCopied =>
      'Richiesta copiata: incollala nell\'assistente AI insieme alla foto.';

  @override
  String get photoShowPrompt => 'Leggi la richiesta';

  @override
  String get photoStep3 => 'Riporta qui l\'elenco';

  @override
  String get photoStep3Text =>
      'Il file che ti ha preparato (.csv o .xlsx), oppure il testo della risposta.';

  @override
  String get photoPrompt =>
      'Ti mando la foto di uno scaffale. Scrivi l\'elenco dei libri che vedi in un file CSV o Excel da scaricare; se non puoi creare file, scrivi il CSV in un blocco di testo.\n\nUna riga per ogni libro, con queste colonne:\nripiano,posizione,titolo,autore,editore,collana,isbn,affidabilita_isbn,note\n\n- ripiano: 1 è quello più in alto nella foto, poi 2, 3 e così via.\n- posizione: 1 è il primo libro a sinistra; ricomincia da 1 a ogni ripiano.\n- autore: nome e cognome; se sono più di uno, separali con un punto e virgola.\n- Scrivi solo quello che leggi nella foto. Quello che non si legge lascialo vuoto e scrivilo nelle note: non indovinare e non aggiungere libri che non vedi.\n- isbn: solo se lo trovi adesso in un catalogo online, mai a memoria. In affidabilita_isbn scrivi Alta se titolo, autore ed editore corrispondono, altrimenti Da verificare.\n- Nel CSV separa le colonne con una virgola e metti i testi tra virgolette doppie.';

  @override
  String get photoReviewTitle => 'Libri nella foto';

  @override
  String get photoWhere => 'Dove sono questi libri?';

  @override
  String photoGroup(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count libri',
      one: '1 libro',
    );
    return '$_temp0';
  }

  @override
  String photoShelfNumber(String number) {
    return 'Ripiano $number della foto';
  }

  @override
  String photoShelfOther(String name) {
    return 'Nella foto: $name';
  }

  @override
  String get photoShelfOnly => 'I libri della foto';

  @override
  String get photoChoosePlace => 'Scegli il ripiano';

  @override
  String get photoSure => 'Riconosciuti';

  @override
  String get photoUnsure => 'Da controllare';

  @override
  String get photoUnsureText =>
      'Somigliano a un tuo libro, ma non ne sono sicuro. Tocca una riga per scegliere quello giusto.';

  @override
  String get photoMissing => 'Non sono nella tua biblioteca';

  @override
  String get photoMissingText =>
      'Se li scegli, li aggiungo con i dati dell\'elenco. Se invece un libro ce l\'hai già, tocca la riga e indicalo.';

  @override
  String photoInList(String title) {
    return 'Nella foto: $title';
  }

  @override
  String photoInListAt(String title, String where) {
    return 'Nella foto: $title ($where)';
  }

  @override
  String photoPosition(String shelf, int position) {
    return 'ripiano $shelf, posto $position';
  }

  @override
  String photoPositionNamed(String shelf, int position) {
    return '$shelf, posto $position';
  }

  @override
  String photoNowIn(String place) {
    return 'Ora è in: $place';
  }

  @override
  String get photoHere => 'È già al suo posto';

  @override
  String photoReorder(int from, int to) {
    return 'Su questo ripiano, dal posto $from al posto $to';
  }

  @override
  String photoReorders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cambiano posto sul loro ripiano.',
      one: '1 cambia posto sul suo ripiano.',
    );
    return '$_temp0';
  }

  @override
  String get photoLeft => 'Sul ripiano, ma non nella foto';

  @override
  String get photoLeftText =>
      'Restano dove sono, a destra degli altri. Se il dorso non si leggeva, dopo li sposti tu trascinandoli.';

  @override
  String photoUnreadable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count libri della foto non hanno il titolo: non si leggevano.',
      one: 'Un libro della foto non ha il titolo: non si leggeva.',
    );
    return '$_temp0';
  }

  @override
  String get photoNoPlace => 'Non ha ancora un posto';

  @override
  String get photoNew => 'Da aggiungere';

  @override
  String photoStatusNow(String status) {
    return 'Ora è «$status»: diventa «Ce l\'ho»';
  }

  @override
  String get photoChoose => 'Quale libro è?';

  @override
  String get photoChooseSearch => 'Cerca tra i tuoi libri';

  @override
  String get photoNotMine => 'Non è nella mia biblioteca';

  @override
  String get photoNothing => 'Nessun libro trovato.';

  @override
  String photoArrange(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sistema $count libri',
      one: 'Sistema 1 libro',
      zero: 'Scegli i libri da sistemare',
    );
    return '$_temp0';
  }

  @override
  String photoMoves(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sono ora in un altro posto e si spostano.',
      one: '1 è ora in un altro posto e si sposta.',
    );
    return '$_temp0';
  }

  @override
  String photoAdds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sono nuovi e si aggiungono.',
      one: '1 è nuovo e si aggiunge.',
    );
    return '$_temp0';
  }

  @override
  String photoDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count libri sono al loro posto.',
      one: '1 libro è al suo posto.',
    );
    return '$_temp0';
  }

  @override
  String get photoOnlyPosition => 'Dei libri che hai già cambia solo il posto.';

  @override
  String get privacy => 'Privacy';

  @override
  String get syncTitle => 'Sincronizzazione nel cloud';

  @override
  String get saveBackup => 'Salva un backup';

  @override
  String get restoreBackup => 'Ripristina da un backup';

  @override
  String get libraryTab => 'Libri';

  @override
  String get shelvesTab => 'Librerie';

  @override
  String issueTitle(String title, String number) {
    return '$title n. $number';
  }

  @override
  String shelfName(String index) {
    return 'Ripiano $index';
  }

  @override
  String sideShelfName(String side, String index) {
    return 'Lato $side, ripiano $index';
  }

  @override
  String get untitled => '(senza titolo)';

  @override
  String get filterAll => 'Tutti';

  @override
  String get filterBooks => 'Libri';

  @override
  String get filterMagazines => 'Riviste';

  @override
  String get filterLoaned => 'In prestito';

  @override
  String get filterWishlist => 'Desideri';

  @override
  String get filterRead => 'Letti';

  @override
  String get filterNotMine => 'Letti in prestito';

  @override
  String get filterGone => 'Ceduti';

  @override
  String get scrollLeft => 'Altri filtri a sinistra';

  @override
  String get scrollRight => 'Altri filtri a destra';

  @override
  String addedToLibrary(String title) {
    return '«$title» è in biblioteca';
  }

  @override
  String get scanAnother => 'Leggi un altro';

  @override
  String get tagFilterTitle => 'Mostra solo i volumi con il tag';

  @override
  String get addTooltip => 'Aggiungi (Ctrl+N)';

  @override
  String get selectItem => 'Seleziona un libro o una rivista';

  @override
  String get myLibrary => 'La mia biblioteca';

  @override
  String aboutVersion(String version) {
    return 'Versione $version';
  }

  @override
  String get versionDevelopment => 'sviluppo';

  @override
  String get versionTestChannel => 'prova';

  @override
  String get aboutLegalese =>
      'Un progetto di Gianmarco Florio.\nSuggerimenti e segnalazioni: giaflogit@gmail.com\n\nCopyright © 2026 Gianmarco Florio.\nSoftware libero, licenza GNU GPL versione 3, fornito senza alcuna garanzia: vedi ⋮ › Note legali.\nCodice sorgente: github.com/giaflogit/kataloga';

  @override
  String get aboutMenu => 'Informazioni e versione';

  @override
  String get feedbackMenu => 'Suggerimenti';

  @override
  String get feedbackIntro =>
      'Hai un\'idea, qualcosa non funziona o vorresti importare i libri da un\'altra app? Scrivilo qui.';

  @override
  String get feedbackIdea => 'Un\'idea';

  @override
  String get feedbackProblem => 'Un problema';

  @override
  String get feedbackImport => 'Importare da un\'altra app';

  @override
  String get feedbackIdeaHint => 'Che cosa ti piacerebbe trovare in Katáloga?';

  @override
  String get feedbackProblemHint =>
      'Che cosa stavi facendo, e che cosa è successo?';

  @override
  String get feedbackImportHint =>
      'Che tipo di file esporta l\'app (per esempio CSV)? Non serve allegarlo: se occorre, te lo chiede l\'autore.';

  @override
  String get feedbackAppName => 'Nome dell\'app';

  @override
  String get feedbackFromApp => 'app Android';

  @override
  String get feedbackFromSite => 'sito';

  @override
  String feedbackAdded(String line) {
    return 'In fondo al messaggio Katáloga aggiunge solo: «$line».';
  }

  @override
  String get feedbackHow =>
      'Si apre la tua app di posta con il messaggio già scritto: lo rileggi e lo invii tu. L\'autore di Katáloga vede il tuo indirizzo email, e così può risponderti. La tua biblioteca non viene inviata. Vedi ⋮ › Privacy.';

  @override
  String get feedbackOpenMail => 'Apri la posta';

  @override
  String get feedbackCopy => 'Copia il messaggio';

  @override
  String get feedbackCopied =>
      'Messaggio e indirizzo copiati: incollali in una nuova email.';

  @override
  String get feedbackNoMailApp =>
      'Non trovo un\'app di posta: copia il messaggio e incollalo in una nuova email.';

  @override
  String get feedbackReport => 'Segnala';

  @override
  String get languageMenu => 'Lingua';

  @override
  String itemsAndVersion(int count, String version) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count volumi',
      one: '1 volume',
    );
    return '$_temp0 · versione $version';
  }

  @override
  String get searchHint => 'Cerca titolo, autore, ISBN (Ctrl+F)';

  @override
  String get clear => 'Cancella';

  @override
  String get removeFilter => 'Togli il filtro';

  @override
  String get tags => 'Tag';

  @override
  String get noResults => 'Nessun risultato';

  @override
  String get noLocation => 'Posizione non indicata';

  @override
  String get emptyLibraryTitle => 'La tua biblioteca è vuota';

  @override
  String get emptyLibraryText =>
      'Aggiungi un libro o una rivista, oppure importa i dati da un\'altra app.';

  @override
  String get languageTitle => 'Lingua dell\'app';

  @override
  String get languageDevice => 'Come il dispositivo';

  @override
  String languageDeviceNow(String language) {
    return 'Ora: $language';
  }

  @override
  String get scanBarcodeSubtitle =>
      'Con la fotocamera: i dati li cerco io nei cataloghi online';

  @override
  String get typeIsbn => 'Scrivi il codice ISBN';

  @override
  String get typeIsbnSubtitle =>
      'Le cifre sotto il codice a barre, o nelle prime pagine';

  @override
  String get gunTitle => 'Spara e continua';

  @override
  String get gunSubtitle =>
      'Con un lettore di codici a barre USB o Bluetooth: un libro dopo l\'altro, senza toccare lo schermo';

  @override
  String get gunIntro =>
      'Leggi i codici a barre uno dopo l\'altro: ogni libro si salva da solo e i dati arrivano dai cataloghi intanto che passi al successivo.';

  @override
  String get gunIntroOff =>
      'Leggi i codici a barre uno dopo l\'altro: ogni libro si salva da solo. La ricerca online nei cataloghi è spenta, quindi si salva il solo ISBN e il resto lo completi tu. Per accenderla: ⋮ › Privacy.';

  @override
  String get gunField => 'Codice ISBN';

  @override
  String get gunFieldHelper =>
      'Il lettore scrive qui. Puoi anche scriverlo tu e premere Invio.';

  @override
  String get gunPlace => 'Metti i libri in';

  @override
  String get gunPlaceNone => 'Nessun posto: lo scegli dopo';

  @override
  String gunSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count salvati',
      one: '1 salvato',
    );
    return '$_temp0';
  }

  @override
  String gunToComplete(int count) {
    return '$count da completare';
  }

  @override
  String get gunSearching => 'Lo cerco nei cataloghi…';

  @override
  String get gunNotFound => 'Non è nei cataloghi: completalo tu';

  @override
  String get gunOffline => 'I cataloghi non rispondono: riprova più tardi';

  @override
  String get gunOff => 'Salvato il solo ISBN: completalo tu';

  @override
  String get gunMagazine => 'È una rivista: aggiungi il numero';

  @override
  String get gunAlready => 'Ce l\'hai già: non l\'ho aggiunto';

  @override
  String gunOther(String status) {
    return 'È già qui, ma come «$status»';
  }

  @override
  String get gunNowHave => 'Ora ce l\'ho';

  @override
  String get gunWrong => 'Non è il codice di un libro';

  @override
  String get gunAddCopy => 'Aggiungi un\'altra copia';

  @override
  String get gunComplete => 'Completa';

  @override
  String get gunRetry => 'Cerca di nuovo';

  @override
  String get gunRemove => 'Togli dalla biblioteca';

  @override
  String gunRemoved(String title) {
    return '«$title» non è più in biblioteca.';
  }

  @override
  String gunPlaceholder(String isbn) {
    return 'Da completare (ISBN $isbn)';
  }

  @override
  String gunPlaceholderMagazine(String issn) {
    return 'Rivista da completare (ISSN $issn)';
  }

  @override
  String get fillByHand => 'Compila a mano';

  @override
  String get addPrivacyNote =>
      'Nella richiesta ai cataloghi (SBN, Google Books, Open Library) metto solo il codice ISBN, mai la tua biblioteca, e la mando attraverso il proxy di Katáloga, così i cataloghi non vedono il tuo indirizzo IP. Dettagli in';

  @override
  String get onlineLookupSwitch => 'Ricerca online nei cataloghi';

  @override
  String get onlineLookupOnHint =>
      'Accesa: con l\'ISBN cerco i dati del libro nei cataloghi, attraverso il proxy di Katáloga. Spegnendola revochi il consenso.';

  @override
  String get onlineLookupOffHint =>
      'Spenta: Katáloga non contatta né il proxy né i cataloghi. Il codice a barre riempie solo l\'ISBN, il resto lo scrivi tu. Accendendola dai il consenso alla ricerca online descritta qui sotto.';

  @override
  String get onlineLookupOffNotice =>
      'La ricerca online nei cataloghi è spenta (⋮ › Privacy): compila i campi a mano.';

  @override
  String get scanBarcodeSubtitleOff =>
      'Con la fotocamera: legge solo l\'ISBN, perché la ricerca online è spenta';

  @override
  String get addPrivacyNoteOff =>
      'La ricerca online nei cataloghi è spenta. Per accenderla:';

  @override
  String get consentTitle => 'Cercare i dati del libro online?';

  @override
  String get consentText =>
      'Con la ricerca online Katáloga compila la scheda da sola, cercando il libro nel catalogo SBN, in Google Books e in Open Library, attraverso il proxy di Katáloga.\n• Nella richiesta mette solo il codice ISBN, mai la tua biblioteca.\n• I cataloghi vedono solo il proxy, non il tuo indirizzo IP.\n• Il proxy non salva le richieste.\nLa ricerca resta spenta finché non la attivi tu. Puoi cambiare idea quando vuoi con l\'interruttore in ⋮ › Privacy.';

  @override
  String get consentDetails => 'Leggi l\'informativa privacy';

  @override
  String get consentNo => 'No, compilo a mano';

  @override
  String get consentYes => 'Attiva la ricerca online';

  @override
  String consentNotice(String button) {
    return 'Premendo «$button» acconsenti al trattamento dei dati descritto nell\'informativa privacy.';
  }

  @override
  String get backupWhere => 'Dove salvare il backup';

  @override
  String backupSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count volumi',
      one: '1 volume',
    );
    return 'Backup salvato: $_temp0. Tienine una copia anche fuori da questo dispositivo.';
  }

  @override
  String backupDownloaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count volumi',
      one: '1 volume',
    );
    return 'Backup scaricato: $_temp0. Lo trovi tra i download del browser (di solito nella cartella Download): tienine una copia anche fuori da questo dispositivo.';
  }

  @override
  String backupFailed(String error) {
    return 'Backup non riuscito: $error';
  }

  @override
  String get restoreChoose => 'Scegli il backup di Katáloga';

  @override
  String get restoreTitle => 'Ripristinare questo backup?';

  @override
  String restoreContains(String items, String places) {
    return 'Il backup contiene $items e $places.';
  }

  @override
  String restoreContainsDated(String date, String items, String places) {
    return 'Il backup del $date contiene $items e $places.';
  }

  @override
  String restoreReplaces(String items) {
    return 'Quello che c\'è ora in Katáloga ($items) verrà sostituito.';
  }

  @override
  String get restore => 'Ripristina';

  @override
  String restored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ripristinati $count volumi.',
      one: 'Ripristinato 1 volume.',
    );
    return '$_temp0';
  }

  @override
  String restoreFailed(String error) {
    return 'Ripristino non riuscito: $error';
  }

  @override
  String get backupNever => 'Non hai ancora salvato un backup.';

  @override
  String get backupWebOnly =>
      'Sul sito, anche se lo installi come app, la biblioteca sta solo nella memoria di questo browser: se cancelli i dati di navigazione, usi una finestra anonima o cambi browser o computer, non la ritrovi.';

  @override
  String backupLast(String date) {
    return 'Ultimo backup il $date: ci sono modifiche nuove.';
  }

  @override
  String get saveBackupShort => 'Salva backup';

  @override
  String get backupNotKataloga => 'Questo file non è un backup di Katáloga.';

  @override
  String get backupDamaged => 'Il backup è danneggiato e non si può leggere.';

  @override
  String get backupTooNew =>
      'Questo backup viene da una versione più nuova di Katáloga: aggiorna l\'app e riprova.';

  @override
  String get importChoose => 'Scegli il file da importare';

  @override
  String get importRunning => 'Importazione in corso…';

  @override
  String get importIsBackup =>
      'Questo è un backup di Katáloga: usa \"Ripristina da un backup\".';

  @override
  String importDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importati $count volumi.',
      one: 'Importato 1 volume.',
    );
    return '$_temp0';
  }

  @override
  String importDoneSkipped(int count, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importati $count volumi',
      one: 'Importato 1 volume',
    );
    String _temp1 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: '$skipped erano già presenti',
      one: '1 era già presente',
    );
    return '$_temp0 ($_temp1).';
  }

  @override
  String importFailed(String error) {
    return 'Importazione non riuscita: $error';
  }

  @override
  String get importNoDatabase =>
      'Nel file .zip non c\'è un database da importare.';

  @override
  String get importUnknownDatabase =>
      'Questo database non è un backup che Katáloga sa leggere.';

  @override
  String get importWebUnsupported =>
      'Questo backup è in un formato che la versione web non sa leggere. Importalo dall\'app Android.';

  @override
  String importDatabaseError(String error) {
    return 'Impossibile leggere il database: $error';
  }

  @override
  String get importJsonInvalid => 'Il file JSON non è valido.';

  @override
  String get importJsonEmpty => 'Nel file JSON non ci sono libri.';

  @override
  String get importCsvUnknown =>
      'In questo file non trovo un elenco di libri: serve almeno una colonna che si chiama «Titolo».';

  @override
  String get importCsvEmpty => 'In questo file non ci sono libri.';

  @override
  String get importOldExcel =>
      'Katáloga non legge i vecchi file Excel .xls né quelli protetti da una password. Aprilo con Excel o LibreOffice e salvalo come .xlsx o .csv.';

  @override
  String get importExcelDamaged =>
      'Questo file Excel è danneggiato e non si può leggere.';

  @override
  String get importUnknownFile =>
      'Questo file non è un elenco di libri che Katáloga sa leggere.';

  @override
  String get importReadingTag => 'in lettura';

  @override
  String get csvYes => 'sì';

  @override
  String get csvNo => 'no';

  @override
  String get csvFileWord => 'elenco';

  @override
  String handylibConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importare $count libri da HandyLib?',
      one: 'Importare 1 libro da HandyLib?',
    );
    return '$_temp0';
  }

  @override
  String get handylibConfirmIntro =>
      'Ecco come Katáloga tratta i dati di HandyLib. Trovi queste spiegazioni anche nella Guida, alla voce «Importare da HandyLib».';

  @override
  String get handylibRules =>
      '• Ogni riga del file diventa un libro. Titolo, sottotitolo, editore, formato, pagine, lingua, ISBN, trama e genere vanno nei campi con lo stesso nome.\n• Autori: HandyLib li scrive «Cognome, Nome», separati da «;». Katáloga li scrive «Nome Cognome»: «Rossi, Anna; Bianchi, Marco» diventano due autori, «Anna Rossi» e «Marco Bianchi».\n• Collana e volume diventano una sola collana, con il numero dopo la virgola, per esempio «Collana, 12». Così «Duplica» sa passare al volume successivo.\n• Data di pubblicazione: una data completa diventa anno-mese-giorno, per esempio «2019-05-02»; un anno da solo resta com\'è.\n• Le altre date (aggiunta, lettura, prestito) vengono lette nel formato scelto in HandyLib, che è scritto nel file stesso (per esempio mese/giorno/anno).\n• Valutazione: HandyLib usa i decimali, Katáloga le stelle intere, quindi il voto si arrotonda: 4,1 diventa 4 stelle, 4,5 diventa 5.\n• Etichette: «#saggistica #giardini» diventano le etichette «saggistica» e «giardini», senza il «#».\n• Letto: il libro risulta letto se in HandyLib è segnato come letto o ha una data di fine lettura, che diventa la data di lettura.\n• Posizione: il luogo (colonna «Location») e lo scaffale (colonna «BookShelf») diventano luoghi in «Librerie», uno dentro l\'altro, per esempio «Studio › Ripiano A»; se ce n\'è solo uno, diventa un luogo a sé. Poi puoi spostarli dentro la stanza o il mobile giusto.\n• Prestiti: un libro che avevi prestato risulta prestato, alla stessa persona e con la stessa data di restituzione; un libro che avevi preso in prestito risulta «Letto in prestito», con il nome della persona in «Preso da»; la data di restituzione e la posizione che aveva in HandyLib vanno nelle note.\n• Quello che in Katáloga non ha un campo apposito finisce nelle note del libro, una cosa per riga: commenti, pagina a cui eri arrivato, inizio della lettura, preferito, prezzo, edizione, collaboratori, classificazione Dewey, codice interno.\n• Non si importano le copertine (nel file ci sono solo i link ai siti da cui HandyLib le aveva prese, e le foto restano nel dispositivo), i link ai negozi online e le impostazioni di HandyLib. Le copertine puoi cercarle dopo con ⋮ › Cerca le copertine mancanti.\n• I libri che hai già (stesso ISBN, oppure stesso titolo e autori) non vengono aggiunti una seconda volta: puoi importare di nuovo lo stesso file senza creare doppioni.';

  @override
  String get importConfirm => 'Importa';

  @override
  String get exportCsv => 'Esporta un elenco';

  @override
  String get exportText =>
      'Salvo un file CSV con i dati scritti di tutti i volumi: titolo, autori, ISBN, posizione, letture, prestiti, acquisti, note. Lo apri con Excel, LibreOffice o Fogli Google, e lo puoi importare di nuovo.\n\nLe copertine, i colori e i mobili non ci stanno: per avere una copia di tutto usa ⋮ › Salva un backup.\n\nIl file ha dentro anche i nomi delle persone (lettori, proprietari, prestiti), la posizione in casa, i prezzi e le tue note: pensaci prima di darlo ad altri. Per mostrare i tuoi libri a qualcuno c\'è ⋮ › Condividi la biblioteca.';

  @override
  String get exportSave => 'Salva l\'elenco';

  @override
  String get exportWhere => 'Dove salvare l\'elenco';

  @override
  String exportSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Elenco salvato: $count volumi.',
      one: 'Elenco salvato: 1 volume.',
    );
    return '$_temp0';
  }

  @override
  String exportDownloaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Elenco scaricato: $count volumi. Lo trovi tra i download del browser.',
      one: 'Elenco scaricato: 1 volume. Lo trovi tra i download del browser.',
    );
    return '$_temp0';
  }

  @override
  String exportFailed(String error) {
    return 'Esportazione non riuscita: $error';
  }

  @override
  String get exportEmpty => 'Non ci sono ancora volumi da esportare.';

  @override
  String get shareTitle => 'Condividi la biblioteca';

  @override
  String get shareShelves => 'Scaffale';

  @override
  String get shareCovers => 'Copertine';

  @override
  String get shareCatalog => 'Catalogo';

  @override
  String get shareCatalogHint =>
      'Dopo questa pagina, i libri con copertina, titolo, autore, editore e anno.';

  @override
  String get shareWhich => 'Quali libri';

  @override
  String shareHome(int count) {
    return 'In casa ($count)';
  }

  @override
  String shareRead(int count) {
    return 'Letti ($count)';
  }

  @override
  String shareFavourites(int count) {
    return 'Preferiti, 4 o 5 stelle ($count)';
  }

  @override
  String shareWished(int count) {
    return 'Lista desideri ($count)';
  }

  @override
  String shareChosen(int count) {
    return 'Scelti da me ($count)';
  }

  @override
  String get shareChoose => 'Li scelgo io…';

  @override
  String get shareChooseTitle => 'Scegli i libri';

  @override
  String shareChooseDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Usa $count libri',
      one: 'Usa 1 libro',
      zero: 'Scegli almeno un libro',
    );
    return '$_temp0';
  }

  @override
  String get shareNameLabel => 'Titolo';

  @override
  String get shareNameHome => 'La mia biblioteca';

  @override
  String get shareNameRead => 'I libri che ho letto';

  @override
  String get shareNameFavourites => 'I miei libri preferiti';

  @override
  String get shareNameWished => 'La mia lista dei desideri';

  @override
  String get shareNameChosen => 'I miei libri';

  @override
  String get shareCount => 'Scrivi quanti sono';

  @override
  String get shareOrder => 'In ordine di';

  @override
  String get shareByAuthor => 'Autore';

  @override
  String get shareByTitle => 'Titolo';

  @override
  String get shareByColor => 'Colore';

  @override
  String get shareShape => 'Formato';

  @override
  String get sharePortrait => 'Verticale';

  @override
  String get shareStory => 'Storia, a tutto schermo';

  @override
  String get shareMore => 'Nel catalogo mostra anche';

  @override
  String get shareMoreRating => 'Voto';

  @override
  String get shareMorePlace => 'Posizione in casa';

  @override
  String get shareMoreNotes => 'Note';

  @override
  String get shareMoreLoans => 'Prestiti';

  @override
  String get shareMorePrices => 'Prezzi';

  @override
  String get shareMoreOff => 'Restano fuori se non le scegli tu.';

  @override
  String get shareMoreOn => 'Chi riceve il catalogo le vedrà.';

  @override
  String shareHidden(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count libri non ci stanno. Scegline meno, o usa il catalogo PDF.',
      one: 'Un libro non ci sta. Scegline meno, o usa il catalogo PDF.',
    );
    return '$_temp0';
  }

  @override
  String get shareNobody => 'Nessun libro da mostrare: scegline almeno uno.';

  @override
  String get shareEmpty => 'Non ci sono ancora volumi da condividere.';

  @override
  String get sharePrivacy =>
      'Si crea su questo dispositivo e Katáloga non lo riceve. A chi mandarlo lo decidi tu.';

  @override
  String get shareRights =>
      'Le copertine sono di editori e autori: usale per parlare dei tuoi libri, non per vendere.';

  @override
  String get shareAction => 'Condividi';

  @override
  String get shareCreate => 'Crea il catalogo';

  @override
  String shareCreating(int done, int total) {
    return 'Preparo il catalogo: $done di $total';
  }

  @override
  String get shareReady => 'Il catalogo è pronto';

  @override
  String shareReadyText(String books, String size) {
    return '$books, in un file PDF di $size.';
  }

  @override
  String shareSaved(String name) {
    return 'Salvato: $name';
  }

  @override
  String shareDownloaded(String name) {
    return 'Scaricato: $name. Lo trovi tra i download del browser.';
  }

  @override
  String shareFailed(String error) {
    return 'Non sono riuscito a creare il file: $error';
  }

  @override
  String get bulkShare => 'Condividi';

  @override
  String get bulkShareHint => 'Un\'immagine o un catalogo PDF di questi volumi';

  @override
  String get importIntro =>
      'Aggiungi alla tua biblioteca i libri che hai già in un\'altra app, in un foglio Excel o in un elenco. Prima di salvarli li controlli.';

  @override
  String get importFileTitle => 'Scegli un file';

  @override
  String get importFileFormats =>
      'Le esportazioni di Goodreads, LibraryThing e HandyLib (.csv), gli elenchi Excel (.xlsx) o .csv con almeno la colonna «Titolo», l\'elenco CSV di Katáloga e i backup di alcune altre app (.zip, .sqlite, .json).';

  @override
  String get importPasteTitle => 'Incolla un elenco';

  @override
  String get importPasteText =>
      'Per esempio copiato da un foglio di calcolo o dalla risposta di un assistente AI. La prima riga deve avere i nomi delle colonne.';

  @override
  String get importPasteHint => 'Incolla qui l\'elenco';

  @override
  String get importPhotoTitle => 'Parti da una foto dello scaffale';

  @override
  String get importPhotoText =>
      'Un assistente AI a tua scelta legge i dorsi e scrive l\'elenco; tu lo riporti qui.';

  @override
  String get importContinue => 'Continua';

  @override
  String get listTitle => 'Controlla l\'elenco';

  @override
  String listFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count libri nell\'elenco',
      one: '1 libro nell\'elenco',
    );
    return '$_temp0';
  }

  @override
  String get listGoodreads =>
      'Arrivano anche letture, voti, recensioni (nelle note) e scaffali di Goodreads (come tag). Goodreads non dice quali libri hai davvero in casa: i libri letti entrano come «Ce l\'ho». Se di alcuni non hai una copia, dopo puoi cambiare lo stato anche a molti insieme.';

  @override
  String get listLibraryThing =>
      'Arrivano anche letture, voti, tag, acquisti e prestiti. I libri della raccolta «Wishlist» vanno nella lista desideri, quelli in «Read but unowned» entrano come «Letto in prestito».';

  @override
  String get listOwn =>
      'È un elenco salvato da Katáloga. Qui si aggiungono libri: quelli che ci sono già non cambiano. Per riavere tutto com\'era, con le copertine e i mobili, usa ⋮ › Ripristina da un backup.';

  @override
  String get listOther =>
      'Ho riconosciuto le colonne dal nome. Controlla che titoli e autori siano al posto giusto.';

  @override
  String listUnknownColumns(String names) {
    return 'Colonne che non conosco e che non importo: $names.';
  }

  @override
  String listUntitled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count righe senza titolo sono state saltate.',
      one: '1 riga senza titolo è stata saltata.',
    );
    return '$_temp0';
  }

  @override
  String listWrongIsbns(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ISBN non sono validi',
      one: '1 ISBN non è valido',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'vengono importati',
      one: 'viene importato',
    );
    return '$_temp0 e non $_temp1: il libro sì.';
  }

  @override
  String listWanted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'I $count libri che su Goodreads sono «to-read» (da leggere)',
      one: 'Il libro che su Goodreads è «to-read» (da leggere)',
    );
    return '$_temp0';
  }

  @override
  String listIsbnToCheck(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Usa anche i $count ISBN da verificare',
      one: 'Usa anche l\'ISBN da verificare',
    );
    return '$_temp0';
  }

  @override
  String get listIsbnToCheckText =>
      'L\'elenco stesso dice che non sono sicuri. Se lasci spento, li trovi scritti nelle note del libro.';

  @override
  String listIsbnNote(String isbn) {
    return 'ISBN da verificare: $isbn';
  }

  @override
  String get listPlace => 'Dove metterli';

  @override
  String get listPlaceAsListed => 'Come scritto nell\'elenco';

  @override
  String get listAll => 'Tutti';

  @override
  String get listAlready => 'Già in biblioteca';

  @override
  String get listTwice => 'Ripetuto nell\'elenco';

  @override
  String listAdd(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Aggiungi $count libri',
      one: 'Aggiungi 1 libro',
      zero: 'Scegli i libri da aggiungere',
    );
    return '$_temp0';
  }

  @override
  String listAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Aggiunti $count libri.',
      one: 'Aggiunto 1 libro.',
    );
    return '$_temp0';
  }

  @override
  String handylibVolume(String number) {
    return 'Volume $number';
  }

  @override
  String handylibPageRead(int page) {
    return 'Letto fino a pagina $page';
  }

  @override
  String handylibStarted(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Iniziato a leggere il $dateString';
  }

  @override
  String get handylibFavorite => 'Tra i preferiti';

  @override
  String handylibPrice(String price) {
    return 'Prezzo: $price';
  }

  @override
  String handylibEdition(String edition) {
    return 'Edizione: $edition';
  }

  @override
  String handylibContributors(String names) {
    return 'Collaboratori: $names';
  }

  @override
  String handylibDdc(String code) {
    return 'Classificazione Dewey: $code';
  }

  @override
  String handylibBarcode(String code) {
    return 'Codice interno: $code';
  }

  @override
  String handylibPlace(String place) {
    return 'Posizione in HandyLib: $place';
  }

  @override
  String handylibReturnBy(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Da restituire entro il $dateString';
  }

  @override
  String get privacyOpening => 'Per Katáloga la tua privacy è fondamentale!';

  @override
  String get privacyCommitment =>
      'Il titolare si è impegnato a mettere a disposizione un servizio pensato fin dall\'inizio per proteggere la tua privacy («privacy by design» e «by default») e per trattare solo i dati strettamente necessari (minimizzazione dei dati): non servono account; la tua biblioteca resta sul tuo dispositivo; la ricerca online resta spenta finché non la attivi tu; le ricerche passano dal proxy di Katáloga, necessario per motivi tecnici, che è stato configurato per non conservare il contenuto delle ricerche e per non far vedere il tuo indirizzo IP ai cataloghi; Google Drive si usa solo se lo colleghi tu; e il codice di Katáloga e del proxy è pubblico, così chiunque può controllare come funziona.';

  @override
  String get privacyIntro =>
      'Katáloga non richiede registrazione né account, non propone pubblicità e non raccoglie statistiche su chi la usa. Il titolare del trattamento (Gianmarco Florio, autore di Katáloga) non conserva i dati di chi la usa, a parte un registro tecnico che Cloudflare tiene per 31 giorni (vedi «Il proxy di Katáloga»), e non li usa per profilare nessuno. Da parte sua ci sono solo due eventuali trattamenti: il transito tecnico delle ricerche per ISBN attraverso il proxy, **soltanto nel caso venissero attivate** (vedi «Il proxy di Katáloga»), e i messaggi che eventualmente gli scrivi. La tua biblioteca resta su questo dispositivo, nei file di backup, negli elenchi CSV, nelle immagini e nei cataloghi PDF che salvi o condividi tu e, se lo colleghi, nel tuo Google Drive. L\'app Android è esclusa dal backup automatico di Android sul tuo account Google.';

  @override
  String get privacyIsbnTitle => 'Ricerca per ISBN';

  @override
  String get privacyIsbn =>
      'La ricerca per ISBN è facoltativa e resta spenta finché non dai il consenso: la prima volta che servirebbe, Katáloga te lo chiede, e puoi accenderla o spegnerla quando vuoi con l\'interruttore in cima a questa pagina. Da spenta, scrivi tu i dati del libro. Da accesa, solo quando cerchi un libro, Katáloga ne cerca i dati (titolo, autori, editore, copertina…) in tre cataloghi pubblici: il catalogo SBN delle biblioteche italiane (ICCU, in Italia), Google Books (Google, Stati Uniti) e Open Library (Internet Archive, Stati Uniti). Nella richiesta mette solo il codice ISBN, mai la tua biblioteca.\nDall\'app Android e dal sito, **tutte le richieste ai cataloghi passano dal proxy**, comprese quelle per le copertine: i cataloghi vedono la richiesta arrivare dal proxy e **non vedono il tuo indirizzo IP** né altri dati che permettano di identificarti. Ognuno tratta le richieste secondo la propria informativa. Se il proxy non risponde, l\'app non chiede mai direttamente ai cataloghi.\nKatáloga non è rivolta ai minori di 14 anni, e chi ha meno di 14 anni non può dare da solo il consenso alla ricerca online.';

  @override
  String get privacyBridgeTitle => 'Il proxy di Katáloga';

  @override
  String get privacyBridge =>
      'Il proxy è un piccolo servizio su Cloudflare gestito dal titolare, e si usa **a ogni ricerca tramite ISBN, e solo per quella**. Gli arrivano solo la ricerca (l\'ISBN o dati che ne derivano, come l\'indirizzo della copertina), il tuo indirizzo IP e pochi dati tecnici della richiesta (per esempio la versione dell\'app o del browser). I dati **non vengono salvati** dal proxy e non sono usati per altri scopi. Cloudflare però tiene in automatico un registro tecnico di ogni richiesta (data e ora, indirizzo IP, paese, catalogo interrogato e alcuni dati tecnici della connessione), ma **non il libro cercato**: secondo Cloudflare si cancella da solo dopo 31 giorni e non si può disattivare. Il titolare lo consulta solo per problemi tecnici o abusi del proxy.\nBase giuridica: per la ricerca, il tuo consenso (art. 6.1.a GDPR), che puoi revocare in ogni momento spegnendo l\'interruttore in cima a questa pagina, senza effetto sulle ricerche fatte prima; per la sicurezza del proxy, compreso il registro tecnico, il legittimo interesse del titolare (art. 6.1.f), a cui puoi opporti (art. 21): poiché fa parte del funzionamento del proxy, in pratica opporsi vuol dire lasciare spenta la ricerca online e compilare a mano. La tua scelta è salvata solo sul tuo dispositivo, con data e ora, e puoi cambiarla quando vuoi in ⋮ › Privacy.\nCloudflare tratta i dati per conto del titolare, come responsabile del trattamento, e per la sicurezza della propria rete come titolare autonomo (cloudflare.com/privacypolicy), anche fuori dall\'Unione europea. Il codice del proxy è pubblico: github.com/giaflogit/kataloga/tree/main/tools/catalog-bridge';

  @override
  String get privacyDrive =>
      'Se colleghi Google Drive, la biblioteca viene copiata nel tuo Drive, in una cartella «Katáloga», e Katáloga può vedere solo i file che crea lei. I dati vanno direttamente dal dispositivo al tuo Drive e li tratta Google, secondo la sua informativa (policies.google.com/privacy): il titolare non li riceve né li vede. Puoi scollegare il Drive quando vuoi. Sul sito, lo script di accesso di Google si scarica solo se apri la pagina della sincronizzazione o se la sincronizzazione è attiva.';

  @override
  String get privacySiteTitle => 'Sito, browser e fotocamera';

  @override
  String get privacySite =>
      'Il sito e i file dell\'app sono ospitati da GitHub, che vede l\'indirizzo IP di chi li apre e lo registra per la sicurezza del proprio servizio, come titolare autonomo. Aprendo il sito, il browser contatta solo GitHub.\nSul sito, Katáloga usa la memoria del browser solo per funzionare (la biblioteca, le impostazioni e l\'accesso al Drive): è strettamente necessaria, e per questo non serve un consenso. Non usa cookie propri né strumenti di tracciamento; gli unici cookie possono essere quelli dell\'accesso a Google, se usi la sincronizzazione.\nLa fotocamera serve solo a leggere il codice a barre, direttamente sul dispositivo: le immagini non vengono salvate né inviate a nessuno.';

  @override
  String get privacyEmailTitle => 'Se scrivi al titolare';

  @override
  String get privacyEmail =>
      'Il tuo indirizzo email e il messaggio servono solo a risponderti e, se mandi un suggerimento o una segnalazione, a migliorare Katáloga; indicare il nome è facoltativo. Base giuridica: per le richieste sui tuoi diritti, l\'obbligo di legge di rispondere (art. 6.1.c GDPR); per le altre domande, i suggerimenti e le segnalazioni, il legittimo interesse a rispondere e a migliorare Katáloga (art. 6.1.f). I messaggi restano nella casella Gmail del titolare (Google li tratta come fornitore del servizio di posta) e vengono cancellati entro 2 anni dalla chiusura della richiesta, per poter dimostrare di aver risposto in caso di contestazioni.';

  @override
  String get privacyRightsTitle => 'I tuoi diritti';

  @override
  String get privacyRights =>
      'La tua biblioteca la gestisci tu: puoi consultarla, modificarla, esportarla o cancellarla quando vuoi dall\'app. Il titolare non la riceve, quindi non può farlo al posto tuo. Per esercitare i diritti previsti dal GDPR (accesso, rettifica, cancellazione, limitazione, portabilità e opposizione: articoli 15-21) o per domande sulla privacy, scrivi a giaflogit@gmail.com: il titolare risponde entro un mese (prorogabile nei casi previsti dalla legge). Poiché non conserva dati che ti identificano, potrebbe non riuscire a riconoscerti tra chi ha fatto una ricerca: in quel caso i diritti degli articoli 15-20 si applicano solo se gli dai informazioni che permettano di identificarti, per esempio il tuo indirizzo IP e il giorno della ricerca (art. 11). Puoi anche proporre reclamo al Garante per la protezione dei dati personali (garanteprivacy.it) o all\'autorità di controllo del paese in cui vivi.\nInformativa completa, con la data dell\'ultimo aggiornamento e tutte le versioni precedenti: github.com/giaflogit/kataloga/blob/main/PRIVACY.md';

  @override
  String get notFound => 'Non trovato';

  @override
  String get fieldIssue => 'Numero';

  @override
  String get fieldPublisher => 'Editore';

  @override
  String get fieldIssueDateShort => 'Uscita';

  @override
  String get fieldPublishedShort => 'Pubblicazione';

  @override
  String get fieldPages => 'Pagine';

  @override
  String get fieldLanguage => 'Lingua';

  @override
  String get fieldFormat => 'Formato';

  @override
  String get fieldSeries => 'Collana o serie';

  @override
  String get fieldGenre => 'Genere';

  @override
  String get fieldReadOn => 'Letto il';

  @override
  String get fieldAddedOn => 'Aggiunto il';

  @override
  String get fieldDescription => 'Descrizione';

  @override
  String get fieldNotes => 'Note';

  @override
  String get deleteItemTitle => 'Eliminare?';

  @override
  String deleteItemText(String title) {
    return '\"$title\" verrà tolto dalla biblioteca.';
  }

  @override
  String get placeSet => 'Indica';

  @override
  String get placeMove => 'Sposta';

  @override
  String get noLocationYet => 'Posizione non ancora indicata.';

  @override
  String ratingOf(int n) {
    return '$n su 5';
  }

  @override
  String removeTag(String tag) {
    return 'Togli \"$tag\"';
  }

  @override
  String get addTag => 'Aggiungi un tag';

  @override
  String get addTagHelper =>
      'Es. \"da regalare\", \"cucina\", \"autografato\". Invio per confermare';

  @override
  String get newMagazine => 'Nuova rivista';

  @override
  String get newBook => 'Nuovo libro';

  @override
  String get editMagazine => 'Modifica rivista';

  @override
  String get editBook => 'Modifica libro';

  @override
  String get fieldMagazineTitle => 'Testata';

  @override
  String get fieldIssueNumber => 'Numero';

  @override
  String get fieldIssueDate => 'Data di uscita';

  @override
  String get fieldCoverTitle => 'Titolo di copertina o tema';

  @override
  String get isbnHelper =>
      'Scrivilo o leggi il codice a barre: i dati li cerco io nei cataloghi online';

  @override
  String get isbnHelperOff =>
      'Scrivilo o leggi il codice a barre (la ricerca online è spenta)';

  @override
  String get searchCatalogsTooltip =>
      'Cerca nei cataloghi online e compila i campi vuoti';

  @override
  String get fieldTitle => 'Titolo';

  @override
  String get fieldSubtitle => 'Sottotitolo';

  @override
  String get fieldAuthors => 'Autori';

  @override
  String get authorsHelper => 'Più autori separati da virgola';

  @override
  String get fieldYear => 'Anno di pubblicazione';

  @override
  String get placeNotSet => 'Non indicato';

  @override
  String get placeNotSetHint =>
      'Scegli la stanza, il mobile e il ripiano, o creali qui';

  @override
  String get fieldPosition => 'Posto sul ripiano';

  @override
  String get positionHelper =>
      'Contando da sinistra; se lo lasci vuoto va in fondo';

  @override
  String get fieldLentTo => 'Prestato a';

  @override
  String get fieldLoanDue => 'Da restituire entro';

  @override
  String get loanDueNeedsName =>
      'Scrivi a chi l\'hai prestato, o togli la data.';

  @override
  String loanUntil(String who, String date) {
    return '$who · entro il $date';
  }

  @override
  String loanLate(String who, String date) {
    return '$who · in ritardo ($date)';
  }

  @override
  String loanDueOn(String date) {
    return 'Da restituire entro il $date';
  }

  @override
  String loanLateDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'In ritardo di $days giorni',
      one: 'Doveva tornare ieri',
    );
    return '$_temp0';
  }

  @override
  String loanDueDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Mancano $days giorni',
      one: 'Da restituire entro domani',
      zero: 'Da restituire oggi',
    );
    return '$_temp0';
  }

  @override
  String get loanNoDue =>
      'Senza una data di restituzione: la puoi aggiungere con «Modifica».';

  @override
  String get loanReturned => 'Restituito';

  @override
  String loanReturnedDone(String title) {
    return '\"$title\" non è più in prestito.';
  }

  @override
  String overdueLoans(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count libri prestati dovevano già essere tornati.',
      one: 'Un libro prestato doveva già essere tornato.',
    );
    return '$_temp0';
  }

  @override
  String get overdueShow => 'Mostra';

  @override
  String get filterOverdue => 'In ritardo';

  @override
  String get changeCover => 'Cambia copertina';

  @override
  String get addCover => 'Aggiungi copertina';

  @override
  String get deleteCover => 'Elimina copertina';

  @override
  String get restoreCover => 'Rimetti la copertina';

  @override
  String get coverDeletedOnSave =>
      'La copertina viene eliminata quando salvi. Puoi aggiungerne un\'altra quando vuoi.';

  @override
  String get purchaseSection => 'Acquisto';

  @override
  String get fieldPurchasePrice => 'Prezzo di acquisto';

  @override
  String get fieldPurchaseDate => 'Data di acquisto';

  @override
  String get fieldPurchaseStore => 'Negozio';

  @override
  String get purchaseStoreHelper => 'Dove l\'hai comprato, anche online';

  @override
  String get invalidPrice => 'Scrivi un importo, per esempio 12,50';

  @override
  String get currency => 'Valuta';

  @override
  String get isbnIsMagazine =>
      'È il codice di una rivista: scegli «Rivista» qui sopra';

  @override
  String get isbnInvalidDigits => 'Codice non valido: controlla le cifre';

  @override
  String get isbnInvalid =>
      'Il codice ISBN non è valido: controlla le cifre (sono 13, o 10 nei libri più vecchi).';

  @override
  String get catalogsNothingToAdd =>
      'Nei cataloghi non c\'è niente da aggiungere';

  @override
  String filledFields(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Compilati $count campi vuoti',
      one: 'Compilato 1 campo vuoto',
    );
    return '$_temp0: controlla e salva';
  }

  @override
  String get notAnImage => 'Questo file non sembra un\'immagine';

  @override
  String alreadyHaveBook(String title) {
    return 'Hai già questo libro: «$title».';
  }

  @override
  String alreadyHaveCopies(int count) {
    return 'Hai già $count copie di questo libro.';
  }

  @override
  String get searchingCatalogs => 'Cerco nei cataloghi online…';

  @override
  String dataFoundIn(String sources) {
    return 'Dati trovati su $sources. Controllali e premi Salva.';
  }

  @override
  String get catalogsOffline =>
      'Non riesco a raggiungere i cataloghi online: sei senza connessione? Puoi riprovare o compilare a mano.';

  @override
  String get isbnNotFound =>
      'Questo ISBN non è nei cataloghi online: compila tu i campi.';

  @override
  String isbnNotFoundSomeOffline(int count, String catalogs) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Non hanno risposto',
      one: 'Non ha risposto',
    );
    return 'Non l\'ho trovato negli altri cataloghi. $_temp0: $catalogs. Puoi riprovare o compilare tu i campi.';
  }

  @override
  String get catalogSbn => 'catalogo SBN delle biblioteche italiane';

  @override
  String get sbnOnlyInApp =>
      'Dal sito non posso consultare il catalogo SBN delle biblioteche italiane: l\'app Android cerca anche lì.';

  @override
  String get scanHintBook => 'Inquadra il codice a barre del libro';

  @override
  String get scanHintMagazine => 'Inquadra il codice a barre della rivista';

  @override
  String get scanMagazineCodeTitle => 'È il codice di una rivista';

  @override
  String get scanMagazineCodeText =>
      'Per un libro serve il codice ISBN, che comincia con 978 o 979.';

  @override
  String get scanBookCodeTitle => 'È il codice di un libro';

  @override
  String get scanBookCodeText =>
      'Per una rivista serve il codice che comincia con 977.';

  @override
  String get scanNotIsbnTitle => 'Non è un codice ISBN';

  @override
  String get scanNotIsbnText =>
      'Cerca il codice a barre con scritto ISBN sopra, di solito sul retro.';

  @override
  String get home => 'Casa';

  @override
  String get tapShelfWhere => 'Tocca il ripiano dove si trova.';

  @override
  String putIn(String name) {
    return 'Metti in \"$name\"';
  }

  @override
  String newPlaceLevel(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      'room': 'Nuova stanza',
      'furniture': 'Nuovo mobile',
      'shelf': 'Nuovo ripiano',
      'other': 'Nuovo luogo',
    });
    return '$_temp0';
  }

  @override
  String addPlaceLevel(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      'room': 'Aggiungi stanza',
      'furniture': 'Aggiungi mobile',
      'shelf': 'Aggiungi ripiano',
      'other': 'Aggiungi luogo',
    });
    return '$_temp0';
  }

  @override
  String placeNameHint(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      'room': 'Es. Soggiorno',
      'furniture': 'Es. Libreria grande',
      'shelf': 'Es. Ripiano 3',
      'other': 'Es. Scatola blu',
    });
    return '$_temp0';
  }

  @override
  String get newFurnitureHint => 'Per esempio una libreria, con le sue misure';

  @override
  String get noPosition => 'Nessuna posizione';

  @override
  String get enterName => 'Scrivi un nome';

  @override
  String get kindBookcase => 'Libreria';

  @override
  String get kindWall => 'Mensole';

  @override
  String get kindOther => 'Altro';

  @override
  String get columns => 'Colonne';

  @override
  String get shelvesCountField => 'Ripiani';

  @override
  String get wallShelvesCountField => 'Mensole';

  @override
  String get width => 'Larghezza';

  @override
  String get height => 'Altezza';

  @override
  String get bookcaseRoughHelp =>
      'Misure di massima del mobile. Subito dopo potrai dare a ogni ripiano la sua larghezza, altezza e posizione, e aggiungere un lato ad angolo.';

  @override
  String get wallRoughHelp =>
      'Mensole appese a una parete, senza un mobile intorno. Subito dopo potrai dare a ognuna la sua larghezza e la sua posizione.';

  @override
  String get plainPlaceHelp =>
      'Un mobile, una scatola o un altro luogo, senza disegno.';

  @override
  String deletePlaceTitle(String name) {
    return 'Eliminare \"$name\"?';
  }

  @override
  String get deletePlaceChildren =>
      'Verranno eliminati anche i luoghi che contiene.';

  @override
  String deletePlaceItemsNoPlace(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'I $count volumi che si trovano qui resteranno senza posizione.',
      one: 'Il volume che si trova qui resterà senza posizione.',
    );
    return '$_temp0';
  }

  @override
  String deletePlaceItemsMove(int count, String parent) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'I $count volumi che si trovano qui passeranno in \"$parent\".',
      one: 'Il volume che si trova qui passerà in \"$parent\".',
    );
    return '$_temp0';
  }

  @override
  String get bookcaseMeasures => 'Misure della libreria';

  @override
  String get describeHomeTitle => 'Descrivi la tua casa';

  @override
  String get describeHomeText =>
      'Aggiungi le stanze, poi in ogni stanza i mobili e in ogni mobile i ripiani. Così di ogni libro saprai esattamente dove si trova.';

  @override
  String get tapShelfCloseUp => 'Tocca un ripiano per vederlo da vicino.';

  @override
  String get shelfMeasuresButton => 'Misure e posizione dei ripiani';

  @override
  String shelfMeasures(String name, String width, String height) {
    return '$name: larghezza $width cm, altezza libera $height cm';
  }

  @override
  String shelfMeasuresWidth(String name, String width) {
    return '$name: larghezza $width cm';
  }

  @override
  String get leftToRight => 'Da sinistra a destra';

  @override
  String get reorderHelp =>
      'Per cambiare l\'ordine trascina un libro dove vuoi: col dito tienilo premuto un attimo, col mouse prendilo e spostalo.';

  @override
  String get reorderHandleHelp =>
      'Trascina un libro dai puntini a destra per cambiargli posto';

  @override
  String get dragToMove => 'Trascina per cambiare posto';

  @override
  String get dragSpineHint => 'Tieni premuto e trascina per spostarlo';

  @override
  String get positionNotSet => 'Posto non indicato';

  @override
  String placesInside(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count luoghi dentro',
      one: '1 luogo dentro',
    );
    return '$_temp0';
  }

  @override
  String get shelvesSubtitle => 'Stanze, mobili e ripiani della tua casa';

  @override
  String get shelvesViewList => 'Elenco';

  @override
  String get shelvesViewHouse => 'Tutta la casa';

  @override
  String get shelvesViewRoom => 'Tutta la stanza';

  @override
  String get shelvesViewHelp =>
      'Tutti i mobili disegnati alla stessa scala. Tocca un ripiano o un cassetto per vederlo da vicino, o il nome di un mobile per aprirlo.';

  @override
  String get notDrawn => 'Non disegnato';

  @override
  String get emptyShelf => 'Ancora vuoto';

  @override
  String shelvesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ripiani',
      one: '1 ripiano',
    );
    return '$_temp0';
  }

  @override
  String cornerSides(int count) {
    return '$count lati ad angolo';
  }

  @override
  String get sidesOpenNote => 'lati affiancati come se l\'angolo fosse aperto';

  @override
  String get viewSidesOpen => 'Vedi i lati aperti, uno accanto all\'altro';

  @override
  String get viewCorner => 'Vedi l\'angolo com\'è';

  @override
  String shelfFull(int percent) {
    return 'pieno al $percent per cento';
  }

  @override
  String get removeShelvesTitle => 'Togliere dei ripiani?';

  @override
  String removeShelvesText(String items) {
    return 'Sui ripiani che hai tolto ci sono $items: resteranno nel mobile, ma senza un ripiano preciso.';
  }

  @override
  String get continueAction => 'Continua';

  @override
  String get freeHeight => 'Altezza libera';

  @override
  String freeHeightAuto(String value) {
    return 'Facoltativa · ora $value';
  }

  @override
  String get freeHeightHelp => 'Spazio sopra i libri';

  @override
  String get freeHeightError => 'Da 5 a 300, o vuota';

  @override
  String wallShelfName(String index) {
    return 'Mensola $index';
  }

  @override
  String removeShelf(String index) {
    return 'Togli il ripiano $index';
  }

  @override
  String removeWallShelf(String index) {
    return 'Togli la mensola $index';
  }

  @override
  String get fromLeftField => 'Da sinistra';

  @override
  String get fromRightField => 'Da destra';

  @override
  String get fromFloorField => 'Da terra';

  @override
  String sideName(String index) {
    return 'Lato $index';
  }

  @override
  String get overallMeasures => 'Misure generali';

  @override
  String removeSide(String index) {
    return 'Togli il lato $index';
  }

  @override
  String get kindWallLong => 'Mensole a parete';

  @override
  String get bookcaseWidth => 'Larghezza mobile';

  @override
  String get wallWidth => 'Larghezza parete';

  @override
  String get bookcaseHeight => 'Altezza mobile';

  @override
  String get wallHeight => 'Altezza parete';

  @override
  String get addShelf => 'Aggiungi un ripiano';

  @override
  String get addWallShelf => 'Aggiungi una mensola';

  @override
  String measuresOf(String name) {
    return 'Misure di \"$name\"';
  }

  @override
  String get bookcaseEditorHelp =>
      'Ogni ripiano ha le sue misure, in centimetri: la larghezza, l\'altezza libera sopra il piano e la posizione (da sinistra o da destra, e da terra). Il ripiano su cui stai scrivendo è evidenziato nel disegno.';

  @override
  String get addCornerSide => 'Aggiungi un lato ad angolo';

  @override
  String get cornerHelp =>
      'Per una libreria o delle mensole ad angolo: ogni lato ha le sue misure e i suoi ripiani, e nel disegno i lati compaiono uno accanto all\'altro.';

  @override
  String todayAt(String time) {
    return 'oggi alle $time';
  }

  @override
  String yesterdayAt(String time) {
    return 'ieri alle $time';
  }

  @override
  String dateAt(String date, String time) {
    return 'il $date alle $time';
  }

  @override
  String get syncing => 'Sincronizzazione in corso…';

  @override
  String get syncTapToSync => 'Tocca per sincronizzare con Google Drive';

  @override
  String get syncOfflineStatus => 'Senza connessione: sincronizzo appena torna';

  @override
  String get syncFailed => 'Sincronizzazione non riuscita';

  @override
  String get syncPending => 'Modifiche da sincronizzare';

  @override
  String get syncDone => 'Sincronizzata con Google Drive';

  @override
  String get firstSyncTitle => 'Nel tuo Drive c\'è già una biblioteca';

  @override
  String firstSyncCounts(int remote, int local) {
    String _temp0 = intl.Intl.pluralLogic(
      remote,
      locale: localeName,
      other: 'Nel Drive ci sono $remote volumi',
      one: 'Nel Drive c\'è 1 volume',
    );
    return '$_temp0, su questo dispositivo $local. Cosa vuoi fare?';
  }

  @override
  String get firstSyncMerge => 'Unisci le due (consigliato)';

  @override
  String get firstSyncMergeText =>
      'Lo stesso libro presente in tutte e due resta uno solo. Se ci sono differenze, vale il Drive.';

  @override
  String get firstSyncUseRemote => 'Usa quella del Drive';

  @override
  String firstSyncUseRemoteText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'I $count volumi di questo dispositivo vengono sostituiti da quelli del Drive.',
      one: 'Il volume di questo dispositivo viene sostituito da quelli del Drive.',
    );
    return '$_temp0';
  }

  @override
  String get firstSyncUseLocal => 'Usa quella di questo dispositivo';

  @override
  String firstSyncUseLocalText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'I $count volumi del Drive vengono sostituiti da quelli di qui.',
      one: 'Il volume del Drive viene sostituito da quelli di qui.',
    );
    return '$_temp0';
  }

  @override
  String get driveConnected =>
      'Google Drive collegato: la biblioteca ora si sincronizza da sola.';

  @override
  String get disconnectTitle => 'Scollegare Google Drive?';

  @override
  String get disconnectText =>
      'La biblioteca smette di sincronizzarsi. I libri restano su questo dispositivo e anche nel tuo Drive, nella cartella «Katáloga».';

  @override
  String get disconnect => 'Scollega';

  @override
  String get syncIntro =>
      'Tieni la stessa biblioteca su tutti i tuoi dispositivi (smartphone, tablet, computer…), al sicuro nel tuo Google Drive. I dati vanno solo nel tuo Drive, in una cartella «Katáloga»: Katáloga non vede gli altri tuoi file, e l\'autore non riceve né vede i tuoi libri.';

  @override
  String get syncNotAvailable =>
      'In questa versione la sincronizzazione con Google Drive non è ancora attiva. Arriverà con un aggiornamento.';

  @override
  String get connectDrive => 'Collega Google Drive';

  @override
  String get connectHelp =>
      'Si apre una finestra di Google: scegli il tuo account e consenti l\'accesso ai file creati da Katáloga.';

  @override
  String get connectedAccount => 'Account collegato';

  @override
  String lastSync(String when) {
    return 'Ultima sincronizzazione $when';
  }

  @override
  String get notSyncedYet => 'Non ancora sincronizzata';

  @override
  String get syncKeepOpen => 'Lascia aperta Katáloga finché non ha finito.';

  @override
  String get syncNow => 'Sincronizza ora';

  @override
  String get syncAutoHelp =>
      'Si sincronizza da sola: all\'apertura, pochi secondi dopo ogni modifica e quando torni nell\'app. Se cambi lo stesso libro su due dispositivi, le modifiche si uniscono.';

  @override
  String get syncBrowserHelp =>
      'Nel browser Google chiede conferma una volta ogni ora: quando serve, in alto compare l\'icona della nuvola da toccare.';

  @override
  String massDeleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Nel Drive mancano $count volumi che su questo dispositivo ci sono.',
      one: 'Nel Drive manca 1 volume che su questo dispositivo c\'è.',
    );
    return '$_temp0';
  }

  @override
  String get massDeleteText =>
      'Forse sono stati eliminati da un altro dispositivo, oppure qualcuno ha cancellato la cartella nel Drive. Prima di toglierli anche da qui, scegli tu.';

  @override
  String get massDeleteKeep => 'Tienili e rimettili nel Drive';

  @override
  String get massDeleteDelete => 'Eliminali anche qui';

  @override
  String syncMassDelete(int count) {
    return 'Il cloud eliminerebbe $count volumi da questo dispositivo: serve una tua conferma.';
  }

  @override
  String get syncCancelled => 'Sincronizzazione annullata.';

  @override
  String syncNewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nuovi',
      one: '1 nuovo',
    );
    return '$_temp0';
  }

  @override
  String syncUpdatedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aggiornati',
      one: '1 aggiornato',
    );
    return '$_temp0';
  }

  @override
  String syncRemovedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tolti',
      one: '1 tolto',
    );
    return '$_temp0';
  }

  @override
  String get syncUploaded => 'Modifiche salvate nel cloud.';

  @override
  String get syncUpToDate => 'Tutto già aggiornato.';

  @override
  String syncFromCloud(String changes) {
    return 'Dal cloud: $changes.';
  }

  @override
  String get progressPreparing => 'Preparo i dati di questo dispositivo…';

  @override
  String progressReading(String service) {
    return 'Leggo la biblioteca nel $service…';
  }

  @override
  String progressDownloadingCovers(int done, int total) {
    return 'Scarico le copertine: $done di $total';
  }

  @override
  String get progressUpdatingLocal =>
      'Aggiorno la biblioteca su questo dispositivo…';

  @override
  String progressUploadingCovers(String service, int done, int total) {
    return 'Carico le copertine nel $service: $done di $total';
  }

  @override
  String progressSaving(String service) {
    return 'Salvo la biblioteca nel $service…';
  }

  @override
  String get syncChooseFirst =>
      'Nel cloud c\'è già una biblioteca: apri la sincronizzazione per scegliere cosa fare.';

  @override
  String syncConnectFailed(String error) {
    return 'Collegamento non riuscito: $error';
  }

  @override
  String syncFailedError(String error) {
    return 'Sincronizzazione non riuscita: $error';
  }

  @override
  String get authNotActive =>
      'La sincronizzazione con Google Drive non è attiva in questa versione.';

  @override
  String get authCancelled => 'Accesso a Google annullato.';

  @override
  String authFailed(String error) {
    return 'Accesso a Google non riuscito: $error';
  }

  @override
  String get authTapToSync => 'Tocca per sincronizzare con Google Drive.';

  @override
  String get driveOffline =>
      'Nessuna connessione a Internet: sincronizzo appena torna.';

  @override
  String get driveAuthAgain =>
      'Google chiede di nuovo il permesso per il tuo Drive.';

  @override
  String get driveFull =>
      'Il tuo Google Drive è pieno: libera spazio e riprova.';

  @override
  String get driveNotEnabled =>
      'Google Drive non è ancora attivato per Katáloga nel progetto Google Cloud.';

  @override
  String driveError(int code) {
    return 'Google Drive ha risposto con un errore ($code). Riprova più tardi.';
  }

  @override
  String get driveFileMissing =>
      'Un file di Katáloga nel Drive non si trova più: riprova.';

  @override
  String get driveCoversFolder => 'copertine';

  @override
  String get cloudDamaged =>
      'Il file della biblioteca nel cloud è danneggiato.';

  @override
  String get cloudNotKataloga =>
      'Il file nel cloud non è una biblioteca di Katáloga.';

  @override
  String get cloudTooNew =>
      'La biblioteca nel cloud viene da una versione più nuova di Katáloga: aggiorna l\'app e riprova.';

  @override
  String get legalNotes => 'Note legali';

  @override
  String get legalFirstTitle => 'Prima di iniziare';

  @override
  String get legalAccept => 'Ho letto e accetto';

  @override
  String get legalIntro =>
      'Katáloga è software libero, distribuito gratuitamente con licenza GNU GPL versione 3.';

  @override
  String get legalNoWarrantyTitle => 'Nessuna garanzia';

  @override
  String get legalNoWarranty =>
      'L\'app è fornita «così com\'è», senza garanzie di alcun tipo, espresse o implicite: non si garantisce che funzioni senza errori o interruzioni, né che sia adatta a uno scopo particolare. Può contenere errori e malfunzionamenti.';

  @override
  String get legalDataTitle => 'I tuoi dati';

  @override
  String get legalData =>
      'I dati restano sul tuo dispositivo e la loro custodia è affidata a te. Possono andare persi o rovinarsi, ad esempio per un errore dell\'app, un aggiornamento, la cancellazione dei dati del browser, la disinstallazione, un guasto o lo smarrimento del dispositivo, o un problema della sincronizzazione. Salva spesso un backup (⋮ › Salva un backup) e tienine una copia fuori dal dispositivo.';

  @override
  String get legalDriveTitle => 'Google Drive';

  @override
  String get legalDrive =>
      'Se attivi la sincronizzazione, Katáloga legge e scrive nel tuo Google Drive solo la sua cartella «Katáloga», con il file della biblioteca e le copertine, e non può vedere gli altri tuoi file. I dati passano direttamente dal tuo dispositivo al tuo Drive: l\'autore non li riceve, non li raccoglie e non li gestisce, perché non passano da server dell\'autore. Per Google Drive valgono le condizioni e l\'informativa privacy di Google. Altri dettagli in ⋮ › Privacy.';

  @override
  String get legalOthersTitle => 'Servizi di altri';

  @override
  String get legalOthers =>
      'I dati trovati con la ricerca per ISBN vengono da cataloghi pubblici di terzi e possono essere incompleti o sbagliati: controllali prima di salvare. Questi cataloghi e Google Drive non dipendono da Katáloga e possono cambiare, interrompersi o smettere di funzionare in qualsiasi momento.';

  @override
  String get legalLiabilityTitle => 'Limitazione di responsabilità';

  @override
  String get legalLiability =>
      'Nei limiti massimi consentiti dalla legge, l\'autore e chi contribuisce a Katáloga non rispondono di alcun danno, diretto o indiretto, derivante dall\'uso dell\'app o dall\'impossibilità di usarla, compresi la perdita o il danneggiamento di dati, i dati inesatti e i malfunzionamenti. Restano salvi i casi in cui la legge non consente di escludere la responsabilità.';

  @override
  String get legalLicenseTitle => 'Licenza';

  @override
  String get legalLicense =>
      'Valgono anche l\'esclusione di garanzia (sezione 15) e la limitazione di responsabilità (sezione 16) della licenza GPLv3, interpretate secondo la sezione 17. Il testo completo della licenza è nell\'app, in ⋮ › Informazioni e versione, nell\'elenco delle licenze alla voce «Katáloga». Il codice sorgente, con la storia di tutte le modifiche, e queste note, anche in inglese, sono su github.com/giaflogit/kataloga.';

  @override
  String get legalContactTitle => 'Autore e contatti';

  @override
  String get legalContact =>
      'Katáloga è un progetto di Gianmarco Florio. Per suggerimenti e segnalazioni scrivi a giaflogit@gmail.com.';

  @override
  String get shelfFullSwitch => 'Ripiano pieno';

  @override
  String get shelfFullHelp =>
      'I libri registrati occupano tutta la larghezza: nel disegno i dorsi si allargano fino a riempirla, e l\'app impara quanto sono spessi i tuoi libri.';

  @override
  String get shelfAlignLabel => 'Libri allineati';

  @override
  String get alignLeft => 'A sinistra';

  @override
  String get alignCenter => 'Al centro';

  @override
  String get alignRight => 'A destra';

  @override
  String calibrationThicker(int percent) {
    return 'Taratura dai ripiani pieni: i tuoi libri sono in media il $percent% più spessi della stima, e il disegno ne tiene conto su tutti i ripiani.';
  }

  @override
  String calibrationThinner(int percent) {
    return 'Taratura dai ripiani pieni: i tuoi libri sono in media il $percent% più sottili della stima, e il disegno ne tiene conto su tutti i ripiani.';
  }

  @override
  String get calibrationExact =>
      'Taratura dai ripiani pieni: i tuoi libri corrispondono alla stima.';

  @override
  String get shelfNotCalibrated =>
      'Questo ripiano non serve alla taratura: per la sua larghezza i libri registrati sembrano troppo pochi o troppi.';

  @override
  String get onTheShelf => 'Sullo scaffale';

  @override
  String get fieldHeightCm => 'Altezza (cm)';

  @override
  String get fieldThicknessCm => 'Spessore (cm)';

  @override
  String get sizeHelper => 'Facoltativi: senza, l\'app usa una stima';

  @override
  String get invalidCm => 'Scrivi i centimetri, per esempio 21 o 2,5';

  @override
  String get spineColorLabel => 'Colore del dorso';

  @override
  String get spineColorAuto => 'Automatico';

  @override
  String get spineColorAutoHint => 'Automatico: preso dalla copertina, se c\'è';

  @override
  String get fieldSize => 'Misure';

  @override
  String sizeHeight(String cm) {
    return '$cm cm di altezza';
  }

  @override
  String sizeThickness(String cm) {
    return '$cm cm di spessore';
  }

  @override
  String get colorWhite => 'Bianco';

  @override
  String get colorCream => 'Crema';

  @override
  String get colorSand => 'Sabbia';

  @override
  String get colorYellow => 'Giallo';

  @override
  String get colorOrange => 'Arancione';

  @override
  String get colorRed => 'Rosso';

  @override
  String get colorBurgundy => 'Bordeaux';

  @override
  String get colorPink => 'Rosa';

  @override
  String get colorPurple => 'Viola';

  @override
  String get colorNavy => 'Blu scuro';

  @override
  String get colorBlue => 'Blu';

  @override
  String get colorLightBlue => 'Azzurro';

  @override
  String get colorTeal => 'Verde acqua';

  @override
  String get colorGreen => 'Verde';

  @override
  String get colorDarkGreen => 'Verde scuro';

  @override
  String get colorOlive => 'Verde oliva';

  @override
  String get colorBrown => 'Marrone';

  @override
  String get colorGrey => 'Grigio';

  @override
  String get colorCharcoal => 'Antracite';

  @override
  String get colorBlack => 'Nero';

  @override
  String get selectItems => 'Seleziona';

  @override
  String selectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selezionati',
      one: '1 selezionato',
      zero: 'Nessuno selezionato',
    );
    return '$_temp0';
  }

  @override
  String get selectAll => 'Seleziona tutti';

  @override
  String get deselectAll => 'Deseleziona tutti';

  @override
  String get exitSelection => 'Esci dalla selezione';

  @override
  String get selectionHint => 'Tocca i volumi da scegliere, poi «Modifica».';

  @override
  String get bulkEdit => 'Modifica';

  @override
  String bulkTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'questi $count volumi',
      one: 'questo volume',
    );
    return 'Cosa vuoi fare con $_temp0?';
  }

  @override
  String get bulkMove => 'Sposta in un ripiano o luogo';

  @override
  String get bulkMoveHint =>
      'Vanno in fondo a destra, nell\'ordine in cui li hai scelti';

  @override
  String get bulkSize => 'Altezza e spessore';

  @override
  String get bulkPurchase => 'Dati di acquisto';

  @override
  String get bulkPurchaseHint => 'Stesso negozio, data o prezzo per tutti';

  @override
  String get bulkPurchaseHelp =>
      'Scrivi solo quello che vuoi cambiare: quello che lasci vuoto resta com\'è in ogni volume.';

  @override
  String get bulkPurchaseClear => 'Cancella i dati di acquisto da tutti';

  @override
  String get bulkLookupSizes => 'Cerca le misure nei cataloghi';

  @override
  String get bulkLookupSizesHint =>
      'Per i libri con ISBN di cui manca l\'altezza';

  @override
  String get bulkAddTag => 'Aggiungi un tag';

  @override
  String get bulkRemoveTag => 'Togli un tag';

  @override
  String get bulkMarkRead => 'Segna come letti';

  @override
  String get bulkMarkUnread => 'Segna come da leggere';

  @override
  String get bulkStatus => 'Cambia stato';

  @override
  String get bulkStatusHint =>
      'Ce l\'ho, Letto in prestito, Ceduto o Lista desideri';

  @override
  String get bulkStatusDetails =>
      'Quello che scrivi vale per tutti i volumi scelti. Quelli che hanno un posto negli scaffali lo lasciano.';

  @override
  String bulkDeleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'questi $count volumi',
      one: 'questo volume',
    );
    return 'Eliminare $_temp0?';
  }

  @override
  String get bulkDeleteText =>
      'Spariscono dalla biblioteca con le loro copertine. Non si può annullare.';

  @override
  String bulkDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count volumi modificati',
      one: '1 volume modificato',
    );
    return 'Fatto: $_temp0';
  }

  @override
  String bulkMoved(int count, String place) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count volumi spostati',
      one: '1 volume spostato',
    );
    return '$_temp0 in $place';
  }

  @override
  String bulkDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count volumi eliminati',
      one: '1 volume eliminato',
    );
    return '$_temp0';
  }

  @override
  String get bulkSizeHelp =>
      'Cambiano solo le misure che scrivi: lascia vuoto quello che non vuoi toccare.';

  @override
  String get bulkSizeClear => 'Togli le misure (torna la stima)';

  @override
  String get apply => 'Applica';

  @override
  String get stop => 'Interrompi';

  @override
  String lookupSizesProgress(int done, int total) {
    return 'Cerco le misure: $done di $total';
  }

  @override
  String lookupSizesResult(int found, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      found,
      locale: localeName,
      other: 'Misure trovate per $found libri',
      one: 'Misure trovate per 1 libro',
      zero: 'Nessuna misura trovata',
    );
    return '$_temp0 (cercati: $total).';
  }

  @override
  String get lookupSizesNone =>
      'Nessuno dei volumi scelti è un libro con ISBN senza altezza.';

  @override
  String get coversAllPresent => 'Tutti i volumi hanno già una copertina.';

  @override
  String coversNoIsbn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count volumi non hanno la copertina',
      one: '1 volume non ha la copertina',
    );
    return '$_temp0, ma nessuno ha un ISBN valido, che serve per cercarla online. Puoi aggiungerla a mano: apri la scheda del volume, tocca «Modifica» e poi «Aggiungi copertina».';
  }

  @override
  String get coversOffNotice =>
      'La ricerca online nei cataloghi è spenta: per cercare le copertine, accendila con l\'interruttore in ⋮ › Privacy.';

  @override
  String get coversConfirmTitle => 'Cercare le copertine mancanti?';

  @override
  String coversConfirmText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count libri con ISBN non hanno la copertina',
      one: '1 libro con ISBN non ha la copertina',
    );
    return '$_temp0: Katáloga la cercherà online, un libro alla volta, prima in Open Library e poi, se serve, in Google Books.';
  }

  @override
  String coversConfirmSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Altri $count volumi senza copertina non hanno',
      one: 'Un altro volume senza copertina non ha',
    );
    return '$_temp0 un ISBN valido: per quelli la copertina si aggiunge a mano dalla scheda.';
  }

  @override
  String coversConfirmRules(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'circa $minutes minuti',
      one: 'circa un minuto',
    );
    return '• Le copertine che hai già non vengono mai cambiate.\n• Alla fine vedi quelle trovate e scegli quali salvare.\n• Ci vorrà $_temp0: tieni Katáloga aperta. Puoi interrompere quando vuoi.';
  }

  @override
  String get coversStart => 'Cerca le copertine';

  @override
  String get coversProgressTitle => 'Cerco le copertine';

  @override
  String coversProgress(int done, int total) {
    return 'Cercati: $done di $total';
  }

  @override
  String coversFoundSoFar(int found) {
    return 'Copertine trovate: $found';
  }

  @override
  String get coversStopping => 'Mi fermo dopo questo libro…';

  @override
  String coversResultTitle(int found) {
    String _temp0 = intl.Intl.pluralLogic(
      found,
      locale: localeName,
      other: '$found copertine trovate',
      one: '1 copertina trovata',
      zero: 'Nessuna copertina trovata',
    );
    return '$_temp0';
  }

  @override
  String coversSearched(int searched, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      searched,
      locale: localeName,
      other: 'Cercati $searched libri',
      one: 'Cercato 1 libro',
    );
    return '$_temp0 su $total.';
  }

  @override
  String coversNotFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Per $count libri i cataloghi non hanno ancora una copertina',
      one: 'Per 1 libro i cataloghi non hanno ancora una copertina',
    );
    return '$_temp0: puoi riprovare più avanti.';
  }

  @override
  String coversUnreachable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Per $count libri un catalogo non ha risposto',
      one: 'Per 1 libro un catalogo non ha risposto',
    );
    return '$_temp0: riprova più tardi.';
  }

  @override
  String get coversOffline =>
      'La ricerca si è fermata perché la rete o il proxy di Katáloga non rispondono. Riprova più tardi.';

  @override
  String get coversReviewHint =>
      'Tocca le copertine sbagliate per scartarle: si salvano solo quelle con la spunta.';

  @override
  String coversSave(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Salva $count copertine',
      one: 'Salva 1 copertina',
      zero: 'Salva',
    );
    return '$_temp0';
  }

  @override
  String get coversDiscard => 'Non salvare';

  @override
  String coversSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count copertine salvate.',
      one: '1 copertina salvata.',
      zero: 'Nessuna copertina salvata.',
    );
    return '$_temp0';
  }

  @override
  String get tagToRemove => 'Quale tag togliere?';

  @override
  String get dragToOtherShelfHelp =>
      'Per spostarlo su un altro ripiano, trascinalo sul disegno qui sopra.';

  @override
  String get dragBetweenShelvesHelp =>
      'Per spostare un libro su un altro ripiano trascinalo lì: col dito tienilo premuto un attimo, col mouse prendilo e spostalo.';

  @override
  String movedToShelf(String title, String place) {
    return '«$title» spostato in $place';
  }

  @override
  String get undo => 'Annulla';

  @override
  String get duplicate => 'Duplica';

  @override
  String get duplicateTooltip =>
      'Aggiungi un altro volume con gli stessi dati, per esempio della stessa collana';

  @override
  String get duplicateAgain => 'Duplica ancora';

  @override
  String copyNoticeBook(String title) {
    return 'Copia di «$title»: i dati in comune ci sono già. Aggiungi l\'ISBN del nuovo volume (lo cerco nei cataloghi) e controlla titolo e numero.';
  }

  @override
  String copyNoticeMagazine(String title) {
    return 'Copia di «$title»: i dati della testata ci sono già. Controlla il numero e aggiungi la data di uscita.';
  }

  @override
  String get guideTab => 'Guida';

  @override
  String get guideIntro =>
      'Katáloga ti aiuta a catalogare i libri e le riviste di casa e a sapere sempre dove si trovano: stanza, mobile, ripiano e posto sul ripiano.';

  @override
  String get guideIntroHint =>
      'Scrivi qui sopra cosa vuoi sapere, con parole tue, oppure tocca un argomento per leggere come funziona.';

  @override
  String get guideSearchHint => 'Cerca nella Guida';

  @override
  String get guideSearchBest => 'Il paragrafo più adatto';

  @override
  String get guideSearchOthers => 'Altri paragrafi che possono servirti';

  @override
  String get guideSearchWhole => 'Leggi tutto l\'argomento';

  @override
  String get guideSearchLess => 'Mostra solo il paragrafo';

  @override
  String guideSearchNothing(String query) {
    return 'Nella Guida non trovo un paragrafo per «$query».';
  }

  @override
  String get guideSearchNothingHint =>
      'Prova con altre parole, oppure tocca la X per vedere tutti gli argomenti. Se manca una spiegazione, scrivilo all\'autore:';

  @override
  String get guideStartTitle => 'Per cominciare';

  @override
  String get guideStart =>
      'Katáloga ha quattro sezioni, in basso (sugli schermi larghi a sinistra):\n• «Libri»: l\'elenco di tutti i tuoi libri e riviste, con la ricerca, i filtri e la scelta della vista;\n• «Librerie»: le stanze, i mobili e i ripiani della tua casa, con le librerie disegnate in scala e i libri sopra;\n• «Lettori»: facoltativa, per una biblioteca condivisa in famiglia (di chi è ogni libro e chi l\'ha letto);\n• «Guida»: questa guida. Nella casella in cima cerchi una spiegazione con parole tue; quello che scrivi resta sul dispositivo.\n\nIn alto in «Libri» ci sono le bandierine per cambiare lingua e il menu ⋮, con il backup, la sincronizzazione, l\'importazione dei libri, le statistiche, la privacy e le informazioni sulla versione. Se attivi la sincronizzazione, accanto compare anche una nuvola che ne mostra lo stato.\n\nPuoi cominciare dai libri o dalle librerie: i luoghi che mancano si possono creare anche mentre aggiungi un libro.\n\nI dati restano su questo dispositivo: salva spesso un backup (vedi «Backup e ripristino»).';

  @override
  String get guideAddTitle => 'Aggiungere un libro o una rivista';

  @override
  String get guideAdd =>
      'In «Libri» tocca «Aggiungi», in basso a destra, e scegli come:\n• «Leggi il codice a barre»: inquadra con la fotocamera il codice a barre, di solito sul retro;\n• «Scrivi il codice ISBN»: scrivi le cifre che trovi sotto il codice a barre o nelle prime pagine (13, o 10 nei libri più vecchi);\n• «Spara e continua»: con un lettore di codici a barre USB o Bluetooth, per tanti libri di seguito (vedi «Tanti libri di seguito con un lettore di codici a barre»);\n• «Compila a mano»: scrivi tu i dati.\n\nCon l\'ISBN, se la ricerca online è accesa, Katáloga cerca il libro nei cataloghi appena l\'ISBN è completo e compila da sola titolo, autori, editore, anno, copertina e, quando le trova, le misure (vedi «La ricerca online nei cataloghi»). Controlla i dati e premi «Salva»: l\'unico campo obbligatorio è il titolo.\n\nDopo un libro letto con la fotocamera, tocca «Leggi un altro» per passare subito al successivo: così catalogare una pila di libri è più veloce.\n\nSe hai già lo stesso libro, Katáloga te lo segnala prima del salvataggio; se vuoi, puoi comunque registrare un\'altra copia.';

  @override
  String get guideGunTitle =>
      'Tanti libri di seguito con un lettore di codici a barre';

  @override
  String get guideGun =>
      'Se hai un lettore di codici a barre USB o Bluetooth, di quelli a pistola, collegalo al dispositivo. Poi in «Libri» tocca «Aggiungi» e scegli «Spara e continua».\n\nLeggi i codici uno dopo l\'altro: ogni libro si salva da solo, e mentre passi al successivo i suoi dati arrivano dai cataloghi, se la ricerca online è accesa. La casella è sempre pronta per il prossimo codice, senza toccare lo schermo.\n\nSe scegli un ripiano in «Metti i libri in», i libri ci finiscono in fila, da sinistra a destra, nell\'ordine in cui li leggi.\n• Se un libro c\'è già non viene aggiunto: con «Aggiungi un\'altra copia» lo registri lo stesso.\n• Se i cataloghi non lo conoscono, il libro resta salvato con il solo codice: tocca «Completa» e scrivi tu il resto, subito o più tardi. Nell\'elenco lo ritrovi cercando «da completare».\n• Per una rivista si salva la testata: il numero va aggiunto a mano, perché il codice a barre non lo dice.\n• Con il cestino togli un libro letto per sbaglio.';

  @override
  String get guideOnlineTitle => 'La ricerca online nei cataloghi';

  @override
  String get guideOnline =>
      'Per compilare un libro dal suo ISBN, Katáloga lo cerca nel catalogo SBN delle biblioteche italiane, in Google Books e in Open Library. Nella richiesta mette solo il codice ISBN, mai la tua biblioteca. Quali richieste passano dal proxy di Katáloga, e chi vede il tuo indirizzo IP, è spiegato in ⋮ › Privacy.\n\nLa ricerca online resta spenta finché non dai il consenso: la prima volta che servirebbe, Katáloga te lo chiede. Se rispondi «No, compilo a mano», il codice a barre riempie solo l\'ISBN e il resto lo scrivi tu. Puoi accenderla o spegnerla quando vuoi con l\'interruttore «Ricerca online nei cataloghi», in cima a ⋮ › Privacy.\n\nSe un catalogo non risponde, Katáloga te lo dice: puoi toccare «Riprova» o compilare a mano. In un volume già salvato, la lente accanto all\'ISBN cerca di nuovo e compila solo i campi rimasti vuoti, senza toccare quelli che hai già scritto.';

  @override
  String get guideCoversTitle => 'Cercare le copertine mancanti';

  @override
  String get guideCovers =>
      'Se hai volumi senza copertina, per esempio inseriti a mano o importati da un\'altra app, scegli ⋮ › Cerca le copertine mancanti: Katáloga cerca online la copertina di ognuno, usando il suo ISBN.\n• Cerca solo per i volumi che non hanno ancora una copertina e hanno un ISBN valido: le copertine che hai già non vengono mai cambiate. Ai volumi senza ISBN la copertina si aggiunge a mano dalla scheda (vedi «Modificare i dati di un volume»).\n• Cerca un libro alla volta, prima in Open Library e poi, se serve, in Google Books. Serve la ricerca online accesa (vedi «La ricerca online nei cataloghi»).\n• Con tanti libri ci vuole qualche minuto: tieni Katáloga aperta. Puoi toccare «Interrompi» quando vuoi.\n• Alla fine vedi le copertine trovate: tocca quelle sbagliate per scartarle, poi tocca «Salva». Sugli scaffali, il dorso prende il colore della nuova copertina, se non ne hai scelto uno tu.\n\nI cataloghi si arricchiscono col tempo: se oggi una copertina non c\'è, puoi riprovare più avanti.';

  @override
  String get guideMagazinesTitle => 'Le riviste';

  @override
  String get guideMagazines =>
      'Per una rivista scegli «Rivista» in cima alla scheda: i campi diventano testata, numero, data di uscita, ISSN, titolo di copertina o tema, editore.\n\nSe leggi con la fotocamera il codice a barre di una rivista (comincia con 977), Katáloga capisce da sola che è una rivista. Se hai già un altro numero della stessa testata, ne riprende testata, editore, lingua, formato e genere: a te resta da scrivere il numero e la data di uscita. Per le riviste non c\'è ricerca nei cataloghi.\n\nPer aggiungere il numero successivo di una rivista che hai già, usa «Duplica» (vedi «Duplicare un volume, per le collane»).';

  @override
  String get guideItemTitle => 'La scheda di un volume';

  @override
  String get guideItem =>
      'Tocca un libro o una rivista nell\'elenco per aprirne la scheda (sugli schermi larghi si apre accanto all\'elenco). Qui puoi:\n• dare un voto da 1 a 5 stelle (tocca di nuovo la stessa stella per toglierlo);\n• segnare se l\'hai letto, toccando «Da leggere» o «Letto», e quando, con «Aggiungi la data»;\n• cambiarne lo stato: «Ce l\'ho», «Letto in prestito», «Ceduto» o «Lista desideri» (vedi «Libri letti in prestito, ceduti e desiderati»);\n• vedere dove si trova: il percorso stanza › mobile › ripiano, il posto contando da sinistra, il disegno della libreria con il volume evidenziato e i dorsi del suo ripiano. Tocca un altro dorso per aprire quel volume;\n• cambiargli posto con «Sposta» (o «Indica», se il posto non c\'è ancora).\n\nVoto, lettura e stato si salvano subito. In fondo alla scheda ci sono «Modifica», «Duplica» ed «Elimina».';

  @override
  String get guideEditTitle => 'Modificare i dati di un volume';

  @override
  String get guideEdit =>
      'Tocca «Modifica» nella scheda di un volume. Oltre a titolo, autori, editore e agli altri dati del libro, puoi indicare:\n• lo «Stato», subito sotto «Libro» e «Rivista»: «Ce l\'ho», «Letto in prestito» (con «Preso da»), «Ceduto» (con come, quando e a chi) o «Lista desideri»;\n• «Collana o serie» e «Genere»;\n• i tag, cioè etichette libere come «da regalare» o «autografato»: scrivi il tag e premi Invio; Katáloga ti propone quelli che hai già usato;\n• «Dove si trova»: tocca «Scegli» e scendi stanza › mobile › ripiano; se un luogo non c\'è ancora, puoi crearlo lì;\n• «Posto sul ripiano», contando da sinistra: se lo lasci vuoto, il volume va in fondo;\n• altezza, spessore e colore del dorso (vedi «Dorsi, misure e colori»);\n• «Prestato a»: il nome di chi ha il libro in prestito, che compare nell\'elenco e nel filtro «In prestito», con la data in «Da restituire entro», se vuoi (vedi «Prestare un libro e farselo restituire»);\n• «Acquisto»: prezzo di acquisto, data di acquisto e negozio (anche online), tutti facoltativi. La valuta si cambia toccando il simbolo accanto al prezzo, la data si sceglie dal calendario e per il negozio Katáloga ti propone quelli che hai già scritto;\n• descrizione, note e copertina: con «Aggiungi copertina» scegli un\'immagine dal dispositivo; con «Elimina copertina» la togli (sparisce quando premi «Salva», e fino ad allora puoi rimetterla).\n\nPremi «Salva» in alto per confermare, o la X per uscire senza salvare.';

  @override
  String get guideDuplicateTitle => 'Duplicare un volume, per le collane';

  @override
  String get guideDuplicate =>
      'Per inserire in fretta i volumi di una collana o di un\'opera in più volumi, apri la scheda di un volume e tocca «Duplica». Si apre un nuovo volume già compilato con i dati in comune: titolo, autori, editore, anno, lingua, formato, collana, genere, tag, posto, misure, colore del dorso, dati di acquisto e stato (per esempio «Letto in prestito», con «Preso da»). Sullo scaffale va subito a destra dell\'originale.\n\nSe nel titolo o nella collana c\'è un numero di volume, come «vol. 3», «n. 12» o «tomo II», o un numero in fondo alla collana dopo una virgola («Classici, 12»), passa da solo al successivo; in una rivista passa al successivo il numero.\n\nRestano vuoti ISBN, sottotitolo, copertina, pagine, descrizione, note, voto, lettura, prestito e, per le riviste, la data di uscita. Scrivi o leggi l\'ISBN del nuovo volume: con la ricerca online accesa, titolo, autori e anno arrivano dal catalogo. Dopo il salvataggio, «Duplica ancora» prepara subito il volume successivo.';

  @override
  String get guideStatusTitle => 'Libri letti in prestito, ceduti e desiderati';

  @override
  String get guideStatus =>
      'Ogni volume ha uno stato. Lo scegli nel modulo, subito sotto «Libro» e «Rivista», oppure nella scheda del volume, toccando il pulsante con lo stato:\n• «Ce l\'ho»: lo stato normale, per i volumi che hai in casa;\n• «Letto in prestito»: un libro che hai letto ma non è tuo, per esempio preso in biblioteca o da un amico. Sceglierlo lo segna anche come letto (se non l\'hai ancora finito, tocca «Letto» per toglierlo). In «Preso da» puoi scrivere da chi o da dove viene;\n• «Ceduto»: un volume che non hai più. Puoi indicare come se n\'è andato (regalato, venduto, scambiato, donato, perso, prestato e mai restituito, altro), quando e a chi;\n• «Lista desideri»: un volume che non hai ma che vorresti.\n\nI volumi «Letti in prestito» e «Ceduti» non stanno negli scaffali: se ne scegli uno che aveva un posto, lo lascia. Se invece sposti su un ripiano un volume letto in prestito o ceduto, torna «Ce l\'ho».\n\n«Tutti» e il numero dei volumi comprendono anche i volumi letti in prestito e ceduti (non la lista desideri); per vedere solo quelli usa i filtri «Letti in prestito» e «Ceduti». Il filtro «Letti» mostra tutto quello che hai letto, tuo, preso in prestito o ceduto: è il catalogo delle tue letture.\n\nPer aggiungere un libro preso in biblioteca, leggi il codice a barre come per gli altri, poi nel modulo tocca «Letto in prestito» prima di salvare. «Leggi un altro» prepara il libro successivo con lo stesso stato e lo stesso «Preso da»: comodo per una pila di libri della biblioteca. Se dopo lo compri, cambia lo stato in «Ce l\'ho» e indica il posto.';

  @override
  String get guideLoansTitle => 'Prestare un libro e farselo restituire';

  @override
  String get guideLoans =>
      'Quando presti un libro, tocca «Modifica» nella sua scheda e scrivi il nome in «Prestato a». Se vuoi, scegli anche una data in «Da restituire entro».\n\nIl nome e la data si vedono nell\'elenco e nella scheda. Quando la data è passata, il libro è segnato in rosso, in cima a «Libri» compare un avviso e tra i filtri c\'è «In ritardo», che mostra solo quei libri. L\'avviso si vede quando apri Katáloga: non arrivano notifiche.\n\nQuando il libro torna, tocca «Restituito» nella scheda. Tutti i libri prestati si trovano con il filtro «In prestito».';

  @override
  String get guideSearchTitle => 'Cercare e filtrare';

  @override
  String get guideSearch =>
      'Nella casella di ricerca, in cima a «Libri», scrivi una o più parole: Katáloga cerca in titolo, sottotitolo, numero, autori, editore, ISBN, ISSN, collana, genere, tag, note, negozio, «Preso da» e «A chi», e mostra i volumi che contengono tutte le parole. La X svuota la casella.\n\nSotto la ricerca ci sono i filtri, su una riga sola: se non ci stanno tutti, sul bordo compare una freccia; toccala, o trascina la riga di lato, per vedere gli altri.\n• «Tutti»: tutti i volumi, compresi quelli letti in prestito e ceduti, tranne quelli della lista desideri;\n• «Libri» e «Riviste»: lo stesso, solo libri o solo riviste;\n• «Da leggere»: quelli non ancora segnati come letti, tuoi o presi in prestito;\n• «Letti»: tutti quelli che hai letto, tuoi, presi in prestito o ceduti;\n• «In prestito»: quelli prestati a qualcuno; se per qualcuno la data di restituzione è passata, accanto compare «In ritardo»;\n• «Desideri»: la lista desideri;\n• «Letti in prestito» e «Ceduti»: vedi «Libri letti in prestito, ceduti e desiderati».\n\nSe usi i tag, il pulsante «Tag» mostra solo i volumi con il tag che scegli; tocca la X sul tag per togliere il filtro. Ricerca, filtri e tag si possono usare insieme.';

  @override
  String get guideBulkTitle => 'Modificare più volumi insieme';

  @override
  String get guideBulk =>
      'In «Libri» tocca «Seleziona», oppure tieni premuto un volume, e tocca i volumi da scegliere. «Seleziona tutti» sceglie tutti quelli che vedi nell\'elenco: puoi prima cercare o filtrare. Poi tocca «Modifica» in basso e scegli cosa fare:\n• «Sposta in un ripiano o luogo»: i volumi vanno in fondo a destra, nell\'ordine in cui li hai scelti;\n• «Condividi»: un\'immagine o un catalogo PDF di quei volumi, vedi «Condividere la biblioteca: immagini e catalogo PDF»;\n• «Colore del dorso» e «Altezza e spessore»;\n• «Cerca le misure nei cataloghi», per i libri con ISBN di cui manca l\'altezza;\n• «Dati di acquisto»: lo stesso negozio, la stessa data o lo stesso prezzo per tutti (quello che lasci vuoto non cambia), oppure «Cancella i dati di acquisto da tutti»;\n• «Aggiungi un tag» o «Togli un tag»;\n• «Cambia stato»: «Ce l\'ho», «Letto in prestito», «Ceduto» o «Lista desideri», per esempio per segnare come ceduta una scatola di libri regalati;\n• «Segna come letti» o «Segna come da leggere»;\n• «Elimina», che non si può annullare.\n\nPer uscire dalla selezione tocca la X in alto (o premi Esc).';

  @override
  String get guideStatsTitle =>
      'Statistiche: quanti libri hai e quanti ne leggi';

  @override
  String get guideStats =>
      'In ⋮ › Statistiche vedi quanti volumi hai in casa, quanti ne hai letti e quanti sono da leggere, prestati o desiderati. Sotto ci sono i libri letti ogni anno, i voti e, per i volumi in casa, i generi, gli autori e gli editori più presenti, le lingue, gli anni di pubblicazione, le stanze in cui stanno e la spesa per gli acquisti.\n\nUn libro conta in un anno se ha la data di lettura: la scegli nella scheda con «Aggiungi la data», o arriva con un\'importazione. Se la biblioteca è di più persone, tocca un nome per vedere le letture di quella sola.\n\nI conti si fanno sul dispositivo e non vanno da nessuna parte.';

  @override
  String get guidePlacesTitle => 'Descrivere la casa: stanze, mobili e ripiani';

  @override
  String get guidePlaces =>
      'Nella sezione «Librerie» si scende di livello: stanza › mobile › ripiano. Il pulsante «Aggiungi» aggiunge quello che serve dove ti trovi: all\'inizio le stanze («Aggiungi stanza»), poi in ogni stanza i mobili. Su uno schermo piccolo è in basso a destra; su uno schermo grande è in alto, accanto al titolo, e c\'è anche il riquadro tratteggiato in fondo all\'elenco.\n\nIn cima a «Librerie», e dentro ogni stanza, scegli come vedere i luoghi: «Elenco», oppure «Tutta la casa» («Tutta la stanza» dentro una stanza), con i mobili di ogni stanza disegnati uno accanto all\'altro, tutti alla stessa scala. Tocca un ripiano per vederlo da vicino, o il nome di un mobile per aprirlo. La scelta resta salvata su questo dispositivo.\n\nQuando aggiungi un mobile, scegli che cos\'è toccando il suo disegno:\n• «Libreria»: un mobile con colonne e ripiani; indica quante colonne e quanti ripiani ha, e le misure di massima;\n• «Mensole»: mensole appese a una parete, senza un mobile intorno;\n• «Scaffale», «Scrivania», «Comodino», «Armadio», «Credenza», «Vetrinetta», «Cassettiera», «Baule» e «Portariviste»: ognuno ha la sua forma; indica le misure di massima e quanti ripiani, vani, cassetti o tasche ha;\n• «Altro»: una scatola o un altro luogo, senza disegno.\n\nIn questi mobili i volumi stanno dove li metti davvero: sul piano della scrivania o del comodino, in un vano, dentro il baule o in un cassetto, che nel disegno si apre quando contiene qualcosa. In un portariviste le riviste si vedono di fronte, con la copertina.\n\nUn mobile che hai già può cambiare forma: aprilo e tocca «Tipo di mobile», sotto il disegno o nel menu ⋮ accanto al nome, scegli che mobile è e tocca «Disegna così». I volumi restano: dall\'alto in basso, i ripiani di prima diventano le parti del nuovo disegno. Da lì si cambia anche quanti cassetti, ripiani o tasche ha.\n\nPer passare da mensole a libreria, o da libreria a mensole, scegli l\'altra in «Tipo di mobile», oppure in cima a «Misure e posizione dei ripiani»: i ripiani, le misure e i libri restano come sono, cambia solo il mobile disegnato intorno.\n\nSe dei volumi sono nel mobile ma in nessuna delle sue parti, nel disegno non si vedono: la pagina del mobile te lo dice, e con un tocco li metti nella prima parte.\n\nIl nome puoi scriverlo o toccarne uno pronto (Soggiorno, Studio, Camera da letto…); se c\'è già un luogo con quel nome, Katáloga aggiunge un numero. Per un mobile disegnato il nome è già scritto («Libreria», «Scrivania», «Scrivania 2»…): puoi tenerlo e andare avanti, oppure scriverci sopra.\n\nPer librerie e mensole si apre subito la schermata delle misure: per ogni ripiano la larghezza, l\'altezza libera sopra il piano e la posizione (da sinistra o da destra, e da terra), in centimetri. Il ripiano su cui stai scrivendo è evidenziato nel disegno. Puoi aggiungere o togliere ripiani e, per una libreria ad angolo, «Aggiungi un lato ad angolo». Le misure si cambiano quando vuoi con «Misure e posizione dei ripiani»; per gli altri mobili il pulsante si chiama «Misure del mobile» e, cambiando larghezza e altezza, le parti si adattano.\n\nI ripiani hanno un nome automatico: «Ripiano 1», «Ripiano 2»… dall\'alto in basso, «Mensola 1», «Mensola 2»… per le mensole a parete, e «Sul piano», «Cassetto 1», «Vano 1» o «Tasca 1» negli altri mobili. Nella stessa schermata delle misure puoi dare a ogni ripiano un nome tuo, tutti insieme, nel campo «Nome (facoltativo)»; se lo lasci vuoto resta quello automatico.\n\nPer cambiare il nome di un luogo tocca il nome in cima alla pagina, o la matita accanto. Il menu ⋮ accanto al nome serve anche a cambiarne le misure (o a disegnarlo, se è un «Altro»), a sceglierne i colori e a eliminarlo. Eliminando un luogo si eliminano anche quelli che contiene; i volumi che c\'erano passano al luogo di sopra, o restano senza posizione se elimini una stanza. Il percorso sotto il titolo ti riporta ai livelli di sopra.';

  @override
  String get guideBookcaseTitle =>
      'La libreria disegnata e il ripiano da vicino';

  @override
  String get guideBookcase =>
      'Aprendo una libreria o un gruppo di mensole vedi il disegno in scala, con i dorsi dei volumi sui ripiani. In una libreria ad angolo puoi passare dalla vista dell\'angolo com\'è a quella con i lati aperti, uno accanto all\'altro. Tocca un dorso per aprire il volume, oppure un ripiano per vederlo da vicino.\n\nCon «Colori», sotto il disegno, scegli i colori del mobile: la struttura (fianchi, cappello e zoccolo), i ripiani, il fondo e, per le mensole a parete, le mensole e il muro dietro. Tocca un colore e il disegno cambia subito; «Altro colore…» ne fa scegliere uno qualsiasi e «Rimetti i colori originali» torna a quelli di sempre. I colori valgono per quel mobile, si salvano con «Salva» e passano agli altri dispositivi con la sincronizzazione.\n\nNel ripiano da vicino, sotto il disegno della libreria con il ripiano evidenziato, ci sono le sue misure: larghezza e altezza libera sopra il piano (per una mensola senza niente sopra, solo la larghezza). Le stesse misure le vedi quando scegli il ripiano di un libro in «Modifica». Poi ci sono i dorsi in fila, le impostazioni del ripiano e l\'elenco «Da sinistra a destra». Le impostazioni sono:\n• «Ripiano pieno»: accendilo se i libri registrati occupano davvero tutta la larghezza del ripiano. Nel disegno i dorsi si allargano fino a riempirlo, e Katáloga impara quanto sono spessi i tuoi libri: la taratura vale poi per il disegno di tutti i ripiani;\n• «Libri allineati»: a sinistra, al centro o a destra.';

  @override
  String get guideMoveTitle => 'Spostare i libri trascinandoli';

  @override
  String get guideMove =>
      'Puoi cambiare l\'ordine dei libri, e spostarli da un ripiano all\'altro, trascinandoli: col dito tieni premuto il libro un attimo e poi muovilo, col mouse prendilo e spostalo.\n• Sullo stesso ripiano: nel ripiano da vicino trascina un dorso, o una riga dell\'elenco «Da sinistra a destra», nel punto in cui deve stare. Dai puntini a destra della riga si trascina subito, anche col dito.\n• Su un altro ripiano: nel disegno della libreria trascina il dorso sul nuovo ripiano; dal ripiano da vicino, trascinalo sul disegno in alto.\n\nQuando un libro cambia ripiano compare «Annulla», per rimetterlo dov\'era. Per spostare molti libri insieme vedi «Modificare più volumi insieme», e per metterli nell\'ordine di una foto vedi «Sistemare i libri da una foto dello scaffale»; per portarne uno in un altro mobile o in un\'altra stanza usa «Sposta» nella sua scheda.';

  @override
  String get guideSpinesTitle => 'Dorsi, misure e colori';

  @override
  String get guideSpines =>
      'Nei disegni ogni dorso è alto e spesso come il libro vero. Se le misure non si conoscono, Katáloga le stima: l\'altezza è uguale per tutti i libri (21 cm, 28 per le riviste) e lo spessore dipende dal numero di pagine, se lo conosci. Le misure puoi scriverle tu in «Modifica» (altezza e spessore in centimetri), oppure arrivano dai cataloghi con la ricerca per ISBN. Per i libri che hai già, usa «Cerca le misure nei cataloghi» (vedi «Modificare più volumi insieme»).\n\nSe c\'è la copertina, il colore del dorso è preso da lì («Automatico»). Puoi sceglierne un altro in «Modifica», alla voce «Colore del dorso», oppure per più volumi insieme.';

  @override
  String get guideBackupTitle => 'Backup e ripristino';

  @override
  String get guideBackup =>
      'I tuoi dati stanno su questo dispositivo. Per non perderli salva spesso un backup con ⋮ › Salva un backup: è un file .zip con tutti i libri, le riviste, i luoghi e le copertine. Scegli dove salvarlo (dal sito, il browser lo scarica tra i download) e tienine una copia anche fuori dal dispositivo, per esempio su una chiavetta o nel cloud. Quando ci sono modifiche non ancora salvate in un backup, in cima a «Libri» compare un promemoria con il pulsante «Salva backup»: appena il backup è salvato, sparisce.\n\nPer tornare a un backup usa ⋮ › Ripristina da un backup e scegli il file .zip. Katáloga ti mostra cosa contiene e chiede conferma, perché il ripristino sostituisce tutto quello che c\'è ora nell\'app.\n\nCon un backup puoi anche portare la biblioteca su un altro dispositivo, o dal sito all\'app Android e viceversa. Il backup automatico di Android non copia Katáloga: per passare a un nuovo dispositivo usa un backup di Katáloga o la sincronizzazione con Google Drive.';

  @override
  String get guideExportTitle => 'Esportare un elenco in CSV, per Excel';

  @override
  String get guideExport =>
      'Con ⋮ › Esporta un elenco salvi un file CSV con i dati scritti di tutti i volumi, una riga per volume: titolo, autori, editore, ISBN, posto, stato, letture, voti, prestiti, acquisti, note e gli altri campi. Lo apri con Excel, LibreOffice o Fogli Google, per stamparlo, contare o cercare a modo tuo.\n\nLo stesso file si può importare di nuovo con ⋮ › Importa libri. L\'importazione aggiunge i libri che mancano, ma non cambia quelli che ci sono già.\n\nUn elenco non è un backup: copertine, colori e mobili disegnati non ci sono. Per non perdere niente usa ⋮ › Salva un backup. Nel file ci sono anche le tue note, i prezzi, la posizione in casa e i nomi delle persone (lettori, proprietari, prestiti): tienilo presente prima di darlo ad altri. Per mostrare i tuoi libri a qualcuno c\'è ⋮ › Condividi la biblioteca.';

  @override
  String get guideShareTitle =>
      'Condividere la biblioteca: immagini e catalogo PDF';

  @override
  String get guideShare =>
      'In ⋮ › Condividi la biblioteca prepari qualcosa di bello da mandare agli amici. In alto scegli che cosa:\n• «Scaffale»: un\'immagine con i dorsi dei tuoi libri in una libreria disegnata;\n• «Copertine»: un\'immagine con tutte le copertine, una accanto all\'altra;\n• «Catalogo»: un file PDF da sfogliare o stampare, con copertina, titolo, autore, editore e anno di ogni volume.\n\nSotto scegli quali libri mostrare: quelli in casa, i letti, i preferiti, la lista desideri, oppure «Li scelgo io…». Puoi cambiare il titolo, l\'ordine (anche per colore, nelle immagini) e il formato. L\'anteprima è proprio l\'immagine che manderai. Se i libri sono tanti, in un\'immagine non ci stanno tutti: Katáloga ti dice quanti restano fuori.\n\n«Condividi» apre le app del tuo dispositivo, per esempio messaggi o email; «Salva» tiene il file per te. Dove il browser non sa condividere i file c\'è solo «Salva».\n\nNelle immagini ci sono solo i libri. Nel catalogo voto, posizione in casa, note, prestiti e prezzi restano fuori finché non li scegli tu, e i lettori e i proprietari non ci sono mai. Tutto si crea sul dispositivo e Katáloga non lo riceve. Le copertine sono di editori e autori: usale per parlare dei tuoi libri, non per vendere.';

  @override
  String get guideSyncTitle => 'Sincronizzazione con Google Drive';

  @override
  String get guideSync =>
      'Per avere la stessa biblioteca su tutti i tuoi dispositivi, apri ⋮ › Sincronizzazione nel cloud e tocca «Collega Google Drive»: scegli il tuo account Google e consenti l\'accesso ai file creati da Katáloga. La biblioteca viene copiata nel tuo Drive, in una cartella «Katáloga»; Katáloga non vede gli altri tuoi file.\n\nDa quel momento si sincronizza da sola: all\'apertura, pochi secondi dopo ogni modifica e quando torni nell\'app. La nuvola in alto in «Libri» mostra se è tutto sincronizzato; toccandola apri la pagina della sincronizzazione. Nel browser Google chiede conferma una volta ogni ora: quando serve, la nuvola si colora e basta toccarla.\n\nSugli altri dispositivi collega lo stesso account Google. Se lì c\'è già una biblioteca diversa, Katáloga ti chiede se unire le due (consigliato), usare quella del Drive o quella del dispositivo. Se cambi lo stesso libro su due dispositivi, le modifiche si uniscono. Se nel Drive mancano molti volumi che sul dispositivo ci sono, Katáloga ti chiede cosa fare prima di toglierli.\n\nPuoi scollegare il Drive quando vuoi, dalla stessa pagina: i libri restano sia sul dispositivo sia nel Drive.';

  @override
  String get guideImportTitle =>
      'Importare i libri da un\'altra app o da un elenco';

  @override
  String get guideImport =>
      'Se hai già un elenco dei tuoi libri, in un\'altra app o in un foglio Excel, scegli ⋮ › Importa libri (o il pulsante che compare quando la biblioteca è vuota). Puoi scegliere un file, incollare un elenco oppure partire da una foto (vedi «Sistemare i libri da una foto dello scaffale»).\n\nKatáloga sa leggere:\n• l\'esportazione di Goodreads (file .csv): arrivano anche letture, voti, recensioni e scaffali, che diventano tag. Per i libri «to-read» scegli tu se vanno nella lista desideri;\n• l\'esportazione di LibraryThing (testo separato da tabulazioni o .csv): arrivano anche raccolte, voti, tag, acquisti e prestiti;\n• l\'esportazione in CSV di HandyLib: vedi «Importare da HandyLib»;\n• un foglio Excel (.xlsx) o un file CSV fatto da te o da un\'altra app: basta una riga con i nomi delle colonne e una colonna «Titolo». Le altre colonne, come autore, editore, ISBN, anno, collana, genere, note o voto, si riconoscono dal nome;\n• l\'elenco CSV di Katáloga: vedi «Esportare un elenco in CSV, per Excel»;\n• il backup di Bibliophilia (file .zip o .sqlite) e i suoi dati recuperati (.json).\n\nPrima di aggiungere i libri di un elenco li vedi tutti e scegli quali tenere: quelli che hai già sono segnati e restano fuori, se non li scegli tu. Con «Dove metterli» finiscono subito nel posto giusto. Se hai sbagliato file, tocca «Annulla» subito dopo.\n\nUn ISBN con le cifre sbagliate non viene importato. Se l\'elenco stesso dice che qualcuno è da verificare, scegli tu se usarlo; se no, lo trovi scritto nelle note.\n\nSe Katáloga non sa leggere un file te lo dice, e con «Segnala» puoi chiedere di aggiungere quel formato. Alcuni backup si possono importare solo dall\'app Android e non dal sito. Per un backup di Katáloga usa invece ⋮ › Ripristina da un backup.';

  @override
  String get guidePhotoTitle => 'Sistemare i libri da una foto dello scaffale';

  @override
  String get guidePhoto =>
      'Se i tuoi libri sono già in Katáloga ma non hanno un posto, o sono in un altro ordine, puoi sistemarli tutti insieme partendo da una foto. Katáloga non legge le foto da sola: lo fa un assistente AI a tua scelta, che scrive l\'elenco dei libri; tu lo riporti in Katáloga.\n• Scegli ⋮ › Sistema i libri da una foto, oppure la stessa voce nel menu ⋮ accanto al nome di un mobile o di un ripiano: così il posto è già scelto.\n• Fotografa lo scaffale, con i dorsi leggibili. Se il mobile ha più colonne, fai una foto per colonna.\n• Tocca «Copia la richiesta», incollala nell\'assistente AI insieme alla foto e aspetta l\'elenco.\n• Riporta l\'elenco con «Scegli un file» o «Incolla un elenco».\n\nPoi dici a Katáloga dove sono quei libri. Il ripiano 1 della foto è quello più in alto: scegli a quale dei tuoi corrisponde, e quelli sotto si abbinano da soli, scendendo. Se un abbinamento non va bene, toccalo e cambialo.\n\nPrima di spostare qualcosa vedi i libri riconosciuti, quelli da controllare e quelli che non sono nella tua biblioteca, che puoi aggiungere. Tocca una riga per indicare tu quale libro è. Con «Sistema» i libri vanno sui ripiani nell\'ordine della foto: di quelli che hai già cambia solo il posto. I libri del ripiano che nella foto non ci sono restano, a destra degli altri. Con «Annulla» torna tutto com\'era.\n\nLa foto la mandi tu all\'assistente AI, secondo le condizioni di quel servizio: Katáloga non la riceve e non la invia. Prima di mandarla controlla che non si vedano persone, documenti o altre cose personali. Un assistente può sbagliare: controlla i libri prima di confermare.';

  @override
  String get guideHandyLibTitle => 'Importare da HandyLib';

  @override
  String get guideHandyLib =>
      'Da HandyLib puoi portare in Katáloga tutti i tuoi libri. In HandyLib esporta la biblioteca in formato CSV (il backup di HandyLib, invece, Katáloga non lo sa leggere); poi in Katáloga scegli ⋮ › Importa libri e indica il file .csv. Prima di importare, Katáloga ti dice quanti libri ha trovato e ti ricorda come li tratta:';

  @override
  String get guideLanguageTitle => 'Lingua';

  @override
  String get guideLanguage =>
      'Katáloga è in italiano e in inglese, e di solito segue la lingua del dispositivo. Per cambiarla tocca una delle bandierine in alto in «Libri», oppure apri ⋮ › Lingua, dove puoi anche tornare a «Come il dispositivo». La scelta vale solo per il dispositivo su cui la fai.';

  @override
  String get guideDevicesTitle => 'Sito, app Android e computer';

  @override
  String get guideDevices =>
      'Katáloga funziona come app Android e come sito, https://giaflogit.github.io/kataloga/, con le stesse funzioni. Dal menu del browser puoi aggiungere il sito alla schermata Home o installarlo come un\'app. Sul sito i dati stanno nella memoria del browser: se la cancelli, la biblioteca sparisce, quindi anche lì salva spesso un backup.\n\nOgni dispositivo, e ogni browser, ha la sua biblioteca: per avere la stessa dappertutto usa la sincronizzazione con Google Drive, oppure un backup e un ripristino.\n\nSugli schermi larghi (tablet, Chromebook, computer) l\'elenco e la scheda del volume stanno affiancati e le sezioni sono a sinistra. Con il mouse i libri si trascinano subito, senza tenere premuto. Dalla tastiera: Ctrl+F per cercare, Ctrl+N per aggiungere un volume, Esc per uscire dalla selezione.';

  @override
  String get guideInfoTitle => 'Privacy, note legali e contatti';

  @override
  String get guideInfo =>
      'Nel menu ⋮ di «Libri» trovi anche:\n• ⋮ › Privacy: quali dati usa Katáloga e chi li vede, con l\'interruttore della ricerca online;\n• ⋮ › Note legali: l\'esclusione di garanzia e i limiti di responsabilità;\n• ⋮ › Suggerimenti: per mandare un\'idea, segnalare un problema o chiedere di importare i libri da un\'altra app;\n• ⋮ › Informazioni e versione: il numero di versione (utile se segnali un problema), il codice sorgente e le licenze.\n\n⋮ › Suggerimenti prepara il messaggio e lo apre nella tua app di posta: lo rileggi e lo invii tu. Se preferisci, scrivi direttamente a giaflogit@gmail.com.';

  @override
  String sideWallShelfName(String side, String index) {
    return 'Lato $side, mensola $index';
  }

  @override
  String get colorsButton => 'Colori';

  @override
  String colorsOf(String name) {
    return 'Colori di \"$name\"';
  }

  @override
  String get colorsHelp =>
      'Tocca un colore: il disegno cambia subito. I colori valgono per questo mobile e si salvano con «Salva».';

  @override
  String get colorPartFrame => 'Struttura del mobile';

  @override
  String get colorPartFrameHelp =>
      'Fianchi, cappello, zoccolo e divisori tra le colonne';

  @override
  String get colorPartShelves => 'Ripiani';

  @override
  String get colorPartBack => 'Fondo del mobile';

  @override
  String get colorPartWallShelves => 'Mensole a parete';

  @override
  String get colorPartWall => 'Muro';

  @override
  String get colorPartWallHelp => 'Il muro dietro le mensole';

  @override
  String get colorOriginal => 'Originale';

  @override
  String get colorSameAsFrame => 'Come la struttura';

  @override
  String get colorOther => 'Altro colore…';

  @override
  String get colorsReset => 'Rimetti i colori originali';

  @override
  String get colorPickerTitle => 'Scegli un colore';

  @override
  String get colorHue => 'Tinta';

  @override
  String get colorSaturation => 'Intensità';

  @override
  String get colorBrightness => 'Luminosità';

  @override
  String get colorCode => 'Codice del colore';

  @override
  String get colorCodeError => 'Scrivi un codice come #6B4423';

  @override
  String get colorWalnut => 'Noce';

  @override
  String get colorWenge => 'Wengé';

  @override
  String get colorCherry => 'Ciliegio';

  @override
  String get colorOak => 'Rovere';

  @override
  String get colorLightOak => 'Rovere chiaro';

  @override
  String get colorBirch => 'Betulla';

  @override
  String get colorLightGrey => 'Grigio chiaro';

  @override
  String get colorSage => 'Verde salvia';

  @override
  String get colorIvory => 'Avorio';

  @override
  String get colorPearlGrey => 'Grigio perla';

  @override
  String get colorDove => 'Tortora';

  @override
  String get colorPaleYellow => 'Giallo tenue';

  @override
  String get colorOldRose => 'Rosa antico';

  @override
  String get colorTerracotta => 'Terracotta';

  @override
  String get colorNightBlue => 'Blu notte';

  @override
  String get shelfNameField => 'Nome (facoltativo)';

  @override
  String shelfNameAutoHelp(String name) {
    return 'Se lo lasci vuoto: «$name»';
  }

  @override
  String get placeSuggestionsLabel => 'Oppure tocca un nome:';

  @override
  String placeSuggestions(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      'room': 'Soggiorno|Studio|Camera da letto|Cameretta|Camera degli ospiti|Ingresso|Corridoio|Cucina|Sala da pranzo|Mansarda|Taverna|Cantina|Garage|Ufficio',
      'furniture': 'Libreria|Libreria grande|Libreria piccola|Mensole|Scaffale|Scrivania|Comodino|Armadio|Credenza|Vetrinetta|Cassettiera|Baule|Portariviste',
      'other': 'Ripiano in alto|Ripiano in mezzo|Ripiano in basso|Cassetto|Anta sinistra|Anta destra|Scatola',
    });
    return '$_temp0';
  }

  @override
  String get defaultBookcaseName => 'Libreria';

  @override
  String get defaultWallShelvesName => 'Mensole';

  @override
  String get peopleMenu => 'Lettori';

  @override
  String get peopleIntro =>
      'Se la biblioteca è di più persone, per esempio una coppia o una famiglia, scrivi qui i nomi dei lettori. Nella scheda di ogni volume potrai indicare, se vuoi, di chi è e chi l\'ha letto, con la data.\n\nÈ tutto facoltativo: finché l\'elenco è vuoto, il resto di Katáloga resta com\'è.';

  @override
  String get peoplePrivacy =>
      'I nomi restano nella tua biblioteca, come quelli di «Prestato a»: sul dispositivo, nei backup che salvi tu e, se la colleghi, nel tuo Google Drive. Non vanno mai ai cataloghi online.';

  @override
  String get peopleSyncHint =>
      'Per avere la stessa biblioteca sui dispositivi di tutti, collegate ⋮ › Sincronizzazione nel cloud con lo stesso account Google.';

  @override
  String get peopleEmpty =>
      'Nessun lettore: la biblioteca è di una persona sola.';

  @override
  String get peopleAdd => 'Aggiungi un lettore';

  @override
  String get peopleName => 'Nome';

  @override
  String get peopleNameHint => 'Per esempio «Anna» o «Nonna Pia»';

  @override
  String get peopleRename => 'Cambia nome';

  @override
  String get peopleRenameHint => 'Il nome cambia anche in tutti i volumi.';

  @override
  String get peopleRemove => 'Togli dall\'elenco';

  @override
  String peopleRemoveTitle(String name) {
    return 'Togliere $name?';
  }

  @override
  String get peopleRemoveText =>
      'Il nome sarà tolto dall\'elenco e da tutti i volumi («Di chi è» e «Letto da»). I volumi restano in biblioteca.';

  @override
  String peopleExists(String name) {
    return '$name è già nell\'elenco.';
  }

  @override
  String peopleCounts(int owned, int read) {
    return 'Suoi: $owned · Letti: $read';
  }

  @override
  String get fieldOwners => 'Di chi è';

  @override
  String get fieldReadBy => 'Letto da';

  @override
  String get householdSection => 'Di chi è e chi l\'ha letto';

  @override
  String get ownersHelper =>
      'Nessuno scelto: non indicato. Si possono scegliere anche più persone.';

  @override
  String get readByHelper =>
      'Tocca chi l\'ha letto e, se vuoi, scegli quando. Il volume conta come «Letto» se l\'ha letto almeno una persona.';

  @override
  String get notSpecified => 'Non indicato';

  @override
  String get readNobodySaid => 'Segnato come letto, senza dire da chi.';

  @override
  String get filterPeople => 'Lettori';

  @override
  String get peopleFilterTitle => 'Mostra solo i volumi';

  @override
  String filterOwnedBy(String name) {
    return 'Di $name';
  }

  @override
  String filterReadBy(String name) {
    return 'Letti da $name';
  }

  @override
  String filterNotReadBy(String name) {
    return 'Non ancora letti da $name';
  }

  @override
  String get bulkOwners => 'Di chi è';

  @override
  String get bulkOwnersHint => 'La stessa persona (o le stesse) per tutti';

  @override
  String get bulkReadBy => 'Letto da';

  @override
  String get bulkReadByHint => 'Aggiungi o togli una persona che li ha letti';

  @override
  String bulkOwnersTitle(int count) {
    return 'Di chi sono i $count volumi scelti?';
  }

  @override
  String bulkReadByTitle(int count) {
    return 'Chi ha letto i $count volumi scelti?';
  }

  @override
  String bulkReadByAdd(String name) {
    return 'Segna come letti da $name';
  }

  @override
  String bulkReadByRemove(String name) {
    return 'Togli $name da «Letto da»';
  }

  @override
  String get guidePeopleTitle => 'Biblioteca condivisa: i lettori';

  @override
  String get guidePeople =>
      'Se in casa la biblioteca è di più persone, apri la sezione «Lettori» e scrivi i loro nomi. È facoltativo: finché l\'elenco è vuoto non cambia nulla.\n\nCon almeno un lettore:\n• nella scheda di ogni volume compaiono «Di chi è» (una o più persone, oppure nessuna se non vuoi indicarlo) e «Letto da», con un pulsante per ogni lettore: toccalo per segnare che l\'ha letto, poi «Aggiungi la data» se vuoi dire quando. Il volume conta come «Letto» se l\'ha letto almeno una persona;\n• nel modulo di modifica c\'è la sezione «Di chi è e chi l\'ha letto», con la data di lettura di ciascuno;\n• in «Libri» il pulsante «Lettori» mostra solo i volumi di una persona, quelli che ha letto o quelli che non ha ancora letto;\n• in «Modificare più volumi insieme» puoi indicare di chi sono o chi li ha letti, per tutti quelli scelti.\n\nNella sezione «Lettori» puoi cambiare il nome di un lettore (cambia anche nei volumi) o toglierlo (sparisce dai volumi, che restano in biblioteca).\n\nPer avere la stessa biblioteca sui dispositivi di tutti, collegate ⋮ › Sincronizzazione nel cloud con lo stesso account Google. I nomi restano nella biblioteca: sul dispositivo, nei backup e nel tuo Google Drive, mai nei cataloghi online.';

  @override
  String get readersTab => 'Lettori';

  @override
  String readByOn(String name, String date) {
    return '$name, $date';
  }

  @override
  String readByDate(String name) {
    return 'Letto da $name il';
  }

  @override
  String get readByNoDate => 'quando? (facoltativo)';

  @override
  String readMarked(String name) {
    return 'Segnato come letto da $name.';
  }

  @override
  String get readAddDate => 'Aggiungi la data';

  @override
  String readNobodySaidOn(String date) {
    return 'Segnato come letto il $date, senza dire da chi.';
  }

  @override
  String get viewButton => 'Vista';

  @override
  String get viewTitle => 'Come vuoi vedere i libri?';

  @override
  String get viewList => 'Elenco';

  @override
  String get viewRows => 'Con copertina';

  @override
  String get viewCompact => 'Compatto';

  @override
  String get viewTable => 'Tabella';

  @override
  String get viewGrid => 'Copertine';

  @override
  String get viewSort => 'Ordina per';

  @override
  String get sortTitle => 'Titolo';

  @override
  String get sortAuthor => 'Autore';

  @override
  String get sortYear => 'Anno';

  @override
  String get sortAdded => 'Data di aggiunta';

  @override
  String get sortReverse => 'Ordine inverso';

  @override
  String get viewDetail => 'Scheda del libro';

  @override
  String get detailRight => 'A destra';

  @override
  String get detailBottom => 'Sotto';

  @override
  String get detailFull => 'A tutto schermo';

  @override
  String get viewDetailHint =>
      'Sugli schermi larghi, come il computer. Con «A destra» e «Sotto» puoi anche trascinare il bordo tra l\'elenco e la scheda per dare più spazio all\'uno o all\'altra.';

  @override
  String get viewDeviceNote => 'La scelta vale solo per questo dispositivo.';

  @override
  String get colTitle => 'Titolo';

  @override
  String get colAuthor => 'Autore';

  @override
  String get colPublisher => 'Editore';

  @override
  String get colYear => 'Anno';

  @override
  String get colPlace => 'Posto';

  @override
  String get resizeTooltip => 'Trascina per allargare o stringere';

  @override
  String get guideViewTitle => 'Scegliere come vedere i libri';

  @override
  String get guideView =>
      'In «Libri» tocca «Vista» per scegliere:\n• l\'elenco: «Con copertina» (com\'era finora), «Compatto» (una riga per libro, per vederne di più), «Tabella» (colonne con titolo, autore, editore, anno, posto e, se ci sono i lettori, chi l\'ha letto: tocca il nome di una colonna per ordinare) o «Copertine» (una griglia di copertine);\n• l\'ordine: per titolo, autore, anno o data di aggiunta, anche al contrario;\n• dove si apre la scheda del libro sugli schermi larghi: «A destra», «Sotto» oppure «A tutto schermo», così l\'elenco usa tutta la finestra.\n\nCon la scheda a destra o sotto puoi trascinare il bordo tra l\'elenco e la scheda. Le scelte valgono solo per il dispositivo su cui le fai.';

  @override
  String furnitureName(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'bookcase': 'Libreria',
      'wall': 'Mensole',
      'shelving': 'Scaffale',
      'desk': 'Scrivania',
      'nightstand': 'Comodino',
      'wardrobe': 'Armadio',
      'sideboard': 'Credenza',
      'cabinet': 'Vetrinetta',
      'drawers': 'Cassettiera',
      'chest': 'Baule',
      'magazineRack': 'Portariviste',
      'other': 'Altro',
    });
    return '$_temp0';
  }

  @override
  String get chooseFurniture => 'Che mobile è?';

  @override
  String get furnitureTypeButton => 'Tipo di mobile';

  @override
  String get furnitureTypeHelp =>
      'I volumi restano: dall\'alto in basso, i ripiani di prima diventano le parti del nuovo disegno. Le misure delle singole parti ripartono da quelle che scrivi qui.';

  @override
  String get furnitureAlready =>
      'È già disegnato così. Per aggiungere o cambiare i ripiani usa «Misure e posizione dei ripiani».';

  @override
  String get furnitureKeepsShelves =>
      'Ripiani, misure e libri restano come sono: cambia solo il disegno, con o senza il mobile intorno.';

  @override
  String looseItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Questi $count volumi sono nel mobile, ma non su un ripiano o in un\'altra sua parte: nel disegno non si vedono.',
      one: 'Questo volume è nel mobile, ma non su un ripiano o in un\'altra sua parte: nel disegno non si vede.',
    );
    return '$_temp0';
  }

  @override
  String looseItemsPlace(String part) {
    return 'Metti in «$part»';
  }

  @override
  String get drawLikeThis => 'Disegna così';

  @override
  String get drawFurniture => 'Disegna questo mobile';

  @override
  String get furnitureMeasures => 'Misure del mobile';

  @override
  String get furnitureRoughHelp =>
      'Misure di massima: il disegno cambia mentre scrivi. Poi, con «Misure del mobile», puoi dare a ogni parte le sue misure e il suo nome.';

  @override
  String get perColumnHelp =>
      'Vani, ripiani e cassetti si contano per ogni colonna.';

  @override
  String get drawersField => 'Cassetti';

  @override
  String get pocketsField => 'Tasche';

  @override
  String get compartmentsField => 'Vani';

  @override
  String get deskDrawersLeft => 'A sinistra';

  @override
  String get deskDrawersRight => 'A destra';

  @override
  String get deskDrawersBoth => 'Ai due lati';

  @override
  String get partTop => 'Sul piano';

  @override
  String get partDrawer => 'Cassetto';

  @override
  String get partPocket => 'Tasca';

  @override
  String get partInside => 'Interno';

  @override
  String get partCompartment => 'Vano';

  @override
  String partsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parti',
      one: '1 parte',
    );
    return '$_temp0';
  }

  @override
  String get tapPartCloseUp =>
      'Tocca una parte del mobile per vederla da vicino.';

  @override
  String get tapPartWhere =>
      'Tocca la parte del mobile dove si trova, nel disegno o nell\'elenco.';

  @override
  String get furnitureEditorHelp =>
      'Cambiando larghezza e altezza del mobile, le sue parti si adattano. Poi ogni parte può avere le sue misure, in centimetri; quella su cui stai scrivendo è evidenziata nel disegno. Per aggiungere o togliere cassetti, ripiani o tasche usa «Tipo di mobile».';

  @override
  String get colorPartFurnitureHelp => 'Struttura, ante, cassetti e piano';

  @override
  String get deskDrawersLabel => 'Dove stanno i cassetti';
}
