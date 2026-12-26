import 'start/open_app.dart';
import 'people/two_phones.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/jobs/weigh.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/farm/record.dart';
import 'package:stockman/farm/sessions.dart';
import 'package:stockman/screens/app.dart';
import 'package:stockman/screens/farm_scope.dart';
import 'package:stockman/screens/look/ear_tag.dart';
import 'package:stockman/screens/look/header.dart';
import 'package:stockman/screens/words/session_words.dart';
import 'package:stockman/storage/farm_files.dart';

import '../pictures.dart';
import '../stand_ins.dart';

const _me = FarmOnPhone(farm: 'farm', person: 'anna', device: 'phone-a');

/// Opens the app on a farm that is on the phone already. [fill] puts something in it first.
Future<void> openApp(
  WidgetTester tester, {
  Future<void> Function(FarmBook book)? fill,
  bool sample = true,
  PickFile? pickFile,
  TakePhoto? takePhoto,
}) async {
  final files = MemoryFiles();
  final book = await openBook(await files.open(_me));
  await book.startFarm(name: 'Sample Farm', personName: 'Anna', sample: sample);
  await fill?.call(book);
  final phone = testPhone(files: files, pickFile: pickFile, takePhoto: takePhoto);
  await files.remember(phone.account.user!.id, _me);

  await tester.pumpWidget(StockMan(key: UniqueKey(), phone: phone));
  await tester.pumpAndSettle();
  // Pictures from the app need real time.
  await tester.runAsync(
    () => precacheImage(
      const AssetImage('assets/images/sample_farm.jpg'),
      tester.element(find.byType(FarmPages)),
    ),
  );
  await tester.pumpAndSettle();
}

/// The invented farm of the design: 78 cattle, 6 groups and 5 cattle without one.
Future<void> designFarm(FarmBook book) async {
  final groups = <String>[];
  for (final (index, camp) in ['Ridge', 'Valley', 'River', 'Hill', 'North', 'South'].indexed) {
    groups.add(await book.addGroup('${index + 1}', camp: await book.addCamp(camp)));
  }
  NewAnimal animal(String tag, String colour, String kind, int group) =>
      NewAnimal(tag: tag, colour: colour, kind: kind, group: group == 0 ? null : groups[group - 1]);
  await book.addCattle([
    animal('0008', 'blue', 'cow', 1),
    animal('0011', 'blue', 'cow', 2),
    animal('0014', 'green', 'heifer', 1),
    animal('0017', 'blue', 'cow', 1),
    animal('17', 'yellow', 'heifer', 2),
    animal('B-04', 'blue', 'bull', 1),
    animal('N-02', 'yellow', 'cow', 2),
    for (var i = 0; i < 71; i++)
      animal(
        '0${100 + i}',
        ['blue', 'yellow', 'green'][i % 3],
        ['cow', 'cow', 'steer', 'calf', 'heifer'][i % 5],
        i < 5 ? 0 : 1 + i % 6,
      ),
  ]);
}

Future<void> joinAsWorker(FarmBook book) => book.save(
  Act.changePeople,
  (_) => Entry('profile-changed', changes: [Change('anna', What.profile, Profile.worker.name)]),
);

Future<void> goTo(WidgetTester tester, String page) async {
  await tester.tap(find.text(page).last);
  await tester.pumpAndSettle();
}

Finder button(String words) => find.widgetWithText(FilledButton, words);

