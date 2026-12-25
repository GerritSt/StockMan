import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/list/farm_list.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/farm/list/list_animal.dart';
import 'package:stockman/farm/list/list_check.dart';
import 'package:stockman/farm/list/list_table.dart';
import 'package:stockman/input/read_list.dart';

import '../farm/list/lists.dart';
import '../stand_ins.dart';

void main() {
  FarmList read(String name) => readList(name, File('test/input/lists/$name').readAsBytesSync());

  Future<ListCheck> check(FarmList list, {Iterable<ListSheet>? sheets}) async {
    final book = await openBook(MemoryStore());
    await book.startFarm(name: 'Sample farm', personName: 'Anna', sample: true);
    final table = ListTable((sheets ?? list.sheets).toList());
    return ListCheck(book.farm, readAnimals(table, planOf(table), today: listDay));
  }

  List<String> tags(Iterable<ListAnimal> rows) => [for (final row in rows) row.tag];

  test('an Afrikaans Excel file of 100 cattle on three sheets', () async {
    final list = read('beeste-2026.xlsx');
    expect([for (final sheet in list.sheets) sheet.name], ['Koeie', 'Kalwers 2026', 'Bulle', 'Verkoop 2025']);
    final sorted = await check(list, sheets: list.sheets.take(3));
    expect(tags(sorted.ready), containsAll(['0011', '0017', '17', 'C-01', 'C-27', 'B-07']));
    expect(sorted.gone, hasLength(4));
    expect(
      [for (final one in sorted.questions) one.about],
      [Asks.struck, Asks.twice, Asks.noTag, Asks.noTag, Asks.day],
    );
    expect(sorted.questions[1].rows.map((row) => row.tag), ['0042', '0042']);
    expect([for (final row in sorted.noAnimal) row.tag], ['Totaal']);
    expect(sorted.ready.length + sorted.waiting.length + sorted.gone.length, 100);
    final heifer = sorted.ready.firstWhere((row) => row.kind == 'heifer' && row.born != null);
    expect(heifer.born!.text, startsWith('2024-'));
    final calf = sorted.ready.firstWhere((row) => row.tag == 'C-01');
    // No column says that these are calves, but their sheet does.
    expect((calf.kind, calf.colour, calf.mother, calf.born!.text), ('calf', 'green', '112', '2026-08-02'));
    expect(sorted.ready.firstWhere((row) => row.tag == 'C-07').details, {Kept.born: 'einde winter'});
  });

  test('an English CSV file with a title and a total', () async {
    final sorted = await check(read('herd-report.csv'));
    expect(tags(sorted.ready), containsAll(['0017', '17', 'A-139']));
    expect((sorted.ready.length, sorted.gone.length), (33, 4));
    expect([for (final one in sorted.questions) one.about], [Asks.twice, Asks.noTag]);
    expect(sorted.ready.firstWhere((row) => row.details.isNotEmpty).details, {Kept.note: 'Lame, left front'});
    expect({for (final row in sorted.ready) row.group}, {'Group 1', 'Weaners'});
  });

  test('a CSV file with semicolons from an older Excel keeps its letters', () async {
    final sorted = await check(read('puntkomma.csv'));
    expect(tags(sorted.ready), ['0021', '0022']);
    expect([for (final row in sorted.ready) row.details[Kept.note]], ['Sê vir dié eienaar', '348,5 kg']);
  });

  test('tabs, lines inside a cell, and files with 16 bits a letter are read', () {
    List<List<String>> rows(List<int> bytes) => [
      for (final row in readList('a.csv', bytes).sheets.single.rows) row.cells,
    ];
    expect(rows(utf8.encode('Tag\tNote\n0017\t"one\ntwo"\n')), [
      ['Tag', 'Note'],
      ['0017', 'one two'],
    ]);
    final wide = [
      0xFF,
      0xFE,
      for (final one in 'Tag;Ras\n0017;Nguni'.codeUnits) ...[one & 255, one >> 8],
    ];
    expect(rows(wide).last, ['0017', 'Nguni']);
  });

  test('a file that can\'t be read says why', () {
    void says(String name, List<int> bytes, ListProblem problem) =>
        expect(() => readList(name, bytes), throwsA(problem), reason: name);
    says('a.pdf', utf8.encode('%PDF-1.7 ...'), ListProblem.pdf);
    says('a.xls', [0xD0, 0xCF, 0x11, 0xE0, 0, 0], ListProblem.oldExcel);
    says('a.xlsx', [0xD0, 0xCF, 0x11, 0xE0, 0, 0], ListProblem.locked);
    says('a.jpg', [0xFF, 0xD8, 0xFF, 0, 0, 1], ListProblem.otherKind);
    says('a.csv', const [], ListProblem.empty);
    says('a.csv', utf8.encode('\r\n\r\n'), ListProblem.empty);
    final whole = File('test/input/lists/beeste-2026.xlsx').readAsBytesSync();
    says('a.xlsx', whole.sublist(0, whole.length ~/ 2), ListProblem.damaged);
    final word = Archive()..addFile(ArchiveFile.string('word/document.xml', '<w:document/>'));
    says('a.docx', ZipEncoder().encode(word), ListProblem.otherKind);
  });
}
