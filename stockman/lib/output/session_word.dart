import 'dart:typed_data';

import '../words/words.dart';
import 'excel.dart' show linksTo, xmlText, zipOf;
import 'report_table.dart';

/// The session as a Word file that can still be changed. It looks like the printed page.
///
/// Word counts in its own way: the size of letters in half points, and every place on the page in
/// twentieths of a point.
Uint8List sessionWord(ReportTable table) => zipOf({
  '[Content_Types].xml':
      '<Types xmlns="$_office/package/2006/content-types">'
      '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
      '<Default Extension="xml" ContentType="application/xml"/>'
      '<Override PartName="/word/document.xml" ContentType="$_word.document.main+xml"/>'
      '<Override PartName="/word/styles.xml" ContentType="$_word.styles+xml"/>'
      '<Override PartName="/word/footer.xml" ContentType="$_word.footer+xml"/>'
      '</Types>',
  '_rels/.rels': linksTo([('officeDocument', 'word/document.xml')]),
  'word/_rels/document.xml.rels': linksTo([('styles', 'styles.xml'), ('footer', 'footer.xml')]),
  'word/document.xml':
      '<w:document $_names><w:body>'
      '${_top(table)}${_cattle(table)}${_bottom(table)}${_paper(table)}'
      '</w:body></w:document>',
  'word/styles.xml': _styles,
  'word/footer.xml': '<w:ftr $_names>${_footer(table)}</w:ftr>',
});

// What stands on the page.

String _top(ReportTable table) => [
  _line(_text(table.title, bold: true, size: 48) + _tab + _text(table.count), _tabRight(table)),
  _line(
    _text('${table.farm}, ${table.day}') + _tab + _text(table.camps),
    '${_border('pBdr', 18, '000000')}${_tabRight(table)}<w:spacing w:after="160"/>',
  ),
  for (final bottle in table.bottles) _line(_text(bottle)),
  if (table.notDone case final notDone?) _line(_text(notDone, bold: true)),
  _line(''),
].join();

String _cattle(ReportTable table) {
  final pageWidth = _pageWidth(table);
  final size = table.small ? 17 : 22, afterNumber = table.small ? 100 : 280;
  final parts = table.columns.fold(0, (sum, column) => sum + column.width);
  final widths = [for (final column in table.columns) pageWidth * column.width ~/ parts];

  /// One cell for each column.
  String cells(List<String> texts, {String border = '', bool withNext = false}) => [
    for (final (index, text) in texts.indexed)
      _cell(
        text,
        widths[index],
        border: border,
        onRight: table.columns[index].isNumber ? afterNumber : null,
        withNext: withNext,
      ),
  ].join();

  String animal(PaperRow row) {
    final note = row.note, border = _border('tcBorders', 4, '999999');
    final results = [
      for (final (index, cell) in row.cells.indexed)
        _text(cell.text, bold: index == 0, italic: cell.noResult, size: size),
    ];
    if (note == null) return _row(cells(results, border: border));
    final below = [
      _cell('', widths.first, border: border),
      _cell(
        _text(note, size: table.small ? size : 20),
        pageWidth - widths.first,
        border: border,
        across: widths.length - 1,
      ),
    ];
    return _row(cells(results, withNext: true)) + _row(below.join());
  }

  final headings = [for (final column in table.columns) _text(column.title, bold: true, size: size)];

  String average(PaperAverage average) {
    final title = _cell(_text(average.title, bold: true, size: size), widths[0] + widths[1], across: 2);
    return _row(
      [
        title,
        for (final (index, text) in average.cells.indexed)
          _cell(
            _text(text, bold: true, size: size),
            widths[index + 2],
            onRight: table.columns[index + 2].isNumber ? afterNumber : null,
          ),
      ].join(),
    );
  }

  return [
    '<w:tbl><w:tblPr><w:tblW w:w="$pageWidth" w:type="dxa"/><w:tblLayout w:type="fixed"/>',
    if (table.small)
      '<w:tblCellMar><w:left w:w="60" w:type="dxa"/><w:right w:w="30" w:type="dxa"/></w:tblCellMar>',
    '</w:tblPr>',
    '<w:tblGrid>',
    for (final width in widths) '<w:gridCol w:w="$width"/>',
    '</w:tblGrid>',
    _row(cells(headings, border: _border('tcBorders', 12, '000000')), onEveryPage: true),
    for (final row in table.rows) animal(row),
    if (table.average case final last?) average(last),
    '</w:tbl>',
  ].join();
}

