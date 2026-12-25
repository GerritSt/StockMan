import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/details.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/jobs/brand.dart';
import 'package:stockman/farm/jobs/castrate.dart';
import 'package:stockman/farm/jobs/dehorn.dart';
import 'package:stockman/farm/jobs/job.dart';
import 'package:stockman/farm/sessions.dart';

import '../../day_steps.dart';
import '../../pictures.dart';
import '../../stand_ins.dart';
import 'session_page_test.dart' show bookOf, button, canTap, idOf, openAnimal, openWork, sessionOf;

const brand = Brand(), castrate = Castrate(), dehorn = Dehorn();

/// Nothing can be tapped for a moment after something was saved.
Future<void> tap(WidgetTester tester, Object what) async {
  await tapOn(tester, what);
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pumpAndSettle();
}

/// Group 3 with 31 and 031, that are heifer calves, and 032 and 036, that are bull calves.
Future<void> calves(FarmBook book) async {
  final group = await book.addGroup('3', camp: book.farm.camps.first);
  await book.addCattle([
    for (final tag in ['31', '031', '032', '036'])
      NewAnimal(tag: tag, colour: 'yellow', kind: 'calf', group: group),
  ]);
  for (final (tag, kind) in [('31', heiferCalf), ('031', heiferCalf), ('032', bullCalf), ('036', bullCalf)]) {
    await book.fixDetail(idOf(book, tag), Detail.kind, kind);
  }
}

