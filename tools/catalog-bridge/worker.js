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

// Il ponte di Katáloga verso i cataloghi (un Cloudflare Worker). Serve a due
// cose:
//
// - Catalogo SBN dal sito. I browser non lasciano al sito di Katáloga leggere
//   opac.sbn.it, perché il catalogo non dà il permesso alle pagine di altri
//   indirizzi (CORS). Il ponte riceve dal sito le stesse richieste che l'app
//   Android fa direttamente al catalogo, le inoltra e restituisce la risposta
//   con quel permesso.
//
// - Copertine, dal sito. Per la stessa ragione il browser non lascia al sito
//   scaricare le immagini di Google Books: il ponte le scarica e le passa,
//   solo immagini e solo dagli indirizzi delle copertine di Google Books e
//   Open Library. L'app Android le scarica da sola.
//
// - Google Books, dall'app e dal sito, con la chiave di Katáloga. Senza chiave
//   Google Books divide un limite giornaliero con tutte le app del mondo che
//   non ne hanno una, e spesso risponde "troppe richieste". La chiave non sta
//   nel codice pubblico ma qui, come segreto del Worker chiamato
//   GOOGLE_BOOKS_KEY (Settings › Variables and Secrets). Senza il segreto il
//   ponte chiede a Google Books senza chiave.
//
// Inoltra solo la ricerca per ISBN (e la scheda completa SBN) e le copertine,
// risponde solo all'app e al sito di Katáloga e non salva né registra niente.

// Le pagine che possono usare il ponte: il sito e le prove sul computer.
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
};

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

async function cover(target, cors) {
  const fail = (status, text) => new Response(text, { status, headers: cors });
  let upstream;
  try {
    upstream = await fetch(target, {
      headers: { 'User-Agent': USER_AGENT, Accept: 'image/*' },
      cf: { cacheTtlByStatus: { '200-299': 86400, '300-599': 0 }, cacheEverything: true },
    });
  } catch {
    return fail(502, 'Katáloga: la copertina non arriva');
  }
  const type = upstream.headers.get('Content-Type') || '';
  if (!upstream.ok || !type.startsWith('image/')) {
    await upstream.body?.cancel();
    return fail(upstream.ok ? 415 : upstream.status, 'Katáloga: copertina non disponibile');
  }
  const bytes = await upstream.arrayBuffer();
  if (bytes.byteLength > COVER_MAX_BYTES) return fail(413, 'Katáloga: copertina troppo grande');
  const headers = new Headers(cors);
  headers.set('Content-Type', type);
  headers.set('Cache-Control', 'public, max-age=86400');
  return new Response(bytes, { status: 200, headers });
}

function sbn(path, query) {
  const url = new URL(path, 'https://opac.sbn.it');
  for (const [name, value] of Object.entries(query)) url.searchParams.set(name, value);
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

// Cresce a ogni cambiamento del ponte: la pagina principale lo mostra, così si
// vede se su Cloudflare c'è il codice nuovo.
const VERSION = 2;

async function ask(target) {
  return fetch(target, {
    headers: { 'User-Agent': USER_AGENT, Accept: 'application/json' },
    // Lo stesso libro cercato più volte: dove Cloudflare lo permette, una
    // risposta buona si tiene per un giorno invece di chiederla di nuovo.
    // Gli errori (per esempio "troppe richieste") non si tengono.
    cf: { cacheTtlByStatus: { '200-299': 86400, '300-599': 0 }, cacheEverything: true },
  });
}

export default {
  async fetch(request, env) {
    const origin = request.headers.get('Origin');
    const app = origin === null && APP.test(request.headers.get('User-Agent') || '');
    const allowed = app || origin === SITE || LOCAL.test(origin || '');
    const cors = {
      'Access-Control-Allow-Origin': origin && allowed ? origin : SITE,
      'Access-Control-Allow-Methods': 'GET, OPTIONS',
      'Access-Control-Max-Age': '86400',
      Vary: 'Origin',
    };
    const reply = (status, body = null) => new Response(body, { status, headers: cors });

    if (request.method === 'OPTIONS') return reply(204);
    if (request.method !== 'GET') return reply(405);
    const url = new URL(request.url);
    const key = (env && env.GOOGLE_BOOKS_KEY) || '';

    // La pagina principale dice solo se il ponte funziona e se ha la chiave,
    // senza mostrarla: serve a controllarlo dopo averlo messo in funzione.
    if (url.pathname === '/' && url.search === '') {
      return reply(200, `Ponte di Katáloga attivo (versione ${VERSION}). Chiave Google Books: ${key ? 'presente' : 'assente'}.`);
    }
    if (!allowed) return reply(403, 'Questo ponte serve solo a Katáloga: https://giaflogit.github.io/kataloga/');

    // Le copertine solo per il sito: l'app le scarica da sola.
    if (url.pathname === '/cover') {
      const target = [...url.searchParams.keys()].length === 1 ? coverTarget(url.searchParams.get('url')) : null;
      if (app || !target) return reply(400, 'Katáloga: richiesta non prevista');
      return cover(target, cors);
    }

    const route = ROUTES[url.pathname];
    const value = route ? url.searchParams.get(route.param) : null;
    if (!value || !route.valid.test(value) || [...url.searchParams.keys()].length !== 1) {
      return reply(400, 'Katáloga: richiesta non prevista');
    }

    let upstream;
    try {
      upstream = await ask(route.target(value, key));
      // Chiave sbagliata, revocata o con il limite del giorno esaurito: si
      // riprova senza, come farebbe l'app da sola.
      if (!upstream.ok && key && url.pathname === '/books/v1/volumes') {
        await upstream.body?.cancel();
        upstream = await ask(route.target(value, ''));
      }
    } catch {
      return reply(502, 'Katáloga: il catalogo non risponde');
    }
    const headers = new Headers(cors);
    headers.set('Content-Type', upstream.headers.get('Content-Type') || 'application/json');
    headers.set('Cache-Control', upstream.ok ? 'public, max-age=3600' : 'no-store');
    return new Response(upstream.body, { status: upstream.status, headers });
  },
};
