import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/jobs/weigh.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/farm/session_report.dart';
import 'package:stockman/farm/sessions.dart';

import 'pictures.dart';
import 'screens/work/correct_test.dart';
import 'screens/work/session_page_test.dart';
import 'stand_ins.dart';

/// One morning at the crush from the first tap to the Excel file, with the real checks and report. Every
/// kind of mistake is in it, and each must still be found at the end.
void main() {
  setUpAll(loadFonts);

  for (final profile in [Profile.farmer, Profile.worker]) {
    testWidgets('a ${profile.name} does a whole session with mistakes', (tester) async {
      onPhone(tester);
      final files = MemoryFiles(), exported = <String, Uint8List>{};
      await openWork(
        tester,
        profile: profile,
        // The vaccine was used before, so its label is known.
        fill: (book) async {
          final session = await startBoth(book);
          await book.discardSession(session, reason: 'Started by mistake');
        },
        files: files,
        saved: exported,
      );
      await tap(tester, 'Start new session');
      await tap(tester, 'Group 2');
      await tap(tester, 'Weigh');
      await tap(tester, 'Vaccinate');
      await tap(tester, 'Choose the bottle');
      await tap(tester, 'Sample Vaccine');
      await tap(tester, 'It matches the bottle');
      await tap(tester, 'Use this bottle');
      await tap(tester, 'Start with 5 cattle');

      // 0011: a weight that looks wrong is typed twice, and corrected twice afterwards.
      await openAnimal(tester, '0011');
      await type(tester, '748');
      await tap(tester, 'Save 748 kg for 0011');
      await type(tester, '748');
      await tap(tester, 'Save 748 kg for 0011');
      for (final (weight, reason) in [('458', 'Entered wrong'), ('448', 'Checked again')]) {
        await change(tester);
        await type(tester, weight);
        await tap(tester, 'Change to $weight kg for 0011');
        await tap(tester, reason);
        await tap(tester, 'Change 0011 to $weight kg');
      }
      await giveTo(tester, '0011');

      // 0017: the dose was ticked by mistake, and given later.
      await openAnimal(tester, '0017');
      await giveTo(tester, '0017');
      await change(tester);
      await tap(tester, 'Tapped by mistake');
      await tap(tester, 'Mark 0017 as not given');
      await type(tester, '348.5');
      await tap(tester, 'Save 348.5 kg for 0017');

      // The app is closed in between, and nothing is lost.
      await openWork(tester, files: files, saved: exported);
      await tap(tester, 'Continue Group 2, 1 of 5 done');
      await openAnimal(tester, '0017');
      expect(find.text('Tick removed: Tapped by mistake'), findsOneWidget);
      await giveTo(tester, '0017');

      // 17: its dose was a mistake and is not given again.
      await openAnimal(tester, '17');
      await giveTo(tester, '17');
      await change(tester);
      await tap(tester, 'Wrong animal');
      await tap(tester, 'Mark 17 as not given');
      await type(tester, '309');
      await tap(tester, 'Save 309 kg for 17');
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();

      // 0460 is not in the herd yet.
      await tester.tap(find.byTooltip('Find a tag number').hitTestable());
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '0460');
      await tester.pumpAndSettle();
      await tap(tester, 'Add 0460 as a new animal');
      await tap(tester, 'Add 0460 and record');
      await type(tester, '300');
      await tap(tester, 'Save 300 kg for 0460');
      await giveTo(tester, '0460');

      // 44 is skipped by hand, N-02 when finishing.
      await openAnimal(tester, '44');
      for (final job in ['weight', 'vaccine']) {
        await tester.tap(find.bySemanticsLabel('Skip $job'));
        await tester.pumpAndSettle();
        await tap(tester, 'Animal absent');
        await tap(tester, 'Skip $job for 44');
      }
      await tap(tester, 'Finish session');
      expect(find.text('4 done, 1 not done, 1 skipped', findRichText: true), findsOneWidget);
      expect(find.text('3 done, 2 not done, 1 skipped', findRichText: true), findsOneWidget);
      await note(tester, 'Too dark');
      await tap(tester, 'Skip 3 and finish');
      expect(find.text('Session finished'), findsOneWidget);

      final farm = bookOf(tester).farm, report = SessionReport.of(farm, farm.sessions.first.id);
      expect(
        [
          for (final row in report.rows)
            '${row.tag}: ${[
              for (final result in row.results) [result.outcome.name, if (result.value != null) result.value, if (result.earlier.isNotEmpty) 'was ${result.earlier.join(', ')}', if (result.reason != null) '(${result.reason})'].join(' '),
            ].join('; ')}',
        ],
        [
          '0011: done 448.0 was 748.0, 458.0 (Entered wrong, Checked again); done',
          '17: done 309.0; skipped was null (Wrong animal, Too dark)',
          '0017: done 348.5; done was null (Tapped by mistake)',
          '44: skipped (Animal absent); skipped (Animal absent)',
          '0460: done 300.0; done',
          'N-02: skipped (Too dark); skipped (Too dark)',
        ],
      );
      final noSlaughter = {
        for (final animal in farm.cattle)
          if (animal.noSlaughterUntil != null) animal.tag,
      };
      expect(noSlaughter, {
        '0011',
        '0017',
        '0460',
      }, reason: 'only a dose that counts keeps it from slaughter');
      expect(farm.lastWeight(idOf(bookOf(tester), '0011'))!.data[Weigh.grams], 448000);

      await tap(tester, 'Excel');
      final sheet = utf8.decode(
        ZipDecoder().decodeBytes(exported.values.single).findFile('xl/worksheets/sheet1.xml')!.content,
      );
      for (final words in ['0011', '448', '748', 'Checked again', 'Tapped by mistake', 'Too dark']) {
        expect(sheet, contains(words));
      }
    });
  }
}

Future<void> giveTo(WidgetTester tester, String tag) async {
  await tap(tester, 'Give to $tag');
  await tap(tester, 'Yes, vaccine given');
}
