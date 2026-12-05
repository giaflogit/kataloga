# Ponte di Katáloga verso i cataloghi

`worker.js` è un piccolo servizio per Cloudflare Workers che fa da ponte tra
Katáloga e i cataloghi:

- **Catalogo SBN, dal sito.** Il browser non può leggere opac.sbn.it da
  un'altra pagina: il catalogo non dà il permesso (il cosiddetto CORS). L'app
  Android invece lo legge direttamente e non usa il ponte per SBN.
- **Copertine, dal sito.** Per la stessa ragione il browser non lascia
  scaricare le immagini di Google Books: il ponte le scarica e le passa, solo
  immagini (fino a 5 MB) e solo dagli indirizzi delle copertine di Google
  Books e Open Library. L'app Android le scarica da sola.
- **Google Books, dall'app e dal sito.** Senza una chiave Google Books divide
  un limite giornaliero con tutte le app del mondo che non ne hanno una, e
  spesso risponde "troppe richieste". La chiave di Katáloga sta solo qui, come
  segreto del Worker, e non nel codice pubblico.

Il ponte inoltra solo la ricerca per ISBN, la scheda completa SBN e le
copertine, risponde solo al sito di Katáloga e all'app (che si presenta come
`Kataloga/…`), non salva e non registra niente. Il piano gratuito di Cloudflare arriva a 100.000
richieste al giorno; oltre, il ponte smette di rispondere fino al giorno dopo
e le ricerche che passano da qui non danno risultati: l'app non chiede mai
direttamente ai cataloghi, perché vedrebbero l'indirizzo IP di chi cerca. Non
costa nulla.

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
   «Ponte di Katáloga attivo (versione 2). Chiave Google Books: presente.»
   Il numero di versione è quello scritto in `VERSION` in `worker.js`.
8. Scrivi quell'indirizzo in `catalogBridge` in `lib/lookup/book_lookup.dart`.

Se `worker.js` cambia, ripeti il punto 4: il segreto resta.

---

# Katáloga's bridge to the catalogues

`worker.js` is a small Cloudflare Worker that sits between Katáloga and two
catalogues: the SBN catalogue and cover images from the website (the browser
cannot read opac.sbn.it or download Google Books images from another site
because of CORS; the Android app reads them directly), and Google Books from the app and the website, with Katáloga's key
kept here as the Worker secret `GOOGLE_BOOKS_KEY` instead of in the public
code (without a key Google Books shares one daily limit with every keyless app
and often answers "too many requests"). It forwards only ISBN searches (the
full SBN record and covers), answers only Katáloga's website and app, and stores or
logs nothing.

To set it up: create a Worker from the Hello World template, replace its code
with `worker.js` and deploy; under Settings › Variables and Secrets add the
secret `GOOGLE_BOOKS_KEY` (a key restricted to the Books API); turn off
Workers Logs under Settings › Observability; check that the Worker's address
shows "Ponte di Katáloga attivo (versione N). Chiave Google Books: presente."
(N = `VERSION` in `worker.js`); then put that address in `catalogBridge` in
`lib/lookup/book_lookup.dart`.
