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
  String get importFromOtherApp => 'Importa da un\'altra app';

  @override
  String get privacy => 'Privacy';

  @override
  String get syncTitle => 'Sincronizzazione nel cloud';

  @override
  String get saveBackup => 'Salva un backup';

  @override
  String get restoreBackup => 'Ripristina da un backup';

  @override
  String get libraryTab => 'Biblioteca';

  @override
  String get shelvesTab => 'Scaffali';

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
  String get fillByHand => 'Compila a mano';

  @override
  String get addPrivacyNote =>
      'Nella richiesta ai cataloghi (SBN, Google Books, Open Library) metto solo il codice ISBN, mai la tua biblioteca. Chi vede anche il tuo indirizzo IP è spiegato in';

  @override
  String get onlineLookupSwitch => 'Ricerca online nei cataloghi';

  @override
  String get onlineLookupOnHint =>
      'Accesa: con l\'ISBN cerco i dati del libro nei cataloghi, anche attraverso il proxy di Katáloga. Spegnendola revochi il consenso.';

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
      'Con la ricerca online Katáloga compila la scheda da sola, cercando il libro nel catalogo SBN, in Google Books e in Open Library, in parte attraverso il proxy di Katáloga.\n• Nella richiesta mette solo il codice ISBN, mai la tua biblioteca.\n• I cataloghi raggiunti direttamente dal tuo dispositivo vedono anche il tuo indirizzo IP; quelli raggiunti attraverso il proxy no.\n• Il proxy non salva le richieste.\nLa ricerca resta spenta finché non la attivi tu. Puoi cambiare idea quando vuoi con l\'interruttore in ⋮ › Privacy.';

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
      'Questo backup è in un formato che la versione web non sa leggere. Importalo dall\'app Android, oppure usa il file biblioteca_recuperata.zip.';

  @override
  String importDatabaseError(String error) {
    return 'Impossibile leggere il database: $error';
  }

  @override
  String get importJsonInvalid => 'Il file JSON non è valido.';

  @override
  String get importJsonEmpty => 'Nel file JSON non ci sono libri.';

  @override
  String get privacyOpening => 'Per Katáloga la tua privacy è fondamentale!';

  @override
  String get privacyIntro =>
      'Katáloga non richiede registrazione né account e non propone pubblicità né utilizza statistiche. Il titolare del trattamento (Gianmarco Florio, autore di Katáloga) non conserva i dati di chi la usa e non li usa per profilare nessuno. Da parte sua ci sono solo due eventuali trattamenti: il transito tecnico delle ricerche per ISBN attraverso il proxy, **soltanto nel caso venissero attivate** (vedi «Il proxy di Katáloga»), e i messaggi che eventualmente gli scrivi. La tua biblioteca resta su questo dispositivo, nei file di backup che salvi tu e, se lo colleghi, nel tuo Google Drive.';

  @override
  String get privacyDrive =>
      'Se colleghi Google Drive, la biblioteca viene copiata nel tuo Drive, in una cartella «Katáloga». Katáloga può vedere solo i file che crea lei, non gli altri tuoi file. I tuoi libri stanno nel servizio di Google, secondo i suoi termini e la sua informativa: il titolare non li riceve né li vede, e Katáloga non li invia a nessun altro. Puoi scollegare il Drive quando vuoi. Sul sito, lo script di accesso di Google si scarica solo quando apri la pagina della sincronizzazione o se la sincronizzazione è attiva. I cookie che può usare servono all\'accesso a Google che chiedi tu: sono strettamente necessari a quel servizio e per questo non serve un consenso separato. Li gestisce Google, secondo la propria informativa; Katáloga non li legge e non li usa.';

  @override
  String get privacyIsbnTitle => 'Ricerca per ISBN';

  @override
  String get privacyIsbn =>
      'La ricerca per ISBN è facoltativa e resta spenta finché non dai il consenso: la prima volta che servirebbe, Katáloga te lo chiede, e puoi accenderla o spegnerla in ogni momento con l\'interruttore in cima a questa pagina. Da spenta, scrivi tu i dati del libro. Quando cerchi un libro, Katáloga lo cerca in questi cataloghi pubblici, per avere titolo, autori, editore e copertina:\n• catalogo SBN delle biblioteche italiane (ICCU, opac.sbn.it)\n• Google Books (Google)\n• Open Library (Internet Archive)\nLa ricerca parte solo quando la chiedi tu.';

  @override
  String get privacyCatalogDataTitle => 'Cosa ricevono i cataloghi';

  @override
  String get privacyCatalogData =>
      'Nella richiesta Katáloga mette solo il codice ISBN del libro cercato, mai il contenuto della tua biblioteca.\nQuando la richiesta parte **direttamente dal tuo dispositivo**, il catalogo vede anche, come succede con qualsiasi sito, il tuo **indirizzo IP** e i dati tecnici della richiesta: dall\'app Android il nome e la versione dell\'app; dal sito il tipo di browser, la lingua preferita e l\'indirizzo del sito. Quando invece passa **dal proxy** (vedi «Il proxy di Katáloga»), il catalogo vede solo il proxy e non te.\n\n**Ricerca dall\'app Android**\n• catalogo SBN: ISBN e il tuo IP\n• Google Books: solo l\'ISBN (tramite proxy)\n• Open Library: ISBN e il tuo IP\n• copertina: il tuo IP (a chi la ospita: Google o Open Library)\n\n**Ricerca dal sito web**\n• catalogo SBN: solo l\'ISBN (tramite proxy)\n• Google Books: solo l\'ISBN (tramite proxy)\n• Open Library: ISBN e il tuo IP\n• copertina: niente di tuo (tramite proxy)\n\nDove compare «il tuo IP», il catalogo riceve anche i dati tecnici della richiesta: dall\'app Android il nome e la versione dell\'app; dal sito il tipo di browser, la lingua preferita e l\'indirizzo del sito.';

  @override
  String get privacyCatalogUseTitle => 'Come trattano questi dati';

  @override
  String get privacyCatalogUse =>
      'Ogni catalogo usa le richieste che riceve come titolare autonomo del trattamento, secondo la propria informativa (per esempio quella di Google: policies.google.com/privacy). Il catalogo SBN è gestito in Italia. Google e Internet Archive (Open Library) hanno sede negli Stati Uniti e possono trattare i dati anche lì: il titolare non controlla questi trasferimenti.';

  @override
  String get privacyCameraTitle => 'Fotocamera';

  @override
  String get privacyCamera =>
      'Serve solo a leggere il codice a barre, direttamente sul dispositivo. Le immagini non vengono salvate né inviate a nessuno.';

  @override
  String get privacyBridgeTitle => 'Il proxy di Katáloga';

  @override
  String get privacyBridge =>
      'Il proxy è un piccolo servizio su Cloudflare (kataloga-ponte.giaflogit.workers.dev) e si usa **a ogni ricerca tramite ISBN, e solo per quella**: dall\'app Android per la parte di ricerca su Google Books; dal sito per le ricerche nel catalogo SBN e su Google Books e per scaricare la copertina. Se il proxy non risponde, quella parte della ricerca non dà risultati: l\'app non la chiede direttamente ai cataloghi. Al proxy arrivano solo: la ricerca (l\'ISBN o, a seconda del caso, il codice della scheda SBN o l\'indirizzo della copertina, che ne derivano), l\'indirizzo IP e i dati tecnici della richiesta (dall\'app Android il nome e la versione dell\'app; dal sito il tipo di browser, la lingua preferita e l\'indirizzo del sito). I dati transitano nell\'istanza Cloudflare creata a questo fine dal titolare ma **non vengono salvati** dal proxy: il titolare non conserva né consulta registri delle richieste, e i Workers Logs di Cloudflare sono disattivati. Base giuridica: per il transito dei dati, il tuo consenso (art. 6.1.a GDPR), che dai attivando la ricerca online e puoi revocare in ogni momento spegnendo l\'interruttore in cima a questa pagina, senza effetto sulle ricerche fatte prima (art. 7.3); per la sicurezza del proxy e della sua chiave, il legittimo interesse del titolare (art. 6.1.f), a cui puoi opporti (art. 21). La tua scelta, con data e ora, la data dell\'informativa e la versione dell\'app, resta salvata solo su questo dispositivo, e puoi mostrarla tu: il titolare non tiene un registro dei consensi, per non raccogliere dati su chi usa Katáloga. I dati non sono usati per altri scopi. Cloudflare li tratta per conto del titolare, come responsabile del trattamento; per proteggere la propria rete agisce invece come titolare autonomo e può conservare dati tecnici, anche fuori dall\'Unione europea, secondo la sua informativa (cloudflare.com/privacypolicy). Secondo quanto dichiarato da Cloudflare, le statistiche che mostra al titolare sono aggregate (numero di richieste e zona geografica approssimativa). I cataloghi interrogati dal proxy (SBN, Google Books e, per le copertine dal sito, Open Library) ricevono solo la ricerca, e non l\'indirizzo IP né gli altri dati tecnici di chi cerca: per loro la richiesta arriva dal proxy. Il codice sorgente del proxy è pubblicato su GitHub: github.com/giaflogit/kataloga/tree/main/tools/catalog-bridge';

  @override
  String get privacyHostingTitle => 'Sito e download';

  @override
  String get privacyHosting =>
      'Il sito e i file dell\'app sono ospitati da GitHub, che come ogni servizio di hosting vede l\'indirizzo IP di chi li apre. Anche i caratteri del sito, compresi quelli per le emoji e per gli altri alfabeti, arrivano dal sito stesso e non da Google Fonts.';

  @override
  String get privacyStorageTitle => 'Memoria del browser e cookie';

  @override
  String get privacyStorage =>
      'Sul sito, Katáloga usa la memoria del browser solo per funzionare: la biblioteca, le impostazioni, l\'accesso al Drive se lo usi e una copia del sito per aprirlo anche senza rete. Non usa cookie propri né strumenti di tracciamento; gli unici cookie possono essere quelli dell\'accesso a Google, e solo se usi la sincronizzazione.';

  @override
  String get privacySecurityTitle => 'Sicurezza, minori e modifiche';

  @override
  String get privacySecurity =>
      'Tutti i collegamenti usano HTTPS. La chiave di Google Books sta solo nel proxy, mai nell\'app, e il proxy è configurato per accettare solo le ricerche che servono a Katáloga. Non ci sono account, e per il Drive Katáloga chiede il permesso più ristretto. Katáloga non è rivolta ai minori di 14 anni, e chi ha meno di 14 anni non può dare da solo il consenso alla ricerca online. Oggi il titolare non conserva dati personali, a parte i messaggi che riceve; se in futuro dovesse conservarne altri, aggiornerà prima questa informativa e lo comunicherà nell\'app. In caso di violazione dei dati avviserebbe il Garante entro 72 ore e, se il rischio è elevato, anche le persone interessate. Questa informativa può cambiare: la data dell\'ultimo aggiornamento è nell\'informativa completa, e le versioni precedenti sono su github.com/giaflogit/kataloga/commits/main/PRIVACY.md';

  @override
  String get privacyRightsTitle => 'Titolare e diritti';

  @override
  String get privacyRights =>
      'Titolare del trattamento: Gianmarco Florio, autore di Katáloga. I dati che inserisci in Katáloga restano sul tuo dispositivo (e, se lo scegli, nel tuo Google Drive): li gestisci tu, e puoi consultarli, modificarli, esportarli o cancellarli in qualsiasi momento dall\'app. Il titolare non riceve né conserva questi dati. Per esercitare i diritti previsti dal GDPR (articoli 15-21, compreso il diritto di opporti alla parte basata sul legittimo interesse; il consenso alla ricerca online lo revochi da solo, con l\'interruttore in cima a questa pagina) o per domande sulla privacy, scrivi a giaflogit@gmail.com: il titolare risponde entro un mese (prorogabile nei casi previsti dalla legge). Poiché i dati del proxy non sono conservati, il titolare potrebbe non essere in grado di identificarti: in quel caso i diritti degli articoli 15-20 non si applicano, salvo che tu fornisca informazioni che permettano di identificarti (art. 11). Se scrivi al titolare, il tuo indirizzo email e il messaggio servono solo a risponderti: restano nella sua casella Gmail (quindi anche nei servizi di Google) e vengono cancellati entro 2 anni dalla chiusura della richiesta. Puoi inoltre proporre reclamo al Garante per la protezione dei dati personali (garanteprivacy.it) o all\'autorità di controllo del paese in cui vivi. Informativa completa: github.com/giaflogit/kataloga/blob/main/PRIVACY.md';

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
  String get changeCover => 'Cambia copertina';

  @override
  String get addCover => 'Aggiungi copertina';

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
  String get drawAsBookcase => 'Disegna come libreria';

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
  String get emptyShelf => 'Ripiano vuoto';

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
    return 'Sui ripiani che hai tolto ci sono $items: resteranno nella libreria, ma senza un ripiano preciso.';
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
}
