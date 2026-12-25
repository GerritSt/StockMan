import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/output/excel.dart';

void main() {
  String sheetOf(List<List<Object>> rows) {
    final zip = ZipDecoder().decodeBytes(excelFile(sheet: 'Weigh & vaccinate', rows: rows));
    return utf8.decode(zip.findFile('xl/worksheets/sheet1.xml')!.content);
  }

  test('a tag stays text and a weight stays a number', () {
    final sheet = sheetOf([
      ['Tag', 'Weight (kg)'],
      ['0017', 348.5],
      ['17', 402],
    ]);
    expect(sheet, contains('<c r="A2" t="inlineStr"><is><t xml:space="preserve">0017</t></is></c>'));
    expect(sheet, contains('<c r="B2"><v>348.5</v></c>'));
    expect(sheet, contains('<c r="A3" t="inlineStr"><is><t xml:space="preserve">17</t></is></c>'));
  });

  test('odd names are safe and nothing runs as a formula', () {
    final sheet = sheetOf([
      ['=1+1', 'Môrester <&> "Koos"', 'a\u0007b'],
    ]);
    expect(sheet, isNot(contains('<f>')));
    expect(sheet, contains('=1+1'));
    expect(sheet, contains('Môrester &lt;&amp;&gt;'));
    expect(sheet, contains('>ab<'));
  });

  test('columns go on after Z', () {
    expect([0, 25, 26, 51, 52, 701, 702].map(columnName), ['A', 'Z', 'AA', 'AZ', 'BA', 'ZZ', 'AAA']);
  });

  test('several sheets stand beside each other, each with its own name', () {
    final zip = ZipDecoder().decodeBytes(
      excelBook([
        for (final name in ['Cattle', 'Weights', 'Everything else'])
          (
            name: name,
            widths: const <int>[],
            rows: [
              [name],
            ],
          ),
      ]),
    );
    String part(String name) => utf8.decode(zip.findFile(name)!.content);
    expect(
      RegExp(
        'sheet name="([^"]+)" sheetId="(.)" r:id="(.{4})"',
      ).allMatches(part('xl/workbook.xml')).map((one) => (one[1], one[2], one[3])),
      [('Cattle', '1', 'rId1'), ('Weights', '2', 'rId2'), ('Everything else', '3', 'rId3')],
    );
    expect(part('xl/_rels/workbook.xml.rels'), contains('Id="rId4" Type='));
    expect(part('xl/worksheets/sheet3.xml'), contains('Everything else'));
    expect(part('[Content_Types].xml'), contains('/xl/worksheets/sheet3.xml'));
  });
}
