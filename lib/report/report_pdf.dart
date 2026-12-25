import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart' as painting;
import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../data/divide_record.dart';
import '../data/month_report.dart';
import '../theme/app_theme.dart';
import '../util/money.dart';
import '../util/month.dart';
import '../widgets/spent_bar.dart' show noAmountSet, notSetYet;

const _ink = PdfColor.fromInt(0xFF141414);
const _muted = PdfColor.fromInt(0xFF6E6E73);
const _line = PdfColor.fromInt(0xFFE4E4E6);
const _tile = PdfColor.fromInt(0xFFF4F4F5);
const _accent = PdfColor.fromInt(0xFFF76E37);
const _warning = PdfColor.fromInt(0xFFC62828);

/// The same report as on the screen, on A4 pages.
Future<Uint8List> buildReportPdf(
  MonthReport report, {
  required String currency,
  required DateTime today,
}) async {
  final medium = await rootBundle.load('assets/fonts/pdf/Medium.ttf');
  final bold = await rootBundle.load('assets/fonts/pdf/Bold.ttf');
  final writer = _Writer(TtfParser(medium).charToGlyphIndexMap.keys.toSet());
  final page = _Page(report, writer, currency, today);
  // The first round only finds the texts that must be drawn as pictures.
  page.content();
  await writer.drawPictures();

  final month = report.month.label;
  final document = pw.Document(title: 'DIVIDE $month', creator: 'DIVIDE')
    ..addPage(
      pw.MultiPage(
        maxPages: 1000,
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(40, 40, 40, 32),
        theme: pw.ThemeData.withFont(
          base: pw.Font.ttf(medium),
          bold: pw.Font.ttf(bold),
        ),
        footer: (context) => pw.Padding(
          padding: const pw.EdgeInsets.only(top: 12),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              writer.text('DIVIDE • $month', size: 8, color: _muted),
              writer.text(
                'Page ${context.pageNumber} of ${context.pagesCount}',
                size: 8,
                color: _muted,
              ),
            ],
          ),
        ),
        build: (_) => page.content(),
      ),
    );
  return document.save();
}

typedef _Words = ({String text, double size, bool bold, PdfColor color});

/// Writes text, also in scripts the bundled font does not have.
///
/// A PDF can only use fonts that are inside it. Names and notes may be in
/// Sinhala or Tamil or hold emoji, so those are drawn by the phone, which has
/// fonts for them, and put in as sharp pictures.
class _Writer {
  _Writer(this._known);

  /// Characters the bundled font has.
  final Set<int> _known;
  final _pictures = <_Words, (pw.MemoryImage, double, double)>{};
  final _missing = <_Words>{};

  static const _sharpness = 4.0;

  pw.Widget text(
    String text, {
    double size = 9,
    bool bold = false,
    PdfColor color = _ink,
  }) {
    // Line breaks and tabs would upset the rows.
    final clean = text.replaceAll(RegExp(r'[\n\r\t]+'), ' ');
    if (clean.runes.every(_known.contains)) {
      return pw.Text(
        clean,
        style: pw.TextStyle(
          fontSize: size,
          color: color,
          fontWeight: bold ? pw.FontWeight.bold : null,
        ),
      );
    }
    final words = (text: clean, size: size, bold: bold, color: color);
    if (_pictures[words] case (final picture, final width, final height)) {
      return pw.Image(picture, width: width, height: height);
    }
    _missing.add(words);
    return pw.SizedBox();
  }

  Future<void> drawPictures() async {
    for (final words in _missing) {
      final painter = painting.TextPainter(
        text: painting.TextSpan(
          text: words.text,
          style: appText(
            words.size,
            weight: words.bold
                ? painting.FontWeight.w700
                : painting.FontWeight.w500,
            color: painting.Color(words.color.toInt()),
          ),
        ),
        textDirection: painting.TextDirection.ltr,
      )..layout(maxWidth: 200);
      final width = math.max(1, (painter.width * _sharpness).ceil());
      final height = math.max(1, (painter.height * _sharpness).ceil());
      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder)..scale(_sharpness);
      painter.paint(canvas, ui.Offset.zero);
      painter.dispose();
      final picture = recorder.endRecording();
      final image = await picture.toImage(width, height);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      picture.dispose();
      image.dispose();
      _pictures[words] = (
        pw.MemoryImage(bytes!.buffer.asUint8List()),
        width / _sharpness,
        height / _sharpness,
      );
    }
    _missing.clear();
  }
}

