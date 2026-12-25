import 'package:flutter/material.dart' hide FormField;
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/attention.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/farm.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/jobs/all_jobs.dart';
import 'package:stockman/farm/sessions.dart';
import 'package:stockman/screens/look/form_rows.dart';

import 'day_steps.dart';
import 'pictures.dart';
import 'screens/start/open_app.dart' show anna, openFarm, openStockMan;
import 'screens/work/pick_bottle_test.dart' show fillIn, pick;
import 'stand_ins.dart';

/// All seventeen common jobs on one farm day, on the real pages. In the middle the app is closed, and at
/// the end everything is there once.
void main() {
  setUpAll(loadFonts);

  /// Fills in the line of a form with this title.
  Future<void> fill(WidgetTester tester, String title, String words) async {
    final field = find.descendant(
      of: find.byWidgetPredicate((widget) => widget is FormField && widget.title == title),
      matching: find.byType(TextField),
    );
    await tester.ensureVisible(field);
    await tester.enterText(field, words);
    await tester.pumpAndSettle();
  }

  /// The message with Undo goes away by itself.
  Future<void> afterUndo(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 11));
    await tester.pumpAndSettle();
  }

  Future<void> openCard(WidgetTester tester, String tag) async {
    await tapOn(tester, find.byTooltip('Find a tag number'));
    await tester.enterText(find.byType(TextField), tag);
    await tester.pumpAndSettle();
    await tapOn(tester, find.text(tag).first);
  }

  Future<void> toWork(WidgetTester tester) async {
    while (find.text('Work').evaluate().isEmpty) {
      await goBack(tester);
    }
    await tapOn(tester, 'Work');
  }

  for (final (width, height, text) in [(360.0, 780.0, 1.0), (320.0, 600.0, 1.3)]) {
    testWidgets('all seventeen jobs on one day, $width by $height with letters $text', (tester) async {
      onPhone(tester, width: width, height: height, text: text);
      final files = MemoryFiles(), account = await anna();
      Future<void> openApp() => openStockMan(tester, files: files, account: account);
      Farm farm() => openFarm(tester).farm;
      Animal tagged(String tag) => [...farm().cattle, ...farm().gone].firstWhere((one) => one.tag == tag);
      await openApp();
      await tapOn(tester, 'Try a sample farm');
      await tapOn(tester, 'Work');

      // 1 to 7. One session of Group 2 with everything that is done at the crush.
      await tapOn(tester, 'Start new session');
      await tapOn(tester, 'Group 2');
      for (final job in ['Weigh', 'Ear tags', 'Condition', 'Pregnancy', 'Inspect', 'Deworm', 'Vaccinate']) {
        await tapOn(tester, job);
      }
      // The wormer is new on this phone, and the vaccine was used before.
      await tapOn(tester, find.text('Choose the bottle').first);
      await tapOn(tester, 'Sample Wormer');
      await fillIn(tester, 'Batch', 'W1');
      await pick(tester, 'Month', 'Jun');
      await pick(tester, 'Year', '2028');
      await tapOn(tester, 'It matches the bottle');
      await tapOn(tester, 'Use this bottle');
      await tapOn(tester, 'Choose the bottle');
      await tapOn(tester, 'Sample Vaccine');
      await tapOn(tester, 'It matches the bottle');
      await tapOn(tester, 'Use this bottle');
      await tapOn(tester, 'Start with 5 cattle');
      await tapOn(tester, find.text('0042').first);
      await typeKeys(tester, '293');
      await tapOn(tester, 'Readable');
      await tapOn(tester, find.descendant(of: find.byType(InkWell), matching: find.text('3')));
      await tapOn(tester, 'Pregnant');
      await tapOn(tester, 'OK');
      await tapOn(tester, 'Save 293 kg for 0042');
      await tapOn(tester, find.text('Give to 0042').first);
      await tapOn(tester, 'Use 6 ml');
      await tapOn(tester, 'Yes, dewormer given');
      await tapOn(tester, 'Give to 0042');
      await tapOn(tester, 'Yes, vaccine given');
      await tapOn(tester, 'Finish session');
      await tapOn(tester, 'Animal absent');
      await tapOn(tester, find.textContaining(RegExp(r'^Skip \d+ and finish')));
      await tapOn(tester, 'Done');

      // 8. The lame animal of the sample farm is better, and another one is treated.
      await tapOn(tester, 'Work');
      await tapOn(tester, find.textContaining('Lame'));
      await tapOn(tester, 'Check');
      await tapOn(tester, 'Better');
      await tapOn(tester, 'Save, better');
      await afterUndo(tester);
      await toWork(tester);
      await openCard(tester, '0021');
      await tapOn(tester, 'Treat');
      await tapOn(tester, 'Eye');
      await tapOn(tester, 'Sample Eye');
      await tapOn(tester, 'Use 5 ml');
      await tapOn(tester, '3 days');
      await tapOn(tester, '5 ml Sample Eye for 0021');
      await tapOn(tester, 'Yes, medicine given');
      await afterUndo(tester);
      await toWork(tester);

      // 9 and 10. A new tag, and one that is missing.
      await openCard(tester, '17');
      await tapOn(tester, 'New tag');
      await typeKeys(tester, '175');
      await tapOn(tester, 'Lost');
      await tapOn(tester, 'Give 17 the tag 175');
      await afterUndo(tester);
      await toWork(tester);
      await openCard(tester, '0023');
      await tapOn(tester, 'Missing');
      await tapOn(tester, 'Mark 0023 as missing');
      await afterUndo(tester);
      await toWork(tester);

      // 11. One died.
      await openCard(tester, '0034');
      await tapOn(tester, 'Death');
      await tapOn(tester, 'Illness');
      await tapOn(tester, 'Record the death of 0034');
      await tapOn(tester, 'Yes, 0034 died');
      await afterUndo(tester);
      await toWork(tester);

      // The phone stops, and goes on without anything twice.
      await openApp();

      // 12 to 14. Group 3 is moved, dipped and counted.
      await tapOn(tester, 'Work');
      await tapOn(tester, 'Move a group');
      await tapOn(tester, find.text('Group 3').first);
      await tapOn(tester, 'House');
      await tapOn(tester, 'Move Group 3 to House');
      await afterUndo(tester);
      await toWork(tester);
      await tapOn(tester, 'Dip');
      await tapOn(tester, 'Group 3');
      await tapOn(tester, 'Sample Dip');
      await tapOn(tester, 'Dip 7 cattle');
      await tapOn(tester, 'Yes, dipped');
      await afterUndo(tester);
      await tapOn(tester, 'Count');
      await tapOn(tester, 'Group 3');
      await fillIn(tester, 'Cattle counted', '7');
      await tapOn(tester, 'Save 7 for Group 3');
      await tapOn(tester, 'Done');
      await afterUndo(tester);

      // 15 to 17. A calf is born, two cattle are bought and one is sold.
      await tapOn(tester, 'Birth');
      await tapOn(tester, find.widgetWithText(OutlinedButton, 'Choose the mother'));
      await tester.enterText(find.byType(TextField).last, '0008');
      await tester.pumpAndSettle();
      await tapOn(tester, find.text('0008').last);
      await tapOn(tester, 'Heifer');
      await fill(tester, 'Tag', 'C-20');
      await tapOn(tester, 'Save heifer calf for 0008');
      await afterUndo(tester);
      await tapOn(tester, 'Buy cattle');
      final tag = find.widgetWithText(TextField, 'Tag number');
      await tester.ensureVisible(tag);
      await tester.enterText(tag, '0450');
      await tester.pumpAndSettle();
      await tapOn(tester, 'Heifer');
      await tapOn(tester, find.widgetWithText(OutlinedButton, 'Add'));
      await fill(tester, 'Bought from', 'Sample Stud');
      await tapOn(tester, 'Group 2');
      await tapOn(tester, 'Add 0450 to Group 2');
      await tapOn(tester, 'Yes, add 0450');
      await afterUndo(tester);
      await tapOn(tester, 'Sell cattle');
      await tapOn(tester, '0011');
      await tapOn(tester, 'Use 1 animal');
      await tapOn(tester, 'Farmer');
      await fill(tester, 'Name', 'Sample Farmer');
      await tapOn(tester, 'Sell 0011');
      await tapOn(tester, 'Yes, sold');
      await afterUndo(tester);
      if (text == 1) await savePicture(tester, 'all-jobs-day-work');

      // Closed and opened once more, everything is there exactly once.
      await openApp();
      final now = farm(), session = now.sessions.first, cow = tagged('0042').id;
      for (final job in allJobs) {
        expect(session.result(cow, job), isNotNull, reason: job.id);
      }
      expect(session.open, isFalse);
      Iterable<String> did(String tag) => now.history(tagged(tag).id).map((record) => record.kind);
      for (final (tag, kind) in [
        ('0203', 'check-answered'),
        ('0021', 'treated'),
        ('175', 'tag-changed'),
        ('0023', 'missing'),
        ('0034', 'died'),
        ('0063', 'dipped'),
        ('0008', 'born'),
        ('C-20', 'born'),
        ('0450', 'bought'),
        ('0011', 'sold'),
      ]) {
        expect(did(tag).where((one) => one == kind), hasLength(1), reason: '$tag $kind');
      }
      final three = now.groups.singleWhere((group) => group.name == '3');
      expect((now.campName(three.camp), now.countOf(three.id)), ('House', null));
      expect(now.records.where((record) => record.kind == 'counted'), hasLength(1));
      // 100, with a calf and a heifer more, and one sold and one dead.
      expect(now.cattle, hasLength(100));
      expect(now.cattle.where((animal) => animal.tag == '17'), isEmpty);
    });
  }
}
