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
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart' show Color, FontWeight, Offset, StringCharacters, TextDirection, TextPainter, TextSpan, TextStyle, Canvas;
import 'package:image/image.dart' as img;
import 'package:pdf/pdf.dart';

/// Un volume nel catalogo da stampare.
class CatalogEntry {
  const CatalogEntry({
    required this.title,
    this.authors = '',
    this.details = '',
    this.stars = 0,
    this.more = const [],
    this.notes = '',
    required this.color,
    required this.ink,
  });

  final String title, authors;

  /// Editore e anno.
  final String details;

  /// Il voto, da 1 a 5; 0: non si mostra.
  final int stars;

  /// Le righe in più scelte dall'utente (posizione, prestito, prezzo).
  final List<String> more;
  final String notes;

  /// Il colore del dorso, per i volumi senza copertina, e quello di chi ci scrive sopra.
  final Color color, ink;
}

/// I caratteri del catalogo: quelli dell'app, così non si scarica niente.
typedef CatalogFonts = ({ByteData title, ByteData text});

const _page = PdfPageFormat.a4;
const _margin = 42.0, _gutter = 22.0, _coverWidth = 66.0, _coverHeight = 99.0;
const _ink = PdfColor.fromInt(0xFF2B2118),
    _soft = PdfColor.fromInt(0xFF5A4A3A),
    _green = PdfColor.fromInt(0xFF2F5D50),
    _line = PdfColor.fromInt(0xFFD9C9B0),
    _gold = PdfColor.fromInt(0xFFB8893A);

/// Quanto è alta una riga di volumi, se in una pagina ce ne sono [rows].
double _rowHeight(int rows) => (_page.height - _margin - 52) / rows;

/// Lo spazio vuoto tra una riga di volumi e l'altra.
const _rowGap = 18.0;

/// Quante righe di volumi stanno in una pagina: meno, se accanto alle copertine
/// c'è più da scrivere. I pochi volumi con testi molto lunghi non contano: le
/// loro note si accorciano, invece di lasciare tutto il catalogo mezzo vuoto.
int catalogRowsPerPage(Iterable<CatalogEntry> entries) {
  // Le righe a occhio, dal numero di lettere che ci stanno in larghezza.
  int lines(String s, int letters, int most) => math.min(most, (s.length / letters).ceil());
  final heights = [
    for (final e in entries)
      lines(e.title, 26, 3) * 15.0 +
          lines(e.authors, 34, 2) * 14 +
          lines(e.details, 38, 2) * 13 +
          (e.stars > 0 ? 14 : 0) +
          e.more.fold(e.more.isEmpty ? 0 : 3, (sum, m) => sum + lines(m, 38, 2) * 12) +
          (e.notes.isEmpty ? 0 : 3 + lines(e.notes, 40, 4) * 11),
  ]..sort();
  if (heights.isEmpty) return 6;
  final need = heights[((heights.length - 1) * 0.9).floor()];
  return [6, 5].firstWhere((rows) => need <= _rowHeight(rows) - _rowGap, orElse: () => 4);
}

/// Crea il catalogo in PDF: in prima pagina [front] (un'immagine A4, in JPEG),
/// poi i volumi su due colonne. [cover] dà la copertina del volume n, in JPEG.
///
/// Dà null se [cancelled] diventa vero. Nel file, oltre a quello che si vede,
/// ci sono solo il titolo, «Katáloga» e la data di creazione.
Future<Uint8List?> buildCatalogPdf({
  required String title,
  required Uint8List front,
  required List<CatalogEntry> entries,
  required Future<Uint8List?> Function(int n) cover,
  required CatalogFonts fonts,
  void Function(int done)? onProgress,
  bool Function()? cancelled,
}) async {
  final document = PdfDocument();
  PdfInfo(document, title: title, creator: 'Katáloga');
  final writer = _Writer(document, PdfTtfFont(document, fonts.title), PdfTtfFont(document, fonts.text));

  final first = PdfPage(document, pageFormat: _page).getGraphics();
  first.drawImage(PdfImage.jpeg(document, image: front), 0, 0, _page.width, _page.height);

  final rows = catalogRowsPerPage(entries), perPage = rows * 2;
  final pages = (entries.length / perPage).ceil();
  final height = _rowHeight(rows), width = (_page.width - 2 * _margin - _gutter) / 2;
  for (var n = 0; n < entries.length; n++) {
    if (n % perPage == 0) {
      writer.canvas = PdfPage(document, pageFormat: _page).getGraphics();
      await writer.footer(title, '${n ~/ perPage + 1} / $pages');
    }
    final slot = n % perPage;
    // Si legge a righe, da sinistra a destra.
    final left = _margin + (slot % 2) * (width + _gutter);
    final top = _page.height - _margin - (slot ~/ 2) * height;
    if (slot >= 2) writer.rule(left, top + 9, width);
    await writer.entry(entries[n], await cover(n), left, top, width, height - _rowGap);
    onProgress?.call(n + 1);
    // Lascia respirare lo schermo e il pulsante «Annulla».
    if (n % 4 == 3) await Future<void>.delayed(Duration.zero);
    if (cancelled?.call() ?? false) return null;
  }
  return document.save();
}

