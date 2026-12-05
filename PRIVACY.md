# Katáloga: informativa privacy / privacy notice

[Italiano](#italiano) · [English](#english)

## Italiano

Ultimo aggiornamento: 5 dicembre 2026.

Katáloga è un'app libera (GPLv3) per catalogare i libri e le riviste di casa.
Non ha account, pubblicità né statistiche d'uso. L'autore non conserva i dati
di chi la usa e non li usa per profilare nessuno: l'unico trattamento da parte
sua è il transito tecnico delle ricerche per ISBN attraverso il «proxy» (un
intermediario tra l'app e i cataloghi), descritto sotto.

### Titolare del trattamento

Gianmarco Florio, autore di Katáloga: <giaflogit@gmail.com>.

### Dove stanno i tuoi dati

La biblioteca (volumi, copertine, scaffali) resta sul tuo dispositivo: nella
memoria dell'app, se usi l'app Android (su smartphone, tablet o altro
dispositivo), o nella memoria del browser, se usi il sito. Esce dal
dispositivo solo:

- nei file di backup che salvi tu, dove scegli tu;
- nel tuo Google Drive, se colleghi la sincronizzazione.

L'autore non riceve mai la tua biblioteca.

### Sincronizzazione con Google Drive (facoltativa)

Se la attivi, accedi con il tuo account Google e la biblioteca viene copiata
nel tuo Drive, in una cartella «Katáloga», per averla uguale su più
dispositivi. Katáloga chiede a Google il permesso più ristretto (`drive.file`):
può vedere e modificare solo i file che crea lei, non gli altri tuoi file. I
dati vanno direttamente dal dispositivo al tuo Drive, senza passare da server
dell'autore. I tuoi libri stanno così nel servizio di Google, secondo i
termini e l'informativa di Google (<https://policies.google.com/privacy>):
l'autore non li riceve né li vede, e Katáloga non li invia a nessun altro.
Puoi scollegare il Drive quando vuoi, dall'app o dalle impostazioni del tuo account
Google.

Sul sito, lo script di accesso di Google (accounts.google.com) si scarica solo
quando apri la pagina della sincronizzazione o se la sincronizzazione è
attiva: chi non la usa non contatta Google. Quando si scarica, lo script può
usare i propri cookie, secondo l'informativa di Google.

### Ricerca per ISBN (facoltativa)

La ricerca per ISBN è facoltativa: puoi usare Katáloga senza, scrivendo a mano
i dati del libro. Puoi spegnerla in ogni momento con l'interruttore «Ricerca
online nei cataloghi», in cima a ⋮ › Privacy: da spenta, Katáloga non contatta
né il proxy né i cataloghi, e il codice a barre riempie solo il campo ISBN.
L'interruttore vale per il dispositivo su cui lo usi. Se non usi la ricerca,
nessun dato parte verso i cataloghi o verso il proxy.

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
proxy di Katáloga (descritto sotto), il resto parte direttamente dal tuo
dispositivo:

| | App Android | Sito |
|---|---|---|
| Catalogo SBN | direttamente | attraverso il proxy |
| Google Books | attraverso il proxy | attraverso il proxy |
| Open Library | direttamente | direttamente |
| Copertina (da Google Books o Open Library) | direttamente | attraverso il proxy |

Se il proxy non risponde, quella parte della ricerca non dà risultati (per
esempio manca la copertina): l'app non prova a chiedere direttamente ai
cataloghi.

Ai cataloghi viene inviato **soltanto il codice ISBN** del libro cercato (e,
per le copertine, l'indirizzo dell'immagine). Chi riceve anche il tuo
indirizzo IP dipende da come parte la richiesta:

- quando passa dal proxy, il catalogo riceve la richiesta dal proxy e non vede
  il tuo indirizzo IP;
- quando parte direttamente dal tuo dispositivo, il catalogo riceve anche
  l'indirizzo IP della connessione e, dall'app Android, il nome e la versione
  dell'app (come chiede Open Library). Succede dall'app Android con il
  catalogo SBN, con Open Library e per le copertine (quindi anche con Google,
  se la copertina è di Google Books); dal sito, solo con Open Library.

Nessun altro dato viene inviato: né il contenuto della tua biblioteca, né
altri dati personali. Ciascun catalogo tratta le richieste che riceve come
titolare autonomo, secondo la propria informativa, ad esempio quella di
Google: <https://policies.google.com/privacy>. Google e Internet Archive sono
organizzazioni con sede negli Stati Uniti e possono trattare questi dati anche
lì; l'autore non gestisce questi trasferimenti e non può garantire su quale
base avvengano. Il catalogo SBN è gestito in Italia.

La ricerca parte solo quando lo chiedi tu: leggendo un codice a barre,
scrivendo l'ISBN di un libro nuovo (anche in una copia fatta con «Duplica»),
premendo il pulsante di ricerca accanto all'ISBN, oppure con «Cerca le misure
nei cataloghi» nella modifica in blocco, che fa una ricerca per ogni libro
scelto. Non ci sono altre ricerche online.

### Il proxy di Katáloga

**Che cos'è.** Un piccolo servizio su Cloudflare Workers, all'indirizzo
kataloga-ponte.giaflogit.workers.dev, gestito dall'autore. Il codice sorgente
è pubblicato nel repository del progetto, in `tools/catalog-bridge/`
(<https://github.com/giaflogit/kataloga/tree/main/tools/catalog-bridge>).

**Quando si usa.** A ogni ricerca tramite ISBN, e solo per quella: dall'app
Android per la parte su Google Books; dal sito per le ricerche nel catalogo
SBN e su Google Books e per scaricare la copertina (vedi la tabella sopra).

**Perché.** Il browser non lascia al sito leggere il catalogo SBN né scaricare
le immagini di Google Books direttamente. Inoltre Google Books risponde in
modo affidabile solo a chi usa una chiave: la chiave di Katáloga sta nel
proxy, non nell'app, e identifica Katáloga, non chi la usa.

**Quali dati ci passano.** L'ISBN ricercato (e, a seconda del caso, il
codice della scheda SBN trovata o l'indirizzo della copertina, che ne
derivano), l'indirizzo IP della tua connessione, il tipo di browser oppure il
nome e la versione dell'app, e l'indirizzo del sito da cui parte la richiesta,
che è sempre lo stesso. Nient'altro: né la tua biblioteca, né account.

**Base giuridica.** Ci sono due basi, ciascuna per la sua parte:

- il transito dei dati necessario a fare la ricerca che chiedi: è necessario
  per darti il servizio previsto dalle condizioni d'uso di Katáloga (le Note
  legali che accetti al primo avvio), art. 6, par. 1, lett. b del Regolamento
  UE 2016/679 (GDPR);
- la sicurezza del proxy e la protezione della chiave di Katáloga da abusi:
  è un legittimo interesse dell'autore, art. 6, par. 1, lett. f del GDPR. A
  questa parte puoi opporti in qualsiasi momento (art. 21 GDPR).

Il trattamento è ridotto al minimo: avviene solo quando cerchi un libro,
riguarda solo i dati necessari a inoltrare la richiesta e a restituirti la
risposta, e i dati non vengono conservati. L'autore non usa questi dati per
altri scopi: niente profili, statistiche o pubblicità. In ogni caso puoi
fermare tutto spegnendo l'interruttore «Ricerca online nei cataloghi» in
⋮ › Privacy: da quel momento il dispositivo non manda più nulla al proxy. Puoi
anche scrivere all'autore.

**Quanto restano.** Solo il tempo di inoltrare la richiesta e restituire la
risposta: i dati **non vengono salvati** dal proxy. Il codice del proxy non
contiene istruzioni per registrare le richieste, l'autore non conserva né
consulta registri delle richieste, e i registri del servizio di Cloudflare
(Workers Logs) sono disattivati. Cloudflare mostra all'autore solo statistiche
che, secondo quanto dichiarato da Cloudflare, sono aggregate (numero di
richieste e zona geografica approssimativa) e non permettono di identificare
nessuno. Cloudflare può però conservare per conto proprio dati tecnici per la
sicurezza della sua rete (vedi sotto).

**Chi altro li tratta.** Cloudflare, Inc. ha due ruoli distinti:

- per far funzionare il proxy tratta i dati per conto dell'autore, come
  responsabile del trattamento, secondo il suo accordo sul trattamento dei
  dati (<https://www.cloudflare.com/cloudflare-customer-dpa/>): li usa solo
  per fornire il servizio, non per il marketing;
- per proteggere la propria rete, per esempio da attacchi e abusi, tratta dati
  tecnici delle connessioni come titolare autonomo, secondo la propria
  informativa (<https://www.cloudflare.com/privacypolicy/>).

Cloudflare può trattare i dati anche fuori dall'Unione europea, compresi gli
Stati Uniti. Cloudflare dichiara di aderire all'EU-U.S. Data Privacy
Framework; l'adesione si può controllare nell'elenco ufficiale
(<https://www.dataprivacyframework.gov/>).

I cataloghi interrogati dal proxy (SBN, Google Books e, per le copertine dal
sito, Open Library) ricevono solo l'ISBN, o l'indirizzo della copertina, e
non l'indirizzo IP di chi cerca: per loro la richiesta arriva dal proxy. Se il
proxy non risponde, l'app non li interroga direttamente.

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

### Memoria del browser e cookie

L'app web usa la memoria del browser solo per funzionare: per tenere la tua
biblioteca, le impostazioni, l'accesso al Drive se lo usi, e una copia del
sito per aprirlo anche senza rete. Katáloga non usa cookie propri né
strumenti di tracciamento. L'unica eccezione è lo script di accesso di Google,
che si scarica solo se usi la sincronizzazione e può usare i propri cookie
(vedi sopra). Puoi cancellare tutto dalle impostazioni del browser; prima
salva un backup, se vuoi tenere la biblioteca.

### Fotocamera

L'app chiede di usare la fotocamera solo per leggere i codici a barre. La
lettura avviene sul dispositivo (con la libreria libera zxing-cpp, anche nel
browser); le immagini non vengono salvate né inviate a nessuno.

### Sicurezza

- Tutti i collegamenti (sito, proxy, cataloghi, Google Drive) usano HTTPS.
- La chiave di Google Books sta solo nel proxy, come dato segreto su
  Cloudflare, e non nell'app né nel codice pubblico.
- Il proxy è configurato per accettare solo i tipi di ricerca che servono a
  Katáloga, e solo le richieste del sito e dell'app di Katáloga.
- Katáloga non ha account né password, e per il Drive chiede il permesso più
  ristretto.

### Minori

Katáloga non è rivolta ai minori di 14 anni, e l'autore non raccoglie
consapevolmente dati che li riguardano.

### I tuoi diritti

I dati che inserisci in Katáloga restano sul tuo dispositivo (e, se lo
scegli, nel tuo Google Drive): li gestisci tu, e puoi consultarli,
modificarli, esportarli o cancellarli in qualsiasi momento dall'app. L'autore
non riceve né conserva questi dati.

L'unico servizio dell'autore da cui possono transitare dati è il proxy, che
si usa **a ogni ricerca tramite ISBN, e solo per quella**:

- dall'app Android, per la parte di ricerca su Google Books;
- dal sito, per le ricerche nel catalogo SBN e su Google Books e per
  scaricare la copertina.

In ogni ricerca vengono inviati al proxy solo l'ISBN ricercato, l'indirizzo IP
e il tipo di browser o app. I dati transitano nell'istanza Cloudflare creata a
questo fine dall'autore ma **non vengono salvati** dal proxy (per i dati che
Cloudflare tratta per conto proprio vedi «Chi altro li tratta»).

Puoi chiedere l'accesso ai tuoi dati, la rettifica, la cancellazione, la
limitazione del trattamento e la portabilità (articoli 15-20 del GDPR), e
opporti alla parte di trattamento basata sul legittimo interesse (articolo 21;
per fermare del tutto la ricerca online basta spegnerla, vedi sopra), oppure
fare domande sulla privacy,
scrivendo a <giaflogit@gmail.com>. L'autore risponde senza ritardo e comunque
entro un mese; solo per richieste complesse il termine può allungarsi di altri
due mesi, e in quel caso te lo dice entro il primo mese (articolo 12).

Poiché i dati che passano dal proxy non vengono conservati, l'autore potrebbe
non essere in grado di identificarti tra chi ha fatto una ricerca. In quel
caso, come prevede l'articolo 11 del GDPR, i diritti degli articoli 15-20 non
si applicano, salvo che tu fornisca informazioni aggiuntive che permettano di
identificarti; l'autore te lo dirà nella risposta.

Puoi inoltre proporre reclamo al Garante per la protezione dei dati personali
(<https://www.garanteprivacy.it>) o all'autorità di controllo del paese in cui
vivi.

### Dati conservati in futuro e violazioni

Oggi l'autore non conserva dati personali di chi usa Katáloga. Se in futuro
dovesse conservarne, aggiornerà prima questa informativa e lo comunicherà
nell'app.

In caso di violazione di dati personali, l'autore la notificherà al Garante
entro 72 ore da quando ne viene a conoscenza, salvo che sia improbabile che
presenti un rischio per le persone, e, se il rischio è elevato, la
comunicherà anche alle persone interessate (articoli 33 e 34 del GDPR).

### Modifiche a questa informativa

L'informativa può cambiare, per esempio quando cambia l'app. La data in cima
indica l'ultimo aggiornamento; tutte le versioni precedenti, con le
differenze, restano consultabili nella cronologia del file su GitHub:
<https://github.com/giaflogit/kataloga/commits/main/PRIVACY.md>.

### Contatti

Per domande sulla privacy: <giaflogit@gmail.com>. Per altre segnalazioni:
<https://github.com/giaflogit/kataloga/issues>.

## English

Last updated: 5 December 2026.

Katáloga is a free (GPLv3) app for cataloguing the books and magazines you
have at home. It has no accounts, ads or usage statistics. The author does
not keep any data about the people who use it and does not use it to profile
anyone: the author's only processing is the technical transit of ISBN
searches through the "proxy" (an
intermediary between the app and the catalogues), described below.

### Data controller

Gianmarco Florio, author of Katáloga: <giaflogit@gmail.com>.

### Where your data is

Your library (items, covers, shelves) stays on your device: in the app's
storage, if you use the Android app (on a smartphone, tablet or other device),
or in the browser's storage, if you use the website. It only leaves the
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
passing through any server of the author's. Your books are therefore kept in
Google's service, under Google's terms and privacy policy
(<https://policies.google.com/privacy>): the author neither receives nor sees
them, and Katáloga does not send them to anyone else. You can disconnect Drive whenever you like,
from the app or from your Google account settings.

On the website, Google's sign-in script (accounts.google.com) is downloaded
only when you open the sync page or if sync is turned on: if you don't use
it, Google is not contacted. Once downloaded, the script may use its own
cookies, under Google's privacy policy.

### ISBN search (optional)

The ISBN search is optional: you can use Katáloga without it, typing in the
book's details by hand. You can turn it off at any time with the "Online
search in the catalogues" switch at the top of ⋮ › Privacy: when it is off,
Katáloga contacts neither the proxy nor the catalogues, and the barcode only
fills in the ISBN field. The switch applies to the device you use it on. If
you don't use the search, no data is sent to the catalogues or to the proxy.

When you add a book by scanning its barcode or typing its ISBN, Katáloga
looks up the book's details (title, authors, publisher, year, pages,
language, series, description and cover) in these free public catalogues:

| Service | Run by | Address |
|---|---|---|
| OPAC SBN, catalogue of the Italian National Library Service | Istituto Centrale per il Catalogo Unico (ICCU), Italian Ministry of Culture | opac.sbn.it |
| Google Books | Google | www.googleapis.com, books.google.com |
| Open Library | Internet Archive | openlibrary.org, covers.openlibrary.org, archive.org |

Every search queries all three catalogues together, then downloads the cover
from the first one that has it. Part of the search always goes through
the Katáloga proxy (described below), the rest goes straight from your
device:

| | Android app | Website |
|---|---|---|
| SBN catalogue | directly | through the proxy |
| Google Books | through the proxy | through the proxy |
| Open Library | directly | directly |
| Cover (from Google Books or Open Library) | directly | through the proxy |

If the proxy does not answer, that part of the search gives no results (for
example the cover is missing): the app does not try to ask the catalogues
directly.

The catalogues receive **only the ISBN** of the book you look up (and, for
covers, the image address). Whether they also receive your IP address depends
on how the request is made:

- when it goes through the proxy, the catalogue receives the request from
  the proxy and does not see your IP address;
- when it goes straight from your device, the catalogue also receives the IP
  address of the connection and, from the Android app, the app's name and
  version (as Open Library asks). This happens from the Android app with the
  SBN catalogue, with Open Library and for covers (so also with Google, if the
  cover comes from Google Books); from the website, only with Open Library.

No other data is sent: neither the contents of your library nor any other
personal data. Each catalogue processes the requests it receives as an
independent controller, under its own privacy policy, for example Google's:
<https://policies.google.com/privacy>. Google and the Internet Archive are
organisations based in the United States and may process this data there
too; the author does not manage these transfers and cannot guarantee on what
basis they happen. The SBN catalogue is run in Italy.

The search only starts when you ask for it: by scanning a barcode, typing the
ISBN of a new book (also in a copy made with "Duplicate"), pressing the search
button next to the ISBN, or with "Look up sizes in the catalogues" in bulk
edit, which runs one search per selected book. There are no other online
searches.

### The Katáloga proxy

**What it is.** A small service on Cloudflare Workers, at
kataloga-ponte.giaflogit.workers.dev, run by the author. Its source code is
published in the project's repository, in `tools/catalog-bridge/`
(<https://github.com/giaflogit/kataloga/tree/main/tools/catalog-bridge>).

**When it is used.** For every ISBN search, and only for that: from the
Android app for the Google Books part; from the website for searches in the
SBN catalogue and in Google Books and to download the cover (see the table
above).

**Why.** The browser does not let the website read the SBN catalogue or
download Google Books images directly. Also, Google Books only answers
reliably to those who use a key: Katáloga's key is kept in the proxy, not in
the app, and it identifies Katáloga, not the person using it.

**What data passes through it.** The ISBN you look up (and, depending on the
case, the code of the SBN record found or the cover address, both derived
from it), the IP address of your connection, the browser type or the app's
name and version, and the address of the website the request comes from,
which is always the same. Nothing else: not your library, and no account.

**Legal basis.** There are two, each for its own part:

- the transit of data needed to run the search you ask for: it is necessary
  to provide the service set out in Katáloga's terms of use (the Legal notice
  you accept at first launch), Article 6(1)(b) of Regulation (EU) 2016/679
  (GDPR);
- the security of the proxy and the protection of Katáloga's key from abuse:
  this is a legitimate interest of the author's, Article 6(1)(f) GDPR. You
  can object to this part at any time (Article 21 GDPR).

The processing is kept to a minimum: it only happens when you look up a book,
it only covers the data needed to pass on the request and return the answer
to you, and the data is not kept. The author does not use this data for any
other purpose: no profiles, statistics or advertising. In any case you can
stop everything by turning off the "Online search in the catalogues" switch
in ⋮ › Privacy: from then on the device sends nothing to the proxy. You can
also write to the author.

**How long it is kept.** Only as long as it takes to forward the request and
return the answer: the data **is not stored** by the proxy. The proxy's
code contains no instructions to log requests, the author does not keep or
look at request logs, and the logs of Cloudflare's service (Workers Logs) are
turned off. Cloudflare only shows the author statistics that, according to
Cloudflare, are aggregate (number of requests and approximate geographic
area) and do not allow anyone to be identified. Cloudflare may however keep
technical data on its own account for the security of its network (see
below).

**Who else processes it.** Cloudflare, Inc. has two separate roles:

- to run the proxy, it processes the data on the author's behalf, as a
  processor, under its data processing addendum
  (<https://www.cloudflare.com/cloudflare-customer-dpa/>): it uses it only to
  provide the service, not for marketing;
- to protect its own network, for example from attacks and abuse, it
  processes technical connection data as an independent controller, under its
  own privacy policy (<https://www.cloudflare.com/privacypolicy/>).

Cloudflare may process the data outside the European Union too, including the
United States. Cloudflare states that it takes part in the EU-U.S. Data
Privacy Framework; this can be checked in the official list
(<https://www.dataprivacyframework.gov/>).

The catalogues the proxy queries (SBN, Google Books and, for covers on the
website, Open Library) receive only the ISBN, or the cover's address, and not
the IP address of whoever searches: to them the request comes from the
proxy. If the proxy does not answer, the app does not query them directly.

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

### Browser storage and cookies

The web app uses the browser's storage only to work: to keep your library,
your settings, your Drive access if you use it, and a copy of the website so
it opens without a connection too. Katáloga uses no cookies of its own and no
tracking tools. The only exception is Google's sign-in script, which is
downloaded only if you use sync and may use its own cookies (see above). You
can delete everything from your browser settings; save a backup first if you
want to keep your library.

### Camera

The app asks to use the camera only to read barcodes. Reading happens on the
device (with the free zxing-cpp library, in the browser too); the images are
not saved or sent to anyone.

### Security

- All connections (website, proxy, catalogues, Google Drive) use HTTPS.
- The Google Books key is kept only in the proxy, as a secret on
  Cloudflare, and not in the app or in the public code.
- The proxy is configured to accept only the kinds of search Katáloga needs,
  and only requests from Katáloga's website and app.
- Katáloga has no accounts or passwords, and for Drive it asks for the
  narrowest permission.

### Children

Katáloga is not meant for children under 14, and the author does not
knowingly collect data about them.

### Your rights

The data you enter in Katáloga stays on your device (and, if you choose, in
your Google Drive): you manage it, and you can view, change, export or delete
it at any time from the app. The author does not receive or keep this data.

The only service of the author's that data can pass through is the proxy,
which is used **for every ISBN search, and only for that**:

- from the Android app, for the Google Books part of the search;
- from the website, for searches in the SBN catalogue and in Google Books and
  to download the cover.

In every search only the ISBN you looked up, the IP address and the type of
browser or app are sent to the proxy. The data passes through the Cloudflare
instance the author created for this purpose but **is not stored** by the
proxy (for the data Cloudflare processes on its own account, see "Who else
processes it").

You can ask for access to your data, rectification, erasure, restriction of
processing and portability (Articles 15-20 GDPR), and object to the part of
the processing based on legitimate interest (Article 21; to stop the online
search altogether, just turn it off, see above), or ask privacy questions, by
writing to
<giaflogit@gmail.com>. The author answers without delay and in any case
within one month; only for complex requests can this be extended by two more
months, and in that case you are told within the first month (Article 12).

Since the data passing through the proxy is not kept, the author may not be
able to identify you among the people who searched. In that case, as
Article 11 GDPR provides, the rights of Articles 15-20 do not apply, unless
you provide additional information that allows you to be identified; the
author will tell you so in the answer.

You can also lodge a complaint with the Italian data protection authority,
the Garante per la protezione dei dati personali
(<https://www.garanteprivacy.it>), or with the supervisory authority of the
country where you live.

### Data kept in the future and breaches

Today the author keeps no personal data about the people who use Katáloga.
If the author ever needed to keep some, this notice would be updated first
and the app would say so.

In case of a personal data breach, the author will notify the Garante within
72 hours of becoming aware of it, unless it is unlikely to result in a risk
to people, and, if the risk is high, will also tell the people concerned
(Articles 33 and 34 GDPR).

### Changes to this notice

This notice may change, for example when the app changes. The date at the
top shows the last update; all earlier versions, with the differences, can
be seen in the file's history on GitHub:
<https://github.com/giaflogit/kataloga/commits/main/PRIVACY.md>.

### Contact

For privacy questions: <giaflogit@gmail.com>. For other reports:
<https://github.com/giaflogit/kataloga/issues>.
