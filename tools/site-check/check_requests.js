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

// Controllo prima di pubblicare il sito: aprendo il sito, il browser deve
// contattare solo il sito stesso (che su GitHub Pages vuol dire solo GitHub).
// L'informativa lo promette («Aprendo il sito, il browser contatta solo
// GitHub»): se un aggiornamento di Flutter o di un plugin facesse chiedere
// qualcosa ad altri (per esempio caratteri a Google Fonts), questo controllo
// si ferma con un errore e il sito non viene pubblicato.
//
// Uso: node tools/site-check/check_requests.js build/web
// Il sito viene servito in locale sotto l'indirizzo di base scritto nel suo
// index.html (su GitHub Pages /kataloga/); si apre in un browser senza
// interfaccia e si annotano tutte le richieste.
// Se c'è la variabile CHROME, si usa quel browser (su GitHub: Chrome già
// installato); altrimenti quello di Playwright.

const http = require('http');
const fs = require('fs');
const path = require('path');

let playwright;
try {
  playwright = require('playwright-core');
} catch {
  playwright = require('playwright');
}

const root = path.resolve(process.argv[2] || 'build/web');
const indexHtml = path.join(root, 'index.html');
const base = fs.existsSync(indexHtml)
  ? (fs.readFileSync(indexHtml, 'utf8').match(/<base\s+href="([^"]*)"/) || [null, '/'])[1]
  : '/';
const waitMs = Number(process.env.WAIT_MS || 15000);

const types = {
  '.html': 'text/html; charset=utf-8',
  '.js': 'text/javascript; charset=utf-8',
  '.mjs': 'text/javascript; charset=utf-8',
  '.json': 'application/json',
  '.wasm': 'application/wasm',
  '.png': 'image/png',
  '.ico': 'image/x-icon',
  '.svg': 'image/svg+xml',
  '.ttf': 'font/ttf',
  '.otf': 'font/otf',
  '.woff': 'font/woff',
  '.woff2': 'font/woff2',
  '.txt': 'text/plain; charset=utf-8',
};

function serve(req, res) {
  const url = new URL(req.url, 'http://localhost');
  if (!url.pathname.startsWith(base) || base === '') {
    res.writeHead(302, { Location: base });
    return res.end();
  }
  let file = path.join(root, decodeURIComponent(url.pathname.slice(base.length)));
  if (!file.startsWith(root)) {
    res.writeHead(403);
    return res.end();
  }
  if (fs.existsSync(file) && fs.statSync(file).isDirectory()) file = path.join(file, 'index.html');
  if (!fs.existsSync(file)) {
    res.writeHead(404);
    return res.end();
  }
  res.writeHead(200, { 'Content-Type': types[path.extname(file)] || 'application/octet-stream' });
  fs.createReadStream(file).pipe(res);
}

async function main() {
  if (!fs.existsSync(indexHtml) || !base.startsWith('/')) {
    throw new Error(`Non trovo il sito costruito in ${root}`);
  }
  const server = http.createServer(serve);
  await new Promise((done) => server.listen(0, '127.0.0.1', done));
  const origin = `http://127.0.0.1:${server.address().port}`;

  const browser = await playwright.chromium.launch(
    process.env.CHROME ? { executablePath: process.env.CHROME } : {},
  );
  const context = await browser.newContext({ locale: 'it-IT', serviceWorkers: 'allow' });
  const seen = [];
  context.on('request', (request) => seen.push(request.url()));
  const page = await context.newPage();
  const errors = [];
  page.on('pageerror', (error) => errors.push(error.message));

  await page.goto(origin + base, { waitUntil: 'load' });
  // Si aspetta che l'app sia disegnata, poi ancora un po': caratteri, immagini
  // e script arrivano anche dopo il primo disegno.
  await page.waitForSelector('flutter-view, flt-glass-pane', { state: 'attached', timeout: 60000 });
  await page.waitForTimeout(waitMs);
  await browser.close();
  server.close();

  const outside = [
    ...new Set(
      seen.filter((url) => /^https?:/.test(url) && new URL(url).origin !== origin).map((url) => new URL(url).origin),
    ),
  ];
  const local = seen.filter((url) => url.startsWith(origin)).length;
  console.log(`Richieste del sito: ${seen.length} (dal sito stesso: ${local}).`);
  if (errors.length) console.log(`Errori nella pagina: ${errors.join(' | ')}`);
  if (local === 0) throw new Error('Il sito non si è aperto: nessuna richiesta registrata.');
  if (outside.length) {
    console.log('::error::Aprendo il sito, il browser contatta anche: ' + outside.join(', '));
    console.log("L'informativa dice che contatta solo GitHub: correggi prima di pubblicare.");
    process.exit(1);
  }
  console.log('OK: aprendo il sito, il browser contatta solo il sito stesso (su GitHub Pages: solo GitHub).');
}

main().catch((error) => {
  console.log('::error::' + error.message);
  process.exit(1);
});
