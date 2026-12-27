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

/// Le parole che la ricerca nella Guida conosce, oltre a quelle dei testi, in
/// italiano e in inglese. Non si vedono nell'app: servono a trovare il
/// paragrafo giusto anche quando chi cerca usa parole sue.
library;

/// Parole di una lingua per la ricerca nella Guida.
class GuideWords {
  const GuideWords({required this.ignored, required this.synonyms, required this.hints, required this.stem});

  /// Parole che non dicono che cosa si cerca («come», «posso», «il»…), scritte
  /// senza accenti.
  final Set<String> ignored;

  /// Gruppi di parole che qui vogliono dire la stessa cosa. Basta una forma
  /// di ogni parola: «spostare» vale anche per «sposto» e «spostati».
  final List<String> synonyms;

  /// Che cosa può scrivere chi cerca un certo paragrafo: [GuideHint.at] è un
  /// pezzo di quel paragrafo (un test controlla che ci sia ancora).
  final List<GuideHint> hints;

  /// La parola senza la desinenza: «libri» e «libro» diventano «libr».
  final String Function(String word) stem;
}

typedef GuideHint = ({String at, String words});

GuideWords guideWords(String languageCode) => languageCode == 'it' ? _italian : _english;

final _italian = GuideWords(
  stem: _italianStem,
  ignored: _set(
    'a ad ai agli al all alla alle allo altra altre altri altro anche ancora avere abbiamo bisogna c ce che ci cio come con cosa cos cui d '
    'da dagli dai dal dall dalla dalle dallo de degli dei del dell della delle dello deve devo di dopo e ed era '
    'essere fa faccio fai fanno far fare fatto fino fra funziona funzionano gia gli ha hai hanno ho i il in invece io '
    'kataloga l la le lei li lo loro lui ma me mi mia mie miei mio modo ne negli nei nel nell nella nelle nello noi non '
    'nostra nostri nostro o ogni oppure per perche pero piu poi posso possiamo possibile puo qual quale quali '
    'quanta quanto quel quella quelle quelli quello questa queste questi questo qui riesco s sapere se '
    'sei senza serve servono si sia sono sta stanno sto su sua sue sugli sui sul sull sulla sulle sullo suo suoi t te '
    'ti tra tua tue tuo tuoi tutta tutte tutti tutto un una uno usa usare uso va vai vi voglio volta vorrei vuoi',
  ),
  synonyms: const [
    'dispositivo telefono cellulare smartphone telefonino tablet',
    'computer pc portatile chromebook notebook',
    'sito browser web pagina internet',
    'online internet rete connessione offline wifi',
    'eliminare cancellare rimuovere togliere tolgo tolto buttare',
    'aggiungere aggiunto inserire allegare metto mettere registrare catalogare nuovo creare',
    'modificare cambiare correggere aggiornare sistemare',
    'spostare trascinare riordinare muovere',
    'ripiano scaffale mensola palchetto',
    'mobile libreria scaffalatura armadio',
    'stanza camera soggiorno studio cantina soffitta garage',
    'luogo posto posizione collocazione ubicazione trova',
    'scatola scatolone cassa',
    'copertina foto immagine fotografia figura',
    'barre barcode scanner scansione scansionare leggi inquadra',
    'fotocamera camera telecamera',
    'backup salvataggio copia sicurezza salva esportare',
    'ripristino recuperare perso sparito perdere',
    'sincronizzazione sync cloud drive nuvola sincronizzato',
    'scollegare disconnettere staccare disattivare',
    'accendere acceso attivare abilitare',
    'spegnere spento disattivare disabilitare',
    'lettore persona famiglia familiare moglie marito figlio figlia bambino utente condiviso condividere',
    'voto stelle valutazione recensione giudizio punteggio rating',
    'tag etichetta categoria',
    'prezzo costo euro valuta soldi spesa speso pagato valore',
    'acquisto comprare comprato pagato',
    'negozio venditore amazon mercatino',
    'lingua inglese italiano tradurre traduzione',
    'prestito prestare prestato imprestare',
    'regalare regalato donare donato',
    'desideri wishlist desiderato vorrei',
    'duplicare clonare copiare',
    'doppione duplicato doppio ripetuto copia',
    'collana serie saga enciclopedia volumi',
    'rivista giornale fumetto periodico magazine mensile settimanale',
    'vista visualizzazione aspetto griglia',
    'ordine alfabetico ordinare ordinamento',
    'cercare ricerca trovare',
    'selezionare selezione scegliere scelgo scelto multipla molti tanti insieme massa',
    'misure altezza larghezza spessore dimensioni centimetri cm grandezza alto largo spesso',
    'colore tinta colorare',
    'privacy gdpr personali riservatezza sicurezza',
    'contatti email mail scrivere assistenza sviluppatore autore',
    'segnalare problema errore bug guasto segnalazione suggerimento',
    'versione aggiornamento',
    'importare importazione trasferire migrare',
    'installare scaricare',
    'nome rinominare intitolare chiamare',
    'letto lettura leggere finito',
    'annullare indietro sbagliato',
    'isbn codice',
    'trama descrizione riassunto sinossi',
    'note appunti commenti',
    'tastiera scorciatoia tasti',
  ],
  hints: const [
    // Per cominciare
    (at: 'In alto in «Libri» ci sono le bandierine', words: 'menu tre puntini opzioni impostazioni bandiera'),
    (at: 'Katáloga ha quattro sezioni', words: 'iniziare inizio sezioni tutorial istruzioni primo'),
    (at: 'Puoi cominciare dai libri o dalle librerie', words: 'iniziare inizio cominciare primo'),
    // Aggiungere
    (at: '«Aggiungi», in basso a destra, e scegli come', words: 'aggiungere inserire libro nuovo'),
    (at: '«Leggi il codice a barre»: inquadra', words: 'scanner barcode fotocamera'),
    (at: '«Compila a mano»: scrivi tu', words: 'isbn vecchio antico manuale manualmente libro'),
    (at: 'Leggi un altro» per passare', words: 'veloce tanti molti pila velocemente'),
    (at: 'Se hai già lo stesso libro', words: 'doppione doppio duplicato ripetuto due copie presente'),
    // Lettore di codici a barre
    (at: 'Se hai un lettore di codici a barre USB', words: 'pistola scanner laser lettore veloce spara collegare'),
    (at: 'Leggi i codici uno dopo l\'altro', words: 'pistola veloce tanti molti pila serie'),
    (at: 'Se i cataloghi non lo conoscono', words: 'completare incompleto titolo mancante'),
    // Ricerca online
    (at: 'Per compilare un libro dal suo ISBN', words: 'internet connessione cataloghi automatico google sbn'),
    (at: 'La ricerca online resta spenta', words: 'consenso attivare disattivare permesso internet offline'),
    (at: 'Se un catalogo non risponde', words: 'errore trova libro introvabile vuoto compila riprovare'),
    // Copertine
    (at: 'Se hai volumi senza copertina', words: 'mancante manca foto'),
    (at: 'tocca quelle sbagliate per scartarle', words: 'errata sbagliata diversa'),
    // Riviste
    (at: 'Per una rivista scegli «Rivista»', words: 'fumetto giornale periodico'),
    (at: 'Per aggiungere il numero successivo di una rivista', words: 'prossimo nuovo numero uscita'),
    // La scheda
    (at: 'dare un voto da 1 a 5 stelle', words: 'recensione valutare votare giudicare'),
    (at: 'segnare se l\'hai letto', words: 'segnare finito terminato'),
    (at: 'In fondo alla scheda ci sono «Modifica»', words: 'eliminare cancellare libro togliere sbagliato'),
    (at: 'vedere dove si trova: il percorso', words: 'dove trovare libro cercare casa'),
    // Modificare
    (at: 'i tag, cioè etichette libere', words: 'etichette categorie parole gruppi'),
    (at: '«Prestato a»: il nome di chi ha il libro', words: 'prestare amico prestato restituire ridare chi'),
    (at: '«Acquisto»: prezzo di acquisto', words: 'costo pagato speso comprato valore soldi'),
    (at: 'descrizione, note e copertina: con «Aggiungi', words: 'copertina cambiare sostituire foto galleria sbagliata trama'),
    (at: '«Collana o serie» e «Genere»', words: 'categoria romanzo saggio giallo tipo'),
    // Duplicare
    (at: 'Per inserire in fretta i volumi di una collana', words: 'serie saga enciclopedia fumetti manga volumi'),
    // Stato
    (at: '«Letto in prestito»: un libro che hai letto', words: 'biblioteca pubblica comunale amico'),
    (at: 'Per aggiungere un libro preso in biblioteca', words: 'biblioteca pubblica comunale'),
    (at: '«Ceduto»: un volume che non hai più', words: 'regalare vendere donare perso smarrito buttato dare via'),
    (at: '«Tutti» e il numero dei volumi', words: 'quanti quante contare conteggio totale'),
    (at: '«Lista desideri»: un volume che non hai', words: 'wishlist comprare comperare voglio'),
    // Prestiti
    (at: 'Quando presti un libro, tocca', words: 'prestare amico scadenza data restituire entro'),
    (at: 'Il nome e la data si vedono', words: 'ritardo scaduto scadenza avviso notifica promemoria chi'),
    (at: 'Quando il libro torna, tocca', words: 'restituito reso ridato tornato'),
    // Cercare
    (at: 'Nella casella di ricerca, in cima', words: 'cercare trovare libro titolo autore'),
    (at: 'Sotto la ricerca ci sono i filtri', words: 'filtrare solo mostrare soltanto'),
    (at: '«Da leggere»: quelli non ancora', words: 'mostrare solo non letti'),
    // Vista
    (at: 'l\'ordine: per titolo, autore', words: 'alfabetico ordinare ordinamento cronologico recenti'),
    (at: 'l\'elenco: «Con copertina»', words: 'griglia lista grandi piccole tabella foto'),
    (at: 'dove si apre la scheda del libro sugli', words: 'schermo intero finestra'),
    // Più volumi
    (at: '«Seleziona», oppure tieni premuto', words: 'selezione multipla blocco massa tanti molti'),
    (at: '«Elimina», che non si può annullare', words: 'tanti molti tutti'),
    // Statistiche
    (at: 'In ⋮ › Statistiche vedi quanti', words: 'numeri conteggio contare quanti grafico totale speso generi autori'),
    (at: 'Un libro conta in un anno', words: 'letture anno quanti letti data'),
    // Lettori
    (at: 'Se in casa la biblioteca è di più persone', words: 'famiglia moglie marito figli coinquilini genitori'),
    (at: '«Letto da», con un pulsante', words: 'quando data chi proprietario'),
    (at: 'Per avere la stessa biblioteca sui dispositivi di tutti', words: 'condividere famiglia moglie marito'),
    // La casa
    (at: 'Nella sezione «Librerie» si scende di livello', words: 'casa stanze aggiungere creare scaffale'),
    (at: '«Libreria»: un mobile con colonne e ripiani', words: 'aggiungere creare nuova billy ikea scaffale'),
    (at: '«Scaffale», «Scrivania»', words: 'aggiungere creare disegnare mobile forma cassetto comodino baule portariviste rivista'),
    (at: 'Un mobile che hai già può cambiare forma', words: 'cambiare tipo mobile trasformare diventare scrivania comodino cassetto aggiungere'),
    (at: 'Per passare da mensole a libreria', words: 'mensole mensola libreria cambiare trasformare diventare convertire parete'),
    (at: 'Se dei volumi sono nel mobile ma', words: 'zero volumi spariti vedono mancano vuoto portariviste disegno'),
    (at: '«Altro»: una scatola', words: 'scatolone cantina soffitta garage'),
    (at: 'Per librerie e mensole si apre subito', words: 'angolo misurare metro centimetri'),
    (at: 'Per cambiare il nome di un luogo', words: 'rinominare'),
    (at: '«Elenco», oppure «Tutta la casa»', words: 'mappa panoramica pianta planimetria insieme'),
    // Il disegno
    (at: 'Con «Colori», sotto il disegno', words: 'bianco legno muro parete tinta'),
    (at: '«Ripiano pieno»: accendilo', words: 'spazio vuoto taratura'),
    // Spostare
    (at: 'Puoi cambiare l\'ordine dei libri', words: 'riordinare mouse dito'),
    (at: 'Quando un libro cambia ripiano compare', words: 'tornare sbaglio errore'),
    // Foto
    (at: 'Se i tuoi libri sono già in Katáloga ma non', words: 'foto fotografia ordine riconoscere intelligenza artificiale ai chatgpt claude gemini posizione'),
    (at: 'Poi dici a Katáloga dove sono quei libri', words: 'ripiano quale abbinare scegliere foto'),
    (at: 'La foto la mandi tu all\'assistente', words: 'privacy foto dati personali assistente ai'),
    // Dorsi
    (at: 'Nei disegni ogni dorso è alto e spesso', words: 'grande piccolo dimensione pagine'),
    (at: 'il colore del dorso è preso da lì', words: 'dorso costa colore'),
    // Backup
    (at: 'I tuoi dati stanno su questo dispositivo', words: 'perdere sicurezza salvare chiavetta'),
    (at: 'Per tornare a un backup', words: 'recuperare perso perduto cancellato sparito libri dati'),
    (at: 'Con un backup puoi anche portare', words: 'cambiare cambio nuovo passare trasferire spostare telefono'),
    // Elenco CSV
    (at: 'Con ⋮ › Esporta un elenco salvi', words: 'esportare excel foglio calcolo stampare stampa csv tabella scaricare'),
    // Condividere
    (
      at: 'In ⋮ › Condividi la biblioteca prepari',
      words: 'mandare inviare amici whatsapp instagram social immagine foto poster catalogo pdf mostrare pubblicare',
    ),
    // Sincronizzazione
    (at: 'Per avere la stessa biblioteca su tutti i tuoi dispositivi', words: 'nuovo cambiare telefono account collegare'),
    (at: 'Sugli altri dispositivi collega lo stesso account', words: 'unire due fondere secondo'),
    (at: 'Puoi scollegare il Drive', words: 'smettere disattivare uscire logout'),
    // Importare
    (at: 'Se hai già un elenco dei tuoi libri', words: 'importare anobii libib excel csv passare altra app'),
    (at: 'l\'esportazione di Goodreads', words: 'goodreads to-read'),
    (at: 'l\'esportazione di LibraryThing', words: 'librarything'),
    (at: 'un foglio Excel (.xlsx)', words: 'excel xlsx foglio calcolo csv colonne'),
    (at: 'il backup di Bibliophilia', words: 'bibliophilia'),
    (at: 'Un ISBN con le cifre sbagliate', words: 'verificare affidabilita'),
    // Lingua
    (at: 'Katáloga è in italiano e in inglese', words: 'english tradurre bandiera francese spagnolo tedesco'),
    // Dispositivi
    (at: 'Katáloga funziona come app Android', words: 'installare scaricare icona iphone ipad windows mac play store'),
    (at: 'Sugli schermi larghi (tablet', words: 'tastiera scorciatoie tasti ctrl'),
    // Info
    (at: '⋮ › Privacy: quali dati usa', words: 'dati personali vede spia sicurezza'),
    (at: '⋮ › Informazioni e versione: il numero', words: 'aggiornare aggiornamento quale licenza'),
    (at: 'giaflogit@gmail.com', words: 'contattare aiuto assistenza sviluppatore autore problema errore bug idea proposta'),
  ],
);