void main() {
  setUpAll(loadFonts);

  Session session(WidgetTester tester) => sessionOf(tester);
  bool done(WidgetTester tester, String tag, Job job) =>
      session(tester).result(idOf(bookOf(tester), tag), job) != null;

  Future<MemoryStore> start(WidgetTester tester, {String mark = 'KB3'}) async {
    final store = await openWork(tester, fill: calves);
    await tap(tester, 'Start new session');
    await tap(tester, 'Group 3');
    for (final job in ['Brand', 'Castrate', 'Dehorn']) {
      await tap(tester, job);
    }
    expect(canTap(tester, 'Type the mark of the farm'), isFalse);
    await tester.enterText(find.byType(TextField), mark);
    await tester.pumpAndSettle();
    return store;
  }

  testWidgets('all three jobs are done, each with one tap that names the job and the tag', (tester) async {
    onPhone(tester);
    final store = await start(tester, mark: 'kb3');
    await savePicture(tester, 'crush-start');
    await tap(tester, 'Start with 4 cattle');
    await savePicture(tester, 'crush-columns');

    await openAnimal(tester, '31');
    expect(find.textContaining('castrated'), findsNothing, reason: 'it is a heifer');
    await savePicture(tester, 'crush-heifer');
    final before = store.own.length;
    // Two quick taps save it once, and never reach the next job.
    await tester.tap(button('31 is branded KB3'));
    await tester.tap(button('31 is branded KB3'), warnIfMissed: false);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(store.own, hasLength(before + 1));
    expect((done(tester, '31', brand), done(tester, '031', brand)), (true, false));
    expect(find.text('KB3'), findsWidgets);
    await tap(tester, '31 is dehorned');
    expect(find.text('31 is dehorned'), findsNothing, reason: 'the last job closes the popup');

    await openAnimal(tester, '032');
    for (final words in ['032 is branded KB3', '032 is castrated']) {
      await tap(tester, words);
    }
    await savePicture(tester, 'crush-bull');
    await tap(tester, '032 is dehorned');
    expect(bookOf(tester).farm.detail(idOf(bookOf(tester), '032'), Detail.kind), steerCalf);

    await openAnimal(tester, '036');
    await tap(tester, '036 is branded KB3');
    await tap(tester, find.bySemanticsLabel('Skip dehorn'));
    expect(find.text('Why skip dehorning for 036?'), findsOneWidget);
    await tap(tester, 'No horns');
    await tap(tester, 'Skip dehorning for 036');
    await tap(tester, '036 is castrated');
    await savePicture(tester, 'crush-done');
    expect(session(tester).left(brand), 1);
    expect(session(tester).skip(idOf(bookOf(tester), '036'), dehorn)!.reason, 'No horns');
  });

  testWidgets('a wrong tap is taken back with a reason, and a skipped job can still be done', (tester) async {
    onPhone(tester);
    await start(tester);
    await tap(tester, 'Start with 4 cattle');
    await openAnimal(tester, '032');
    await tap(tester, '032 is castrated');
    await tap(tester, 'Change');
    expect(find.text('Why is 032 not castrated after all?'), findsOneWidget);
    await tap(tester, 'Wrong animal');
    await tap(tester, 'Mark 032 as not castrated');
    expect(done(tester, '032', castrate), isFalse);
    expect(find.text('Not castrated: Wrong animal'), findsOneWidget);

    await tap(tester, find.bySemanticsLabel('Skip castrate'));
    await tap(tester, 'Later');
    await tap(tester, 'Skip castrating for 032');
    await tap(tester, 'Change');
    expect(done(tester, '032', castrate), isFalse, reason: 'Change alone does nothing');
    await tap(tester, find.bySemanticsLabel('Keep castrate'));
    expect(find.text('Skipped'), findsOneWidget);
    await tap(tester, 'Change');
    await tap(tester, '032 is castrated');
    expect(done(tester, '032', castrate), isTrue);
  });

  testWidgets('a phone that can\'t write says so, and nothing is done', (tester) async {
    onPhone(tester);
    final store = await start(tester);
    await tap(tester, 'Start with 4 cattle');
    await openAnimal(tester, '032');
    store.fails = true;
    await tap(tester, '032 is castrated');
    expect(find.textContaining('Not saved'), findsOneWidget);
    store.fails = false;
    await tap(tester, '032 is castrated');
    expect(find.textContaining('Not saved'), findsNothing);
    expect(done(tester, '032', castrate), isTrue);
  });

  testWidgets('the mark is remembered, can be changed, and stands on an animal that has it', (tester) async {
    onPhone(tester);
    await start(tester, mark: 'KB8');
    await tap(tester, 'Start with 4 cattle');
    await openAnimal(tester, '31');
    await tap(tester, '31 is branded KB8');
    await tap(tester, find.byTooltip('Close'));
    await tap(tester, find.byTooltip('More'));
    await tap(tester, 'Change the mark KB8');
    expect(find.textContaining('keeps KB8'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'KB3');
    await tester.pumpAndSettle();
    await savePicture(tester, 'crush-change-mark');
    await tap(tester, 'Use KB3 from now on');
    await openAnimal(tester, '031');
    await tap(tester, '031 is branded KB3');
    final book = bookOf(tester), id = session(tester).id;
    await book.finishSession(id, reason: 'Later');
    final next = await book.startSession(
      groups: [book.farm.groups.last.id],
      jobs: const [brand, dehorn],
      mark: book.farm.lastMark,
    );
    expect(book.farm.session(next)!.mark!.text, 'KB3');
    expect(book.farm.session(next)!.left(brand), 2);
  });

  for (final (width, height, text) in const [(360.0, 780.0, 1.3), (320.0, 600.0, 1.0), (320.0, 600.0, 1.3)]) {
    testWidgets('it fits $width by $height with text $text', (tester) async {
      onPhone(tester, width: width, height: height, text: text);
      await start(tester);
      expect(tester.takeException(), isNull);
      await savePicture(tester, 'crush-start-${width.round()}-$text');
      await tap(tester, 'Start with 4 cattle');
      await openAnimal(tester, '032');
      await tap(tester, '032 is branded KB3');
      await savePicture(tester, 'crush-bull-${width.round()}-$text');
      await tap(tester, '032 is castrated');
      await tap(tester, '032 is dehorned');
      expect(tester.takeException(), isNull);
      expect(session(tester).left(castrate), 1);
    });
  }
}
