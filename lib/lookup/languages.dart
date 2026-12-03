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

/// Nomi delle lingue, nella lingua dell'app, dai codici usati dai cataloghi
/// online: due lettere (Google Books: "it"), tre lettere (Open Library e SBN:
/// "ita", "/languages/ita") o il nome per esteso ("ITALIANO", "Italian").
library;

import '../l10n/l10n.dart';

/// Nome italiano, nome inglese e codici di ogni lingua.
const _languages = [
  ('Italiano', 'Italian', ['it', 'ita']),
  ('Inglese', 'English', ['en', 'eng']),
  ('Francese', 'French', ['fr', 'fre', 'fra']),
  ('Tedesco', 'German', ['de', 'ger', 'deu']),
  ('Spagnolo', 'Spanish', ['es', 'spa']),
  ('Portoghese', 'Portuguese', ['pt', 'por']),
  ('Olandese', 'Dutch', ['nl', 'dut', 'nld']),
  ('Latino', 'Latin', ['la', 'lat']),
  ('Greco', 'Greek', ['el', 'gre', 'ell']),
  ('Greco antico', 'Ancient Greek', ['grc']),
  ('Russo', 'Russian', ['ru', 'rus']),
  ('Polacco', 'Polish', ['pl', 'pol']),
  ('Ceco', 'Czech', ['cs', 'cze', 'ces']),
  ('Ungherese', 'Hungarian', ['hu', 'hun']),
  ('Rumeno', 'Romanian', ['ro', 'rum', 'ron']),
  ('Svedese', 'Swedish', ['sv', 'swe']),
  ('Danese', 'Danish', ['da', 'dan']),
  ('Norvegese', 'Norwegian', ['no', 'nb', 'nn', 'nor', 'nob', 'nno']),
  ('Finlandese', 'Finnish', ['fi', 'fin']),
  ('Sloveno', 'Slovenian', ['sl', 'slv']),
  ('Croato', 'Croatian', ['hr', 'hrv']),
  ('Serbo', 'Serbian', ['sr', 'srp']),
  ('Turco', 'Turkish', ['tr', 'tur']),
  ('Ebraico', 'Hebrew', ['he', 'heb']),
  ('Arabo', 'Arabic', ['ar', 'ara']),
  ('Cinese', 'Chinese', ['zh', 'chi', 'zho']),
  ('Giapponese', 'Japanese', ['ja', 'jpn']),
  ('Coreano', 'Korean', ['ko', 'kor']),
  ('Catalano', 'Catalan', ['ca', 'cat']),
  ('Sardo', 'Sardinian', ['sc', 'srd']),
  ('Friulano', 'Friulian', ['fur']),
  ('Ladino', 'Ladin', ['lld']),
  ('Più lingue', 'Multiple languages', ['mul']),
];

/// Da ogni codice o nome (in minuscolo) alla coppia di nomi italiano e inglese.
final Map<String, (String, String)> _names = {
  for (final (it, en, codes) in _languages) ...{
    it.toLowerCase(): (it, en),
    en.toLowerCase(): (it, en),
    for (final c in codes) c: (it, en),
  },
};

String? _key(String? code) {
  if (code == null) return null;
  var key = code.trim().toLowerCase();
  if (key.contains('/')) key = key.split('/').where((s) => s.isNotEmpty).lastOrNull ?? '';
  if (key.isEmpty || key == 'und' || key == 'zxx') return null;
  return key;
}

/// Il nome della lingua indicata da [code] se è una di quelle conosciute,
/// altrimenti null.
String? knownLanguageName(String? code) {
  final names = _names[_key(code)];
  if (names == null) return null;
  return tr.isEnglish ? names.$2 : names.$1;
}

/// Il nome della lingua indicata da [code], o null se il codice è vuoto o
/// dice "lingua non indicata".
String? languageName(String? code) {
  final key = _key(code);
  if (key == null) return null;
  final known = knownLanguageName(key);
  if (known != null) return known;
  // Codici non in elenco: si lasciano come sono, ma leggibili.
  if (key.length <= 3) return key.toUpperCase();
  return key[0].toUpperCase() + key.substring(1);
}