final _english = GuideWords(
  stem: _englishStem,
  ignored: _set(
    'a about after all also an and another any are as at be been before but by can cannot can t could d did do does doesn don '
    'each every for from get got had has have having help how i if in into is isn it its just kataloga ll like m made '
    'make many may me more my need no not of on one or other our possible re s should so some that the their them then there '
    'these they this those to until up us use used using ve want was way we were what which whose why '
    'will with without won work works would you your',
  ),
  synonyms: const [
    'device phone smartphone mobile tablet cellphone',
    'computer pc laptop desktop chromebook notebook',
    'website site browser web internet page',
    'online internet network connection offline wifi',
    'delete remove erase trash discard take off',
    'add insert attach enter register catalogue catalog new create',
    'edit change modify correct fix update',
    'move drag reorder rearrange',
    'shelf shelves rack',
    'bookcase bookshelf furniture cabinet',
    'room bedroom living study attic basement garage cellar',
    'place position location spot',
    'box crate trunk',
    'cover photo picture image photograph',
    'barcode scanner scan',
    'camera webcam',
    'backup save copy safety export',
    'restore recover lost lose disappeared',
    'sync synchronize synchronise synchronization cloud drive synced',
    'disconnect unlink',
    'on enable activate',
    'off disable deactivate',
    'reader person people family wife husband son daughter child kids user shared share',
    'rate rating stars review score vote',
    'tag label category',
    'price cost currency money spent paid value',
    'purchase buy bought paid',
    'shop store seller amazon',
    'language italian english translate translation',
    'loan lend lent lending',
    'borrow borrowed',
    'gone sold sell donate donated gift gave given',
    'wishlist wish wanted',
    'duplicate clone copy',
    'series saga encyclopedia volumes collection',
    'magazine comic newspaper periodical journal',
    'view display layout grid appearance',
    'order sort sorting alphabetical',
    'search find look',
    'select selection pick choose chosen multiple several bulk batch',
    'size height width thickness dimension centimetre centimeter cm measurement tall wide thick big',
    'colour color paint',
    'catalogue catalog',
    'privacy gdpr personal security',
    'contact email mail write support developer author',
    'report problem error bug issue feedback suggestion',
    'version update upgrade',
    'import transfer migrate',
    'install download',
    'name rename call',
    'read reading finished',
    'undo revert wrong mistake',
    'isbn code',
    'description plot summary synopsis blurb',
    'notes comments',
    'keyboard shortcut keys',
  ],
  hints: const [
    // Getting started
    (at: 'At the top of “Books” there are the flags', words: 'menu three dots options settings flag'),
    (at: 'Katáloga has four sections', words: 'begin beginning sections tutorial instructions first'),
    (at: 'You can start from the books', words: 'begin beginning first'),
    // Adding
    (at: '“Add”, at the bottom right, and choose how', words: 'add new book insert'),
    (at: '“Scan the barcode”: point the camera', words: 'scanner barcode'),
    (at: '“Fill in by hand”: type the details', words: 'isbn old antique manual manually'),
    (at: 'Scan another” to go straight', words: 'fast quick stack pile many'),
    (at: 'If you already have the same book', words: 'duplicate double twice copies two'),
    // Barcode scanner
    (at: 'If you have a USB or Bluetooth barcode scanner', words: 'gun laser reader fast connect'),
    (at: 'Scan the codes one after another', words: 'gun fast quick many pile stack'),
    (at: 'If the catalogues don\'t know it', words: 'complete incomplete missing title'),
    // Online search
    (at: 'To fill in a book from its ISBN', words: 'internet connection catalogue automatic google sbn'),
    (at: 'Online search stays off until', words: 'consent enable disable permission internet offline'),
    (at: 'If a catalogue doesn\'t answer', words: 'error not found missing empty retry'),
    // Covers
    (at: 'If you have items without a cover', words: 'missing photo'),
    (at: 'tap any wrong ones to leave them out', words: 'wrong different mistaken'),
    // Magazines
    (at: 'For a magazine choose “Magazine”', words: 'comic newspaper periodical'),
    (at: 'To add the next issue of a magazine', words: 'following new number'),
    // Item page
    (at: 'rate it from 1 to 5 stars', words: 'review score vote'),
    (at: 'mark whether you have read it', words: 'mark finished'),
    (at: 'At the bottom of the page there are “Edit”', words: 'delete remove book erase'),
    (at: 'see where it is: the room', words: 'where find book home'),
    // Editing
    (at: 'tags, free labels like', words: 'labels categories keywords groups'),
    (at: '“Lent to”: the name of the person', words: 'lend friend lent return give back who borrowed'),
    (at: '“Purchase”: purchase price', words: 'cost paid spent bought value money'),
    (at: 'description, notes and cover: with “Add cover”', words: 'cover change replace photo gallery wrong plot'),
    (at: '“Series” and “Genre”', words: 'category novel essay crime type'),
    // Duplicating
    (at: 'To quickly add the volumes of a series', words: 'saga encyclopedia comics manga volumes'),
    // Status
    (at: '“Borrowed & read”: a book you have read', words: 'public library friend'),
    (at: 'To add a book borrowed from the library', words: 'public library'),
    (at: '“Gone”: an item you no longer have', words: 'give gave away sell sold donate lost thrown gift'),
    (at: '“All” and the number of items', words: 'count total'),
    (at: '“Wishlist”: an item you don\'t have', words: 'buy want wish'),
    // Loans
    (at: 'When you lend a book, tap', words: 'lend friend due date return by'),
    (at: 'The name and the date are shown', words: 'overdue late expired notice notification reminder who'),
    (at: 'When the book comes back, tap', words: 'returned given back'),
    // Searching
    (at: 'In the search box at the top', words: 'search find book title author'),
    (at: 'Below the search box there are the filters', words: 'filter only show just'),
    (at: '“To read”: those not yet marked', words: 'show only unread'),
    // View
    (at: 'the order: by title, author', words: 'alphabetical alphabetically sort sorting chronological recent'),
    (at: 'the list: “With covers”', words: 'grid list large small table photos'),
    (at: 'where the book page opens on wide', words: 'full screen window'),
    // Several items
    (at: '“Select”, or press and hold', words: 'multiple selection bulk batch many'),
    (at: '“Delete”, which cannot be undone', words: 'many all'),
    // Statistics
    (at: 'In ⋮ › Statistics you see how many', words: 'numbers count chart graph total spent genres authors'),
    (at: 'A book counts in a year', words: 'reads year how many date'),
    // Readers
    (at: 'If the library at home belongs to more', words: 'family wife husband children flatmates parents'),
    (at: '“Read by”, with a button', words: 'when date who owner'),
    (at: 'To have the same library on everyone\'s devices', words: 'share family wife husband'),
    // Home
    (at: 'In the “Bookcases” section you go down', words: 'home house rooms add create'),
    (at: '“Bookcase”: a piece of furniture with columns', words: 'add create new billy ikea bookshelf number columns'),
    (at: '“Shelving unit”, “Desk”', words: 'add create draw furniture shape drawer nightstand trunk magazine rack'),
    (at: 'A piece of furniture you already have can change shape', words: 'change type furniture turn into desk nightstand drawer add'),
    (at: 'To switch from wall shelves to a bookcase', words: 'wall shelves bookcase change turn convert switch'),
    (at: 'If some items are in the furniture but', words: 'zero items disappeared missing empty magazine rack drawing'),
    (at: '“Other”: a box', words: 'crate attic basement garage'),
    (at: 'For bookcases and wall shelves the measurements', words: 'corner measure metre centimetres'),
    (at: 'To change a place\'s name', words: 'rename'),
    (at: '“List”, or “Whole house”', words: 'map overview floor plan'),
    // Drawing
    (at: 'With “Colours”, under the drawing', words: 'white wood wall paint'),
    (at: '“Full shelf”: turn it on', words: 'space empty calibration'),
    // Moving
    (at: 'You can change the order of the books', words: 'reorder rearrange mouse finger'),
    (at: 'When a book changes shelf', words: 'back mistake error'),
    // Photo
    (at: 'If your books are already in Katáloga but', words: 'photo picture shelf order recognise artificial intelligence ai chatgpt claude gemini position'),
    (at: 'Then you tell Katáloga where those books', words: 'which shelf match choose photo'),
    (at: 'You send the photo to the AI assistant', words: 'privacy photo personal data assistant ai'),
    // Spines
    (at: 'In the drawings each spine is as tall', words: 'big small size pages'),
    (at: 'the spine colour is taken from it', words: 'spine colour'),
    // Backup
    (at: 'Your data is stored on this device', words: 'lose safety save'),
    (at: 'To go back to a backup', words: 'recover lost deleted disappeared books data'),
    (at: 'With a backup you can also move', words: 'change new switch transfer phone'),
    // CSV list
    (at: 'With ⋮ › Export a list you save', words: 'export excel spreadsheet print csv table download'),
    // Sharing
    (
      at: 'With ⋮ › Share your library you make',
      words: 'send friends whatsapp instagram social picture image poster catalogue pdf show post',
    ),
    // Sync
    (at: 'To have the same library on all your devices', words: 'new change phone account connect'),
    (at: 'On your other devices connect the same', words: 'merge two join second'),
    (at: 'You can disconnect Drive', words: 'stop disable logout'),
    // Import
    (at: 'If you already have a list of your books', words: 'import libib excel csv switch another app'),
    (at: 'the Goodreads export', words: 'goodreads to-read'),
    (at: 'the LibraryThing export', words: 'librarything'),
    (at: 'an Excel sheet (.xlsx)', words: 'excel xlsx spreadsheet csv columns'),
    (at: 'the Bibliophilia backup', words: 'bibliophilia'),
    (at: 'An ISBN with wrong digits', words: 'check reliability'),
    // Language
    (at: 'Katáloga is in Italian and English', words: 'translate flag french spanish german'),
    // Devices
    (at: 'Katáloga works as an Android app', words: 'install download icon iphone ipad windows mac play store'),
    (at: 'On wide screens (tablets', words: 'keyboard shortcuts keys ctrl'),
    // Info
    (at: '⋮ › Privacy: what data', words: 'personal data sees tracking security'),
    (at: '⋮ › About and version: the version', words: 'update which licence license'),
    (at: 'giaflogit@gmail.com', words: 'contact help support developer author problem error bug idea'),
  ],
);

