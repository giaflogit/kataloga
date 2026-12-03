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

// Ponte di Katáloga per il catalogo SBN (un Cloudflare Worker).
//
// I browser non lasciano al sito di Katáloga leggere opac.sbn.it, perché il
// catalogo non dà il permesso per le pagine di altri indirizzi (CORS). Questo
// piccolo servizio riceve dal sito le stesse richieste che l'app Android fa
// direttamente al catalogo, le inoltra a opac.sbn.it e restituisce la
// risposta con quel permesso.
//
// Inoltra solo la ricerca per ISBN e la scheda completa, non accetta altre
// pagine web oltre a Katáloga e non salva né registra niente.

const CATALOG = 'https://opac.sbn.it';

// Le pagine che possono usare il ponte: il sito e le prove sul computer.
const SITE = 'https://giaflogit.github.io';
const LOCAL = /^http:\/\/(localhost|127\.0\.0\.1)(:\d+)?$/;

// Gli unici indirizzi inoltrati, ciascuno con il suo unico parametro.
const ROUTES = {
  '/opacmobilegw/search.json': { param: 'isbn', valid: /^[0-9Xx-]{10,17}$/ },
  '/opacmobilegw/full.json': { param: 'bid', valid: /^[A-Za-z0-9\\._-]{5,40}$/ },
};

const USER_AGENT = 'Kataloga-sbn-bridge (+https://github.com/giaflogit/kataloga)';

export default {
  async fetch(request) {
    // Senza Origin la richiesta non viene da una pagina web (per esempio una
    // prova a mano): il permesso CORS non le serve, ma la si lascia passare.
    const origin = request.headers.get('Origin');
    const allowed = origin === null || origin === SITE || LOCAL.test(origin);
    const cors = {
      'Access-Control-Allow-Origin': origin && allowed ? origin : SITE,
      'Access-Control-Allow-Methods': 'GET, OPTIONS',
      'Access-Control-Max-Age': '86400',
      Vary: 'Origin',
    };
    const reply = (status, body = null) => new Response(body, { status, headers: cors });

    if (request.method === 'OPTIONS') return reply(204);
    if (request.method !== 'GET') return reply(405);
    if (!allowed) return reply(403, 'Questo ponte serve solo a Katáloga: https://giaflogit.github.io/kataloga/');

    const url = new URL(request.url);
    const route = ROUTES[url.pathname];
    const value = route ? url.searchParams.get(route.param) : null;
    if (!value || !route.valid.test(value) || [...url.searchParams.keys()].length !== 1) {
      return reply(400, 'Katáloga: richiesta non prevista');
    }

    const target = new URL(url.pathname, CATALOG);
    target.searchParams.set(route.param, value);
    let upstream;
    try {
      upstream = await fetch(target, {
        headers: { 'User-Agent': USER_AGENT, Accept: 'application/json' },
        // Lo stesso libro cercato più volte: dove Cloudflare lo permette, la
        // risposta si tiene per un giorno invece di chiederla di nuovo.
        cf: { cacheTtl: 86400, cacheEverything: true },
      });
    } catch {
      return reply(502, 'Katáloga: il catalogo SBN non risponde');
    }
    const headers = new Headers(cors);
    headers.set('Content-Type', upstream.headers.get('Content-Type') || 'application/json');
    headers.set('Cache-Control', 'public, max-age=3600');
    return new Response(upstream.body, { status: upstream.status, headers });
  },
};
