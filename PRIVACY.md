# Katáloga: informativa privacy / privacy notice

[Italiano](#italiano) · [English](#english)

## Italiano

Ultimo aggiornamento: 5 dicembre 2026.

Katáloga è un'app libera (GPLv3) per catalogare i libri e le riviste di casa.
Non ha account, pubblicità né statistiche d'uso, e l'autore non raccoglie né
conserva dati di chi la usa. L'unico servizio gestito dall'autore è il
«ponte» per la ricerca per ISBN, descritto sotto: fa passare alcune richieste
ai cataloghi senza conservarle.

### Titolare del trattamento

Gianmarco Florio, autore di Katáloga: <giaflogit@gmail.com>.

### Dove stanno i tuoi dati

La biblioteca (volumi, copertine, scaffali) resta sul dispositivo: nel
telefono per l'app Android, nella memoria del browser per l'app web. Esce dal
dispositivo solo:

- nei file di backup che salvi tu, dove scegli tu;
- nel tuo Google Drive, se colleghi la sincronizzazione.

L'autore non riceve mai la tua biblioteca.

### Sincronizzazione con Google Drive (facoltativa)

Se la attivi, accedi con il tuo account Google e la biblioteca viene copiata
nel tuo Drive, in una cartella «Katáloga», per averla uguale su più
dispositivi. Katáloga chiede a Google il permesso più ristretto (`drive.file`):
può vedere e modificare solo i file che crea lei, non gli altri tuoi file. I
dati vanno direttamente dal dispositivo al tuo Drive, senza passare da altri
server; nessun altro vede i tuoi libri. Puoi scollegare il Drive quando vuoi,
dall'app o dalle impostazioni del tuo account Google.

Sul sito, lo script di accesso di Google (accounts.google.com) si scarica solo
quando apri la pagina della sincronizzazione o se la sincronizzazione è
attiva: chi non la usa non contatta Google.

### Ricerca per ISBN

Quando aggiungi un libro con il codice a barre o scrivendo l'ISBN, Katáloga
cerca i dati del libro (titolo, autori, editore, anno, pagine, lingua,
collana, descrizione e copertina) in questi cataloghi pubblici e gratuiti:

| Servizio | Gestito da | Indirizzo |
|---|---|---|
| OPAC SBN, catalogo del Servizio Bibliotecario Nazionale | Istituto Centrale per il Catalogo Unico (ICCU), Ministero della Cultura | opac.sbn.it |
| Google Books | Google | www.googleapis.com, books.google.com |
| Open Library | Internet Archive | openlibrary.org, covers.openlibrary.org, archive.org |

Ogni ricerca interroga tutti e tre i cataloghi insieme, e poi scarica la
copertina dal primo che ne ha una. Una parte della ricerca passa sempre dal
ponte di Katáloga (descritto sotto), il resto parte direttamente dal tuo
dispositivo:

| | App Android | Sito |
|---|---|---|
| Catalogo SBN | direttamente | attraverso il ponte |
| Google Books | attraverso il ponte | attraverso il ponte |
| Open Library | direttamente | direttamente |
| Copertina | direttamente | attraverso il ponte |

Se il ponte non risponde, l'app prova a chiedere direttamente, senza chiave.

Ai cataloghi viene inviato **soltanto il codice ISBN** del libro cercato (e,
per le copertine, l'indirizzo dell'immagine). Quando la richiesta parte
direttamente dal tuo dispositivo, il catalogo riceve anche l'indirizzo IP
della connessione e, dall'app Android, il nome e la versione dell'app (come
chiede Open Library). Le richieste che passano dal ponte arrivano invece al
catalogo dal ponte, non dalla tua connessione. Nessun altro dato viene
inviato: né il contenuto della tua biblioteca, né altri dati personali. Per
l'uso che i cataloghi fanno delle richieste valgono le loro informative, ad
esempio quella di Google: <https://policies.google.com/privacy>.

La ricerca parte solo quando lo chiedi tu: leggendo un codice a barre,
scrivendo l'ISBN di un libro nuovo (anche in una copia fatta con «Duplica»),
premendo il pulsante di ricerca accanto all'ISBN, oppure con «Cerca le misure
nei cataloghi» nella modifica in blocco, che fa una ricerca per ogni libro
scelto. Non ci sono altre ricerche online. Se non vuoi usarla, puoi compilare
i campi a mano.

### Il ponte di Katáloga

**Che cos'è.** Un piccolo servizio su Cloudflare Workers, all'indirizzo
kataloga-ponte.giaflogit.workers.dev, gestito dall'autore. Il suo codice è
pubblico e verificabile, in `tools/catalog-bridge/`.

**Quando si usa.** A ogni ricerca tramite ISBN, e solo per quella: dall'app
Android per la parte su Google Books; dal sito per le ricerche nel catalogo
SBN e su Google Books e per scaricare la copertina (vedi la tabella sopra).

**Perché.** Il browser non lascia al sito leggere il catalogo SBN né scaricare
le immagini di Google Books direttamente. Inoltre Google Books risponde in
modo affidabile solo a chi usa una chiave: la chiave di Katáloga sta nel
ponte, non nell'app, e identifica Katáloga, non chi la usa.

**Quali dati ci passano.** L'ISBN ricercato (e, a seconda del caso, il
codice della scheda SBN trovata o l'indirizzo della copertina, che ne
derivano), l'indirizzo IP della tua connessione, il tipo di browser oppure il
nome e la versione dell'app, e l'indirizzo del sito da cui parte la richiesta,
che è sempre lo stesso. Nient'altro: né la tua biblioteca, né account.

