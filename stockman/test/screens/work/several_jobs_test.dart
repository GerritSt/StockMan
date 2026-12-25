import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/jobs/all_jobs.dart';
import 'package:stockman/farm/jobs/condition.dart';
import 'package:stockman/farm/jobs/ear_tag.dart';
import 'package:stockman/farm/jobs/inspect.dart';
import 'package:stockman/farm/jobs/job.dart';
import 'package:stockman/farm/jobs/pregnancy.dart';
import 'package:stockman/farm/jobs/weigh.dart';
import 'package:stockman/farm/medicine.dart';
import 'package:stockman/farm/record.dart';
import 'package:stockman/farm/sessions.dart';
import 'package:stockman/screens/look/ear_tag.dart';
import 'package:stockman/screens/look/look.dart';
import 'package:stockman/screens/work/save_entered.dart';

import '../../day_steps.dart';
import '../../pictures.dart';
import '../../stand_ins.dart';
import 'session_page_test.dart' show bookOf, button, canTap, idOf, openAnimal, openWork, sessionOf, type;

/// One session with all seven jobs, for both groups. 204 is a bull.
Future<String> startAll(FarmBook book) async {
  Future<Bottle> bottle(String job, String name, Label label) async => Bottle(
    product: await book.saveProduct(name: name, label: label),
    name: name,
    batch: '007',
    expires: '2027-05',
    label: label,
  );
  return book.startSession(
    groups: [for (final group in book.farm.groups) group.id],
    jobs: allJobs,
    bottles: {
      'deworm': await bottle(
        'deworm',
        'Sample Wormer',
        const Label(job: 'deworm', dose: 1000, perKg: 50, noSlaughter: 28),
      ),
      'vaccinate': await bottle(
        'vaccinate',
        'Sample Vaccine',
        const Label(job: 'vaccinate', dose: 2000, noSlaughter: 21),
      ),
    },
  );
}

/// The same with results, for the table.
Future<void> halfDone(FarmBook book) async {
  final id = await startAll(book);
  Future<void> all(String tag, int kg, String ear, int score, String pregnant, [String state = Inspect.ok]) =>
      book.recordAll(id, idOf(book, tag), {
        const Weigh(): {Weigh.grams: kg * 1000},
        const CheckEarTag(): {CheckEarTag.state: ear},
        const Condition(): {Condition.score: score},
        const Pregnancy(): {Pregnancy.state: pregnant},
        const Inspect(): {Inspect.state: state, if (state != Inspect.ok) Inspect.part: 'hoof'},
      });
  await all('0011', 448, CheckEarTag.readable, 3, Pregnancy.pregnant);
  await all('0017', 351, CheckEarTag.damaged, 2, Pregnancy.notPregnant, Inspect.checkAgain);
  await all('17', 312, CheckEarTag.readable, 4, Pregnancy.unsure);
}

