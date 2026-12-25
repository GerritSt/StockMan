import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/session_report.dart';
import 'package:stockman/output/report_table.dart';
import 'package:stockman/output/session_pdf.dart';
import 'package:stockman/words/words.dart';

import 'known_answers.dart';

void main() {
  /// The words on each page, in the order in which they were drawn. The footer of a page comes first.
  List<String> pagesOf(List<int> file) {
    final all = latin1.decode(file);
    final pages = <String>[];
    for (final part in RegExp(
      r'/FlateDecode[^>]*>>\s*stream\r?\n(.*?)endstream',
      dotAll: true,
    ).allMatches(all)) {
      final drawn = latin1.decode(zlib.decode(latin1.encode(part[1]!)));
      final words = [for (final word in RegExp(r'\[\((.*?)\)\]TJ').allMatches(drawn)) word[1]!];
      if (words.isNotEmpty) pages.add(words.join(' '));
    }
    return pages;
  }

  test('the known answers of the rehearsal', () async {
    final file = await sessionPdf(ReportTable(knownAnswers, appWords));
    keepExample('known-answers.pdf', file);
    final page = pagesOf(file).single;
    expect(page, contains('Page 1 of 1'));
    expect(page, contains('Group 1 Môreson, 4 January 2027 2 cattle Camp Hoë Kamp'));
    expect(page, contains('Vaccine: Sample, batch 007, expires June 2027'));
    expect(page, contains('0017 Bonsmara cow 348.5 Given 17 Angus heifer 312 Skipped'));
    expect(page, contains('Vaccine skipped: Needs review Average of 2 330 Recorded by Zoë Signed Date'));
  });

  test('it prints in the language of the phone', () async {
    language = Language.afrikaans;
    addTearDown(() => language = Language.english);
    final page = pagesOf(await sessionPdf(ReportTable(knownAnswers, appWords))).single;
    expect(page, contains(tr('Page {page} of {all}', {'page': 1, 'all': 1})));
    expect(page, contains('${tr('Group {name}', {'name': '1'})} Môreson, 4 Januarie 2027 2 beeste'));
    expect(page, contains('0017 Bonsmara-koei 348.5'));
    expect(page, isNot(contains('Recorded by')));
  });

  test('100 cattle take several pages, each with the headings and its number', () async {
    final file = await sessionPdf(ReportTable(manyCattle, appWords));
    keepExample('many-cattle.pdf', file);
    final pages = pagesOf(file);
    expect(pages.length, inInclusiveRange(4, 5));
    for (final (index, page) in pages.indexed) {
      expect(page, contains('Page ${index + 1} of ${pages.length}'));
      expect('Tag Animal Group Weight, kg Vaccine'.allMatches(page), hasLength(1));
    }
    final all = pages.join(' ');
    for (final row in manyCattle.rows) {
      expect('${row.tag} Bonsmara'.allMatches(all), hasLength(1));
    }
  });

  test('a sign that the printed letters lack is still seen', () async {
    const done = ReportResult(Outcome.done, value: 1);
    const skipped = ReportResult(Outcome.skipped, reason: 'Koos’ bakkie – “stuk” 🐄 ê');
    final file = await sessionPdf(ReportTable(oneAnimal(done, skipped), appWords));
    expect(pagesOf(file).single, contains('Koos\' bakkie - "stuk" ? ê'));
  });

  test('1,000 cattle still make a page', () async {
    final herd = SessionReport(
      farm: manyCattle.farm,
      day: manyCattle.day,
      groups: manyCattle.groups,
      people: manyCattle.people,
      jobs: manyCattle.jobs,
      rows: [for (var i = 0; i < 10; i++) ...manyCattle.rows],
    );
    expect(pagesOf(await sessionPdf(ReportTable(herd, appWords))).length, greaterThan(30));
  });

  test('a page with seven jobs lies on its side', () async {
    final file = await sessionPdf(ReportTable(sevenJobs, appWords));
    keepExample('seven-jobs.pdf', file);
    expect(latin1.decode(file), contains(RegExp(r'/MediaBox\s*\[0 0 841\.\d+ 595\.\d+\]')));
    expect(pagesOf(file).single, contains('204'));
  });

  test('ten jobs still fit on a page that lies on its side', () async {
    final file = await sessionPdf(ReportTable(tenJobs, appWords));
    keepExample('ten-jobs.pdf', file);
    expect(pagesOf(file).single, contains('Dehorn skipped: No horns'));
  });
}
