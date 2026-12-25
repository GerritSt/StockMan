import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

/// One sheet of an Excel file. The first of the [rows] has the headings. They are bold and stay in view.
/// [widths] has the width of each column, counted in letters.
typedef ExcelSheet = ({String name, List<List<Object>> rows, List<int> widths});

/// Makes an Excel file with one sheet.
Uint8List excelFile({required String sheet, required List<List<Object>> rows, List<int> widths = const []}) =>
    excelBook([(name: sheet, rows: rows, widths: widths)]);

/// Makes an Excel file. A number stays a number. Everything else is text, so 0017 keeps its zeros and a name
/// that starts with = is never run as a formula.
Uint8List excelBook(List<ExcelSheet> sheets) => zipOf({
  '[Content_Types].xml':
      '<Types xmlns="$_office/package/2006/content-types">'
      '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
      '<Default Extension="xml" ContentType="application/xml"/>'
      '<Override PartName="/xl/workbook.xml" ContentType="$_excel.sheet.main+xml"/>'
      '<Override PartName="/xl/styles.xml" ContentType="$_excel.styles+xml"/>'
      '${[for (var n = 1; n <= sheets.length; n++) '<Override PartName="/xl/worksheets/sheet$n.xml" ContentType="$_excel.worksheet+xml"/>'].join()}'
      '</Types>',
  '_rels/.rels': linksTo([('officeDocument', 'xl/workbook.xml')]),
  'xl/workbook.xml':
      '<workbook xmlns="$_sheets" xmlns:r="$_links"><sheets>'
      '${[for (final (index, sheet) in sheets.indexed) '<sheet name="${xmlText(sheet.name)}" sheetId="${index + 1}" r:id="rId${index + 1}"/>'].join()}'
      '</sheets></workbook>',
  'xl/_rels/workbook.xml.rels': linksTo([
    for (var n = 1; n <= sheets.length; n++) ('worksheet', 'worksheets/sheet$n.xml'),
    ('styles', 'styles.xml'),
  ]),
  'xl/styles.xml': _styles,
  for (final (index, sheet) in sheets.indexed) 'xl/worksheets/sheet${index + 1}.xml': _sheetOf(sheet),
});

String _sheetOf(ExcelSheet sheet) {
  final columns = [
    for (final (index, width) in sheet.widths.indexed)
      '<col min="${index + 1}" max="${index + 1}" width="$width" customWidth="1"/>',
  ];
  final cells = StringBuffer();
  for (final (index, row) in sheet.rows.indexed) {
    cells.write('<row r="${index + 1}">');
    for (final (column, value) in row.indexed) {
      cells.write(_cell('${columnName(column)}${index + 1}', value, bold: index == 0));
    }
    cells.write('</row>');
  }
  return '<worksheet xmlns="$_sheets">'
      '<sheetViews><sheetView workbookViewId="0">'
      '<pane ySplit="1" topLeftCell="A2" activePane="bottomLeft" state="frozen"/>'
      '</sheetView></sheetViews>'
      '${columns.isEmpty ? '' : '<cols>${columns.join()}</cols>'}'
      '<sheetData>$cells</sheetData></worksheet>';
}

/// Excel and Word files are both a zip with text files inside.
Uint8List zipOf(Map<String, String> files) {
  final zip = Archive();
  files.forEach((name, text) => zip.addFile(ArchiveFile.bytes(name, utf8.encode(text))));
  return Uint8List.fromList(ZipEncoder().encode(zip));
}

/// Makes any text safe inside such a file, also with <, & or a hidden character.
String xmlText(String text) =>
    const HtmlEscape(HtmlEscapeMode.attribute).convert(text.replaceAll(_hidden, ''));

/// The letters above a column: 0 is A, 25 is Z and 26 is AA.
String columnName(int column) =>
    (column < 26 ? '' : columnName(column ~/ 26 - 1)) + String.fromCharCode(65 + column % 26);

/// Says which other text files inside the zip belong to this one: the kind of each, and where it stands.
/// The first gets the name rId1, the second rId2.
String linksTo(List<(String kind, String place)> files) {
  final links = [
    for (final (index, (kind, place)) in files.indexed)
      '<Relationship Id="rId${index + 1}" Type="$_links/$kind" Target="$place"/>',
  ];
  return '<Relationships xmlns="$_office/package/2006/relationships">${links.join()}</Relationships>';
}

String _cell(String place, Object value, {required bool bold}) {
  final style = bold ? ' s="1"' : '';
  return value is num
      ? '<c r="$place"$style><v>$value</v></c>'
      : '<c r="$place"$style t="inlineStr"><is><t xml:space="preserve">${xmlText('$value')}</t></is></c>';
}

/// Style 0 is plain and style 1 is bold.
const _styles =
    '<styleSheet xmlns="$_sheets">'
    '<fonts count="2"><font><sz val="11"/><name val="Calibri"/></font>'
    '<font><b/><sz val="11"/><name val="Calibri"/></font></fonts>'
    '<fills count="2"><fill><patternFill patternType="none"/></fill>'
    '<fill><patternFill patternType="gray125"/></fill></fills>'
    '<borders count="1"><border/></borders>'
    '<cellStyleXfs count="1"><xf/></cellStyleXfs>'
    '<cellXfs count="2"><xf/><xf fontId="1" applyFont="1"/></cellXfs>'
    '<cellStyles count="1"><cellStyle name="Normal" xfId="0" builtinId="0"/></cellStyles>'
    '</styleSheet>';

final _hidden = RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F]');
const _office = 'http://schemas.openxmlformats.org';
const _sheets = '$_office/spreadsheetml/2006/main';
const _links = '$_office/officeDocument/2006/relationships';
const _excel = 'application/vnd.openxmlformats-officedocument.spreadsheetml';
