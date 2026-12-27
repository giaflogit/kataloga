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

import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:xml/xml.dart' show XmlException;
import 'package:xml/xml_events.dart';

import '../l10n/l10n.dart';
import 'handylib_importer.dart';
import 'old_app_importer.dart';

/// Una tabella: righe di celle, tutte di testo.
typedef TableRows = List<List<String>>;

/// Le estensioni dei file con una tabella che Katáloga sa aprire.
const tableExtensions = ['csv', 'tsv', 'txt', 'xlsx'];

/// Le tabelle contenute in un file: una sola per un CSV, una per ogni foglio
/// di un file Excel (.xlsx), nell'ordine dei fogli.
List<TableRows> readTables(Uint8List bytes) {
  bool starts(List<int> magic) =>
      bytes.length >= magic.length && [for (var i = 0; i < magic.length; i++) i].every((i) => bytes[i] == magic[i]);
  if (starts([0x50, 0x4B, 0x03, 0x04])) return _readXlsx(bytes);
  // I vecchi file .xls, e quelli Excel protetti da una password.
  if (starts([0xD0, 0xCF, 0x11, 0xE0])) throw ImportException(tr.importOldExcel);
  return [parseCsv(_decodeText(bytes))];
}

/// Come [decodeCsvBytes], ma legge anche l'UTF-16 (LibraryThing) e salta la
/// riga «sep=;» che alcuni programmi mettono in cima per Excel.
String _decodeText(Uint8List bytes) {
  final little = bytes.length >= 2 && bytes[0] == 0xFF && bytes[1] == 0xFE;
  final big = bytes.length >= 2 && bytes[0] == 0xFE && bytes[1] == 0xFF;
  final String text;
  if (little || big) {
    text = String.fromCharCodes([
      for (var i = 2; i + 1 < bytes.length; i += 2) little ? bytes[i] | bytes[i + 1] << 8 : bytes[i] << 8 | bytes[i + 1],
    ]);
  } else {
    text = decodeCsvBytes(bytes);
  }
  return text.replaceFirst(RegExp(r'^sep=.\r?\n', caseSensitive: false), '');
}

/// Una tabella incollata come testo, per esempio dalla risposta di un
/// assistente AI: toglie quello che c'è prima e dopo (il blocco «```», le
/// frasi di accompagnamento) e legge anche le tabelle con le barre «|».
TableRows parsePastedTable(String text) {
  var body = text.replaceAll('\r\n', '\n').replaceAll('\r', '\n').replaceFirst('\uFEFF', '').trim();
  final fence = RegExp(r'```[^\n]*\n(.*?)(?:\n```|$)', dotAll: true).firstMatch(body);
  if (fence != null) body = fence.group(1)!;
  final lines = body.split('\n');
  bool bars(String l) => l.trim().startsWith('|');
  if (lines.where(bars).length > 1) {
    return [
      for (final l in lines.where(bars))
        // La riga «|---|---|» separa solo l'intestazione.
        if (!RegExp(r'^[\s|:\-]+$').hasMatch(l))
          [
            for (final c in l.trim().replaceFirst(RegExp(r'^\|'), '').replaceFirst(RegExp(r'\|$'), '').split('|'))
              c.trim(),
          ],
    ];
  }
  // La prima riga con almeno due separatori è l'intestazione.
  final start = lines.indexWhere((l) => RegExp(r'[,;\t]').allMatches(l).length >= 2);
  return parseCsv(start <= 0 ? body : lines.skip(start).join('\n'));
}

// ----------------------------------------------------------------- Excel

List<TableRows> _readXlsx(Uint8List bytes) {
  final Archive archive;
  try {
    archive = ZipDecoder().decodeBytes(bytes);
  } catch (_) {
    throw ImportException(tr.importExcelDamaged);
  }
  String? part(String path) {
    final wanted = path.toLowerCase();
    for (final f in archive.files) {
      if (f.isFile && f.name.replaceAll('\\', '/').toLowerCase() == wanted) {
        return utf8.decode(f.content, allowMalformed: true);
      }
    }
    return null;
  }

  final workbook = part('xl/workbook.xml');
  if (workbook == null) throw ImportException(tr.importUnknownFile);
  try {
    final targets = <String, String>{
      for (final e in _starts(part('xl/_rels/workbook.xml.rels') ?? '', 'Relationship'))
        _attribute(e, 'Id') ?? '': _attribute(e, 'Target') ?? '',
    };
    final shared = _sharedStrings(part('xl/sharedStrings.xml'));
    final dates = _dateStyles(part('xl/styles.xml'));
    final from1904 = _starts(workbook, 'workbookPr').any((e) => const ['1', 'true'].contains(_attribute(e, 'date1904')));
    final sheets = <TableRows>[];
    for (final sheet in _starts(workbook, 'sheet')) {
      final target = targets[_attribute(sheet, 'id') ?? ''];
      if (target == null) continue;
      final xml = part(target.startsWith('/') ? target.substring(1) : 'xl/$target');
      if (xml != null) sheets.add(_sheetRows(xml, shared, dates, from1904: from1904));
    }
    return sheets;
  } on XmlException {
    throw ImportException(tr.importExcelDamaged);
  }
}

Iterable<XmlStartElementEvent> _starts(String xml, String name) =>
    parseEvents(xml).whereType<XmlStartElementEvent>().where((e) => e.localName == name);

