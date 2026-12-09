# Katáloga: informativa privacy / privacy notice

[Italiano](#italiano) · [English](#english)

## Italiano

**Per Katáloga la tua privacy è fondamentale!**

Il titolare si è impegnato a mettere a disposizione un servizio pensato fin
dall'inizio per proteggere la tua privacy («privacy by design» e «by default»)
e per trattare solo i dati strettamente necessari (minimizzazione dei dati):
non servono account; la tua biblioteca resta sul tuo dispositivo; la ricerca
online resta spenta finché non la attivi tu; le ricerche passano dal proxy di
Katáloga, necessario per motivi tecnici, che è stato configurato per non
conservare il contenuto delle ricerche e per non far vedere il tuo indirizzo
IP ai cataloghi; Google Drive si usa solo se lo colleghi tu; e il codice di
Katáloga e del proxy è pubblico, così chiunque può controllare come funziona.

Ultimo aggiornamento: 9 dicembre 2026.

Katáloga è un'app libera (GPLv3) per catalogare i libri e le riviste di casa.
Non richiede registrazione né account e non propone pubblicità né utilizza
statistiche. Il titolare non conserva i dati di chi la usa, a parte un
registro tecnico che Cloudflare tiene per 31 giorni (vedi «Il proxy di
Katáloga»), e non li usa per profilare nessuno. Da parte sua ci sono solo tre
eventuali trattamenti: il transito tecnico delle ricerche per ISBN attraverso
il «proxy» (un intermediario tra l'app e i cataloghi), **soltanto nel caso
venissero attivate** (vedi «Il proxy di Katáloga»), i messaggi che
eventualmente gli scrivi (vedi «Se scrivi al titolare») e, finché la
sincronizzazione con Google Drive è in fase di test, il tuo indirizzo Gmail se
chiedi di provarla (vedi «Sincronizzazione con Google Drive»).

### Titolare del trattamento

Gianmarco Florio, autore di Katáloga: <giaflogit@gmail.com>. In questa informativa, «il titolare» indica Gianmarco Florio.

### Dove stanno i tuoi dati

La biblioteca (volumi, copertine, scaffali) resta sul tuo dispositivo: nella
memoria dell'app, se usi l'app Android (su smartphone, tablet o altro
dispositivo), o nella memoria del browser, se usi il sito. Esce dal
dispositivo solo:

- nei file di backup che salvi tu, dove scegli tu;
- nel tuo Google Drive, se colleghi la sincronizzazione.

Il titolare non riceve mai la tua biblioteca.

L'app Android è esclusa dal backup automatico di Android sul tuo account
Google, così la biblioteca non esce dal dispositivo per altre vie: per passare
a un altro dispositivo usa un backup di Katáloga o la sincronizzazione con
Google Drive.

### Sincronizzazione con Google Drive (facoltativa)

Se la attivi, accedi con il tuo account Google e la biblioteca viene copiata
nel tuo Drive, in una cartella «Katáloga», per averla uguale su più
dispositivi. Katáloga chiede a Google il permesso più ristretto (`drive.file`):
può vedere e modificare solo i file che crea lei, non gli altri tuoi file. I
dati vanno direttamente dal dispositivo al tuo Drive, senza passare da server
del titolare. I tuoi libri stanno così nel servizio di Google, secondo i
termini e l'informativa di Google (<https://policies.google.com/privacy>):
il titolare non li riceve né li vede, e Katáloga non li invia a nessun altro.
Puoi scollegare il Drive quando vuoi, dall'app o dalle impostazioni del tuo account
Google.

Finché la sincronizzazione è in fase di test, Google la fa usare solo agli
account che il titolare inserisce nell'elenco dei tester del progetto Google
Cloud di Katáloga (al massimo 100). Per usarla devi chiedere al titolare di
abilitarti, mandandogli il tuo indirizzo Gmail: lo usa solo per inserirti
nell'elenco, che Google conserva come fornitore del servizio. Base giuridica:
la tua richiesta (art. 6, par. 1, lett. b GDPR). L'indirizzo resta nell'elenco
fino alla fine dei test o finché non chiedi di essere tolto: allora il
titolare lo toglie dall'elenco. Il messaggio con cui hai chiesto di essere
abilitato viene trattato come gli altri messaggi al titolare e cancellato
entro 2 anni (vedi «Se scrivi al titolare»).

Sul sito, lo script di accesso di Google (<https://accounts.google.com>) si
scarica solo quando apri la pagina della sincronizzazione, per poterti far
accedere al tuo account, o quando la sincronizzazione è già attiva: chi non la
usa non contatta Google. I cookie che lo script può usare servono all'accesso
a Google che chiedi tu: sono strettamente necessari a un servizio che hai
richiesto esplicitamente, e per questo non serve un consenso separato (art.
122 del Codice in materia di protezione dei dati personali, che recepisce
l'art. 5, par. 3 della direttiva ePrivacy). Li gestisce Google, secondo la
propria informativa; Katáloga non li legge e non li usa.

### Ricerca per ISBN (facoltativa)

La ricerca per ISBN è facoltativa ed è **spenta finché non dai il tuo
consenso**: puoi usare Katáloga senza, scrivendo a mano i dati del libro. La
prima volta che ti servirebbe (leggendo un codice a barre, scrivendo l'ISBN di
un libro nuovo, premendo il pulsante di ricerca, con «Cerca le misure nei
cataloghi» o con «Cerca le copertine mancanti»), Katáloga ti chiede se
attivarla, con due risposte ugualmente semplici: «Attiva la ricerca online» o
«No, compilo a mano». Se rispondi di no,
non te lo chiede più. Puoi accenderla o spegnerla in ogni momento con
l'interruttore «Ricerca online nei cataloghi», in cima a ⋮ › Privacy: da
spenta, Katáloga non contatta né il proxy né i cataloghi, e il codice a barre
riempie solo il campo ISBN. La scelta vale per il dispositivo su cui la fai.
Finché la ricerca è spenta, nessun dato parte verso i cataloghi o verso il
proxy.

Se la ricerca online è accesa e abilitata, quando aggiungi un libro – con il
codice a barre o scrivendo l'ISBN – Katáloga cerca i dati del libro (titolo,
autori, editore, anno, pagine, lingua, collana, descrizione e copertina) in
questi cataloghi pubblici e gratuiti:

| Servizio | Gestito da | Indirizzo |
|---|---|---|
| OPAC SBN, catalogo del Servizio Bibliotecario Nazionale | Istituto Centrale per il Catalogo Unico (ICCU), Ministero della Cultura | <https://opac.sbn.it> |
| Google Books | Google | `www.googleapis.com` (indirizzo tecnico), <https://books.google.com> |
| Open Library | Internet Archive | <https://openlibrary.org>, <https://covers.openlibrary.org>, <https://archive.org> |

Ogni ricerca interroga tutti e tre i cataloghi insieme, e poi scarica la
copertina dal primo che ne ha una. Fa eccezione «Cerca le copertine mancanti»,
che cerca solo la copertina: per ogni libro chiede prima a Open Library e, solo
se lì non c'è, a Google Books; il catalogo SBN, che non ha copertine, non lo
interroga.

#### Cosa ricevono i cataloghi

Nella richiesta Katáloga mette solo il codice ISBN del libro cercato, mai il
contenuto della tua biblioteca.

Dall'app Android e dal sito, **tutte le richieste ai cataloghi passano dal
proxy** (vedi «Il proxy di Katáloga»), comprese quelle per scaricare la
copertina. I cataloghi, e chi ospita le copertine (Google, Open Library e
Internet Archive), ricevono quindi solo la ricerca: vedono la richiesta
arrivare dal proxy e **non vedono il tuo indirizzo IP** né i dati tecnici
della tua richiesta (dall'app Android il nome e la versione dell'app; dal sito
il tipo e la versione del browser e del sistema operativo, la lingua preferita
e l'indirizzo del sito).

Se il proxy non risponde, la ricerca (o una sua parte, per esempio la
copertina) non dà risultati: l'app non prova a chiedere direttamente ai
cataloghi.

#### Come trattano questi dati

Ogni catalogo tratta le richieste che riceve secondo la propria informativa
(per esempio quella di Google: <https://policies.google.com/privacy>). Poiché
le richieste arrivano dal proxy, i cataloghi ricevono solo la ricerca, non il
tuo indirizzo IP né altri dati che permettano di identificarti. Il catalogo
SBN è gestito in Italia; Google e Internet Archive (Open Library) hanno sede
negli Stati Uniti.

#### Quando parte la ricerca

La ricerca parte solo quando lo chiedi tu: leggendo un codice a barre,
scrivendo l'ISBN di un libro nuovo (anche in una copia fatta con «Duplica»),
premendo il pulsante di ricerca accanto all'ISBN, con «Cerca le misure nei
cataloghi» nella modifica in blocco, che fa una ricerca per ogni libro scelto,
oppure con ⋮ › Cerca le copertine mancanti, che, dopo che hai confermato, fa
una ricerca per ogni libro con ISBN che non ha ancora la copertina. Non ci sono
altre ricerche online.

### Il proxy di Katáloga

**Che cos'è.** Un piccolo servizio su Cloudflare Workers, all'indirizzo
<https://kataloga-ponte.giaflogit.workers.dev>, gestito dal titolare. Il codice
sorgente è pubblicato nel repository del progetto, in `tools/catalog-bridge/`
(<https://github.com/giaflogit/kataloga/tree/main/tools/catalog-bridge>).

**Quando si usa.** A ogni ricerca tramite ISBN, e solo per quella: dall'app
Android e dal sito, tutte le richieste ai cataloghi passano da qui, comprese
quelle per scaricare la copertina (vedi «Ricerca per ISBN» › «Cosa ricevono i
cataloghi»).

**Perché.** Il browser non lascia leggere direttamente il catalogo SBN né
scaricare le immagini di Google Books. Inoltre Google Books risponde in modo
affidabile solo a chi usa una chiave: la chiave di Katáloga risiede nel proxy,
non nell'app, e identifica Katáloga, non chi la usa. Infine, passando dal
proxy, i cataloghi non vedono il tuo indirizzo IP né i dati tecnici della tua
richiesta.

**Quali dati ci passano.** Questo è l'elenco completo, a cui rimandano le
altre parti dell'informativa:

- la ricerca: l'ISBN ricercato oppure, a seconda del caso, il codice della
  scheda SBN trovata o l'indirizzo della copertina, che ne derivano;
- l'indirizzo IP della tua connessione;
- i dati tecnici della richiesta: dall'app Android il nome e la versione
  dell'app; dal sito il tipo e la versione del browser e del sistema operativo,
  la lingua preferita e l'indirizzo del sito da cui parte la richiesta, che è
  sempre lo stesso.

Nient'altro: né la tua biblioteca, né account.

**Base giuridica.** Ci sono due basi, ciascuna per la sua parte:

- il transito dei dati per fare la ricerca: il tuo **consenso**, art. 6, par.
  1, lett. a del Regolamento UE 2016/679 (GDPR). Lo dai attivando la ricerca
  online, alla domanda che Katáloga ti fa la prima volta o con l'interruttore
  in ⋮ › Privacy, e puoi **revocarlo in qualsiasi momento** spegnendo lo
  stesso interruttore, con la stessa facilità con cui l'hai dato. La revoca
  non rende illecite le ricerche fatte prima (art. 7, par. 3 GDPR);
- la sicurezza del proxy e la protezione della chiave di Katáloga da abusi
  (per esempio accettare solo le richieste del sito e dell'app di Katáloga),
  compreso il registro tecnico descritto in «Quanto restano»: è un legittimo
  interesse del titolare, art. 6, par. 1, lett. f del GDPR. A questa parte
  puoi opporti in qualsiasi momento (art. 21 GDPR). Poiché queste protezioni
  fanno parte del funzionamento del proxy, in pratica opporsi vuol dire non
  usare la ricerca online: basta lasciarla spenta e compilare a mano i dati
  del libro.

La tua scelta è salvata solo sul tuo dispositivo, con data e ora, e puoi
cambiarla quando vuoi in ⋮ › Privacy.

**Il trattamento è ridotto al minimo**: avviene solo quando cerchi un libro,
riguarda solo i dati necessari a inoltrare la richiesta e a restituirti la
risposta, e il proxy non li conserva (resta solo il registro tecnico di
Cloudflare descritto in «Quanto restano», senza il libro cercato). Il titolare
non usa questi dati per altri scopi: niente profili, statistiche o pubblicità.
Spegnendo l'interruttore «Ricerca online nei cataloghi» in ⋮ › Privacy il
dispositivo non manda più nulla al proxy.

**Quanto restano.** Il proxy non salva i dati: li usa solo il tempo di
inoltrare la richiesta e restituire la risposta. Il codice del proxy non
contiene istruzioni per registrare le richieste, i registri del servizio di
Cloudflare (Workers Logs) sono disattivati, e né Cloudflare né il browser
tengono copia delle risposte dei cataloghi.

Cloudflare però tiene in automatico, per ogni richiesta che arriva al proxy,
un **registro tecnico**: data e ora, indirizzo IP, il paese da cui arriva la
richiesta (ricavato dall'indirizzo IP), l'indirizzo chiamato sul proxy, che
dice quale catalogo è stato interrogato (per esempio Open Library), e alcuni
dati tecnici della connessione. Il **libro cercato non c'è**: Katáloga manda
la ricerca nel corpo della richiesta, che il registro non contiene. Secondo la
documentazione di Cloudflare il registro **si cancella da solo dopo 31
giorni**; non si può disattivare, perché fa parte del servizio di Cloudflare.
Il titolare può vederlo nel proprio account Cloudflare e lo consulta solo per
risolvere problemi tecnici o abusi del proxy (legittimo interesse, vedi «Base
giuridica»). Cloudflare può inoltre conservare per conto proprio dati tecnici
per la sicurezza della sua rete (vedi «Chi altro li tratta»).

**Chi altro li tratta.** Cloudflare, Inc. ha due ruoli distinti:

- per far funzionare il proxy tratta i dati per conto del titolare, come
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

I cataloghi interrogati dal proxy (SBN, Google Books e Open Library, comprese
le copertine) ricevono solo la ricerca (l'ISBN, il codice della scheda
SBN o l'indirizzo della copertina) e non l'indirizzo IP né gli altri dati
tecnici di chi cerca: per loro la richiesta arriva dal proxy. Se il
proxy non risponde, l'app non li interroga direttamente.

### Il sito e i download

Il sito (<https://giaflogit.github.io/kataloga/>) e i file dell'app sono
ospitati da GitHub. Come ogni servizio di hosting, GitHub riceve l'indirizzo
IP di chi apre il sito o scarica l'app, e lo registra per la sicurezza del
proprio servizio: per questi dati GitHub è titolare autonomo del trattamento,
e vale la sua informativa:
<https://docs.github.com/site-policy/privacy-policies/github-general-privacy-statement>.

Aprendo il sito, il browser contatta solo GitHub. Anche i caratteri sono nel
sito stesso, compresi quelli di riserva per le emoji e per gli altri alfabeti
(cinese, arabo…): non vengono chiesti a Google Fonts. Gli altri servizi si
contattano solo quando usi la ricerca per ISBN o la sincronizzazione, come
descritto in «Ricerca per ISBN» e «Sincronizzazione con Google Drive».

### Dati fuori dall'Unione europea

Alcuni servizi usati da Katáloga hanno sede negli Stati Uniti e possono
trattare lì i dati che ricevono:

- **Cloudflare** (il proxy), se la ricerca online è accesa: la ricerca,
  l'indirizzo IP e i dati tecnici della richiesta, per conto del titolare.
  Cloudflare aderisce all'EU-U.S. Data Privacy Framework, e il suo accordo sul
  trattamento dei dati prevede anche le clausole contrattuali standard
  dell'Unione europea (vedi «Il proxy di Katáloga» › «Chi altro li tratta»).
- **GitHub** (il sito e i download): l'indirizzo IP di chi apre il sito o
  scarica l'app, come titolare autonomo. GitHub aderisce all'EU-U.S. Data
  Privacy Framework.
- **Google**, con un ruolo che dipende dal servizio: con la sincronizzazione,
  la biblioteca e l'accesso nel tuo account Google, che Google tratta come
  titolare autonomo; se chiedi di provare la sincronizzazione mentre è in
  fase di test, il tuo indirizzo Gmail nell'elenco dei tester del progetto
  Google Cloud di Katáloga, che Google conserva come fornitore del servizio;
  se scrivi al titolare, i messaggi nella sua casella Gmail, che Google
  tratta come fornitore del servizio di posta. Google aderisce all'EU-U.S.
  Data Privacy Framework.

Con la ricerca online, anche Google Books e Open Library (Internet Archive)
ricevono le richieste negli Stati Uniti, ma solo dal proxy e solo la ricerca:
non il tuo indirizzo IP né altri dati che permettano di identificarti (vedi
«Ricerca per ISBN» › «Cosa ricevono i cataloghi»).

Il catalogo SBN è gestito in Italia. L'adesione al Data Privacy Framework si
può controllare nell'elenco ufficiale (<https://www.dataprivacyframework.gov/>).

### Memoria del browser e cookie

L'app web usa la memoria del browser solo per funzionare: per tenere la tua
biblioteca, le impostazioni e l'accesso al Drive se lo usi. Questa memoria è
strettamente necessaria per far funzionare il servizio che chiedi, e per questo non serve un consenso
(art. 122 del Codice in materia di protezione dei dati personali). Katáloga
non usa cookie propri né strumenti di tracciamento. Gli unici cookie possono essere quelli dello script di
accesso di Google, necessari all'accesso, e solo se usi la sincronizzazione
(vedi «Sincronizzazione con Google Drive»). Puoi cancellare tutto dalle
impostazioni del browser; prima salva un backup, se vuoi tenere la biblioteca.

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

Katáloga non è rivolta ai minori di 14 anni, e il titolare non raccoglie
consapevolmente dati che li riguardano. Chi ha meno di 14 anni non può dare da
solo il consenso alla ricerca online: serve chi esercita la responsabilità
genitoriale (art. 8 GDPR e art. 2-quinquies del Codice in materia di
protezione dei dati personali).

### Se scrivi al titolare

Se scrivi al titolare (per esempio a <giaflogit@gmail.com>, per esercitare i
tuoi diritti o per una domanda), riceve il tuo indirizzo email, il nome se lo
indichi e il contenuto del messaggio. Indicare il nome è facoltativo: per
risponderti basta l'indirizzo email. Li usa solo per risponderti e, se serve,
per dimostrare di averti risposto; non li usa per altri scopi e non li passa a
nessuno. Base giuridica: per le richieste sui tuoi diritti, l'obbligo di legge
di rispondere (art. 6, par. 1, lett. c e articoli 12-22 GDPR); per le altre
domande, il legittimo interesse a rispondere a chi scrive (art. 6, par. 1,
lett. f). I messaggi passano da Gmail e restano nella casella Gmail del
titolare: Google li tratta come fornitore del servizio di posta, secondo la
propria informativa (<https://policies.google.com/privacy>). I messaggi
vengono **cancellati entro 2 anni** dalla chiusura della richiesta: il tempo
che serve per poter dimostrare di aver risposto in caso di contestazioni.

### I tuoi diritti

I dati che inserisci in Katáloga restano sul tuo dispositivo (e, se lo scegli,
nel tuo Google Drive): li gestisci tu, e puoi consultarli, modificarli,
esportarli o cancellarli in qualsiasi momento dall'app. Il titolare non riceve
né conserva questi dati, quindi non può consultarli, modificarli o cancellarli
al posto tuo: può gestire solo i messaggi che riceve (vedi «Se scrivi al
titolare») e l'elenco dei tester della sincronizzazione, da cui può toglierti
quando lo chiedi (vedi «Sincronizzazione con Google Drive»).

L'unico servizio del titolare da cui possono transitare dati è il proxy, che
si usa **a ogni ricerca tramite ISBN, e solo per quella**, dall'app Android e
dal sito: tutte le richieste ai cataloghi passano da lì, comprese quelle per
scaricare la copertina.

In ogni ricerca passano dal proxy solo i dati elencati sopra, in «Il proxy di
Katáloga» › «Quali dati ci passano». I dati transitano nell'istanza Cloudflare
creata a questo fine dal titolare ma **non vengono salvati** dal proxy: resta
solo il registro tecnico che Cloudflare tiene per 31 giorni (vedi «Il proxy di
Katáloga» › «Quanto restano»). Per i dati che Cloudflare tratta per conto
proprio vedi «Chi altro li tratta».

Puoi chiedere l'accesso ai tuoi dati, la rettifica, la cancellazione, la
limitazione del trattamento e la portabilità (articoli 15-20 del GDPR), e
opporti alla parte di trattamento basata sul legittimo interesse (articolo 21),
oppure fare domande sulla privacy,
scrivendo a <giaflogit@gmail.com>. Il titolare risponde senza ritardo e comunque
entro un mese; solo per richieste complesse il termine può allungarsi di altri
due mesi, e in quel caso te lo dice entro il primo mese (articolo 12).
Puoi anche chiedere una copia dei messaggi che vi siete scambiati. Se ha dubbi
ragionevoli sulla tua identità, il titolare può chiederti di confermarla
(articolo 12, par. 6).

Il consenso alla ricerca online lo revochi da solo, in ogni momento,
spegnendo l'interruttore «Ricerca online nei cataloghi» in ⋮ › Privacy
(articolo 7, par. 3).

Poiché il proxy non conserva i dati e il registro tecnico di Cloudflare
contiene solo indirizzi IP, senza nomi né libri cercati, il titolare potrebbe
non essere in grado di identificarti tra chi ha fatto una ricerca. In quel
caso, come prevede l'articolo 11 del GDPR, i diritti degli articoli 15-20 non
si applicano, salvo che tu fornisca informazioni aggiuntive che permettano di
identificarti (per esempio il tuo indirizzo IP e il giorno della ricerca,
entro 31 giorni); il titolare te lo dirà nella risposta.

Puoi inoltre proporre reclamo al Garante per la protezione dei dati personali
(<https://www.garanteprivacy.it>) o all'autorità di controllo del paese in cui
vivi.

### Dati conservati in futuro e violazioni

Oggi il titolare non conserva dati personali di chi usa Katáloga, a parte i
messaggi che riceve (vedi «Se scrivi al titolare»), l'indirizzo Gmail dei
tester della sincronizzazione finché è in fase di test (vedi
«Sincronizzazione con Google Drive») e il registro tecnico che
Cloudflare tiene per 31 giorni (vedi «Il proxy di Katáloga» › «Quanto
restano»). Se in futuro dovesse conservarne altri, aggiornerà prima questa
informativa e lo comunicherà nell'app.

In caso di violazione di dati personali, il titolare la notificherà al Garante
entro 72 ore da quando ne viene a conoscenza, salvo che sia improbabile che
presenti un rischio per le persone, e, se il rischio è elevato, la
comunicherà anche alle persone interessate (articoli 33 e 34 del GDPR).

### Modifiche a questa informativa

L'informativa può cambiare, per esempio quando cambia l'app. La data in cima
indica l'ultimo aggiornamento; tutte le versioni precedenti, con le
differenze, restano consultabili nella cronologia del file su GitHub:
<https://github.com/giaflogit/kataloga/commits/main/PRIVACY.md>.

### Contatti

Per domande sulla privacy: <giaflogit@gmail.com>.

## English

**Your privacy is essential to Katáloga!**

The controller has worked to offer a service designed from the start to
protect your privacy ("privacy by design" and "by default") and to process
only the data that is strictly necessary (data minimisation): no account is
needed; your library stays on your device; online search stays off until you
turn it on; searches go through the Katáloga proxy, which is needed for
technical reasons and has been set up not to keep the content of the searches
and not to show your IP address to the catalogues; Google Drive is used only
if you connect it; and the code of Katáloga and of its proxy is public, so
anyone can check how it works.

Last updated: 9 December 2026.

Katáloga is a free (GPLv3) app for cataloguing the books and magazines you
have at home. It requires no registration or account, shows no ads and uses no
statistics. The controller does not keep any data about the people who use it,
apart from a technical log that Cloudflare keeps for 31 days (see "The
Katáloga proxy"), and does not use it to profile anyone. On the controller's
side there are only three possible kinds of processing: the technical transit of
ISBN searches through the "proxy" (an intermediary between the app and the
catalogues), **only if they are turned on** (see "The Katáloga proxy"), any
messages you write to the controller (see "If you write to the controller")
and, while sync with Google Drive is in its test phase, your Gmail address if
you ask to try it (see "Sync with Google Drive").

### Data controller

Gianmarco Florio, author of Katáloga: <giaflogit@gmail.com>. In this privacy notice, "the controller" means Gianmarco Florio.

### Where your data is

Your library (items, covers, shelves) stays on your device: in the app's
storage, if you use the Android app (on a smartphone, tablet or other device),
or in the browser's storage, if you use the website. It only leaves the
device:

- in the backup files you save, wherever you choose;
- in your Google Drive, if you turn on sync.

The controller never receives your library.

The Android app is excluded from Android's automatic backup to your Google
account, so your library does not leave the device in any other way: to move
to another device, use a Katáloga backup or sync with Google Drive.

### Sync with Google Drive (optional)

If you turn it on, you sign in with your Google account and your library is
copied to your Drive, in a "Katáloga" folder, so that it is the same on
several devices. Katáloga asks Google for the narrowest permission
(`drive.file`): it can only see and change the files it creates, not your
other files. Data goes straight from the device to your Drive, without
passing through any server of the controller's. Your books are therefore kept in
Google's service, under Google's terms and privacy policy
(<https://policies.google.com/privacy>): the controller neither receives nor sees
them, and Katáloga does not send them to anyone else. You can disconnect Drive whenever you like,
from the app or from your Google account settings.

While sync is in its test phase, Google lets only the accounts that the
controller adds to the testers list of Katáloga's Google Cloud project use it
(at most 100). To use it, you need to ask the controller to enable you by
sending your Gmail address: it is used only to add you to the list, which
Google keeps as the service provider. Legal basis: your request (Article
6(1)(b) GDPR). The address stays on the list until the end of the tests or
until you ask to be removed: then the controller removes it from the list.
The message in which you asked to be enabled is handled like the other
messages to the controller and deleted within 2 years (see "If you write to
the controller").

On the website, Google's sign-in script (<https://accounts.google.com>) is
downloaded only when you open the sync page, so that you can sign in to your
account, or when sync is already turned on: if you don't use it, Google is not
contacted. The cookies the script may use serve the Google sign-in you ask
for: they are strictly necessary for a service you explicitly requested, so no
separate consent is needed (Article 122 of the Italian Personal Data
Protection Code, implementing Article 5(3) of the ePrivacy Directive). Google
manages them under its own privacy policy; Katáloga does not read or use them.

### ISBN search (optional)

The ISBN search is optional and **stays off until you give your consent**: you
can use Katáloga without it, typing in the book's details by hand. The first
time you would need it (scanning a barcode, typing the ISBN of a new book,
pressing the search button, with "Look up sizes in the catalogues" or with
"Find missing covers"), Katáloga asks whether to turn it on, with two equally
simple answers: "Turn
on online search" or "No, I'll fill it in by hand". If you say no, it does
not ask again. You can turn it on or off at any time with the "Online search
in the catalogues" switch at the top of ⋮ › Privacy: when it is off,
Katáloga contacts neither the proxy nor the catalogues, and the barcode only
fills in the ISBN field. The choice applies to the device you make it on. As
long as the search is off, no data is sent to the catalogues or to the
proxy.

If online search is on and enabled, when you add a book – by scanning its
barcode or typing its ISBN – Katáloga looks up the book's details (title,
authors, publisher, year, pages, language, series, description and cover) in
these free public catalogues:

| Service | Run by | Address |
|---|---|---|
| OPAC SBN, catalogue of the Italian National Library Service | Istituto Centrale per il Catalogo Unico (ICCU), Italian Ministry of Culture | <https://opac.sbn.it> |
| Google Books | Google | `www.googleapis.com` (technical address), <https://books.google.com> |
| Open Library | Internet Archive | <https://openlibrary.org>, <https://covers.openlibrary.org>, <https://archive.org> |

Every search queries all three catalogues together, then downloads the cover
from the first one that has it. The exception is "Find missing covers", which
only looks for the cover: for each book it asks Open Library first and, only
if the cover isn't there, Google Books; it does not query the SBN catalogue,
which has no covers.

#### What the catalogues receive

In the request Katáloga puts only the ISBN of the book you look up, never the
contents of your library.

From the Android app and from the website, **every request to the catalogues
goes through the proxy** (see "The Katáloga proxy"), including those to
download the cover. The catalogues, and whoever hosts the covers (Google, Open
Library and the Internet Archive), therefore receive only the search: they see
the request coming from the proxy and **do not see your IP address** or the
technical data of your request (from the Android app, the app's name and
version; from the website, the type and version of the browser and operating
system, the preferred language and the website's address).

If the proxy does not answer, the search (or part of it, for example the
cover) gives no results: the app does not try to ask the catalogues directly.

#### How they process this data

Each catalogue processes the requests it receives under its own privacy
policy (for example Google's: <https://policies.google.com/privacy>). Since
the requests come from the proxy, the catalogues receive only the search, not
your IP address or any other data that could identify you. The SBN catalogue
is run in Italy; Google and the Internet Archive (Open Library) are based in
the United States.

#### When the search starts

The search only starts when you ask for it: by scanning a barcode, typing the
ISBN of a new book (also in a copy made with "Duplicate"), pressing the search
button next to the ISBN, with "Look up sizes in the catalogues" in bulk edit,
which runs one search per selected book, or with ⋮ › Find missing covers,
which, after you confirm, runs one search per book with an ISBN that doesn't
have a cover yet. There are no other online searches.

### The Katáloga proxy

**What it is.** A small service on Cloudflare Workers, at
<https://kataloga-ponte.giaflogit.workers.dev>, run by the controller. Its source
code is published in the project's repository, in `tools/catalog-bridge/`
(<https://github.com/giaflogit/kataloga/tree/main/tools/catalog-bridge>).

**When it is used.** For every ISBN search, and only for that: from the
Android app and from the website, every request to the catalogues goes through
it, including those to download the cover (see "ISBN search" › "What the
catalogues receive").

**Why.** The browser does not allow reading the SBN catalogue or downloading
Google Books images directly. Also, Google Books only answers reliably to
those who use a key: Katáloga's key resides in the proxy, not in the app, and
it identifies Katáloga, not the person using it. Finally, because requests go
through the proxy, the catalogues do not see your IP address or the technical
data of your request.

**What data passes through it.** This is the complete list, which the other
parts of this notice refer to:

- the search: the ISBN you look up or, depending on the case, the code of the
  SBN record found or the cover address, both derived from it;
- the IP address of your connection;
- the technical data of the request: from the Android app, the app's name and
  version; from the website, the type and version of the browser and operating
  system, the preferred language and the address of the website the request
  comes from, which is always the same.

Nothing else: not your library, and no account.

**Legal basis.** There are two, each for its own part:

- the transit of data to run the search: your **consent**, Article 6(1)(a) of
  Regulation (EU) 2016/679 (GDPR). You give it by turning on the online
  search, when Katáloga asks you the first time or with the switch in ⋮ ›
  Privacy, and you can **withdraw it at any time** by turning the same switch
  off, as easily as you gave it. Withdrawing it does not make the searches
  made before unlawful (Article 7(3) GDPR);
- the security of the proxy and the protection of Katáloga's key from abuse
  (for example, accepting only requests from Katáloga's website and app),
  including the technical log described in "How long it is kept": this is a
  legitimate interest of the controller's, Article 6(1)(f) GDPR. You can
  object to this part at any time (Article 21 GDPR). Since these protections
  are part of how the proxy works, in practice objecting means not using the
  online search: just leave it off and fill in the book's details by hand.

Your choice is saved only on your device, with date and time, and you can
change it whenever you like in ⋮ › Privacy.

**The processing is kept to a minimum**: it only happens when you look up a
book, it only covers the data needed to pass on the request and return the
answer to you, and the proxy does not keep it (only Cloudflare's technical log
described in "How long it is kept" remains, without the book searched for).
The controller does not use this data for any other purpose: no profiles,
statistics or advertising. By turning off the "Online search in the
catalogues" switch in ⋮ › Privacy, the device sends nothing more to the proxy.

**How long it is kept.** The proxy does not store the data: it uses it only
for as long as it takes to forward the request and return the answer. The
proxy's code contains no instructions to log requests, the logs of
Cloudflare's service (Workers Logs) are turned off, and neither Cloudflare nor
the browser keeps a copy of the catalogues' answers.

Cloudflare does, however, automatically keep a **technical log** of every
request that reaches the proxy: date and time, IP address, the country the
request comes from (worked out from the IP address), the address called on the
proxy, which says which catalogue was queried (for example Open Library), and
some technical data about the connection. The **book searched for is not in
it**: Katáloga sends the search in the body of the request, which the log does
not contain. According to Cloudflare's documentation the log **deletes itself
after 31 days**; it cannot be turned off, because it is part of Cloudflare's
service. The controller can see it in the controller's Cloudflare account and
looks at it only to solve technical problems or abuse of the proxy (legitimate
interest, see "Legal basis"). Cloudflare may also keep technical data on its
own account for the security of its network (see "Who else processes it").

**Who else processes it.** Cloudflare, Inc. has two separate roles:

- to run the proxy, it processes the data on the controller's behalf, as a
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

The catalogues the proxy queries (SBN, Google Books and Open Library, covers
included) receive only the search (the ISBN, the SBN record code
or the cover's address) and not the IP address or the other technical data of
whoever searches: to them the request comes from the
proxy. If the proxy does not answer, the app does not query them directly.

### The website and downloads

The website (<https://giaflogit.github.io/kataloga/>) and the app files are
hosted by GitHub. Like any hosting service, GitHub receives the IP address of
whoever opens the website or downloads the app, and logs it for the security
of its own service: for this data GitHub is an independent controller, and its
privacy statement applies:
<https://docs.github.com/site-policy/privacy-policies/github-general-privacy-statement>.

When you open the website, the browser only contacts GitHub. The fonts are on
the website itself too, including the fallback ones for emoji and other
alphabets (Chinese, Arabic…): they are not requested from Google Fonts. Other
services are contacted only when you use the ISBN search or sync, as described
in "ISBN search" and "Sync with Google Drive".

### Data outside the European Union

Some services used by Katáloga are based in the United States and may
process the data they receive there:

- **Cloudflare** (the proxy), if online search is on: the search, the IP
  address and the technical data of the request, on the controller's behalf.
  Cloudflare participates in the EU-U.S. Data Privacy Framework, and its data
  processing addendum also includes the European Union's standard contractual
  clauses (see "The Katáloga proxy" › "Who else processes it").
- **GitHub** (the website and downloads): the IP address of whoever opens the
  website or downloads the app, as an independent controller. GitHub
  participates in the EU-U.S. Data Privacy Framework.
- **Google**, in a role that depends on the service: with sync, your library
  and sign-in in your Google account, which Google processes as an
  independent controller; if you ask to try sync while it is in its test
  phase, your Gmail address on the testers list of Katáloga's Google Cloud
  project, which Google keeps as the service provider; if you write to the
  controller, the messages in the controller's Gmail inbox, which Google
  processes as the email service provider. Google participates in the EU-U.S.
  Data Privacy Framework.

With online search, Google Books and Open Library (Internet Archive) also
receive requests in the United States, but only from the proxy and only the
search: not your IP address or any other data that could identify you (see
"ISBN search" › "What the catalogues receive").

The SBN catalogue is run in Italy. Participation in the Data Privacy
Framework can be checked in the official list
(<https://www.dataprivacyframework.gov/>).

### Browser storage and cookies

The web app uses the browser's storage only to work: to keep your library,
your settings and your Drive access if you use it. This storage is strictly
necessary to provide the service you ask for, so no consent is needed (Article 122 of the
Italian Personal Data Protection Code). Katáloga uses no cookies of its own
and no tracking tools. The only cookies may be those of Google's sign-in script,
needed for signing in, and only if you use sync (see "Sync with Google
Drive"). You can delete everything from your browser settings; save a backup
first if you want to keep your library.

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

Katáloga is not meant for children under 14, and the controller does not
knowingly collect data about them. Children under 14 cannot give consent to
the online search on their own: it takes the holder of parental
responsibility (Article 8 GDPR and Article 2-quinquies of the Italian Personal
Data Protection Code).

### If you write to the controller

If you write to the controller (for example at <giaflogit@gmail.com>, to exercise
your rights or to ask a question), the controller receives your email address,
your name if you give it and the content of the message. Giving your name is
optional: your email address is enough for an answer. They are used only
to answer you and, if needed, to show that you were answered; they are not
used for anything else and are not passed on to anyone. Legal basis: for
requests about your rights, the legal obligation to answer (Article 6(1)(c)
and Articles 12-22 GDPR); for other questions, the legitimate interest in
answering whoever writes (Article 6(1)(f)). Messages go through Gmail and stay
in the controller's Gmail inbox: Google processes them as the email service
provider, under its own privacy policy
(<https://policies.google.com/privacy>). Messages are
**deleted within 2 years** of the request being closed: the time needed to
be able to show that you were answered, in case of disputes.

### Your rights

The data you enter in Katáloga stays on your device (and, if you choose, in
your Google Drive): you manage it, and you can view, change, export or delete
it at any time from the app. The controller does not receive or keep this
data, so cannot look at, change or delete it for you: the controller can only
handle the messages received (see "If you write to the controller") and the
sync testers list, from which you can be removed whenever you ask (see "Sync
with Google Drive").

The only service of the controller's that data can pass through is the proxy,
which is used **for every ISBN search, and only for that**, from the Android
app and from the website: every request to the catalogues goes through it,
including those to download the cover.

In every search only the data listed above, in "The Katáloga proxy" › "What
data passes through it", goes through the proxy. The data passes through the
Cloudflare instance the controller created for this purpose but **is not
stored** by the proxy: only the technical log that Cloudflare keeps for 31
days remains (see "The Katáloga proxy" › "How long it is kept"). For the data
Cloudflare processes on its own account, see "Who else processes it".

You can ask for access to your data, rectification, erasure, restriction of
processing and portability (Articles 15-20 GDPR), and object to the part of
the processing based on legitimate interest (Article 21), or ask privacy
questions, by writing to
<giaflogit@gmail.com>. The controller answers without delay and in any case
within one month; only for complex requests can this be extended by two more
months, and in that case you are told within the first month (Article 12).
You can also ask for a copy of the messages you have exchanged. If the
controller has reasonable doubts about your identity, you may be asked to
confirm it (Article 12(6)).

You withdraw your consent to the online search yourself, at any time, by
turning off the "Online search in the catalogues" switch in ⋮ › Privacy
(Article 7(3)).

Since the proxy does not keep the data and Cloudflare's technical log contains
only IP addresses, without names or books searched for, the controller may not
be able to identify you among the people who searched. In that case, as
Article 11 GDPR provides, the rights of Articles 15-20 do not apply, unless
you provide additional information that allows you to be identified (for
example your IP address and the day of the search, within 31 days); the
controller will tell you so in the answer.

You can also lodge a complaint with the Italian data protection authority,
the Garante per la protezione dei dati personali
(<https://www.garanteprivacy.it>), or with the supervisory authority of the
country where you live.

### Data kept in the future and breaches

Today the controller keeps no personal data about the people who use Katáloga,
apart from the messages received (see "If you write to the controller"), the
Gmail addresses of sync testers while sync is in its test phase (see "Sync
with Google Drive") and the technical log that Cloudflare keeps for 31 days
(see "The Katáloga proxy" › "How long it is kept"). If the controller ever needed to keep any other
data, this notice would be updated first and the app would say so.

In case of a personal data breach, the controller will notify the Garante within
72 hours of becoming aware of it, unless it is unlikely to result in a risk
to people, and, if the risk is high, will also tell the people concerned
(Articles 33 and 34 GDPR).

### Changes to this notice

This notice may change, for example when the app changes. The date at the
top shows the last update; all earlier versions, with the differences, can
be seen in the file's history on GitHub:
<https://github.com/giaflogit/kataloga/commits/main/PRIVACY.md>.

### Contact

For privacy questions: <giaflogit@gmail.com>.
