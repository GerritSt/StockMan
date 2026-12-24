import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

/// Makes an Excel file with one sheet. A number stays a number. Everything else is text, so 0017 keeps
/// its zeros and a name that starts with = is never run as a formula.
///
/// The first of the [rows] has the headings. They are bold and stay in view. [widths] has the width of each
/// column, counted in letters.
Uint8List excelFile({required String sheet, required List<List<Object>> rows, List<int> widths = const []}) {
  final columns = [
    for (final (index, width) in widths.indexed)
      '<col min="${index + 1}" max="${index + 1}" width="$width" customWidth="1"/>',
  ];
  final cells = StringBuffer();
  for (final (index, row) in rows.indexed) {
    cells.write('<row r="${index + 1}">');
    for (final (column, value) in row.indexed) {
      cells.write(_cell('${columnName(column)}${index + 1}', value, bold: index == 0));
    }
    cells.write('</row>');
  }
  return zipOf({
    '[Content_Types].xml':
        '<Types xmlns="$_office/package/2006/content-types">'
        '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
        '<Default Extension="xml" ContentType="application/xml"/>'
        '<Override PartName="/xl/workbook.xml" ContentType="$_excel.sheet.main+xml"/>'
        '<Override PartName="/xl/styles.xml" ContentType="$_excel.styles+xml"/>'
        '<Override PartName="/xl/worksheets/sheet1.xml" ContentType="$_excel.worksheet+xml"/>'
        '</Types>',
    '_rels/.rels': linksTo({'officeDocument': 'xl/workbook.xml'}),
    'xl/workbook.xml':
        '<workbook xmlns="$_sheets" xmlns:r="$_links">'
        '<sheets><sheet name="${xmlText(sheet)}" sheetId="1" r:id="rId1"/></sheets></workbook>',
    'xl/_rels/workbook.xml.rels': linksTo({'worksheet': 'worksheets/sheet1.xml', 'styles': 'styles.xml'}),
    'xl/styles.xml': _styles,
    'xl/worksheets/sheet1.xml':
        '<worksheet xmlns="$_sheets">'
        '<sheetViews><sheetView workbookViewId="0">'
        '<pane ySplit="1" topLeftCell="A2" activePane="bottomLeft" state="frozen"/>'
        '</sheetView></sheetViews>'
        '${columns.isEmpty ? '' : '<cols>${columns.join()}</cols>'}'
        '<sheetData>$cells</sheetData></worksheet>',
  });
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
String linksTo(Map<String, String> files) {
  final links = [
    for (final (index, MapEntry(key: kind, value: place)) in files.entries.indexed)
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
