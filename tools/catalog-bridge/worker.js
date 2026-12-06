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

// Il proxy di Katáloga verso i cataloghi (un Cloudflare Worker). Tutte le
// ricerche per ISBN dell'app Android e del sito passano da qui, comprese le
// copertine: così i cataloghi vedono solo il proxy e mai l'indirizzo IP di chi
// cerca. Inoltre:
//
// - dal sito, il browser non lascia leggere opac.sbn.it né scaricare le
//   immagini di Google Books, perché quei servizi non danno il permesso alle
//   pagine di altri indirizzi (CORS): il proxy risponde con quel permesso;
//
// - Google Books si interroga con la chiave di Katáloga. Senza chiave Google
//   Books divide un limite giornaliero con tutte le app del mondo che non ne
//   hanno una, e spesso risponde "troppe richieste". La chiave non sta nel
//   codice pubblico ma qui, come segreto del Worker chiamato GOOGLE_BOOKS_KEY
//   (Settings › Variables and Secrets). Senza il segreto il proxy chiede a
//   Google Books senza chiave.
//
// Inoltra solo la ricerca per ISBN (e la scheda completa SBN) e le copertine,
// risponde solo all'app e al sito di Katáloga e non salva né registra niente.
// Se il proxy non risponde, l'app non chiede mai direttamente ai cataloghi.
//
// L'app manda la ricerca nel corpo di una richiesta POST, non nell'indirizzo:
// Cloudflare tiene per il titolare un registro delle richieste (data e ora,
// indirizzo IP, paese, indirizzo chiamato), e così nel registro non c'è il
// libro cercato ma solo il catalogo (per esempio /api/books).

// Le pagine che possono usare il proxy: il sito e le prove sul computer.
const SITE = 'https://giaflogit.github.io';
const LOCAL = /^http:\/\/(localhost|127\.0\.0\.1)(:\d+)?$/;

// L'app Android non manda Origin, come qualsiasi programma che non sia un
// browser, ma si presenta con questo nome. Senza Origin e senza questo nome
// la richiesta non viene da Katáloga e non passa.
const APP = /^Kataloga\//;

// I campi di Google Books che servono a Katáloga.
const GOOGLE_FIELDS =
  'items(volumeInfo(title,subtitle,authors,publisher,publishedDate,description,' +
  'pageCount,language,imageLinks,industryIdentifiers,dimensions))';

// Gli unici indirizzi inoltrati, ciascuno con il suo unico parametro, e come
// si costruisce la richiesta al catalogo.
const ROUTES = {
  '/opacmobilegw/search.json': {
    param: 'isbn',
    valid: /^[0-9Xx-]{10,17}$/,
    target: (isbn) => sbn('/opacmobilegw/search.json', { isbn }),
  },
  '/opacmobilegw/full.json': {
    param: 'bid',
    valid: /^[A-Za-z0-9\\._-]{5,40}$/,
    target: (bid) => sbn('/opacmobilegw/full.json', { bid }),
  },
  '/books/v1/volumes': {
    param: 'q',
    valid: /^isbn:[0-9Xx]{10,13}$/,
    target: (q, key) => google({ q, key }),
  },
  '/api/books': {
    param: 'bibkeys',
    valid: /^ISBN:[0-9]{13}(,ISBN:[0-9]{9}[0-9Xx])?$/,
    target: (bibkeys) => openLibrary(bibkeys),
  },
};

// La ricerca nel corpo della richiesta non può essere più lunga di così.
const BODY_MAX_BYTES = 2048;

// Le copertine si scaricano solo da qui, e solo immagini fino a questa misura.
const COVER_MAX_BYTES = 5 * 1024 * 1024;
const GOOGLE_COVER_PARAMS = new Set(['id', 'printsec', 'img', 'zoom', 'source', 'edge']);

// L'indirizzo di una copertina, se è di Google Books o di Open Library.
function coverTarget(value) {
  let url;
  try {
    url = new URL(value);
  } catch {
    return null;
  }
  if (url.protocol !== 'https:' || url.username || url.password || url.port || url.hash) return null;
  if (
    url.hostname === 'books.google.com' &&
    /^\/books(\/publisher)?\/content$/.test(url.pathname) &&
    url.searchParams.has('id') &&
    [...url.searchParams.keys()].every((k) => GOOGLE_COVER_PARAMS.has(k))
  ) {
    return url;
  }
  if (
    url.hostname === 'covers.openlibrary.org' &&
    /^\/b\/(id|isbn|olid)\/[A-Za-z0-9-]{1,40}-[SML]\.jpg$/.test(url.pathname) &&
    url.search === ''
  ) {
    return url;
  }
  return null;
}