**Base giuridica.** Il trattamento è necessario per darti il servizio che
chiedi tu, cioè la ricerca di quel libro (art. 6, par. 1, lett. b del
Regolamento UE 2016/679, GDPR): l'indirizzo IP serve solo a farti arrivare la
risposta. L'autore non ha alcun interesse a usare questi dati per altro, e non
li usa per altro: niente profili, statistiche o pubblicità.

**Quanto restano.** Solo il tempo di inoltrare la richiesta e restituire la
risposta: i dati **non vengono salvati**. Il ponte non registra niente, e i
registri del servizio di Cloudflare (Workers Logs) sono spenti. Cloudflare
conserva statistiche aggregate e anonime (numero di richieste e zona
geografica approssimativa), che non permettono di identificare nessuno.

**Chi altro li tratta.** Cloudflare, Inc., che fa funzionare il ponte per
conto dell'autore, come responsabile del trattamento, secondo il suo accordo
sul trattamento dei dati (<https://www.cloudflare.com/cloudflare-customer-dpa/>)
e la sua informativa (<https://www.cloudflare.com/privacypolicy/>).
Cloudflare può trattare dati tecnici delle connessioni per far funzionare e
proteggere la sua rete, anche fuori dall'Unione europea, compresi gli Stati
Uniti, dove aderisce all'EU-U.S. Data Privacy Framework. I cataloghi
interrogati dal ponte (SBN, Google Books e, per le copertine dal sito, Open
Library) ricevono solo l'ISBN, o l'indirizzo della copertina, e non
l'indirizzo IP di chi cerca: per loro la richiesta arriva dal ponte.

### Il sito e i download

Il sito (giaflogit.github.io/kataloga) e i file dell'app sono ospitati da
GitHub. Come ogni servizio di hosting, GitHub riceve l'indirizzo IP di chi
apre il sito o scarica l'app; vale l'informativa di GitHub:
<https://docs.github.com/site-policy/privacy-policies/github-general-privacy-statement>.

Aprendo il sito, il browser contatta solo GitHub. Anche i caratteri sono nel
sito stesso, compresi quelli di riserva per le emoji e per le altre scritture
(cinese, arabo…): non vengono chiesti a Google Fonts. Gli altri servizi si
contattano solo quando usi la ricerca per ISBN o la sincronizzazione, come
descritto sopra.

### Fotocamera

L'app chiede di usare la fotocamera solo per leggere i codici a barre. La
lettura avviene sul dispositivo (con la libreria libera zxing-cpp, anche nel
browser); le immagini non vengono salvate né inviate a nessuno.

### I tuoi diritti

I dati che inserisci in Katáloga restano sul tuo dispositivo (e, se lo
scegli, nel tuo Google Drive): li gestisci tu, e puoi consultarli,
modificarli, esportarli o cancellarli in qualsiasi momento dall'app. L'autore
non riceve né conserva questi dati.

L'unico servizio dell'autore da cui possono transitare dati è il ponte, che
si usa **a ogni ricerca tramite ISBN, e solo per quella**:

- dall'app Android, per la parte di ricerca su Google Books;
- dal sito, per le ricerche nel catalogo SBN e su Google Books e per
  scaricare la copertina.

In ogni ricerca vengono inviati al ponte solo l'ISBN ricercato, l'indirizzo IP
e il tipo di browser o app. I dati transitano nell'istanza Cloudflare creata a
questo fine dall'autore ma **non vengono salvati**.

Per esercitare i diritti previsti dal GDPR (articoli 15-20) o per domande
sulla privacy, scrivi a <giaflogit@gmail.com>. Puoi inoltre proporre reclamo
al Garante per la protezione dei dati personali
(<https://www.garanteprivacy.it>) o all'autorità di controllo del paese in cui
vivi.

### Contatti

Per domande sulla privacy: <giaflogit@gmail.com>. Per altre segnalazioni:
<https://github.com/giaflogit/kataloga/issues>.

## English

Last updated: 5 December 2026.

Katáloga is a free (GPLv3) app for cataloguing the books and magazines you
have at home. It has no accounts, ads or usage statistics, and the author
does not collect or keep any data about the people who use it. The only
service run by the author is the "bridge" for the ISBN search, described
below: it passes some requests on to the catalogues without keeping them.

### Data controller

Gianmarco Florio, author of Katáloga: <giaflogit@gmail.com>.

### Where your data is

Your library (items, covers, shelves) stays on your device: on the phone for
the Android app, in the browser's storage for the web app. It only leaves the
device:

- in the backup files you save, wherever you choose;
- in your Google Drive, if you turn on sync.

The author never receives your library.

### Sync with Google Drive (optional)

If you turn it on, you sign in with your Google account and your library is
copied to your Drive, in a "Katáloga" folder, so that it is the same on
several devices. Katáloga asks Google for the narrowest permission
(`drive.file`): it can only see and change the files it creates, not your
other files. Data goes straight from the device to your Drive, without
passing through other servers; nobody else sees your books. You can
disconnect Drive whenever you like, from the app or from your Google account
settings.

On the website, Google's sign-in script (accounts.google.com) is downloaded
only when you open the sync page or if sync is turned on: if you don't use
it, Google is not contacted.

### ISBN search

When you add a book by scanning its barcode or typing its ISBN, Katáloga looks
up the book's details (title, authors, publisher, year, pages, language,
series, description and cover) in these free public catalogues:

| Service | Run by | Address |
|---|---|---|
| OPAC SBN, catalogue of the Italian National Library Service | Istituto Centrale per il Catalogo Unico (ICCU), Italian Ministry of Culture | opac.sbn.it |
| Google Books | Google | www.googleapis.com, books.google.com |
| Open Library | Internet Archive | openlibrary.org, covers.openlibrary.org, archive.org |

Each search queries all three catalogues at once, then downloads the cover
from the first one that has it. Part of every search goes through Katáloga's
bridge (described below), the rest goes straight from your device:

| | Android app | Website |
|---|---|---|
| SBN catalogue | directly | through the bridge |
| Google Books | through the bridge | through the bridge |
| Open Library | directly | directly |
| Cover | directly | through the bridge |

If the bridge does not answer, the app tries asking directly, without a key.

The catalogues receive **only the ISBN** of the book you are looking up (and,
for covers, the address of the image). When a request goes straight from your
device, the catalogue also receives the IP address of your connection and,
from the Android app, the app's name and version (as Open Library asks).
Requests that go through the bridge reach the catalogue from the bridge
instead, not from your connection. No other data is sent: neither the
contents of your library nor any other personal data. How the catalogues use
the requests is covered by their own privacy policies, for example Google's:
<https://policies.google.com/privacy>.

A search only starts when you ask for it: by scanning a barcode, typing the
ISBN of a new book (also in a copy made with "Duplicate"), pressing the search
button next to the ISBN, or with "Look up sizes in the catalogues" in bulk
edit, which runs one search for each chosen book. There are no other online
searches. If you don't want to use it, you can fill in the fields by hand.

### Katáloga's bridge

**What it is.** A small service on Cloudflare Workers, at
kataloga-ponte.giaflogit.workers.dev, run by the author. Its code is public
and can be checked, in `tools/catalog-bridge/`.

**When it is used.** For every ISBN search, and only for that: from the
Android app for the Google Books part; from the website for searches in the
SBN catalogue and in Google Books and to download the cover (see the table
above).

**Why.** The browser does not let the website read the SBN catalogue or
download Google Books images directly. Also, Google Books only answers
reliably to those who use a key: Katáloga's key is kept in the bridge, not in
the app, and it identifies Katáloga, not the person using it.

**What data goes through it.** The ISBN you looked up (and, depending on the
case, the code of the SBN record found or the address of the cover, which
derive from it), the IP address of your connection, the type of browser or the
app's name and version, and the address of the site the request comes from,
which is always the same. Nothing else: neither your library nor any
account.

**Legal basis.** The processing is necessary to provide the service you ask
for, that is, the search for that book (Article 6(1)(b) of Regulation (EU)
2016/679, GDPR): the IP address is only used to get the answer back to you.
The author has no interest in using this data for anything else, and does
not: no profiles, statistics or advertising.

**How long it is kept.** Only as long as it takes to forward the request and
return the answer: the data **is not stored**. The bridge logs nothing, and
the logs of Cloudflare's service (Workers Logs) are turned off. Cloudflare
keeps aggregate, anonymous statistics (number of requests and approximate
geographic area), which do not allow anyone to be identified.

**Who else processes it.** Cloudflare, Inc., which runs the bridge on the
author's behalf as a processor, under its data processing addendum
(<https://www.cloudflare.com/cloudflare-customer-dpa/>) and its privacy policy
(<https://www.cloudflare.com/privacypolicy/>). Cloudflare may process
technical connection data to run and protect its network, also outside the
European Union, including the United States, where it takes part in the
EU-U.S. Data Privacy Framework. The catalogues the bridge queries (SBN,
Google Books and, for covers on the website, Open Library) receive only the
ISBN, or the cover's address, and not the IP address of whoever searches: to
them the request comes from the bridge.

### The website and downloads

The website (giaflogit.github.io/kataloga) and the app files are hosted by
GitHub. Like any hosting service, GitHub receives the IP address of whoever
opens the website or downloads the app; GitHub's privacy statement applies:
<https://docs.github.com/site-policy/privacy-policies/github-general-privacy-statement>.

When you open the website, the browser only contacts GitHub. The fonts are on
the website itself too, including the fallback ones for emoji and other
scripts (Chinese, Arabic…): they are not requested from Google Fonts. Other
services are contacted only when you use the ISBN search or sync, as
described above.

### Camera

The app asks to use the camera only to read barcodes. Reading happens on the
device (with the free zxing-cpp library, in the browser too); the images are
not saved or sent to anyone.

### Your rights

The data you enter in Katáloga stays on your device (and, if you choose, in
your Google Drive): you manage it, and you can view, change, export or delete
it at any time from the app. The author does not receive or keep this data.

The only service of the author's that data can pass through is the bridge,
which is used **for every ISBN search, and only for that**:

- from the Android app, for the Google Books part of the search;
- from the website, for searches in the SBN catalogue and in Google Books and
  to download the cover.

In every search only the ISBN you looked up, the IP address and the type of
browser or app are sent to the bridge. The data passes through the Cloudflare
instance the author created for this purpose but **is not stored**.

To exercise your rights under the GDPR (Articles 15-20) or for privacy
questions, write to <giaflogit@gmail.com>. You can also lodge a complaint with
the Italian data protection authority, the Garante per la protezione dei dati
personali (<https://www.garanteprivacy.it>), or with the supervisory authority
of the country where you live.

### Contact

For privacy questions: <giaflogit@gmail.com>. For other reports:
<https://github.com/giaflogit/kataloga/issues>.
