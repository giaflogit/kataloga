# Ponte per il catalogo SBN

Dal sito di Katáloga il browser non può leggere il catalogo SBN
(opac.sbn.it): il catalogo non dà il permesso alle pagine di altri siti
(il cosiddetto CORS). L'app Android invece lo legge direttamente.

`worker.js` è un piccolo servizio per Cloudflare Workers che fa da ponte: il
sito gli chiede la scheda di un ISBN, lui la chiede al catalogo SBN e la
restituisce con quel permesso. Inoltra solo la ricerca per ISBN e la scheda
completa, solo per le pagine di Katáloga, e non salva né registra niente. Il
piano gratuito di Cloudflare arriva a 100.000 richieste al giorno (ogni libro
cercato ne usa due).

## Come si mette in funzione

1. Crea un account gratuito su <https://dash.cloudflare.com/sign-up>.
2. Nel menu a sinistra apri **Workers & Pages** e premi **Create application**.
3. Parti dal modello **Hello World**, chiamalo `kataloga-sbn` e premi
   **Deploy**.
4. Premi **Edit code**, cancella tutto il codice che c'è, incolla tutto il
   contenuto di `worker.js` e premi di nuovo **Deploy**.
5. Copia l'indirizzo del servizio, che finisce con `.workers.dev`, e scrivilo
   in `sbnWebBridge` in `lib/lookup/book_lookup.dart`. Va aggiunto anche
   all'informativa sulla privacy (PRIVACY.md e ⋮ › Privacy nell'app).

Per provarlo, apri nel browser
`https://<indirizzo>/opacmobilegw/search.json?isbn=<ISBN di un libro italiano>`:
deve comparire la scheda del libro.

Se `worker.js` cambia, ripeti il punto 4.

---

# Bridge for the SBN catalogue

From the Katáloga website the browser cannot read the SBN catalogue
(opac.sbn.it), because the catalogue does not allow pages from other sites
(CORS). The Android app reads it directly.

`worker.js` is a small Cloudflare Worker that acts as a bridge: it forwards
only the ISBN search and the full record, only for Katáloga's pages, and
stores or logs nothing. To set it up, create a Worker from the Hello World
template, replace its code with `worker.js`, deploy it and put its
`.workers.dev` address in `sbnWebBridge` in `lib/lookup/book_lookup.dart`
(and in the privacy notice).