// Dove può portare un rinvio (redirect) di chi ospita le copertine: Open
// Library tiene le immagini all'Internet Archive, Google a volte le passa da
// googleusercontent. Nessun altro indirizzo: il proxy non va mai dove non deve.
function coverRedirectAllowed(url) {
  const host = url.hostname;
  return (
    host === 'covers.openlibrary.org' ||
    host === 'archive.org' ||
    host.endsWith('.archive.org') ||
    host === 'books.google.com' ||
    host === 'books.googleusercontent.com'
  );
}

// Chiede a un catalogo seguendo i rinvii a mano, al massimo 3 e solo verso
// indirizzi permessi da [allowed], sempre in HTTPS e senza credenziali.
async function fetchFollowing(target, init, allowed) {
  let url = target;
  for (let hops = 0; ; hops++) {
    // cache: 'no-store': Cloudflare non tiene copia delle risposte.
    const response = await fetch(url, { ...init, redirect: 'manual', cache: 'no-store' });
    if (response.status < 300 || response.status > 399) return response;
    await response.body?.cancel();
    const location = response.headers.get('Location');
    if (!location || hops >= 3) throw new Error('troppi rinvii');
    const next = new URL(location, url);
    if (next.protocol !== 'https:' || next.username || next.password || next.port || !allowed(next)) {
      throw new Error('rinvio non permesso');
    }
    url = next;
  }
}

// Legge al massimo [max] byte: oltre, si ferma e restituisce null.
async function readLimited(body, max) {
  if (!body) return new Uint8Array(0);
  const reader = body.getReader();
  const chunks = [];
  let size = 0;
  for (;;) {
    const { done, value } = await reader.read();
    if (done) break;
    size += value.byteLength;
    if (size > max) {
      await reader.cancel();
      return null;
    }
    chunks.push(value);
  }
  const bytes = new Uint8Array(size);
  let at = 0;
  for (const chunk of chunks) {
    bytes.set(chunk, at);
    at += chunk.byteLength;
  }
  return bytes;
}

async function cover(target, cors) {
  const fail = (status, text) => new Response(text, { status, headers: cors });
  let upstream;
  try {
    upstream = await fetchFollowing(
      target,
      {
        headers: { 'User-Agent': USER_AGENT, Accept: 'image/*' },
      },
      coverRedirectAllowed,
    );
  } catch {
    return fail(502, 'Katáloga: la copertina non arriva');
  }
  const type = upstream.headers.get('Content-Type') || '';
  if (!upstream.ok || !type.startsWith('image/')) {
    await upstream.body?.cancel();
    return fail(upstream.ok ? 415 : 502, 'Katáloga: copertina non disponibile');
  }
  // Troppo grande già a dirlo, o leggendola: non si scarica oltre il limite.
  if (Number(upstream.headers.get('Content-Length') || 0) > COVER_MAX_BYTES) {
    await upstream.body?.cancel();
    return fail(413, 'Katáloga: copertina troppo grande');
  }
  const bytes = await readLimited(upstream.body, COVER_MAX_BYTES);
  if (!bytes) return fail(413, 'Katáloga: copertina troppo grande');
  const headers = new Headers(cors);
  headers.set('Content-Type', type);
  headers.set('Cache-Control', 'no-store');
  return new Response(bytes, { status: 200, headers });
}

function sbn(path, query) {
  const url = new URL(path, 'https://opac.sbn.it');
  for (const [name, value] of Object.entries(query)) url.searchParams.set(name, value);
  return url;
}

function openLibrary(bibkeys) {
  const url = new URL('https://openlibrary.org/api/books');
  url.searchParams.set('bibkeys', bibkeys);
  url.searchParams.set('jscmd', 'data');
  url.searchParams.set('format', 'json');
  return url;
}

function google({ q, key }) {
  const url = new URL('https://www.googleapis.com/books/v1/volumes');
  url.searchParams.set('q', q);
  url.searchParams.set('maxResults', '5');
  url.searchParams.set('fields', GOOGLE_FIELDS);
  if (key) url.searchParams.set('key', key);
  return url;
}

const USER_AGENT = 'Kataloga-bridge (+https://github.com/giaflogit/kataloga)';

// Il proxy non tiene copia di niente: né Cloudflare (cache: 'no-store' in
// fetchFollowing) né il browser (Cache-Control: no-store). L'opzione 'no-store'
// funziona solo con una data di compatibilità del Worker dal 2024-11-11 in poi:
// la pagina principale dice se è disponibile.
function noStore() {
  try {
    new Request('https://example.com/', { cache: 'no-store' });
    return true;
  } catch {
    return false;
  }
}