class _Page {
  _Page(this.report, this.writer, this.currency, this.today);

  final MonthReport report;
  final _Writer writer;
  final String currency;
  final DateTime today;

  static const _column = 100.0;

  String _money(int cents) => formatMoney(cents, currency);

  /// Many small pieces, because only the space between them can be split over
  /// two pages.
  List<pw.Widget> content() {
    final record = report.record;
    final warnLeft = record.total > 0 && record.remaining < 0;
    return [
      writer.text('DIVIDE', size: 11, bold: true, color: _accent),
      pw.SizedBox(height: 4),
      writer.text(report.month.label, size: 24, bold: true),
      pw.SizedBox(height: 2),
      writer.text(
        'Monthly report, made on ${formatDay(today)} ${today.year}',
        color: _muted,
      ),
      pw.SizedBox(height: 16),
      _boxes([
        ('Income', record.total, false),
        ('Total planned', record.divided(), false),
        ('Total spent', record.spent, false),
      ]),
      pw.SizedBox(height: 8),
      _boxes([
        ('Saved', record.saved, false),
        ('Money left', record.remaining, warnLeft),
        ('Unallocated', record.unallocated, record.overBy > 0),
      ]),
      if (record.divides.isNotEmpty) ..._shares(),
      if (report.divides.isNotEmpty) ..._divides(),
      ..._changes(),
      ..._heading('Savings'),
      _row(['Saved this month', _money(record.saved)]),
      _row(['Saved in all months', _money(report.savedInAll)]),
    ];
  }

  List<pw.Widget> _heading(String title) => [
    // Never leaves a heading alone at the bottom of a page.
    pw.NewPage(freeSpace: 90),
    pw.SizedBox(height: 22),
    writer.text(title, size: 13, bold: true),
    pw.SizedBox(height: 6),
  ];

