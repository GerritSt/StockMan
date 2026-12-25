import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/output/report_table.dart';
import 'package:stockman/output/session_word.dart';

import 'known_answers.dart';

void main() {
  String pageOf(List<int> file) =>
      utf8.decode(ZipDecoder().decodeBytes(file).findFile('word/document.xml')!.content);

  /// The texts in one piece of the page.
  List<String> texts(String xml) => [
    for (final text in RegExp(r'<w:t [^>]*>(.*?)</w:t>').allMatches(xml)) text[1]!,
  ];

  List<List<String>> rowsOf(String page) => [
    for (final row in RegExp(r'<w:tr>.*?</w:tr>').allMatches(page)) texts(row[0]!),
  ];

  test('the known answers of the rehearsal', () {
    final table = ReportTable(knownAnswers, appWords);
    final file = sessionWord(table);
    keepExample('known-answers.docx', file);
    final page = pageOf(file);
    expect(rowsOf(page), [
      ['Tag', 'Animal', 'Weight, kg', 'Vaccine'],
      ['0017', 'Bonsmara cow', '348.5', 'Given'],
      ['17', 'Angus heifer', '312', 'Skipped'],
      ['Vaccine skipped: Needs review'],
      ['Average of 2', '330', ''],
    ]);
    expect(
      texts(page),
      containsAllInOrder(['Group 1', '2 cattle', 'Môreson, 4 January 2027', 'Camp Hoë Kamp']),
    );
    expect(texts(page), containsAllInOrder([table.bottles.single, 'Recorded by Zoë', 'Signed', 'Date']));
  });

  test('100 cattle, with the headings on every page', () {
    final table = ReportTable(manyCattle, appWords);
    final file = sessionWord(table);
    keepExample('many-cattle.docx', file);
    final page = pageOf(file);
    final notes = table.rows.where((row) => row.note != null).length;
    expect(rowsOf(page), hasLength(1 + 100 + notes + 1));
    expect('<w:tblHeader/>'.allMatches(page), hasLength(1));
    expect('<w:cantSplit/>'.allMatches(page), hasLength(rowsOf(page).length));
    expect(texts(page), contains('Not done: Weight 3, Vaccine 3'));
  });

  test('a page with seven jobs lies on its side', () {
    final file = sessionWord(ReportTable(sevenJobs, appWords));
    keepExample('seven-jobs.docx', file);
    final page = pageOf(file);
    expect(page, contains('<w:pgSz w:w="16838" w:h="11906" w:orient="landscape"/>'));
    expect(rowsOf(page)[1], [
      '0017', 'Bonsmara cow', 'Group 1', '351', 'Damaged', '3', 'Pregnant, due Jun 2027', //
      'Check again, hoof, limps on the left side', '6.5 ml, batch W1', 'Given, batch 007',
    ]);
    final widths = [
      for (final width in RegExp(r'<w:gridCol w:w="(\d+)"').allMatches(page)) int.parse(width[1]!),
    ];
    expect(widths.reduce((a, b) => a + b), inInclusiveRange(15000, 15024), reason: 'it fills the page');
    expect(pageOf(sessionWord(ReportTable(knownAnswers, appWords))), isNot(contains('landscape')));
  });

  test('ten jobs still fit, with the mark in words', () {
    final file = sessionWord(ReportTable(tenJobs, appWords));
    keepExample('ten-jobs.docx', file);
    final rows = rowsOf(pageOf(file));
    expect(rows.first, hasLength(13));
    expect(rows[1].sublist(8, 11), ['KB3, tattoo', '–', '–']);
    expect(rows.firstWhere((row) => row.first == '204').sublist(8, 11), [
      'KB3, tattoo',
      'Castrated',
      'Skipped',
    ]);
  });
}
