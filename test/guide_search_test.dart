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
import 'package:flutter_test/flutter_test.dart';
import 'package:kataloga/l10n/app_localizations.dart';
import 'package:kataloga/models/plain_text.dart';
import 'package:kataloga/ui/guide.dart';
import 'package:kataloga/ui/guide_search.dart';
import 'package:kataloga/ui/guide_words.dart';
import 'package:material_ui/material_ui.dart';

/// Domande come le scriverebbe chi usa l'app, con l'argomento (o gli
/// argomenti) che risponde; vuoto se nella Guida non c'è risposta.
const _questions = {
  'it': {
    'come aggiungo un libro': 'add',
    'codice a barre': 'add gun',
    'cancellare un libro': 'item bulk',
    'ho cambiato telefono': 'backup sync',
    'cellulare nuovo': 'backup sync',
    'copertina sbagliata': 'edit covers',
    'foto della copertina': 'edit covers',
    'prestare un libro a un amico': 'loans edit',
    'libro della biblioteca': 'status',
    'ho regalato dei libri': 'status',
    'mettere i libri in ordine alfabetico': 'view',
    'cambiare lingua': 'language',
    'inglese': 'language',
    'fumetti': 'magazines duplicate',
    'aggiungere una libreria': 'places',
    'cambiare colore alla libreria': 'bookcase',
    'colore del dorso': 'spines',
    'spostare un libro': 'move item',
    'quanti centimetri è alto il ripiano': 'places bookcase',
    'importare da bibliophilia': 'import',
    'handylib': 'handylib',
    'google drive': 'sync',
    'condividere la biblioteca con mia moglie': 'people',
    'chi vede i miei dati': 'info online',
    'dare un voto': 'item',
    'recensione': 'item',
    'tag': 'edit search bulk',
    'prezzo': 'edit',
    'quanto ho speso': 'edit stats',
    'serve internet': 'online',
    'ho perso i dati': 'backup',
    'installare su computer': 'devices',
    'sincronizare': 'sync',
    'bakup': 'backup',
    'copetina': 'covers edit',
    'scaffale': 'places bookcase',
    'libri già letti': 'item status search stats',
    'lista dei desideri': 'status',
    'scorciatoie da tastiera': 'devices',
    'contattare lo sviluppatore': 'info',
    'che versione ho': 'info',
    'collana in più volumi': 'duplicate',
    'selezionare tanti libri': 'bulk',
    'libreria ad angolo': 'places bookcase',
    'libro senza isbn': 'add covers',
    'annullare uno spostamento': 'move',
    'ricetta torta al cioccolato': '',
    'come tolgo la copertina': 'edit',
    'libro doppio': 'add',
    'la ricerca non compila i dati': 'online',
    'vendere un libro': 'status',
    'passare i libri dal sito all\'app': 'backup devices',
    'vedere solo i libri da leggere': 'search',
    'libri di mio figlio': 'people',
    'quando ho letto un libro': 'people item stats',
    'scatola in cantina': 'places',
    'rinominare una stanza': 'places',
    'vedere tutta la casa': 'places',
    'elenco con le copertine grandi': 'view',
    'riordinare i libri sullo scaffale': 'move',
    'numero di pagine e spessore': 'spines',
    'eliminare un mobile': 'places',
    'consenso ricerca online': 'online',
    'numero successivo della rivista': 'magazines duplicate',
    'copia di sicurezza': 'backup',
    'scollegare drive': 'sync',
    'segnalare un errore': 'info',
    'negozio dove ho comprato il libro': 'edit',
    'foto dal telefono': 'edit',
    'trascinare col mouse': 'move devices',
    'cognome nome autore': 'handylib',
    'etichette': 'edit bulk',
    'scheda sotto l\'elenco': 'view',
    'squadra di calcio': '',
    'come faccio a scegliere più libri insieme': 'bulk',
    'metto un libro nella lista desideri': 'status',
    'mi hanno restituito il libro': 'loans edit',
    'app per iphone': 'devices',
    'esportare in excel': 'export',
    'non ho la fotocamera': 'add',
    'cambiare la data di acquisto': 'edit bulk',
    'ho due copie dello stesso libro': 'add',
    'mio marito ha letto questo libro': 'people',
    'misurare il mobile': 'places',
    'muro verde': 'bookcase',
    'libri allineati a sinistra': 'bookcase',
    'dewey': 'handylib',
    'salvataggio su chiavetta usb': 'backup',
    'account google': 'sync',
    'modo scuro': '',
    'sinossi del libro': 'edit',
    'tabella': 'view',
    'il codice sorgente': 'info',
    'editoer': 'edit search view',
    'sposto libri in un\'altra stanza': 'move item',
    'cataloghi stranieri': 'online',
    'come faccio a sapere chi ha il mio libro': 'loans edit',
    'posso usare l\'app senza internet': 'online',
    'libri autografati': 'edit',
    'cambiare il numero di ripiani': 'places',
    'disegnare una scrivania': 'places',
    'comodino': 'places',
    'portariviste': 'places',
    'aggiungere un cassetto': 'places',
    'cambiare tipo di mobile': 'places',
    'baule in soffitta': 'places',
    'fare uno screenshot': '',
    'ho sbagliato a scrivere il titolo': 'edit item',
    'quanti libri ho': 'search status stats',
    'trasferire tutto sul chromebook': 'backup devices sync',
    'il codice a barre non si legge': 'add gun',
    'libri in inglese': 'language edit',
    'aggiungere un figlio come lettore': 'people',
    'scaffale troppo pieno': 'bookcase',
    'togliere una stella': 'item',
    'numeri di focus': 'magazines',
    'disegno della libreria brutto': 'bookcase',
    'chi riceve i miei messaggi': 'info',
    'ricerca per autore': 'search',
    'aggiornare la app': 'info',
    'pistola per codici a barre': 'gun',
    'lettore bluetooth': 'gun',
    'mensole': 'places',
    'da mensole a libreria': 'places',
    'cambiare le mensole in libreria': 'places',
    'libro in ritardo': 'loans search',
    'scadenza del prestito': 'loans',
    'goodreads': 'import',
    'librarything': 'import',
    'foglio excel': 'import export',
    'importare un csv': 'import handylib export',
    'stampare l\'elenco': 'export',
    'foto dello scaffale': 'photo',
    'intelligenza artificiale': 'photo',
    'chatgpt': 'photo',
    'mettere i libri in ordine con una foto': 'photo',
    'statistiche': 'stats',
    'condividere la biblioteca': 'share',
    'mandare i miei libri su whatsapp': 'share',
    'catalogo pdf': 'share',
    'mostrare i libri agli amici': 'share',
    'quanti libri ho letto quest\'anno': 'stats',
    'portariviste vuoto': 'places',
    'assistente ai': 'photo',
  },
  'en': {
    'add a book': 'add',
    'scan barcode': 'add',
    'delete a book': 'item bulk',
    'new phone': 'backup sync',
    'wrong cover': 'edit covers',
    'lend a book': 'loans edit',
    'library book': 'status',
    'i gave away some books': 'status',
    'sort alphabetically': 'view',
    'change language': 'language',
    'comics': 'magazines duplicate',
    'add a bookcase': 'places',
    'wall color': 'bookcase',
    'spine color': 'spines',
    'move a book': 'move item',
    'import from another app': 'import',
    'share with my wife': 'people',
    'privacy': 'info online',
    'rating': 'item',
    'price': 'edit',
    'i lost my data': 'backup',
    'install on computer': 'devices',
    'sincronization': 'sync',
    'bacup': 'backup',
    'keyboard shortcuts': 'devices',
    'contact': 'info',
    'corner bookcase': 'places bookcase',
    'book series': 'duplicate',
    'next issue of a magazine': 'magazines',
    'who read it': 'people',
    'pizza recipe': '',
    'remove cover': 'edit',
    'duplicate entries': 'duplicate add',
    'catalogue doesn\'t answer': 'online',
    'sold a book': 'status',
    'borrowed from a friend': 'status',
    'wishlist': 'status',
    'undo a move': 'move',
    'rename a room': 'places',
    'box in the attic': 'places',
    'whole house': 'places',
    'how thick is the book': 'spines',
    'offline': 'online',
    'transfer to another device': 'backup sync',
    'usb stick': 'backup',
    'merge two libraries': 'sync',
    'version number': 'info',
    'select many books': 'bulk',
    'labels': 'edit',
    'photo from my gallery': 'edit',
    'show as a table': 'view',
    'football team': '',
    'dark mode': '',
    'export to excel': 'export',
    'my husband has read this book': 'people',
    'returned book': 'loans edit',
    'two copies of the same book': 'add',
    'is there an iphone app': 'devices',
    'turn off online search': 'online',
    'green wall': 'bookcase',
    'how do i group books by category': 'edit',
    'remove several books at once': 'bulk',
    'goodreads': 'import',
    'unread books': 'search',
    'where is my book': 'item',
    'attach a photo': 'edit',
    'serial number of a magazine': 'magazines',
    'how many shelves can i add': 'places',
    'does it work without internet': 'online',
    'who borrowed my book': 'edit',
    'signed copies': 'edit',
    'barcode does not scan': 'add',
    'change number of columns': 'places',
    'draw a desk': 'places',
    'nightstand': 'places',
    'magazine rack': 'places',
    'add a drawer': 'places',
    'remove a star': 'item',
    'search by author': 'search',
    'magazine subscription': 'magazines',
    'barcode gun': 'gun',
    'bluetooth scanner': 'gun',
    'wall shelves to bookcase': 'places',
    'overdue book': 'loans search',
    'librarything': 'import',
    'excel sheet': 'import export',
    'print the list': 'export',
    'photo of the shelf': 'photo',
    'artificial intelligence': 'photo',
    'chatgpt': 'photo',
    'statistics': 'stats',
    'share my library': 'share',
    'pdf catalogue': 'share',
    'send my books to friends': 'share',
    'how many books did i read this year': 'stats',
    'empty magazine rack': 'places',
  },
};