Set<String> _set(String words) => words.split(' ').toSet();

// Le desinenze dei verbi e dei nomi più comuni, dalla più lunga: quello che
// resta deve avere almeno tre lettere.
final _italianEndings =
    'azione azioni izione izioni amento amenti imento imenti andoli andola andole andolo endoli endola endole endolo '
            'arsi arlo arla arli arle armi arti arci arne ersi erlo erla erli erle ermi irsi irlo irla irli irle '
            'ando endo are ere ire ato ata ati ate uto uta uti ute ito ita iti ite ano ono iamo ava avo avi'
        .split(' ')
      ..sort((a, b) => b.length.compareTo(a.length));

String _italianStem(String word) {
  // Altrimenti «prestito» (di chi prende) e «prestato» (di chi dà) sarebbero uguali.
  if (word == 'prestito' || word == 'prestiti') return 'prestit';
  if (word.length <= 3 || RegExp(r'\d').hasMatch(word)) return word;
  var w = word;
  for (final e in _italianEndings) {
    if (w.length - e.length >= 4 && w.endsWith(e)) {
      w = w.substring(0, w.length - e.length);
      break;
    }
  }
  // «biblioteche» e «biblioteca», «sincronizzazioni» e «sincronizzazione».
  while (w.length > 3 && 'aeiou'.contains(w[w.length - 1])) {
    w = w.substring(0, w.length - 1);
  }
  if (w.length > 3 && (w.endsWith('ch') || w.endsWith('gh'))) w = w.substring(0, w.length - 1);
  return w;
}