  pw.Widget _boxes(List<(String, int, bool)> figures) => pw.Row(
    children: [
      for (final (i, (title, cents, warn)) in figures.indexed) ...[
        if (i > 0) pw.SizedBox(width: 8),
        pw.Expanded(
          child: pw.Container(
            padding: const pw.EdgeInsets.all(12),
            decoration: const pw.BoxDecoration(
              color: _tile,
              borderRadius: pw.BorderRadius.all(pw.Radius.circular(12)),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                writer.text(title, color: _muted),
                pw.SizedBox(height: 3),
                writer.text(
                  _money(cents),
                  size: 12,
                  bold: true,
                  color: warn ? _warning : _ink,
                ),
              ],
            ),
          ),
        ),
      ],
    ],
  );

  /// The first text takes the free space; the others are right-aligned.
  pw.Widget _row(
    List<String> cells, {
    bool bold = false,
    bool warn = false,
    PdfColor color = _ink,
    double indent = 0,
    PdfColor? dot,
    bool line = true,
  }) => pw.Container(
    padding: pw.EdgeInsets.fromLTRB(indent, 5, 0, 5),
    decoration: line
        ? const pw.BoxDecoration(
            border: pw.Border(bottom: pw.BorderSide(color: _line, width: 0.5)),
          )
        : null,
    child: pw.Row(
      children: [
        if (dot != null) ...[
          pw.Container(
            width: 7,
            height: 7,
            decoration: pw.BoxDecoration(color: dot, shape: pw.BoxShape.circle),
          ),
          pw.SizedBox(width: 6),
        ],
        pw.Expanded(
          child: pw.Align(
            alignment: pw.Alignment.centerLeft,
            child: writer.text(cells.first, bold: bold, color: color),
          ),
        ),
        for (final (i, cell) in cells.indexed.skip(1))
          pw.Container(
            width: _column,
            alignment: pw.Alignment.centerRight,
            child: writer.text(
              cell,
              bold: bold,
              color: warn && i == cells.length - 1 ? _warning : color,
            ),
          ),
      ],
    ),
  );

  List<pw.Widget> _shares() {
    final record = report.record;
    final whole = report.whole;
    final shares = [
      for (final divide in record.divides)
        (
          divide.name,
          divide.cents,
          divide.notSet ? notSetYet : _money(divide.cents),
          PdfColor.fromInt(divide.colour.color.toARGB32()),
        ),
      if (record.unallocated > 0)
        ('Unallocated', record.unallocated, _money(record.unallocated), _line),
    ];
    return [
      ..._heading('How it was divided'),
      if (whole > 0)
        pw.Padding(
          padding: const pw.EdgeInsets.only(bottom: 6),
          child: pw.Row(
            children: [
              for (final (_, cents, _, color) in shares)
                if (cents > 0)
                  pw.Expanded(
                    flex: cents,
                    child: pw.Container(
                      height: 12,
                      decoration: pw.BoxDecoration(
                        color: color,
                        border: const pw.Border(
                          right: pw.BorderSide(
                            color: PdfColors.white,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ),
            ],
          ),
        ),
      for (final (name, cents, text, color) in shares)
        _row([name, '${percentOf(cents, whole)}%', text], dot: color),
      if (record.overBy > 0)
        pw.Padding(
          padding: const pw.EdgeInsets.only(top: 6),
          child: writer.text(
            'Divided ${_money(record.overBy)} more than the income.',
            color: _warning,
          ),
        ),
    ];
  }

  List<pw.Widget> _divides() => [
    ..._heading('Planned and spent'),
    _row(['', 'Planned', 'Spent or saved', 'Left'], color: _muted),
    for (final divide in report.divides) ...[
      _divideRow(divide),
      for (final item in divide.items) ...[
        if (divide.divide?.items.isNotEmpty ?? false)
          _itemRow(item, divide.divide!),
        for (final line in item.lines)
          _row(
            [
              [
                formatDay(line.day, short: true),
                if (line.day.year != report.month.year) '${line.day.year}',
                if (line.entry.isReturn)
                  line.isSavings ? '• Taken out' : '• Money back',
                if (line.note.isNotEmpty) '• ${line.note}',
              ].join(' '),
              '',
              _money(-line.change),
              '',
            ],
            indent: 26,
            color: _muted,
            line: false,
          ),
      ],
    ],
  ];

  pw.Widget _divideRow(DivideReport report) {
    final DivideRecord? divide = report.divide;
    return _row(
      [
        divide?.name ?? 'No divide',
        switch (divide) {
          DivideRecord(notSet: true) => notSetYet,
          null || DivideRecord(cents: 0) => '–',
          DivideRecord(:final cents) => _money(cents),
        },
        _money(report.spent),
        switch (divide?.remaining) {
          final remaining? => _money(remaining),
          null => '–',
        },
      ],
      bold: true,
      warn: divide?.isOverspent ?? false,
      dot: divide == null
          ? _line
          : PdfColor.fromInt(divide.colour.color.toARGB32()),
    );
  }

  pw.Widget _itemRow(ItemReport report, DivideRecord divide) {
    final item = report.item;
    final planned = item?.cents;
    return _row(
      [
        item?.name ?? 'Without a sub-item',
        switch ((item, planned)) {
          (null, _) => '–',
          (_, null) => noAmountSet,
          (_, final planned?) => _money(planned),
        },
        _money(report.spent),
        planned == null ? '–' : _money(planned - report.spent),
      ],
      warn: planned != null && !divide.isSavings && report.spent > planned,
      indent: 13,
    );
  }

  List<pw.Widget> _changes() {
    final before = report.previous.month;
    if (report.previous.isEmpty) return const [];
    return [
      ..._heading('Compared with ${before.name}'),
      _row(['', before.short, report.month.short], color: _muted),
      for (final change in report.changes)
        _row([change.title, _money(change.before), _money(change.now)]),
    ];
  }
}
