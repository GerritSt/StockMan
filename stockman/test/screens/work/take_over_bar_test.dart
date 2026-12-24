import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/jobs/weigh.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/farm/sessions.dart';
import 'package:stockman/farm/take_over.dart';
import 'package:stockman/screens/app.dart';
import 'package:stockman/sharing/farm_sharing.dart';
import 'package:stockman/storage/farm_files.dart';

import '../../pictures.dart';
import '../../sharing/stand_in_service.dart';
import '../../stand_ins.dart';
import 'session_page_test.dart';

/// The phone that is not on the screen. The test says what its person does.
class Other {
  Other(this.book, this.service);

  final FarmBook book;
  final StandInService service;

  Future<void> contact() => FarmSharing(book, service).contact();
}

/// Anna has a session in Group 2, with 0011 weighed. The app opens on the phone of [me], on the Work page.
Future<Other> openPhone(
  WidgetTester tester,
  String me, {
  Profile profile = Profile.farmer,
  void Function(StandInService service)? signal,
}) async {
  final online = Online(), books = <String, FarmBook>{};
  final files = {
    for (final name in ['anna', 'ben']) name: MemoryFiles(),
  };
  FarmOnPhone on(String name) => FarmOnPhone(farm: 'farm', person: name, device: 'phone-$name');
  Future<FarmBook> open(String name) async =>
      books[name] = await openBook(await files[name]!.open(on(name)), device: 'phone-$name', person: name);

  final anna = await open('anna');
  await anna.startFarm(name: 'Sample Farm', personName: 'Anna', sample: true);
  await crushFarm(anna);
  await weigh(anna, await startBoth(anna), '0011', 448);
  final code = await FarmSharing(anna, online.as('anna')).invite(profile);
  final ben = await open('ben');
  await online.as('ben').joinFarm(code, person: 'ben');
  await FarmSharing(ben, online.as('ben')).fetchFarm();
  await ben.joinFarm(personName: 'Ben', profile: profile);
  await FarmSharing(ben, online.as('ben')).contact();
  await FarmSharing(anna, online.as('anna')).contact();
  for (final MapEntry(key: name, value: book) in books.entries) {
    FarmSharing(book, online.as(name)).pause();
  }

  books[me]!.close();
  final service = online.as(me);
  signal?.call(service);
  final phone = testPhone(files: files[me], service: service);
  await files[me]!.remember(phone.account.user!.id, on(me));
  await tester.pumpWidget(StockMan(key: UniqueKey(), phone: phone));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Work').last);
  await tester.pumpAndSettle();
  final other = me == 'anna' ? 'ben' : 'anna';
  return Other(books[other]!, online.as(other));
}

/// The time between two contacts of the phone on the screen.
Future<void> wait(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 16));
  await tester.pumpAndSettle();
}

/// Closes the app inside the test, because its timers must be gone when the test ends.
void phoneTest(String name, Future<void> Function(WidgetTester tester) body) =>
    testWidgets(name, (tester) async {
      onPhone(tester);
      await body(tester);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    });