String _englishStem(String word) {
  if (word.length <= 3 || RegExp(r'\d').hasMatch(word)) return word;
  var w = word;
  if (w.endsWith('ies') && w.length > 4) {
    w = '${w.substring(0, w.length - 3)}y';
  } else if (w.endsWith('es') && RegExp(r'(s|x|z|ch|sh)es$').hasMatch(w)) {
    w = w.substring(0, w.length - 2);
  } else if (w.endsWith('s') && !w.endsWith('ss') && !w.endsWith('us') && !w.endsWith('is')) {
    w = w.substring(0, w.length - 1);
  }
  for (final e in const ['ically', 'ations', 'ation', 'ating', 'ated', 'ical', 'ate', 'ing', 'ed']) {
    if (w.length - e.length >= 3 && w.endsWith(e)) {
      w = w.substring(0, w.length - e.length);
      // «scanning» e «scan».
      if (w.length > 3 && w[w.length - 1] == w[w.length - 2] && !'lsz'.contains(w[w.length - 1])) {
        w = w.substring(0, w.length - 1);
      }
      break;
    }
  }
  if (w.length > 3 && w.endsWith('e')) w = w.substring(0, w.length - 1);
  if (w.length > 3 && w.endsWith('y')) w = '${w.substring(0, w.length - 1)}i';
  return w;
}