/// Scrive sulle pagine, dall'alto verso il basso.
class _Writer {
  _Writer(this.document, this.serif, this.sans);

  final PdfDocument document;
  final PdfTtfFont serif, sans;
  late PdfGraphics canvas;

  void rule(double x, double y, double width) => canvas
    ..setStrokeColor(_line)
    ..setLineWidth(0.5)
    ..drawLine(x, y, x + width, y)
    ..strokePath();

  Future<void> footer(String title, String page) async {
    const y = 26.0;
    final right = _page.width - _margin;
    final number = _width(sans, 8.5, page);
    _write(sans, 8.5, page, _soft, right - number, y);
    const first = 'Katá', second = 'loga', size = 10.0;
    final x = (_page.width - _width(sans, size, '$first$second')) / 2;
    _write(sans, size, first, _green, x, y);
    _write(sans, size, second, _gold, x + _width(sans, size, first), y);
    await lines(sans, 8.5, title, _soft, _margin, y + 8.5, x - _margin - 16, 1);
  }

  Future<void> entry(CatalogEntry e, Uint8List? cover, double x, double top, double width, double height) async {
    if (cover != null) {
      final image = PdfImage.jpeg(document, image: cover);
      final scale = math.min(_coverWidth / image.width, _coverHeight / image.height);
      final w = image.width * scale, h = image.height * scale;
      canvas.drawImage(image, x + (_coverWidth - w) / 2, top - h, w, h);
    } else {
      await _drawnCover(e, x, top);
    }
    final left = x + _coverWidth + 12, room = width - _coverWidth - 12;
    final bottom = top - height;
    var y = top;
    // Quante righe di un testo ci stanno ancora.
    int fit(double size, int most) => math.min(most, ((y - bottom) / (size * _leading)).floor());
    Future<void> add(PdfTtfFont font, double size, String text, PdfColor color, int most, {double before = 0}) async {
      if (text.isEmpty) return;
      y -= before;
      final count = fit(size, most);
      if (count > 0) y = await lines(font, size, text, color, left, y, room, count, bold: font == serif);
    }

    await add(serif, 12, e.title, _ink, 3);
    await add(sans, 10, e.authors, _ink, 2, before: 1.5);
    await add(sans, 9, e.details, _soft, 2, before: 1.5);
    if (e.stars > 0 && y - 14 > bottom) {
      _stars(e.stars, left, y - 11);
      y -= 14;
    }
    for (final (n, line) in e.more.indexed) {
      await add(sans, 9, line, _green, 2, before: n == 0 ? 3 : 0.5);
    }
    await add(sans, 8.5, e.notes, _soft, 4, before: 3);
  }

  Future<void> _drawnCover(CatalogEntry e, double x, double top) async {
    canvas
      ..setFillColor(PdfColor.fromInt(e.color.toARGB32()))
      ..drawRRect(x, top - _coverHeight, _coverWidth, _coverHeight, 2, 2)
      ..fillPath();
    await lines(
      serif,
      7.5,
      e.title,
      PdfColor.fromInt(e.ink.toARGB32()),
      x + 7,
      top - 8,
      _coverWidth - 13,
      6,
      bold: true,
    );
  }

  void _stars(int count, double x, double y) {
    const r = 4.4;
    for (var n = 0; n < 5; n++) {
      final cx = x + r + n * 11, cy = y + r;
      for (var p = 0; p < 10; p++) {
        final angle = math.pi / 2 + p * math.pi / 5, far = p.isEven ? r : r * 0.42;
        final px = cx + math.cos(angle) * far, py = cy + math.sin(angle) * far;
        p == 0 ? canvas.moveTo(px, py) : canvas.lineTo(px, py);
      }
      canvas
        ..closePath()
        ..setFillColor(n < count ? _gold : _line)
        ..fillPath();
    }
  }

  static const _leading = 1.24;