void main() {
  setUpAll(loadFonts);

  for (final (width, height, text) in [
    (360.0, 780.0, 1.0),
    (360.0, 780.0, 1.3),
    (320.0, 600.0, 1.0),
    (320.0, 600.0, 1.3),
  ]) {
    // Flutter itself fails the test when something does not fit.
    testWidgets('all pages fit at $width wide with text $text times', (tester) async {
      onPhone(tester, width: width, height: height, text: text);
      // Real shadows in the pictures.
      debugDisableShadows = false;
      await openApp(tester, fill: designFarm);
      final normal = width == 360 && text == 1, small = width == 320 && text == 1.3;
      Future<void> picture(String page) async {
        if (normal) await savePicture(tester, 'look-and-pages-$page');
        if (small) await savePicture(tester, 'look-and-pages-$page-small');
      }

      expect(find.text('Sample Farm'), findsOneWidget);
      expect(find.text('78 cattle, 6 groups'), findsOneWidget);
      await picture('farm');
      await tester.drag(find.byType(ListView), const Offset(0, -2000));
      await tester.pumpAndSettle();
      expect(find.text('Group 6').hitTestable(), findsOneWidget);

      await goTo(tester, 'Work');
      expect(button('Start new session'), findsOneWidget);
      await picture('work');

      await goTo(tester, 'Herd');
      expect(find.text('5 without a group'), findsOneWidget);
      await picture('herd');

      await tester.tap(find.byTooltip('Groups and camps'));
      await tester.pumpAndSettle();
      expect(find.text('New group').hitTestable(), findsOneWidget);
      await picture('sheet');
      debugDisableShadows = true;
    });
  }

  testWidgets('a search on any page puts the exact tag first', (tester) async {
    await openApp(tester, fill: designFarm);
    for (final page in ['Farm', 'Work', 'Herd']) {
      await goTo(tester, page);
      await tester.tap(find.byTooltip('Find a tag number').hitTestable());
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '17');
      await tester.pumpAndSettle();
      final tags = tester.widgetList<EarTag>(find.byType(EarTag).hitTestable()).map((one) => one.tag);
      expect(tags.take(2), ['17', '0017']);

      await tester.enterText(find.byType(TextField), '999');
      await tester.pumpAndSettle();
      expect(find.text('No 999 here'), findsOneWidget);
      await tester.tap(find.byTooltip('Close search'));
      await tester.pumpAndSettle();
      expect(find.byType(FindHeader), findsNothing);
    }
  });

  testWidgets('Work goes on with my open session and shows what is done', (tester) async {
    onPhone(tester);
    late Session session;
    await openApp(
      tester,
      fill: (book) async {
        await designFarm(book);
        final id = await book.startSession(groups: [book.farm.groups[1].id], jobs: [const Weigh()]);
        session = book.farm.session(id)!;
        await book.record(id, session.animals.first, const Weigh(), {Weigh.grams: 285500});
      },
    );
    await goTo(tester, 'Work');
    expect(button('Start new session'), findsNothing);
    final goOn = button('Continue Group 2, 1 of ${session.animals.length} done');
    await tester.tap(goOn);
    await tester.pumpAndSettle();
    expect(find.text('285.5'), findsOneWidget);
  });

  testWidgets('an empty farm says what comes first', (tester) async {
    onPhone(tester);
    await openApp(tester, sample: false);
    expect(find.text('No cattle yet'), findsOneWidget);
    expect(find.text('Groups and camps'), findsNothing);
    await savePicture(tester, 'look-and-pages-empty');
    await tester.tap(find.text('Add your cattle'));
    await tester.pumpAndSettle();
    expect(find.text('Add cattle'), findsOneWidget);
  });

  testWidgets('a worker sees no button for what a worker may not do', (tester) async {
    await openApp(
      tester,
      fill: (book) async {
        await designFarm(book);
        await joinAsWorker(book);
      },
    );
    await goTo(tester, 'Work');
    expect(button('Start new session'), findsOneWidget);
    await goTo(tester, 'Herd');
    expect(find.byTooltip('Add cattle'), findsNothing);
    expect(find.byTooltip('Groups and camps'), findsNothing);
    expect(find.text('Put in a group'), findsNothing);
  });

  test('a session is called after its groups', () async {
    final book = await openBook(MemoryStore());
    await book.startFarm(name: 'Sample Farm', personName: 'Anna', sample: true);
    await designFarm(book);
    await book.addGroup('Weaners');
    final groups = {for (final group in book.farm.groups) group.name: group.id};
    Future<String> nameOf(List<String> names) async {
      final id = await book.startSession(
        groups: [for (final name in names) groups[name]!],
        jobs: [const Weigh()],
      );
      return sessionName(book.farm, book.farm.session(id)!);
    }

    expect(await nameOf(['1']), 'Group 1');
    expect(await nameOf(['1', '2', '3']), 'Groups 1, 2 and 3');
    expect(await nameOf(['1', 'Weaners']), '2 groups');
    expect(await nameOf(['1', '2', '3', '4']), '4 groups');
  });

  group('sharing', () {
    int contacts(Someone person) => person.service.calls.where((call) => call == 'fetch').length;

    testWidgets('stops while the app is not on the screen, and goes on at once after that', (tester) async {
      final (anna, _) = await farmOfTwo(tester);
      final before = contacts(anna);
      await tester.pump(const Duration(seconds: 16));
      expect(contacts(anna), greaterThan(before));

      for (final state in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pump();
      final away = contacts(anna);
      await tester.pump(const Duration(minutes: 10));
      expect(contacts(anna), away);

      for (final state in [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pump();
      expect(contacts(anna), away + 1);
    });

    testWidgets('of the last farm stops when another one opens', (tester) async {
      final (anna, _) = await farmOfTwo(tester);
      final last = openFarm(tester);
      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
      await tap(tester, 'Another farm');
      await tap(tester, 'Go to my own farm');
      await type(tester, 'Name of your farm', 'Doornhoek');
      await tap(tester, 'Start');
      expect(openFarm(tester), isNot(last));
      final before = contacts(anna);
      await tester.pump(const Duration(minutes: 5));
      expect(contacts(anna), before);
    });
  });
}
