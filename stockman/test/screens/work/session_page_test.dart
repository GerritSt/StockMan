import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/breed.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/jobs/dose.dart';
import 'package:stockman/farm/jobs/vaccinate.dart';
import 'package:stockman/farm/jobs/weigh.dart';
import 'package:stockman/farm/medicine.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/farm/record.dart';
import 'package:stockman/farm/sessions.dart';
import 'package:stockman/screens/app.dart';
import 'package:stockman/screens/farm_scope.dart';
import 'package:stockman/screens/look/ear_tag.dart';
import 'package:stockman/screens/look/number_pad.dart';
import 'package:stockman/screens/work/session_page.dart';
import 'package:stockman/storage/farm_files.dart';

import '../../pictures.dart';
import '../../stand_ins.dart';

const _me = FarmOnPhone(farm: 'farm', person: 'anna', device: 'phone-a');
const _label = Label(job: 'vaccinate', dose: 2000, noSlaughter: 21);

/// The invented cattle of the design. Group 2 in Valley has 0011, 0017, 17, 44 and N-02, and 204 is in
/// Group 1. On 12 November 0011 had 438 kg and 0017 had 340 kg.
Future<void> crushFarm(FarmBook book) async {
  final [one, two] = [
    for (final (name, camp) in [('1', 'Ridge'), ('2', 'Valley')])
      await book.addGroup(name, camp: await book.addCamp(camp)),
  ];
  NewAnimal animal(String tag, String colour, String kind, String group) =>
      NewAnimal(tag: tag, colour: colour, kind: kind, group: group, breed: Breed.pure('Bonsmara'));
  await book.addCattle([
    animal('0011', 'blue', 'cow', two),
    animal('0017', 'blue', 'cow', two),
    animal('17', 'yellow', 'heifer', two),
    animal('44', 'green', 'steer', two),
    animal('N-02', 'yellow', 'cow', two),
    animal('204', 'green', 'bull', one),
  ]);
  var minutes = 0;
  await book.saveTogether((draft) async {
    final id = await draft.startSession(groups: [two], jobs: [const Weigh()]);
    await weigh(draft, id, '0011', 438);
    await weigh(draft, id, '0017', 340);
    await draft.finishSession(id, reason: 'Later');
  }, clock: () => DateTime(2026, 11, 12, 9, minutes++));
}

String idOf(FarmBook book, String tag) => book.farm.cattle.firstWhere((animal) => animal.tag == tag).id;

Future<void> weigh(FarmBook book, String session, String tag, num kg) =>
    book.record(session, idOf(book, tag), const Weigh(), {Weigh.grams: (kg * 1000).round()});

/// A session in Group 2 to weigh and to vaccinate, with a product that was used before.
Future<String> startBoth(FarmBook book, {Label label = _label, String expires = '2027-05'}) async {
  final product = await book.saveProduct(name: 'Sample Vaccine', label: label);
  return book.startSession(
    groups: [book.farm.groups[1].id],
    jobs: [const Weigh(), const Vaccinate()],
    bottles: {
      'vaccinate': Bottle(
        product: product,
        name: 'Sample Vaccine',
        batch: '007',
        expires: expires,
        label: label,
      ),
    },
  );
}

/// Opens the app on the Work page. The same [files] again are the same phone after closing the app. Files
/// that are exported come into [saved].
Future<MemoryStore> openWork(
  WidgetTester tester, {
  Future<void> Function(FarmBook book)? fill,
  MemoryFiles? files,
  Map<String, Uint8List>? saved,
  Profile profile = Profile.farmer,
}) async {
  final reopened = files != null && files.stores.isNotEmpty;
  files ??= MemoryFiles();
  final phone = testPhone(files: files, saved: saved);
  if (!reopened) {
    final book = await openBook(await files.open(_me));
    await book.startFarm(name: 'Sample Farm', personName: 'Anna', sample: true);
    await crushFarm(book);
    await fill?.call(book);
    if (profile != Profile.farmer) {
      await book.save(
        Act.changePeople,
        (_) => Entry('profile-changed', changes: [Change('anna', What.profile, profile.name)]),
      );
    }
    await files.remember(phone.account.user!.id, _me);
  }
  await tester.pumpWidget(StockMan(key: UniqueKey(), phone: phone));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Work').last);
  await tester.pumpAndSettle();
  return files.stores[_me.device]!;
}