String _bottom(ReportTable table) =>
    _line(_text(table.recordedBy), '<w:spacing w:before="360"/>') +
    _line(
      _text(tr('Signed')) + _tab + _text(tr('Date')),
      '${_border('pBdr', 6, '000000')}'
      '<w:tabs><w:tab w:val="left" w:pos="6800"/></w:tabs><w:spacing w:before="440"/>',
    );

// The parts that Word knows.

String _text(String text, {bool bold = false, bool italic = false, int size = 22}) =>
    '<w:r><w:rPr>${bold ? '<w:b/>' : ''}${italic ? '<w:i/>' : ''}<w:sz w:val="$size"/></w:rPr>'
    '<w:t xml:space="preserve">${xmlText(text)}</w:t></w:r>';

/// A line of text. [how] has its tabs, borders and spaces, in the order that Word asks for.
String _line(String texts, [String how = '']) => '<w:p><w:pPr>$how</w:pPr>$texts</w:p>';

/// A row is never cut in two by the end of a page.
String _row(String cells, {bool onEveryPage = false}) =>
    '<w:tr><w:trPr><w:cantSplit/>${onEveryPage ? '<w:tblHeader/>' : ''}</w:trPr>$cells</w:tr>';

/// [onRight] puts the text on the right, with that much room after it. [withNext] keeps its row on the same page as the row below, and [across] is over how many columns it goes.
String _cell(
  String text,
  int width, {
  String border = '',
  int? onRight,
  bool withNext = false,
  int across = 1,
}) {
  final how = [
    if (withNext) '<w:keepNext/>',
    '<w:spacing w:before="80" w:after="80"/>',
    if (onRight != null) '<w:ind w:right="$onRight"/><w:jc w:val="right"/>',
  ].join();
  return '<w:tc><w:tcPr><w:tcW w:w="$width" w:type="dxa"/><w:gridSpan w:val="$across"/>$border</w:tcPr>'
      '${_line(text, how)}</w:tc>';
}

/// A line below a text or cell.
String _border(String of, int thickness, String colour) =>
    '<w:$of><w:bottom w:val="single" w:sz="$thickness" w:space="4" w:color="$colour"/></w:$of>';

const _tab = '<w:r><w:tab/></w:r>';
String _tabRight(ReportTable table) => '<w:tabs><w:tab w:val="right" w:pos="${_pageWidth(table)}"/></w:tabs>';

/// Between the margins of an A4 page.
int _pageWidth(ReportTable table) => (table.onItsSide ? _a4Long : _a4Short) - 2 * 907;
const _a4Short = 11906, _a4Long = 16838;

String _paper(ReportTable table) =>
    '<w:sectPr><w:footerReference w:type="default" r:id="rId2"/>'
    '${table.onItsSide ? '<w:pgSz w:w="$_a4Long" w:h="$_a4Short" w:orient="landscape"/>' : '<w:pgSz w:w="$_a4Short" w:h="$_a4Long"/>'}'
    '<w:pgMar w:top="1020" w:right="907" w:bottom="907" w:left="907" w:header="720" w:footer="500" w:gutter="0"/>'
    '</w:sectPr>';

/// Word fills in the numbers of the pages.
String _footer(ReportTable table) =>
    '<w:p><w:pPr>${_tabRight(table)}</w:pPr><w:r><w:t>StockMan</w:t></w:r>$_tab'
    '<w:r><w:t xml:space="preserve">${tr('Page')} </w:t></w:r><w:fldSimple w:instr="PAGE"><w:r><w:t>1</w:t></w:r></w:fldSimple>'
    '<w:r><w:t xml:space="preserve"> ${tr('of')} </w:t></w:r><w:fldSimple w:instr="NUMPAGES"><w:r><w:t>1</w:t></w:r></w:fldSimple>'
    '</w:p>';

const _styles =
    '<w:styles $_names><w:docDefaults><w:rPrDefault><w:rPr>'
    '<w:rFonts w:ascii="Calibri" w:hAnsi="Calibri" w:cs="Calibri"/><w:sz w:val="22"/>'
    '</w:rPr></w:rPrDefault><w:pPrDefault><w:pPr><w:spacing w:after="80"/></w:pPr></w:pPrDefault></w:docDefaults>'
    '<w:style w:type="paragraph" w:default="1" w:styleId="Normal"><w:name w:val="Normal"/></w:style></w:styles>';

const _office = 'http://schemas.openxmlformats.org';
const _word = 'application/vnd.openxmlformats-officedocument.wordprocessingml';
const _names =
    'xmlns:w="$_office/wordprocessingml/2006/main" xmlns:r="$_office/officeDocument/2006/relationships"';
