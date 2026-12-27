# Katáloga

[Italiano](#italiano) · [English](#english)

## Italiano

App libera e gratuita per catalogare i libri e le riviste di casa e sapere sempre **dove si trovano**:
stanza, mobile, ripiano e posizione sul ripiano.

Funziona su Android (smartphone, tablet, Chromebook e altri dispositivi) e sul web, in italiano e in inglese.
I dati restano sul dispositivo, con sincronizzazione facoltativa nel cloud personale dell'utente.
Importa i dati da altre app di catalogazione e da elenchi Excel o CSV, ed esporta il tuo in CSV.
Per mostrare i propri libri agli amici crea un'immagine della libreria, un mosaico di copertine o un catalogo in PDF.
Si può usare anche in famiglia: per ogni libro, di chi è e chi l'ha letto.

### Guida

Come si usa ogni funzione: [guida all'utilizzo](GUIDE.md#italiano), la stessa che si legge nell'app, nella sezione «Guida».

### Stato

Prima versione (1.1). L'app web è su <https://giaflogit.github.io/kataloga/>; per Android c'è per ora la versione di prova, nelle [release](https://github.com/giaflogit/kataloga/releases).

### Privacy

L'autore non conserva dati di chi usa l'app, a parte i messaggi che riceve, usati solo per rispondere. Se attivi la ricerca online (è spenta finché non dai il consenso), per compilare un libro dal codice ISBN l'app cerca in tre cataloghi pubblici (SBN, Google Books, Open Library) mettendo nella richiesta solo l'ISBN, sempre attraverso un piccolo proxy che non salva le richieste: i cataloghi non vedono l'indirizzo IP di chi cerca. I dettagli sono nell'[informativa privacy](PRIVACY.md#italiano).

### Nessuna garanzia

Katáloga è fornita «così com'è», senza alcuna garanzia. Nei limiti consentiti dalla legge, chi la sviluppa non risponde di errori, malfunzionamenti o perdite di dati: salva spesso un backup. Testo completo nelle [note legali](DISCLAIMER.md#italiano) e nell'app in ⋮ › Note legali.

### Licenza

Copyright © 2026 Gianmarco Florio. Software libero: puoi usarlo, studiarlo, modificarlo e redistribuirlo secondo la [GNU GPL v3 o successive](LICENSE). Il testo della licenza si legge anche nell'app, in ⋮ › Informazioni e versione, nell'elenco delle licenze alla voce «Katáloga». Ogni versione dell'app è costruita automaticamente da questo codice: il sito dal ramo `main`, l'APK di prova con il link al codice esatto nelle note della release, le versioni ufficiali (quando ci saranno) con un tag `v1.1.N`. Ogni file sorgente comincia con il copyright e l'avviso della licenza (`SPDX-License-Identifier: GPL-3.0-or-later`).

#### Componenti di terze parti

Il codice di Katáloga è scritto per questo progetto. Usa componenti liberi con licenze compatibili con la GPLv3:

- Flutter e i pacchetti Dart (BSD, MIT, Apache 2.0, MPL 2.0): l'elenco completo, con il testo di ogni licenza, è nell'app in ⋮ › Informazioni e versione, nell'elenco delle licenze.
- Caratteri Literata e Source Sans 3: SIL Open Font License 1.1 ([testo](assets/fonts/)).
- SQLite (`web/sqlite3.wasm`): pubblico dominio.
- Lettura dei codici a barre: [flutter_zxing](https://pub.dev/packages/flutter_zxing) (MIT) con [zxing-cpp](https://github.com/zxing-cpp/zxing-cpp) (Apache 2.0), anche nel browser. Nessun componente Google.
- Icone Material: Apache 2.0.

Il logo e l'icona (`assets/logo/marchio.svg`) sono disegnati per Katáloga.

## English

A free app for cataloguing the books and magazines you have at home and always knowing **where they are**:
room, piece of furniture, shelf and position on the shelf.

It runs on Android (smartphones, tablets, Chromebooks and other devices) and on the web, in English and Italian.
Your data stays on your device, with optional sync to your own personal cloud.
It imports data from other cataloguing apps and from Excel or CSV lists, and exports yours as CSV.
To show your books to friends, it makes a picture of the bookcase, a mosaic of covers or a PDF catalogue.
It also works for a household: for each book, whose it is and who has read it.

### Guide

How to use every feature: [user guide](GUIDE.md#english), the same one you can read in the app, in the “Guide” section.

### Status

First version (1.1). The web app is at <https://giaflogit.github.io/kataloga/>; for Android there is a test version for now, in the [releases](https://github.com/giaflogit/kataloga/releases).

### Privacy

The author keeps no data about the people who use the app, apart from the messages received, used only to answer. If you turn on the online search (it stays off until you give your consent), to fill in a book from its ISBN the app searches three public catalogues (SBN, Google Books, Open Library) putting only the ISBN in the request, always through a small proxy that does not store the requests: the catalogues do not see the IP address of the person searching. The details are in the [privacy notice](PRIVACY.md#english).

### No warranty

Katáloga is provided "as is", without any warranty. To the extent permitted by law, its developers are not liable for errors, malfunctions or data loss: back up your data often. Full text in the [legal notice](DISCLAIMER.md#english) and in the app under ⋮ › Legal notice.

### License

Copyright © 2026 Gianmarco Florio. Free software: you can use, study, change and redistribute it under the [GNU GPL v3 or later](LICENSE). The license text is also in the app, under ⋮ › About and version, in the list of licenses under "Katáloga". Every version of the app is built automatically from this code: the website from the `main` branch, the test APK with a link to its exact source code in the release notes, and official releases (when there are some) with a `v1.1.N` tag. Every source file starts with the copyright and license notice (`SPDX-License-Identifier: GPL-3.0-or-later`).

#### Third-party components

Katáloga's code is written for this project. It uses free components with licenses compatible with the GPLv3:

- Flutter and the Dart packages (BSD, MIT, Apache 2.0, MPL 2.0): the full list, with the text of each license, is in the app under ⋮ › About and version, in the list of licenses.
- Literata and Source Sans 3 fonts: SIL Open Font License 1.1 ([text](assets/fonts/)).
- SQLite (`web/sqlite3.wasm`): public domain.
- Barcode reading: [flutter_zxing](https://pub.dev/packages/flutter_zxing) (MIT) with [zxing-cpp](https://github.com/zxing-cpp/zxing-cpp) (Apache 2.0), in the browser too. No Google components.
- Material icons: Apache 2.0.

The logo and icon (`assets/logo/marchio.svg`) are designed for Katáloga.