/// The farm as the app shows it now.
FarmBook bookOf(WidgetTester tester) => FarmScope.of(tester.element(find.byType(Scaffold).last)).book;

Session sessionOf(WidgetTester tester) => bookOf(tester).farm.sessions.first;

Future<void> tap(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text).last);
  await tester.pumpAndSettle();
  await tester.tap(find.text(text).last);
  await tester.pumpAndSettle();
}

/// Types on StockMan's own keys.
Future<void> type(WidgetTester tester, String number) async {
  for (final key in number.split('')) {
    await tester.tap(find.descendant(of: find.byType(NumberPad), matching: find.text(key)));
  }
  await tester.pumpAndSettle();
}

Finder button(String words) => find.widgetWithText(FilledButton, words);

bool canTap(WidgetTester tester, String words) =>
    tester.widget<FilledButton>(button(words)).onPressed != null;

Future<void> openAnimal(WidgetTester tester, String tag) async {
  await tester.tap(find.byWidgetPredicate((one) => one is EarTag && one.tag == tag).first);
  await tester.pumpAndSettle();
}

/// How many weights or doses are really saved in the open session.
int saved(MemoryStore store, String job) =>
    store.own.where((record) => record.kind == job && record.on.text == '2027-01-04').length;

/// Goes on with the open session. A farmer reads how far it is on the button, a worker above it.
Future<void> openTable(WidgetTester tester, {int done = 0}) async {
  // The button stands at the top, and the page can have been scrolled.
  await tester.drag(find.byType(ListView).last, const Offset(0, 900));
  await tester.pumpAndSettle();
  expect(find.textContaining('$done of 5 done'), findsOneWidget);
  await tester.ensureVisible(find.textContaining('Continue'));
  await tester.pumpAndSettle();
  await tester.tap(find.textContaining('Continue'));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(loadFonts);

  for (final profile in [Profile.farmer, Profile.worker]) {
    testWidgets('a ${profile.name} weighs and vaccinates 0017', (tester) async {
      onPhone(tester);
      final store = await openWork(tester, fill: startBoth, profile: profile);
      await openTable(tester);
      await openAnimal(tester, '0017');
      expect(find.text('Bonsmara cow'), findsOneWidget);
      expect(find.text('17 is also in the herd'), findsOneWidget);
      expect(find.text('340 kg on 12 Nov'), findsOneWidget);

      await type(tester, '348.5');
      expect(find.text('+8.5 kg since 12 Nov'), findsOneWidget);
      await tap(tester, 'Save 348.5 kg for 0017');
      expect(find.text('1 of 2 jobs done'), findsOneWidget);
      expect(sessionOf(tester).result(idOf(bookOf(tester), '0017'), const Weigh())!.data, {
        Weigh.grams: 348500,
      });
      expect(saved(store, 'vaccinate'), 0);

      await tap(tester, 'Give to 0017');
      expect(find.text('Vaccine given to 0017?'), findsOneWidget);
      expect(find.text('Sample Vaccine, 2\u00A0ml'), findsOneWidget);
      expect(find.text('007'), findsOneWidget);
      expect(find.text('up to and including 25 Jan'), findsOneWidget);
      expect(saved(store, 'vaccinate'), 0);
      await tap(tester, 'Yes, vaccine given');
      expect(saved(store, 'vaccinate'), 1);

      // The popup is closed and the table says what is done.
      expect(find.text('Bonsmara cow'), findsNothing);
      expect(find.text('348.5'), findsOneWidget);
      expect(find.text('0017 both jobs done', findRichText: true), findsOneWidget);
      expect(find.text('1 of 5 done', findRichText: true), findsOneWidget);
    });
  }

  for (final (width, height, text) in [
    (320.0, 600.0, 1.0),
    (320.0, 600.0, 1.3),
    (360.0, 780.0, 1.0),
    (360.0, 780.0, 1.3),
    (390.0, 844.0, 1.0),
    (390.0, 844.0, 1.3),
    (412.0, 915.0, 1.0),
    (412.0, 915.0, 1.3),
  ]) {
    testWidgets('quick taps at $width wide, text $text times, save one weight and no dose', (tester) async {
      onPhone(tester, width: width, height: height, text: text);
      final store = await openWork(tester, fill: startBoth);
      await openTable(tester);
      await openAnimal(tester, '0011');
      await type(tester, '448');
      final save = tester.getCenter(button('Save 448 kg for 0011'));
      final dose = tester.getRect(find.widgetWithText(OutlinedButton, 'Give to 0011'));
      expect(dose.contains(save), isFalse);

      // As fast as a thumb can, and again while the popup changes.
      for (var i = 0; i < 12; i++) {
        await tester.tapAt(save);
        await tester.pump(const Duration(milliseconds: 60));
      }
      await tester.pumpAndSettle();
      expect(saved(store, 'weigh'), 1);
      expect(saved(store, 'vaccinate'), 0);
      expect(find.text('Vaccine given to 0011?'), findsNothing);
      expect(sessionOf(tester).left(const Weigh()), 4);
    });

    testWidgets('two quick taps on the dose at $width wide, text $text times, give nothing', (tester) async {
      onPhone(tester, width: width, height: height, text: text);
      final store = await openWork(tester, fill: startBoth);
      await openTable(tester);
      await openAnimal(tester, '0011');
      final give = find.widgetWithText(OutlinedButton, 'Give to 0011');
      await tester.ensureVisible(give);
      await tester.pumpAndSettle();
      final place = tester.getCenter(give);
      await tester.tapAt(place);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tapAt(place);
      await tester.pumpAndSettle();
      expect(saved(store, 'vaccinate'), 0);
    });
  }

  testWidgets('the sheet for a dose takes no tap right after it opens, and then only one', (tester) async {
    onPhone(tester);
    final store = await openWork(tester, fill: startBoth);
    await openTable(tester);
    await openAnimal(tester, '0011');
    await tester.tap(find.text('Give to 0011'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(canTap(tester, 'Yes, vaccine given'), isFalse);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 400));
    final yes = tester.getCenter(button('Yes, vaccine given'));
    await tester.tapAt(yes);
    await tester.tapAt(yes);
    await tester.pumpAndSettle();
    expect(saved(store, 'vaccinate'), 1);
    expect(find.text('1 of 2 jobs done'), findsOneWidget, reason: 'the weight is still to do');
  });

  testWidgets('a weight far from expected is typed again', (tester) async {
    onPhone(tester);
    final store = await openWork(tester, fill: startBoth);
    await openTable(tester);
    await openAnimal(tester, '0011');
    await type(tester, '700');
    await tap(tester, 'Save 700 kg for 0011');
    expect(saved(store, 'weigh'), 0);
    expect(find.text('Far from 438 kg. Read the scale again.'), findsOneWidget);
    expect(canTap(tester, 'Save weight'), isFalse, reason: 'nothing is filled in');

    // Another unusual weight does not count as the same.
    await type(tester, '710');
    await tap(tester, 'Save 710 kg for 0011');
    expect(saved(store, 'weigh'), 0);
    expect(find.text('First 700, then 710 kg. Read the scale once more.'), findsOneWidget);

    await type(tester, '710');
    await tap(tester, 'Save 710 kg for 0011');
    expect(saved(store, 'weigh'), 1);
  });

  testWidgets('a weight that could not be saved stays typed', (tester) async {
    onPhone(tester);
    final store = await openWork(tester, fill: startBoth);
    await openTable(tester);
    await openAnimal(tester, '0011');
    await type(tester, '448');
    store.fails = true;
    await tap(tester, 'Save 448 kg for 0011');
    expect(find.text('Not saved. Try again.'), findsOneWidget);
    store.fails = false;
    await tap(tester, 'Save 448 kg for 0011');
    expect(saved(store, 'weigh'), 1);

    store.fails = true;
    await tap(tester, 'Give to 0011');
    await tap(tester, 'Yes, vaccine given');
    expect(find.text('Not saved. Try again.'), findsOneWidget);
    expect(saved(store, 'vaccinate'), 0);
    store.fails = false;
    await tap(tester, 'Yes, vaccine given');
    expect(saved(store, 'vaccinate'), 1);
  });

  testWidgets('a typed weight never disappears by itself, and never goes to the next animal', (tester) async {
    onPhone(tester);
    final store = await openWork(tester, fill: startBoth);
    await openTable(tester);
    await openAnimal(tester, '0011');
    await type(tester, '448');
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Not saved for 0011'), findsOneWidget);
    await tap(tester, 'Keep recording');
    expect(button('Save 448 kg for 0011'), findsOneWidget);

    // The back button of the phone asks the same.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tap(tester, 'Close without saving');
    expect(find.text('Bonsmara cow'), findsNothing);
    expect(saved(store, 'weigh'), 0);

    await openAnimal(tester, '44');
    expect(canTap(tester, 'Save weight'), isFalse);
    await type(tester, '300');
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    await tap(tester, 'Save for 44');
    expect(sessionOf(tester).result(idOf(bookOf(tester), '44'), const Weigh())!.data, {Weigh.grams: 300000});
    expect(saved(store, 'weigh'), 1);
  });

  testWidgets('0017 and 17 stay two animals, and To do hides what is done', (tester) async {
    onPhone(tester);
    await openWork(tester, fill: (book) async => weigh(book, await startBoth(book), '17', 309));
    await openTable(tester);
    final session = sessionOf(tester), book = bookOf(tester);
    expect(session.result(idOf(book, '0017'), const Weigh()), isNull);
    await openAnimal(tester, '17');
    await tap(tester, 'Give to 17');
    await tap(tester, 'Yes, vaccine given');
    expect(find.byType(EarTag), findsNWidgets(5));
    await tap(tester, 'To do 4');
    final tags = tester.widgetList<EarTag>(find.byType(EarTag)).map((one) => one.tag);
    expect(tags, ['0011', '0017', '44', 'N-02']);
  });

  testWidgets('a dose by weight shows the weight and is only filled in by a tap', (tester) async {
    onPhone(tester);
    const label = Label(job: 'vaccinate', dose: 1000, perKg: 50, noSlaughter: 0);
    final store = await openWork(tester, fill: (book) => startBoth(book, label: label));
    await openTable(tester);
    await openAnimal(tester, '0011');
    await tap(tester, 'Give to 0011');
    expect(find.text('9 ml for 438 kg, weighed 12 Nov'), findsOneWidget);
    expect(canTap(tester, 'Fill in the dose'), isFalse);
    await savePicture(tester, 'group-session-dose-by-weight');
    await tap(tester, 'Use 9 ml');
    await tap(tester, 'Yes, vaccine given');
    expect(store.own.last.data[Dose.given], 9000);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    await openAnimal(tester, '44');
    await tap(tester, 'Give to 44');
    expect(find.text('No weight yet to work out the dose. Read the label.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '7,5');
    await tester.pumpAndSettle();
    await tap(tester, 'Yes, vaccine given');
    expect(store.own.last.data[Dose.given], 7500);
  });

  testWidgets('after closing the app the session goes on', (tester) async {
    onPhone(tester);
    final files = MemoryFiles();
    final first = await openBook(await files.open(_me));
    await first.startFarm(name: 'Sample Farm', personName: 'Anna', sample: true);
    await crushFarm(first);
    await startBoth(first);
    await files.remember(testPhone().account.user!.id, _me);

    await openWork(tester, files: files);
    await openTable(tester);
    await openAnimal(tester, '0011');
    await type(tester, '448');
    await tap(tester, 'Save 448 kg for 0011');

    await openWork(tester, files: files);
    await openTable(tester);
    expect(find.text('448'), findsOneWidget);
    await openAnimal(tester, '0011');
    expect(find.text('448 kg'), findsOneWidget);
    expect(find.text('Give to 0011'), findsOneWidget);
  });

  testWidgets('someone else can look at a session, not record in it', (tester) async {
    onPhone(tester);
    await openWork(
      tester,
      fill: (book) async {
        final id = await startBoth(book);
        await weigh(book, id, '0011', 448);
        await book.save(
          Act.recordWork,
          (_) => Entry('session-taken-over', session: id, changes: [Change(id, What.recorder, 'ben')]),
        );
      },
    );
    expect(find.textContaining('Continue'), findsNothing);
    final page = tester.element(find.byType(Scaffold).last);
    openSession(page, sessionOf(tester).id);
    await tester.pumpAndSettle();
    expect(find.text('Finish session'), findsNothing);
    expect(find.text('Add cattle'), findsNothing);
    await openAnimal(tester, '0011');
    expect(find.text('448 kg'), findsOneWidget);
    expect(find.text('Not done'), findsOneWidget);
    expect(find.text('Give to 0011'), findsNothing);
    expect(find.textContaining('Save'), findsNothing);
  });

  testWidgets('a search finds the exact tag first and adds an animal of another group', (tester) async {
    onPhone(tester);
    await openWork(tester, fill: startBoth);
    await openTable(tester);
    await tester.tap(find.byTooltip('Find a tag number').hitTestable());
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '17');
    await tester.pumpAndSettle();
    expect(tester.widgetList<EarTag>(find.byType(EarTag)).map((one) => one.tag), ['17', '0017']);

    await tester.enterText(find.byType(TextField), '999');
    await tester.pumpAndSettle();
    expect(find.text('999 is not in this session'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '204');
    await tester.pumpAndSettle();
    await savePicture(tester, 'group-session-search');
    await tap(tester, 'Add');
    expect(find.text('Add 204 to this session?'), findsOneWidget);
    await tester.tap(button('Add 204'));
    await tester.pumpAndSettle();
    expect(find.text('Bonsmara bull'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.text('All 6'), findsOneWidget);
    expect(bookOf(tester).farm.group(bookOf(tester).farm.groups.first.id)!.cattle, hasLength(1));
  });

  testWidgets('a search finds an old tag, in this session and in other groups', (tester) async {
    onPhone(tester, width: 320, height: 600, text: 1.3);
    await openWork(
      tester,
      fill: (book) async {
        await startBoth(book);
        await book.changeTag(idOf(book, '0011'), tag: '301', colour: 'green', reason: 'Lost');
        await book.changeTag(idOf(book, '204'), tag: '302', colour: 'green', reason: 'Lost');
      },
    );
    await openTable(tester);
    await tester.tap(find.byTooltip('Find a tag number').hitTestable());
    await tester.pumpAndSettle();
    for (final (typed, tag) in [('0011', '301'), ('204', '302')]) {
      await tester.enterText(find.byType(TextField), typed);
      await tester.pumpAndSettle();
      expect(tester.widgetList<EarTag>(find.byType(EarTag)).map((one) => one.tag), [tag]);
      expect(find.text('Was $typed').hitTestable(), findsOneWidget);
    }
  });

  for (final (width, height, text, name) in [(360.0, 780.0, 1.0, ''), (320.0, 600.0, 1.3, '-small')]) {
    testWidgets('pictures at $width wide with text $text times', (tester) async {
      onPhone(tester, width: width, height: height, text: text);
      debugDisableShadows = false;
      Future<void> picture(String what) => savePicture(tester, 'group-session-$what$name');
      await openWork(
        tester,
        fill: (book) async {
          final id = await startBoth(book);
          await weigh(book, id, '17', 309);
          await weigh(book, id, 'N-02', 285.5);
          await book.record(
            id,
            idOf(book, 'N-02'),
            const Vaccinate(),
            Dose.dataOf(book.farm.session(id)!.bottle(const Vaccinate())!),
          );
        },
      );
      await openTable(tester, done: 1);
      await picture('table');
      await openAnimal(tester, '0011');
      await type(tester, '700');
      await tap(tester, 'Save 700 kg for 0011');
      await picture('unusual');
      await type(tester, '448');
      await picture('popup');
      await tap(tester, 'Save 448 kg for 0011');
      await picture('saved');
      await tap(tester, 'Give to 0011');
      await picture('dose');
      await tap(tester, 'Yes, vaccine given');
      await picture('done');
      await tap(tester, 'To do 3');
      await picture('to-do');
      debugDisableShadows = true;
    });
  }
}
