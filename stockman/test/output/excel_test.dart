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
}