  /// Nel PDF i caratteri hanno solo il peso più leggero, SourceSans3 sottilissimo:
  /// un filo di contorno li ingrossa, e quello senza grazie respira un po' di più.
  double _stroke(PdfTtfFont font) => font == serif ? 0.022 : 0.032;
  double _space(PdfTtfFont font) => font == serif ? 0 : 0.014;

  double _width(PdfTtfFont font, double size, String text) =>
      (font.stringMetrics(text).advanceWidth + _space(font) * text.runes.length) * size;

  void _write(PdfTtfFont font, double size, String text, PdfColor color, double x, double y) => canvas
    ..saveContext()
    ..setFillColor(color)
    ..setStrokeColor(color)
    ..setLineWidth(size * _stroke(font))
    ..drawString(
      font,
      size,
      text,
      x,
      y,
      charSpace: _space(font) * size,
      mode: PdfTextRenderingMode.fillAndStroke,
    )
    ..restoreContext();

  /// Scrive [text] in al massimo [most] righe larghe [width], da [top] in giù,
  /// e dà l'altezza a cui è arrivato. Le scritture che i caratteri dell'app non
  /// hanno (cinese, arabo…) si disegnano con quelli del dispositivo.
  Future<double> lines(
    PdfTtfFont font,
    double size,
    String text,
    PdfColor color,
    double x,
    double top,
    double width,
    int most, {
    bool bold = false,
  }) async {
    final clean = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (clean.isEmpty) return top;
    if (!clean.runes.every(font.isRuneSupported)) {
      return _picture(clean, size, color, x, top, width, most, serif: font == serif, bold: bold);
    }
    var y = top;
    for (final line in wrapText(clean, most, width, (s) => _width(font, size, s))) {
      _write(font, size, line, color, x, y - size * 0.95);
      y -= size * _leading;
    }
    return y;
  }

  Future<double> _picture(
    String text,
    double size,
    PdfColor color,
    double x,
    double top,
    double width,
    int most, {
    required bool serif,
    required bool bold,
  }) async {
    const zoom = 4.0;
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: serif ? 'Literata' : 'SourceSans3',
          fontSize: size * zoom,
          fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
          color: Color(color.toInt()),
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: most,
      ellipsis: '…',
    )..layout(maxWidth: width * zoom);
    final w = painter.width.ceil(), h = painter.height.ceil();
    final recorder = ui.PictureRecorder();
    painter.paint(Canvas(recorder), Offset.zero);
    painter.dispose();
    final picture = recorder.endRecording();
    final image = await picture.toImage(w, h);
    picture.dispose();
    final pixels = await image.toByteData(format: ui.ImageByteFormat.rawStraightRgba);
    image.dispose();
    if (pixels == null) return top;
    canvas.drawImage(
      PdfImage(document, image: pixels.buffer.asUint8List(), width: w, height: h),
      x,
      top - h / zoom,
      w / zoom,
      h / zoom,
    );
    return top - h / zoom;
  }
}

/// Divide [text] in al massimo [most] righe non più larghe di [width]; quello
/// che non ci sta si taglia con «…».
List<String> wrapText(String text, int most, double width, double Function(String) measure) {
  final result = <String>[];
  var rest = text;
  while (rest.isNotEmpty && result.length < most) {
    if (measure(rest) <= width) return [...result, rest];
    final last = result.length == most - 1;
    // Fin dove si arriva in questa riga, lettera per lettera (senza spezzare
    // quelle fatte di più segni).
    final letters = rest.characters.toList();
    var low = 1, high = letters.length;
    while (low < high) {
      final middle = (low + high + 1) ~/ 2;
      measure(letters.take(middle).join() + (last ? '…' : '')) <= width ? low = middle : high = middle - 1;
    }
    var line = letters.take(low).join();
    if (last) {
      result.add('${line.trimRight()}…');
      break;
    }
    final space = line.lastIndexOf(' ');
    // Se la riga finisce proprio tra due parole, va già bene.
    if (space > 0 && letters[low] != ' ') line = line.substring(0, space);
    result.add(line.trimRight());
    rest = rest.substring(line.length).trimLeft();
  }
  return result;
}

/// Un'immagine già disegnata, come JPEG: solo i colori dei punti, senza i dati
/// che una foto porta con sé (luogo, data, dispositivo).
Future<Uint8List?> jpegOf(ui.Image image, {int quality = 82}) async {
  final pixels = await image.toByteData(format: ui.ImageByteFormat.rawStraightRgba);
  if (pixels == null) return null;
  return img.encodeJpg(
    img.Image.fromBytes(
      width: image.width,
      height: image.height,
      bytes: pixels.buffer,
      bytesOffset: pixels.offsetInBytes,
      numChannels: 4,
    ),
    quality: quality,
  );
}