void main() {
  setUpAll(loadFonts);

  for (final profile in [Profile.farmer, Profile.worker]) {
    phoneTest('Ben, a ${profile.name}, looks at the session of Anna and takes it over', (tester) async {
      final anna = await openPhone(tester, 'ben', profile: profile);
      expect(find.text('Start new session'), findsOneWidget);
      expect(find.text('Anna is busy with Group 2'), findsOneWidget);
      expect(find.text('0 of 5 done'), findsOneWidget);
      await tap(tester, 'Anna is busy with Group 2');
      expect(find.text('Anna records in this session'), findsOneWidget);
      expect(find.text('448'), findsOneWidget);
      expect(find.text('Finish session'), findsNothing);
      if (profile == Profile.farmer) await savePicture(tester, 'take-over-look');
      await openAnimal(tester, '0011');
      expect(find.text('Anna records in this session'), findsWidgets);
      expect(find.text('Change'), findsNothing);
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();

      await tap(tester, 'Take over');
      expect(find.text('Take over Group 2?'), findsOneWidget);
      if (profile == Profile.farmer) await savePicture(tester, 'take-over-ask');
      await tester.tap(button('Take over'));
      await tester.pumpAndSettle();
      expect(find.text('Waiting for Anna\'s phone'), findsOneWidget);
      if (profile == Profile.farmer) await savePicture(tester, 'take-over-wait');
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Waiting for Anna\'s phone'), findsOneWidget);
      if (profile == Profile.farmer) await savePicture(tester, 'take-over-work');

      await wait(tester);
      await anna.contact();
      await anna.book.giveUp(anna.book.farm.sessions.first.id);
      await anna.contact();
      await wait(tester);
      await tap(tester, 'Continue Group 2, 0 of 5 done');
      expect(find.text('Anna records in this session'), findsNothing);
      await openAnimal(tester, '0011');
      expect(find.text('448 kg'), findsOneWidget);
      expect(find.text('Give to 0011'), findsOneWidget);
    });
  }

  phoneTest('without signal Ben waits for the phone of Anna and can stop waiting', (tester) async {
    await openPhone(tester, 'ben', signal: (service) => service.noSignal = true);
    await tap(tester, 'Anna is busy with Group 2');
    await tap(tester, 'Take over');
    await tester.tap(button('Take over'));
    await tester.pumpAndSettle();
    await wait(tester);
    expect(find.text('Waiting for Anna\'s phone'), findsOneWidget);
    await tap(tester, 'Stop waiting');
    expect(find.text('Anna records in this session'), findsOneWidget);
    expect(find.text('Take over'), findsOneWidget);
  });

  phoneTest('the phone of Anna gives the session up, and then she can only look', (tester) async {
    final ben = await openPhone(tester, 'anna');
    await tap(tester, 'Continue Group 2, 0 of 5 done');
    await ben.book.takeOver(sessionOf(tester).id);
    await ben.contact();
    await wait(tester);
    expect(find.text('Ben records in this session'), findsOneWidget);
    expect(find.text('Finish session'), findsNothing);
    await wait(tester);
    await ben.contact();
    expect(ben.book.mayRecordIn(sessionOf(tester).id), isTrue);
  });

  phoneTest('what Anna is typing is never lost: her phone keeps the session until it is saved', (
    tester,
  ) async {
    final ben = await openPhone(tester, 'anna');
    await tap(tester, 'Continue Group 2, 0 of 5 done');
    await openAnimal(tester, '0017');
    await type(tester, '34');
    await ben.book.takeOver(sessionOf(tester).id);
    await ben.contact();
    await wait(tester);
    expect(find.text('Ben wants to take over'), findsOneWidget);
    await savePicture(tester, 'take-over-typing');
    await tester.pump(GivesUp.patience * 2);
    await type(tester, '8.5');
    await tap(tester, 'Save 348.5 kg for 0017');
    expect(sessionOf(tester).recorder, 'anna', reason: 'the dose of this animal can still be recorded');
    await tap(tester, 'Give to 0017');
    await tester.pump(GivesUp.patience * 2);
    expect(sessionOf(tester).recorder, 'anna');
    await tap(tester, 'Yes, vaccine given');
    await tester.pumpAndSettle();
    expect(sessionOf(tester).recorder, 'ben');
    expect(sessionOf(tester).result(idOf(bookOf(tester), '0017'), const Weigh()), isNotNull);
  });

  phoneTest('an animal that is left open keeps the session for two minutes', (tester) async {
    final ben = await openPhone(tester, 'anna');
    await tap(tester, 'Continue Group 2, 0 of 5 done');
    await openAnimal(tester, '0017');
    await ben.book.takeOver(sessionOf(tester).id);
    await ben.contact();
    await wait(tester);
    expect(find.text('Save weight'), findsOneWidget);
    await tester.pump(GivesUp.patience);
    await tester.pumpAndSettle();
    expect(find.text('Save weight'), findsNothing);
    expect(find.text('Ben records in this session'), findsWidgets);
    expect(find.text('Not done'), findsNWidgets(2));
  });

  phoneTest('when Anna is off the farm, Ben takes it once there is signal', (tester) async {
    late StandInService signal;
    final anna = await openPhone(tester, 'ben', signal: (service) => signal = service);
    await signal.changePerson('farm', 'anna', null);
    await bookOf(tester).removePerson('anna');
    await wait(tester);
    expect(find.text('Group 2 is not finished'), findsOneWidget);
    expect(find.text('Anna is not on the farm any more'), findsOneWidget);
    signal.noSignal = true;
    await tap(tester, 'Group 2 is not finished');
    await tap(tester, 'Take over');
    await savePicture(tester, 'take-over-gone');
    await tester.tap(button('Take over'));
    await tester.pumpAndSettle();
    expect(find.text('Waiting for signal'), findsOneWidget);
    expect(find.text('Finish session'), findsNothing);
    signal.noSignal = false;
    await tester.pump(const Duration(minutes: 1));
    await tester.pumpAndSettle();
    expect(find.text('Waiting for signal'), findsNothing);
    expect(find.text('Finish session'), findsOneWidget);
    expect(anna.book.farm.sessions, isNotEmpty);
  });

  phoneTest('someone with an open session finishes that one first', (tester) async {
    await openPhone(tester, 'ben');
    final session = sessionOf(tester).id;
    await bookOf(tester).startSession(groups: [bookOf(tester).farm.groups.first.id], jobs: const [Weigh()]);
    await tester.pumpAndSettle();
    await tap(tester, 'Anna is busy with Group 2');
    await tap(tester, 'Take over');
    expect(canTap(tester, 'Finish Group 1 first'), isFalse);
    expect(bookOf(tester).farm.waitingFor(session), isEmpty);
  });

  phoneTest('it warns before the same cattle get the same job twice', (tester) async {
    await openPhone(tester, 'ben');
    await tap(tester, 'Start new session');
    await tap(tester, 'Group 2');
    await tap(tester, 'Weigh');
    await tap(tester, 'Start with 5 cattle');
    expect(find.text('Anna is already busy with this'), findsOneWidget);
    expect(find.text('5 of your cattle would get the same job twice.'), findsOneWidget);
    await savePicture(tester, 'take-over-twice');
    await tap(tester, 'Choose something else');
    expect(find.text('Which cattle'), findsOneWidget);
    await tap(tester, 'Group 2');
    await tap(tester, 'Group 1');
    await tap(tester, 'Start with 1 animal');
    expect(find.text('Anna is already busy with this'), findsNothing);
    expect(sessionOf(tester).recorder, 'ben');
  });

  phoneTest('starting anyway is possible', (tester) async {
    await openPhone(tester, 'ben');
    await tap(tester, 'Start new session');
    await tap(tester, 'Group 2');
    await tap(tester, 'Weigh');
    await tap(tester, 'Start with 5 cattle');
    await tap(tester, 'Start anyway');
    expect(sessionOf(tester).recorder, 'ben');
    expect(bookOf(tester).farm.sessions.where((session) => session.open), hasLength(2));
  });

  for (final (width, height) in [(320.0, 568.0), (360.0, 640.0)]) {
    phoneTest('everything fits at $width wide with text 1.3 times', (tester) async {
      onPhone(tester, width: width, height: height, text: 1.3);
      await openPhone(tester, 'ben');
      await tap(tester, 'Anna is busy with Group 2');
      await savePicture(tester, 'take-over-look-${width.round()}');
      await tap(tester, 'Take over');
      await savePicture(tester, 'take-over-ask-${width.round()}');
      await tester.tap(button('Take over'));
      await tester.pumpAndSettle();
      await savePicture(tester, 'take-over-wait-${width.round()}');
      expect(find.text('Waiting for Anna\'s phone'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
