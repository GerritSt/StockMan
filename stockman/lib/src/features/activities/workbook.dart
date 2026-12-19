import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

import 'activity_book.dart';

// Keep text as literal inline strings, including 0017 and anything starting
// with a formula marker. Weights are numeric kg. One row per animal and job.
Uint8List resultWorkbook(FieldSession s) {
  const ns = 'http://schemas.openxmlformats.org';
  const sheetNs = '$ns/spreadsheetml/2006/main';
  const rel = '$ns/officeDocument/2006/relationships';
  final zip = Archive();
  void part(String name, String xml) {
    zip.addFile(ArchiveFile.bytes(name, utf8.encode(xml)));
  }

  part(
    '[Content_Types].xml',
    '<Types xmlns="$ns/package/2006/content-types">'
        '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
        '<Default Extension="xml" ContentType="application/xml"/>'
        '<Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>'
        '<Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>'
        '</Types>',
  );
  String link(String type, String target) =>
      '<Relationships xmlns="$ns/package/2006/relationships">'
      '<Relationship Id="rId1" Type="$rel/$type" Target="$target"/></Relationships>';
  part('_rels/.rels', link('officeDocument', 'xl/workbook.xml'));
  part(
    'xl/workbook.xml',
    '<workbook xmlns="$sheetNs" xmlns:r="$rel">'
        '<sheets><sheet name="Activities" sheetId="1" r:id="rId1"/></sheets></workbook>',
  );
  part(
    'xl/_rels/workbook.xml.rels',
    link('worksheet', 'worksheets/sheet1.xml'),
  );

  final xml = StringBuffer(
    '<worksheet xmlns="$sheetNs"><cols>'
    '<col min="1" max="12" width="22" customWidth="1"/></cols><sheetData>',
  );
  var index = 0;
  void row(List<Object> values) {
    index++;
    xml.write('<row r="$index">');
    for (var i = 0; i < values.length; i++) {
      final ref = '${String.fromCharCode(65 + i)}$index';
      final value = values[i];
      if (value is num) {
        xml.write('<c r="$ref"><v>$value</v></c>');
      } else {
        final text = const HtmlEscape(HtmlEscapeMode.element).convert(
          value.toString().replaceAll(
            RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F]'),
            '',
          ),
        );
        xml.write(
          '<c r="$ref" t="inlineStr"><is><t xml:space="preserve">$text</t></is></c>',
        );
      }
    }
    xml.write('</row>');
  }

  row([
    'Tag',
    'Activity',
    'Status',
    'Weight (kg)',
    'Result or reason',
    'Product',
    'Batch',
    'Recorded (UTC)',
    'Farm / camp',
    'Animal ID',
    'Session ID',
    'Event ID',
  ]);
  for (final animal in s.animals.values) {
    for (final job in s.jobs.values) {
      final e = s.result(animal.id, job.id);
      final grams = e?.value;
      row([
        animal.tagNumber,
        job.definition.title,
        e == null
            ? 'Outstanding'
            : e.skipped
            ? 'Skipped'
            : 'Done',
        grams is int ? grams / 1000 : '',
        grams is int ? '' : e?.label ?? '',
        e?.value == true ? job.product : '',
        e?.value == true ? job.batch : '',
        e?.at.toIso8601String() ?? '',
        s.label,
        animal.id,
        s.id,
        e?.id ?? '',
      ]);
    }
  }
  xml.write('</sheetData></worksheet>');
  part('xl/worksheets/sheet1.xml', xml.toString());
  return Uint8List.fromList(ZipEncoder().encode(zip));
}