String? _attribute(XmlStartElementEvent e, String name) =>
    e.attributes.where((a) => a.localName == name).firstOrNull?.value;

String _textOf(XmlEvent e) => switch (e) {
  XmlTextEvent() => e.value,
  XmlCDATAEvent() => e.value,
  _ => '',
};

/// I testi in comune ai fogli, salvati una volta sola. Le parti in `rPh` sono
/// solo indicazioni di pronuncia.
List<String> _sharedStrings(String? xml) {
  if (xml == null) return const [];
  final strings = <String>[];
  var buffer = StringBuffer();
  var inText = false, phonetic = false;
  for (final e in parseEvents(xml)) {
    if (e is XmlStartElementEvent) {
      if (e.localName == 'si') {
        buffer = StringBuffer();
        if (e.isSelfClosing) strings.add('');
      }
      if (e.localName == 'rPh') phonetic = !e.isSelfClosing;
      if (e.localName == 't') inText = !e.isSelfClosing && !phonetic;
    } else if (e is XmlEndElementEvent) {
      if (e.localName == 't') inText = false;
      if (e.localName == 'rPh') phonetic = false;
      if (e.localName == 'si') strings.add(buffer.toString());
    } else if (inText) {
      buffer.write(_textOf(e));
    }
  }
  return strings;
}

/// Per ogni stile di cella, se mostra una data: Excel salva le date come
/// numeri di giorni, e solo lo stile dice che sono date.
List<bool> _dateStyles(String? xml) {
  if (xml == null) return const [];
  final custom = <int, bool>{
    for (final e in _starts(xml, 'numFmt'))
      int.tryParse(_attribute(e, 'numFmtId') ?? '') ?? -1: RegExp(
        r'[ymdhYMDH]',
      ).hasMatch((_attribute(e, 'formatCode') ?? '').replaceAll(RegExp(r'"[^"]*"|\[[^\]]*\]|\\.'), '')),
  };
  final styles = <bool>[];
  var inCells = false;
  for (final e in parseEvents(xml)) {
    if (e is XmlStartElementEvent && e.localName == 'cellXfs') inCells = true;
    if (e is XmlEndElementEvent && e.localName == 'cellXfs') inCells = false;
    if (inCells && e is XmlStartElementEvent && e.localName == 'xf') {
      final id = int.tryParse(_attribute(e, 'numFmtId') ?? '') ?? 0;
      styles.add(custom[id] ?? (id >= 14 && id <= 22 || id >= 27 && id <= 36 || id >= 45 && id <= 47));
    }
  }
  return styles;
}

TableRows _sheetRows(String xml, List<String> shared, List<bool> dates, {required bool from1904}) {
  final rows = <List<String>>[];
  var row = <String>[];
  var column = 0;
  String? type;
  var style = 0;
  var value = StringBuffer();
  var inValue = false;

  void endCell() {
    final raw = value.toString();
    final text = switch (type) {
      's' => switch (int.tryParse(raw)) {
        final i? when i >= 0 && i < shared.length => shared[i],
        _ => '',
      },
      'inlineStr' || 'str' || 'd' => raw,
      'b' => raw == '1' ? 'TRUE' : 'FALSE',
      'e' => '',
      _ => _number(raw, isDate: style < dates.length && dates[style], from1904: from1904),
    };
    if (text.isEmpty) return;
    while (row.length <= column) {
      row.add('');
    }
    row[column] = text;
  }

  for (final e in parseEvents(xml)) {
    if (e is XmlStartElementEvent) {
      switch (e.localName) {
        case 'row':
          row = [];
          column = -1;
        case 'c':
          column = _columnOf(_attribute(e, 'r')) ?? column + 1;
          type = _attribute(e, 't');
          style = int.tryParse(_attribute(e, 's') ?? '') ?? 0;
          value = StringBuffer();
        case 'v' || 't':
          inValue = !e.isSelfClosing;
      }
    } else if (e is XmlEndElementEvent) {
      switch (e.localName) {
        case 'v' || 't':
          inValue = false;
        case 'c':
          endCell();
        case 'row':
          if (row.any((c) => c.trim().isNotEmpty)) rows.add(row);
      }
    } else if (inValue) {
      value.write(_textOf(e));
    }
  }
  return rows;
}

/// La colonna (da 0) di una cella «C12».
int? _columnOf(String? reference) {
  final letters = RegExp(r'^[A-Z]+').firstMatch(reference ?? '')?.group(0);
  if (letters == null || letters.length > 3) return null;
  return letters.codeUnits.fold(0, (n, c) => n * 26 + c - 64) - 1;
}

/// Un numero di Excel come testo: una data come «2024-05-02», un numero
/// intero senza decimali né esponente (un ISBN può essere «9.78880E+12»).
String _number(String raw, {required bool isDate, required bool from1904}) {
  final n = double.tryParse(raw);
  if (n == null) return raw;
  if (isDate && n >= 1 && n < 2958466) {
    final day = DateTime.utc(from1904 ? 1904 : 1899, from1904 ? 1 : 12, from1904 ? 1 : 30).add(Duration(days: n.floor()));
    return day.toIso8601String().substring(0, 10);
  }
  if (n == n.roundToDouble() && n.abs() < 1e15) return n.toStringAsFixed(0);
  return raw;
}