void main() {
  setUpAll(loadFonts);

  Future<MemoryStore> open(WidgetTester tester, {Future<void> Function(FarmBook)? fill}) async {
    final store = await openWork(tester, fill: fill ?? startAll);
    await tapOn(tester, find.textContaining('Continue'));
    return store;
  }

  Data? data(WidgetTester tester, String tag, Job job) =>
      sessionOf(tester).result(idOf(bookOf(tester), tag), job)?.data;

  List<String> tagsInOrder(WidgetTester tester) => [
    for (final tag in tester.widgetList<EarTag>(find.byType(EarTag))) tag.tag,
  ];

  for (final (width, text) in [(320.0, 1.0), (320.0, 1.3), (360.0, 1.0), (412.0, 1.3)]) {
    testWidgets('one Save for everything at $width with text $text', (tester) async {
      onPhone(tester, width: width, height: width < 360 ? 600 : 780, text: text);
      final store = await open(tester);
      await openAnimal(tester, '0017');
      await type(tester, '351');
      await tapOn(tester, 'Readable');
      await tapOn(tester, find.descendant(of: find.byType(InkWell), matching: find.text('2')));
      await tapOn(tester, 'Pregnant');
      await tapOn(tester, 'Check again');
      expect(find.text('Choose what to check again'), findsOneWidget);
      expect(canTap(tester, 'Choose what to check again'), isFalse);
      // The line below it can be read on the grey button too.
      final below = find.descendant(of: find.byType(SaveEntered), matching: find.byType(Text)).last;
      expect(tester.widget<Text>(below).style!.color, Look.quiet);
      await tapOn(tester, 'Hoof');
      if (width == 360) await savePicture(tester, 'session-jobs-popup');
      final before = store.own.length;

      final save = button('Save 351 kg for 0017');
      expect(
        find.descendant(
          of: save,
          matching: find.text('Ear tag readable, condition 2, pregnant, inspection check again, hoof'),
        ),
        findsOneWidget,
      );
      await tester.tap(save);
      await tester.tap(save, warnIfMissed: false);
      await tester.pumpAndSettle();
      final saved = store.own.skip(before).toList();
      expect(saved, hasLength(5), reason: 'one for each job, and nothing twice');
      expect({for (final record in saved) record.about.first}, {idOf(bookOf(tester), '0017')});
      expect(data(tester, '0017', const Weigh()), {Weigh.grams: 351000});
      expect(data(tester, '0017', const Inspect()), {'state': 'check-again', 'part': 'hoof'});
      expect(find.text('5 of 7 jobs done'), findsOneWidget, reason: 'each dose has its own step');
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a bull is not asked for a pregnancy check', (tester) async {
    onPhone(tester);
    await open(tester);
    await openAnimal(tester, '204');
    expect(find.text('6 jobs to do'), findsOneWidget);
    expect(find.text('Not pregnant'), findsNothing);
    expect(find.text('Condition'), findsWidgets);
  });

  testWidgets('a choice is skipped with a reason and corrected with a reason', (tester) async {
    onPhone(tester);
    await open(tester);
    await openAnimal(tester, '17');
    await tapOn(tester, find.bySemanticsLabel('Skip pregnancy'));
    await tapOn(tester, 'Animal absent');
    await tapOn(tester, 'Skip pregnancy check for 17');
    expect(sessionOf(tester).skip(idOf(bookOf(tester), '17'), const Pregnancy()), isNotNull);

    await tapOn(tester, find.descendant(of: find.byType(InkWell), matching: find.text('4')));
    await tapOn(tester, 'Save condition 4 for 17');
    await tapOn(tester, find.widgetWithText(TextButton, 'Change').first);
    await tapOn(tester, find.descendant(of: find.byType(InkWell), matching: find.text('3')));
    await tapOn(tester, find.textContaining('Change to condition 3'));
    expect(find.text('4 to 3'), findsOneWidget);
    expect(data(tester, '17', const Condition()), {Condition.score: 4}, reason: 'the reason comes first');
    await tapOn(tester, 'Entered wrong');
    await tapOn(tester, 'Change 17 to condition 3');
    expect(data(tester, '17', const Condition()), {Condition.score: 3});
    expect(find.text('Was 4: Entered wrong'), findsOneWidget);

    await tapOn(tester, find.widgetWithText(TextButton, 'Change').first);
    await tapOn(tester, 'Remove condition');
    await tapOn(tester, 'Wrong animal');
    await tapOn(tester, 'Remove condition of 17');
    expect(data(tester, '17', const Condition()), isNull);
    expect(find.text('Save checks'), findsOneWidget, reason: 'it is to do again');
  });

  testWidgets('a weight and choices stay while a dose, a skip or the card is open', (tester) async {
    onPhone(tester);
    await open(tester);
    await openAnimal(tester, '0011');
    await type(tester, '448');
    await tapOn(tester, 'Damaged');
    await tapOn(tester, 'Something else for 0011');
    await goBack(tester);
    expect(button('Save 448 kg for 0011'), findsOneWidget);
    await goBack(tester);
    expect(find.text('Not saved for 0011'), findsOneWidget);
    expect(find.text('448 kg, ear tag damaged'), findsOneWidget);
    await goBack(tester);
    await tapOn(tester, button('Save 448 kg for 0011'));
    expect(data(tester, '0011', const CheckEarTag()), {CheckEarTag.state: CheckEarTag.damaged});
  });

  testWidgets('an odd weight is asked for again and the choices stay', (tester) async {
    onPhone(tester);
    final store = await open(tester);
    await openAnimal(tester, '0011');
    await tapOn(tester, 'Readable');
    await tapOn(tester, 'Add weight');
    await type(tester, '844');
    await tapOn(tester, button('Save 844 kg for 0011'));
    expect(
      store.own.where((record) => record.kind == 'weigh' && record.session == sessionOf(tester).id),
      isEmpty,
    );
    await type(tester, '844');
    await tapOn(tester, button('Save 844 kg for 0011'));
    expect(data(tester, '0011', const Weigh()), {Weigh.grams: 844000});
    expect(data(tester, '0011', const CheckEarTag()), {CheckEarTag.state: CheckEarTag.readable});
  });

  testWidgets('a tap on a heading sorts, and the tag stays in view', (tester) async {
    onPhone(tester);
    await open(tester, fill: halfDone);
    await savePicture(tester, 'session-jobs-table');
    await tester.tap(find.text('Ear tag'));
    await tester.pumpAndSettle();
    expect(tagsInOrder(tester).last, '17', reason: 'what is readable needs no look');
    await tester.tap(find.text('Weight'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.arrow_upward));
    await tester.pumpAndSettle();
    expect(tagsInOrder(tester).skip(3), ['0011', '0017', '17']);

    final tag = find.byWidgetPredicate((one) => one is EarTag && one.tag == '0011');
    final place = tester.getTopLeft(tag);
    await tester.drag(find.text('351'), const Offset(-250, 0));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(tag), place);
    expect(find.text('Vaccine').hitTestable(), findsOneWidget);
    await savePicture(tester, 'session-jobs-table-slid');
  });

  testWidgets('jobs are added to an open session, with their bottle', (tester) async {
    onPhone(tester);
    await open(
      tester,
      fill: (book) => book.startSession(groups: [book.farm.groups.first.id], jobs: [const Weigh()]),
    );
    await tapOn(tester, find.byTooltip('More'));
    await tapOn(tester, 'Add jobs');
    expect(canTap(tester, 'Choose the jobs'), isFalse);
    await tapOn(tester, 'Condition');
    await tapOn(tester, 'Deworm');
    expect(canTap(tester, 'Choose the dewormer bottle'), isFalse);
    await savePicture(tester, 'session-jobs-add');
    await tapOn(tester, 'Deworm');
    await tapOn(tester, 'Add condition');
    expect([for (final job in sessionOf(tester).jobs) job.id], ['weigh', 'condition']);
    expect(find.text('Condition'), findsOneWidget);
  });
}
