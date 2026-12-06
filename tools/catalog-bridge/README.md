# Proxy di Katáloga verso i cataloghi

`worker.js` è un piccolo servizio per Cloudflare Workers che fa da proxy tra
Katáloga e i cataloghi. **Tutte** le ricerche per ISBN dell'app Android e del
sito passano da qui, comprese le copertine: Catalogo SBN, Google Books, Open
Library e le immagini delle copertine. Così i cataloghi vedono solo il proxy e
mai l'indirizzo IP di chi cerca. Inoltre:

- **Dal sito.** Il browser non può leggere opac.sbn.it né scaricare le
  immagini di Google Books da un'altra pagina: quei servizi non danno il
  permesso (il cosiddetto CORS). Il proxy risponde con quel permesso.
- **Google Books con la chiave di Katáloga.** Senza una chiave Google Books
  divide un limite giornaliero con tutte le app del mondo che non ne hanno
  una, e spesso risponde "troppe richieste". La chiave di Katáloga sta solo
  qui, come segreto del Worker, e non nel codice pubblico.

Il proxy inoltra solo la ricerca per ISBN, la scheda completa SBN e le
copertine (solo immagini fino a 5 MB, solo dagli indirizzi delle copertine di
Google Books e Open Library; i rinvii si seguono solo verso indirizzi permessi,
e i testi d'errore dei cataloghi non si inoltrano), risponde solo al sito di Katáloga e all'app (che
si presenta come `Kataloga/…`), non salva e non registra niente. Il piano
gratuito di Cloudflare arriva a 100.000 richieste al giorno; oltre, il proxy
smette di rispondere fino al giorno dopo e le ricerche non danno risultati:
l'app non chiede mai direttamente ai cataloghi, perché vedrebbero l'indirizzo
IP di chi cerca. Non costa nulla.

## Come si mette in funzione

1. Crea un account gratuito su <https://dash.cloudflare.com/sign-up>.
2. Nel menu a sinistra apri **Workers & Pages** (a volte è dentro
   **Compute**) e premi **Create application** (o **Create**).
3. Parti da **Hello World**, chiamalo `kataloga-ponte` e premi **Deploy**.
4. Premi **Edit code**, cancella tutto il codice, incolla tutto il contenuto
   di `worker.js` e premi di nuovo **Deploy**.
5. Torna alla pagina del Worker, apri **Settings** e in **Variables and
   Secrets** premi **Add**: tipo **Secret**, nome `GOOGLE_BOOKS_KEY`, valore la
   chiave della Books API (progetto Google Cloud di Katáloga, limitata alla
   sola Books API). Premi **Deploy**.
6. Sempre in **Settings**, nella sezione **Observability**, spegni **Workers
   Logs** se è attivo, così Cloudflare non conserva nemmeno l'elenco delle
   richieste.
7. Apri l'indirizzo del Worker (finisce con `.workers.dev`): deve comparire
   «Proxy di Katáloga attivo (versione 5). Chiave Google Books: presente.
   Copie delle risposte: nessuna.» Il numero di versione è quello scritto in
   `VERSION` in `worker.js`. Se invece dice «Copie delle risposte: NON
   escluse», in **Settings** › **Runtime** porta la **Compatibility date** a
   una data dal 2024-11-11 in poi (per esempio quella di oggi) e premi
   **Deploy**.
8. Scrivi quell'indirizzo in `catalogBridge` in `lib/lookup/book_lookup.dart`.

Se `worker.js` cambia, ripeti il punto 4: il segreto resta.

---

# Katáloga's proxy to the catalogues

`worker.js` is a small Cloudflare Worker that sits between Katáloga and the
catalogues. **Every** ISBN search from the Android app and the website goes
through it, covers included: the SBN catalogue, Google Books, Open Library and
cover images. The catalogues therefore see only the proxy, never the IP
address of the person searching. It also lets the website read opac.sbn.it and
Google Books images (the browser blocks them otherwise because of CORS), and
queries Google Books with Katáloga's key, kept here as the Worker secret
`GOOGLE_BOOKS_KEY` instead of in the public code (without a key Google Books
shares one daily limit with every keyless app and often answers "too many
requests"). It forwards only ISBN searches (the full SBN record and covers),
answers only Katáloga's website and app, and stores or logs nothing. If the
proxy does not answer, the app never asks the catalogues directly.

To set it up: create a Worker from the Hello World template, replace its code
with `worker.js` and deploy; under Settings › Variables and Secrets add the
secret `GOOGLE_BOOKS_KEY` (a key restricted to the Books API); turn off
Workers Logs under Settings › Observability; check that the Worker's address
shows "Proxy di Katáloga attivo (versione N). Chiave Google Books: presente.
Copie delle risposte: nessuna." (N = `VERSION` in `worker.js`; if it says the
copies are "NON escluse", set the Worker's compatibility date to 2024-11-11 or
later, so Cloudflare keeps no cached copy of the answers); then put that address in `catalogBridge` in
`lib/lookup/book_lookup.dart`.
