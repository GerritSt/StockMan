import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

/// Makes an Excel file with one sheet. A number stays a number. Everything else is text, so 0017 keeps
/// its zeros and a name that starts with = is never run as a formula.
Uint8List excelFile({required String sheet, required List<List<Object>> rows, double columnWidth = 22}) {
  final widest = rows.fold(1, (most, row) => row.length > most ? row.length : most);
  final cells = StringBuffer();
  for (final (index, row) in rows.indexed) {
    cells.write('<row r="${index + 1}">');
    for (final (column, value) in row.indexed) {
      cells.write(_cell('${columnName(column)}${index + 1}', value));
    }
    cells.write('</row>');
  }
  return zipOf({
    '[Content_Types].xml':
        '<Types xmlns="$_office/package/2006/content-types">'
        '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
        '<Default Extension="xml" ContentType="application/xml"/>'
        '<Override PartName="/xl/workbook.xml" ContentType="$_excel.sheet.main+xml"/>'
        '<Override PartName="/xl/worksheets/sheet1.xml" ContentType="$_excel.worksheet+xml"/>'
        '</Types>',
    '_rels/.rels': _link('officeDocument', 'xl/workbook.xml'),
    'xl/workbook.xml':
        '<workbook xmlns="$_sheets" xmlns:r="$_links">'
        '<sheets><sheet name="${xmlText(sheet)}" sheetId="1" r:id="rId1"/></sheets></workbook>',
    'xl/_rels/workbook.xml.rels': _link('worksheet', 'worksheets/sheet1.xml'),
    'xl/worksheets/sheet1.xml':
        '<worksheet xmlns="$_sheets">'
        '<cols><col min="1" max="$widest" width="$columnWidth" customWidth="1"/></cols>'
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

String _cell(String place, Object value) => value is num
    ? '<c r="$place"><v>$value</v></c>'
    : '<c r="$place" t="inlineStr"><is><t xml:space="preserve">${xmlText('$value')}</t></is></c>';

String _link(String type, String target) =>
    '<Relationships xmlns="$_office/package/2006/relationships">'
    '<Relationship Id="rId1" Type="$_links/$type" Target="$target"/></Relationships>';

final _hidden = RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F]');
const _office = 'http://schemas.openxmlformats.org';
const _sheets = '$_office/spreadsheetml/2006/main';
const _links = '$_office/officeDocument/2006/relationships';
const _excel = 'application/vnd.openxmlformats-officedocument.spreadsheetml';
