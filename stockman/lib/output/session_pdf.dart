import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart';

import '../words/words.dart';
import 'report_table.dart';

/// The session as an A4 page to print, or more pages when there are many cattle.
Future<Uint8List> sessionPdf(ReportTable table) {
  final pages = Document(title: _printable('${table.title}, ${table.day}'), creator: 'StockMan')
    ..addPage(
      MultiPage(
        pageFormat: table.onItsSide ? PdfPageFormat.a4.landscape : PdfPageFormat.a4,
        margin: const EdgeInsets.fromLTRB(45, 51, 45, 36),
        // The package stops at 20 pages, in case something never ends. Here every page has cattle on it.
        maxPages: 20 + table.rows.length,
        footer: _footer,
        build: (_) => [_top(table), _cattle(table), _bottom(table)],
      ),
    );
  return pages.save();
}

Widget _top(ReportTable table) => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _text(table.title, bold: true, size: 24),
              SizedBox(height: 3),
              _text('${table.farm}, ${table.day}'),
            ],
          ),
        ),
        SizedBox(width: 20),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 200),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [_text(table.count), SizedBox(height: 3), _text(table.camps, onRight: true)],
          ),
        ),
      ],
    ),
    SizedBox(height: 7),
    _line(2),
    SizedBox(height: 7),
    for (final bottle in table.bottles) Padding(padding: _below, child: _text(bottle)),
    if (table.notDone case final notDone?) Padding(padding: _below, child: _text(notDone, bold: true)),
    SizedBox(height: 8),
  ],
);

/// One row holds everything about an animal, so the end of a page never comes between a result and its
/// note. The headings stand again on every page.
Widget _cattle(ReportTable table) {
  final columns = table.columns;
  final size = table.small ? 8.5 : 11.0, headingSize = table.small ? 8.0 : 10.0;
  final left = table.small ? 3.0 : 5.0,
      right = table.small ? 2.0 : 4.0,
      afterNumber = table.small ? 8.0 : 14.0;

  Widget cell(Widget text, {required int width, bool onRight = false}) => Expanded(
    flex: width,
    child: Container(
      padding: EdgeInsets.fromLTRB(left, 5, onRight ? afterNumber : right, 5),
      alignment: onRight ? Alignment.topRight : Alignment.topLeft,
      child: text,
    ),
  );

  /// One cell for each column, or for each one from column [from] on.
  List<Widget> cells(List<Widget> texts, {int from = 0}) => [
    for (final (index, text) in texts.indexed)
      cell(text, width: columns[from + index].width, onRight: columns[from + index].isNumber),
  ];

  Widget row(List<Widget> cells) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: cells);

  Widget rowOf(PaperRow animal) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      row(
        cells([
          for (final (index, one) in animal.cells.indexed)
            _text(one.text, bold: index == 0, italic: one.noResult, size: size),
        ]),
      ),
      if (animal.note case final note?)
        Row(
          children: [
            Spacer(flex: columns.first.width),
            Expanded(
              flex: columns.skip(1).fold(0, (sum, column) => sum + column.width),
              child: Padding(
                padding: EdgeInsets.fromLTRB(left, 0, right, 6),
                child: _text(note, size: table.small ? size : 10),
              ),
            ),
          ],
        ),
      _line(0.5, colour: PdfColors.grey600),
    ],
  );

  final headings = [for (final column in columns) _text(column.title, bold: true, size: headingSize)];
  return Table(
    defaultColumnWidth: const FlexColumnWidth(),
    children: [
      TableRow(
        repeat: true,
        children: [
          Column(children: [row(cells(headings)), _line(1.5)]),
        ],
      ),
      for (final animal in table.rows) TableRow(children: [rowOf(animal)]),
      if (table.average case final average?)
        TableRow(
          children: [
            row([
              cell(_text(average.title, bold: true, size: size), width: columns[0].width + columns[1].width),
              ...cells([for (final text in average.cells) _text(text, bold: true, size: size)], from: 2),
            ]),
          ],
        ),
    ],
  );
}

Widget _bottom(ReportTable table) => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    SizedBox(height: 28),
    _text(table.recordedBy),
    SizedBox(height: 28),
    Row(
      children: [
        Expanded(flex: 2, child: _toFillIn(tr('Signed'))),
        SizedBox(width: 16),
        Expanded(child: _toFillIn(tr('Date'))),
      ],
    ),
  ],
);

Widget _toFillIn(String word) => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [_text(word), SizedBox(height: 5), _line(1)],
);

Widget _footer(Context page) => Padding(
  padding: const EdgeInsets.only(top: 12),
  child: Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      _text('StockMan', size: 9),
      _text(tr('Page {page} of {all}', {'page': page.pageNumber, 'all': page.pagesCount}), size: 9),
    ],
  ),
);

Widget _line(double thickness, {PdfColor colour = PdfColors.black}) =>
    Container(height: thickness, color: colour);

Widget _text(String text, {bool bold = false, bool italic = false, bool onRight = false, double size = 11}) =>
    Text(
      _printable(text),
      textAlign: onRight ? TextAlign.right : null,
      style: TextStyle(
        fontSize: size,
        fontWeight: bold ? FontWeight.bold : null,
        fontStyle: italic ? FontStyle.italic : null,
      ),
    );

const _below = EdgeInsets.only(bottom: 4);

/// The letters inside every PDF reader know é, ê, ë, ô and the like, but no emoji, for example. What they
/// don't know becomes the nearest sign, or a question mark so that it is seen that something stood there.
String _printable(String text) =>
    String.fromCharCodes(text.runes.expand((sign) => sign < 0x100 ? [sign] : (_nearest[sign] ?? '?').runes));

const _nearest = {
  0x2018: "'",
  0x2019: "'",
  0x201C: '"',
  0x201D: '"',
  0x2013: '-',
  0x2014: '-',
  0x2026: '...',
  0x149: "'n",
};
