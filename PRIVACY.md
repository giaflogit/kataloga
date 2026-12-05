# Katáloga: informativa privacy / privacy notice

[Italiano](#italiano) · [English](#english)

## Italiano

Katáloga è un'app libera (GPLv3) per catalogare i libri e le riviste di casa.
Non ha un server suo e non raccoglie dati: nessun account, nessuna
pubblicità, nessuna statistica d'uso.

### Dove stanno i tuoi dati

La biblioteca (volumi, copertine, scaffali) resta sul dispositivo: nel
telefono per l'app Android, nella memoria del browser per l'app web. Esce dal
dispositivo solo:

- nei file di backup che salvi tu, dove scegli tu;
- nel tuo Google Drive, se colleghi la sincronizzazione.

### Sincronizzazione con Google Drive (facoltativa)

Se la attivi, accedi con il tuo account Google e la biblioteca viene copiata
nel tuo Drive, in una cartella «Katáloga», per averla uguale su più
dispositivi. Katáloga chiede a Google il permesso più ristretto (`drive.file`):
può vedere e modificare solo i file che crea lei, non gli altri tuoi file. I
dati vanno direttamente dal dispositivo al tuo Drive, senza passare da altri
server; nessun altro vede i tuoi libri. Puoi scollegare il Drive quando vuoi,
dall'app o dalle impostazioni del tuo account Google.

### Ricerca per ISBN

Quando aggiungi un libro con il codice a barre o scrivendo l'ISBN, Katáloga
cerca i dati del libro (titolo, autori, editore, anno, pagine, lingua,
collana, descrizione e copertina) in questi cataloghi pubblici e gratuiti:

| Servizio | Gestito da | Indirizzo |
|---|---|---|
| OPAC SBN, catalogo del Servizio Bibliotecario Nazionale | Istituto Centrale per il Catalogo Unico (ICCU), Ministero della Cultura | opac.sbn.it |
| Google Books | Google | www.googleapis.com, books.google.com |
| Open Library | Internet Archive | openlibrary.org, covers.openlibrary.org |

A questi servizi viene inviato **soltanto il codice ISBN** del libro cercato.
Come per qualsiasi sito, ricevono anche l'indirizzo IP della connessione e,
dall'app Android, il nome e la versione dell'app (come chiede Open Library).
Nessun altro dato viene inviato: né il contenuto della tua biblioteca, né
dati personali. Per l'uso che questi servizi fanno delle richieste valgono le
loro informative, ad esempio quella di Google:
<https://policies.google.com/privacy>.

Le ricerche in Google Books (dall'app e dal sito) e, dal sito, quelle nel
catalogo SBN passano da un piccolo "ponte" di Katáloga su Cloudflare
(kataloga-ponte.giaflogit.workers.dev). Il ponte riceve lo stesso codice
ISBN, lo inoltra al catalogo e restituisce la risposta, senza salvare né
registrare niente. Serve perché il browser non lascia leggere il catalogo SBN
direttamente, e perché Google Books risponde in modo affidabile solo a chi usa
una chiave: la chiave di Katáloga sta nel ponte, non nell'app, e identifica
Katáloga, non chi la usa. Così Google Books riceve la ricerca dal ponte, non
dalla tua connessione. Dal sito anche le copertine passano dal ponte, perché
il browser non lascia scaricare le immagini di Google Books direttamente: il
ponte le scarica e le passa, senza tenerle. Il codice del ponte è pubblico, in
`tools/catalog-bridge/`. Per Cloudflare vale la sua informativa:
<https://www.cloudflare.com/privacypolicy/>.

La ricerca parte solo quando lo chiedi tu (leggendo un codice a barre,
scrivendo un ISBN in un libro nuovo o premendo il pulsante di ricerca).

### Fotocamera

L'app chiede di usare la fotocamera solo per leggere i codici a barre. La
lettura avviene sul dispositivo (con la libreria libera zxing-cpp, anche nel
browser); le immagini non vengono salvate né inviate a nessuno.

### Contatti

Per domande o segnalazioni: <https://github.com/giaflogit/kataloga/issues>.

## English

Katáloga is a free (GPLv3) app for cataloguing the books and magazines you
have at home. It has no server of its own and collects no data: no account,
no ads, no usage statistics.

### Where your data is

Your library (items, covers, shelves) stays on your device: on the phone for
the Android app, in the browser's storage for the web app. It only leaves the
device:

- in the backup files you save, wherever you choose;
- in your Google Drive, if you turn on sync.

### Sync with Google Drive (optional)

If you turn it on, you sign in with your Google account and your library is
copied to your Drive, in a "Katáloga" folder, so that it is the same on
several devices. Katáloga asks Google for the narrowest permission
(`drive.file`): it can only see and change the files it creates, not your
other files. Data goes straight from the device to your Drive, without
passing through other servers; nobody else sees your books. You can
disconnect Drive whenever you like, from the app or from your Google account
settings.

### ISBN search

When you add a book by scanning its barcode or typing its ISBN, Katáloga looks
up the book's details (title, authors, publisher, year, pages, language,
series, description and cover) in these free public catalogues:

| Service | Run by | Address |
|---|---|---|
| OPAC SBN, catalogue of the Italian National Library Service | Istituto Centrale per il Catalogo Unico (ICCU), Italian Ministry of Culture | opac.sbn.it |
| Google Books | Google | www.googleapis.com, books.google.com |
| Open Library | Internet Archive | openlibrary.org, covers.openlibrary.org |

These services receive **only the ISBN** of the book you are looking up. As
with any website, they also receive the IP address of your connection and,
from the Android app, the app's name and version (as Open Library asks). No
other data is sent: neither the contents of your library nor any personal
data. How these services use the requests is covered by their own privacy
policies, for example Google's: <https://policies.google.com/privacy>.

Searches in Google Books (from the app and the website) and, from the
website, searches in the SBN catalogue go through a small Katáloga "bridge" on
Cloudflare (kataloga-ponte.giaflogit.workers.dev). The bridge receives the same
ISBN, forwards it to the catalogue and returns the answer, without storing or
logging anything. It is needed because the browser does not let the site read
the SBN catalogue directly, and because Google Books only answers reliably to
those who use a key: Katáloga's key is kept in the bridge, not in the app, and
it identifies Katáloga, not the person using it. So Google Books receives the
search from the bridge, not from your connection. From the website, covers
also go through the bridge, because the browser does not let the site download
Google Books images directly: the bridge downloads and passes them on without
keeping them. The bridge's code is public, in `tools/catalog-bridge/`.
Cloudflare's privacy policy applies:
<https://www.cloudflare.com/privacypolicy/>.

A search only starts when you ask for it (by scanning a barcode, typing an
ISBN in a new book or pressing the search button).

### Camera

The app asks to use the camera only to read barcodes. Reading happens on the
device (with the free zxing-cpp library, in the browser too); the images are
not saved or sent to anyone.

### Contact

For questions or reports: <https://github.com/giaflogit/kataloga/issues>.
