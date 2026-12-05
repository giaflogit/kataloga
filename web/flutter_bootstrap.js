// Copyright (C) 2026 Gianmarco Florio
// SPDX-License-Identifier: GPL-3.0-or-later
//
// This file is part of Katáloga. See LICENSE for the full GPL-3.0 text.
//
// Avvio del sito. È quello che Flutter scrive da sé, con una sola aggiunta:
// fontFallbackBaseUrl. Quando serve un carattere che i nostri font non hanno
// (un'emoji, un titolo in cinese...), Flutter di suo scarica un font Noto da
// fonts.gstatic.com, cioè da Google, che vedrebbe l'indirizzo IP di chi usa il
// sito. Così invece lo prende da fonts/ sul sito stesso: ce li mette
// tools/web-fonts/fetch_fallback_fonts.py durante la costruzione del sito.
//
// Site start-up: Flutter's default, plus fontFallbackBaseUrl, so fallback
// fonts come from the site itself (fonts/) and never from Google Fonts.

{{flutter_js}}
{{flutter_build_config}}

_flutter.loader.load({
  config: {
    fontFallbackBaseUrl: new URL('fonts/', document.baseURI).href,
  },
  serviceWorkerSettings: {
    serviceWorkerVersion: {{flutter_service_worker_version}},
  },
});