// Cresce a ogni cambiamento del proxy: la pagina principale lo mostra, così si
// vede se su Cloudflare c'è il codice nuovo.
const VERSION = 6;

async function ask(target) {
  return fetchFollowing(
    target,
    {
      headers: { 'User-Agent': USER_AGENT, Accept: 'application/json' },
    },
    // Un catalogo può rinviare solo a sé stesso.
    (next) => next.hostname === target.hostname,
  );
}

export default {
  async fetch(request, env) {
    const origin = request.headers.get('Origin');
    const app = origin === null && APP.test(request.headers.get('User-Agent') || '');
    const allowed = app || origin === SITE || LOCAL.test(origin || '');
    const cors = {
      'Access-Control-Allow-Origin': origin && allowed ? origin : SITE,
      'Access-Control-Allow-Methods': 'GET, POST, OPTIONS',
      'Access-Control-Max-Age': '86400',
      Vary: 'Origin',
      // Il browser non deve mai interpretare una risposta come una pagina.
      'X-Content-Type-Options': 'nosniff',
    };
    const reply = (status, body = null) => new Response(body, { status, headers: cors });

    if (request.method === 'OPTIONS') return reply(204);
    if (request.method !== 'GET' && request.method !== 'POST') return reply(405);
    const url = new URL(request.url);
    const key = (env && env.GOOGLE_BOOKS_KEY) || '';

    // La pagina principale dice solo se il proxy funziona e se ha la chiave,
    // senza mostrarla: serve a controllarlo dopo averlo messo in funzione.
    if (request.method === 'GET' && url.pathname === '/' && url.search === '') {
      return reply(
        200,
        `Proxy di Katáloga attivo (versione ${VERSION}). Chiave Google Books: ${key ? 'presente' : 'assente'}. ` +
          `Copie delle risposte: ${noStore() ? 'nessuna' : 'NON escluse: aggiorna la data di compatibilità del Worker'}.`,
      );
    }
    if (!allowed) return reply(403, 'Questo proxy serve solo a Katáloga: https://giaflogit.github.io/kataloga/');

    // La ricerca: nel corpo della richiesta POST, come la manda l'app, o
    // nell'indirizzo di una richiesta GET. Mai in tutti e due.
    let params = url.searchParams;
    if (request.method === 'POST') {
      if (url.search !== '') return reply(400, 'Katáloga: richiesta non prevista');
      const body = await readLimited(request.body, BODY_MAX_BYTES);
      if (!body) return reply(413, 'Katáloga: richiesta troppo lunga');
      params = new URLSearchParams(new TextDecoder().decode(body));
    }

    // Le copertine, per l'app e per il sito.
    if (url.pathname === '/cover') {
      const target = [...params.keys()].length === 1 ? coverTarget(params.get('url')) : null;
      if (!target) return reply(400, 'Katáloga: richiesta non prevista');
      return cover(target, cors);
    }

    const route = ROUTES[url.pathname];
    const value = route ? params.get(route.param) : null;
    if (!value || !route.valid.test(value) || [...params.keys()].length !== 1) {
      return reply(400, 'Katáloga: richiesta non prevista');
    }

    let upstream;
    try {
      upstream = await ask(route.target(value, key));
      // Chiave sbagliata, revocata o con il limite del giorno esaurito: si
      // riprova senza chiave, sempre dal proxy.
      if (!upstream.ok && key && url.pathname === '/books/v1/volumes') {
        await upstream.body?.cancel();
        upstream = await ask(route.target(value, ''));
      }
    } catch {
      return reply(502, 'Katáloga: il catalogo non risponde');
    }
    // Un errore del catalogo arriva all'app solo come numero: il testo del
    // catalogo non si inoltra (potrebbe dire qualcosa sulla chiave o sul
    // progetto Google).
    if (!upstream.ok) {
      await upstream.body?.cancel();
      const status = upstream.status === 404 || upstream.status === 429 ? upstream.status : 502;
      return new Response('Katáloga: il catalogo non ha risposto', {
        status,
        headers: { ...cors, 'Cache-Control': 'no-store' },
      });
    }
    const headers = new Headers(cors);
    headers.set('Content-Type', 'application/json; charset=utf-8');
    headers.set('Cache-Control', 'no-store');
    return new Response(upstream.body, { status: 200, headers });
  },
};