void main() {
  Future<(List<GuideSection>, GuideSearch)> load(String language) async {
    final sections = guideSections(await AppLocalizations.delegate.load(Locale(language)));
    return (
      sections,
      GuideSearch([for (final s in sections) (title: s.title, body: s.body)], guideWords(language)),
    );
  }

  for (final MapEntry(key: language, value: questions) in _questions.entries) {
    test('la ricerca nella Guida risponde alle domande ($language)', () async {
      final (sections, search) = await load(language);
      final notFirst = <String>[];
      questions.forEach((question, topics) {
        final found = [for (final h in search.find(question)) sections[h.section].id];
        if (topics.isEmpty) {
          expect(found, isEmpty, reason: question);
          return;
        }
        expect(found.take(3).any(topics.split(' ').contains), isTrue, reason: '$question: $found');
        if (!topics.split(' ').contains(found.first)) notFirst.add(question);
      });
      // Il paragrafo giusto è quasi sempre il primo.
      expect(notFirst.length, lessThanOrEqualTo(questions.length ~/ 20), reason: '$notFirst');
    });

    test('ogni suggerimento della ricerca indica un paragrafo che c\'è ($language)', () async {
      final (sections, _) = await load(language);
      final texts = [for (final s in sections) ...guidePassages(s.body).map((p) => p.text)];
      for (final h in guideWords(language).hints) {
        expect(texts.where((t) => t.contains(h.at)), hasLength(1), reason: h.at);
      }
    });
  }

  test('la ricerca riconosce accenti, parole a metà ed errori di battitura', () async {
    final (sections, search) = await load('it');
    String first(String q) => sections[search.find(q).first.section].id;
    expect(foldLetters('Perché È più'), 'perche e piu');
    expect(first('sincr'), 'sync');
    expect(first('sincronizare'), 'sync');
    expect(first('BAKUP'), 'backup');
    expect(editDistance('copetina', 'copertina', 2), 1);
    expect(editDistance('rivsita', 'rivista', 1), 1);
    expect(editDistance('torta', 'libro', 1), greaterThan(1));
    // Senza una parola da cercare restano gli argomenti.
    expect(search.canSearch('come si fa'), isFalse);
    expect(search.canSearch('  '), isFalse);
    expect(search.find('?!'), isEmpty);
  });

  test('le parole trovate si evidenziano al posto giusto', () async {
    final (sections, search) = await load('it');
    final hit = search.find('come sposto un libro').first;
    final text = guidePassages(sections[hit.section].body)[hit.passage].text;
    final words = [for (final m in search.marks(hit, text)) text.substring(m.start, m.end)];
    expect(words, contains('spostarli'));
    // «libro» è dappertutto: evidenziarlo confonderebbe.
    expect(words, isNot(contains('libro')));
  });
}
