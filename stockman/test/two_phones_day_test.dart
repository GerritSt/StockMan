import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/farm.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/jobs/weigh.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/farm/sessions.dart';

import 'day_steps.dart';
import 'pictures.dart';
import 'screens/people/two_phones.dart';
import 'screens/start/open_app.dart' show openFarm, scrollTo;

/// A farmer and a worker do the small day on two phones. The app is opened on one phone at a time, and in
/// between the other one is in a pocket. Only the online service is a stand-in.
void main() {
  setUpAll(loadFonts);

  /// Long enough for a few contacts with the service.
  Future<void> waitForSignal(WidgetTester tester) async {
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(seconds: 16));
      await tester.pumpAndSettle();
    }
  }

  testWidgets('a farmer moves a group while a worker weighs it, both without signal', (tester) async {
    onPhone(tester);
    final (anna, ben) = await farmOfTwo(tester);

    // Ben is at the crush, without signal. His phone stops halfway.
    ben.service.noSignal = true;
    await ben.pickUp(tester);
    await tapOn(tester, 'Start new session');
    await tapOn(tester, 'Group 2');
    await tapOn(tester, 'Weigh');
    await tapOn(tester, 'Start with 5 cattle');
    await tapOn(tester, find.text('44').first);
    await typeKeys(tester, '391');
    await tapOn(tester, 'Save 391 kg for 44');
    await ben.pickUp(tester);
    expect(find.text('1 of 5 done'), findsOneWidget);
    await tapOn(tester, 'Continue');
    await tapOn(tester, find.text('0042').first);
    await typeKeys(tester, '293');
    await tapOn(tester, 'Save 293 kg for 0042');

    // Anna moves that group at the same time, and doesn't know of the session.
    anna.service.noSignal = true;
    await anna.pickUp(tester);
    await tapOn(tester, 'Farm');
    await tapOn(tester, 'Group 2');
    await tapOn(tester, 'Move');
    await tapOn(tester, 'River');
    await tapOn(tester, 'Move Group 2 to River');
    expect(openFarm(tester).farm.sessions.where((session) => session.open), isEmpty);

    // Ben has signal first.
    ben.service.noSignal = false;
    await ben.pickUp(tester);
    await waitForSignal(tester);
    anna.service.noSignal = false;
    await anna.pickUp(tester);
    await waitForSignal(tester);
    await tapOn(tester, 'Work');
    expect(find.text('Ben is busy with Group 2'), findsOneWidget);
    await savePicture(tester, 'two-phones-day-work');
    final hers = _told(openFarm(tester).farm);

    await ben.pickUp(tester);
    await waitForSignal(tester);
    final farm = openFarm(tester).farm, session = farm.sessions.first;
    expect(_told(farm), hers);
    final two = farm.groups.firstWhere((group) => group.name == '2');
    expect(farm.campName(two.camp), 'River');
    final weight = session.result(two.cattle.firstWhere((one) => one.tag == '44').id, const Weigh())!.latest;
    // He weighed it before he could know of the move.
    expect(farm.campName(farm.placeThen(weight, weight.about.single).camp), 'Valley');

    // He finishes, and Anna finds it under Done with his name.
    await tapOn(tester, 'Continue');
    await tapOn(tester, 'Finish session');
    await tapOn(tester, 'Animal absent');
    await tapOn(tester, 'Skip 3 and finish');
    await tapOn(tester, 'Done');
    expect(find.text('Group 2, weigh'), findsOneWidget);
    await waitForSignal(tester);
    await anna.pickUp(tester);
    await waitForSignal(tester);
    await tapOn(tester, 'Work');
    expect(find.textContaining('Ben is busy'), findsNothing);
    await scrollTo(tester, 'Group 2, weigh');
    expect(find.text('Group 2, weigh'), findsWidgets);
    expect(find.textContaining('Ben, '), findsWidgets);

    // Ben leaves the farm. What he recorded stays.
    await openPeoplePage(tester);
    await tapOn(tester, 'Ben');
    await tapOn(tester, 'Take Ben off the farm');
    await tapOn(tester, 'Take Ben off');
    expect(openFarm(tester).farm.sessions.first.recorder, session.recorder);
    await ben.pickUp(tester);
    expect(find.text('You were taken off Sample Farm'), findsOneWidget);
    expect(find.text('Work'), findsNothing);
  });

  testWidgets('two people move one group to two camps, and one of them says which it is', (tester) async {
    onPhone(tester);
    final (anna, ben) = await farmOfTwo(tester, profile: Profile.foreman);
    for (final (phone, camp) in [(ben, 'Ridge'), (anna, 'River')]) {
      phone.service.noSignal = true;
      await phone.pickUp(tester);
      await tapOn(tester, 'Farm');
      await tapOn(tester, 'Group 2');
      await tapOn(tester, 'Move');
      await tapOn(tester, camp);
      await tapOn(tester, 'Move Group 2 to $camp');
    }

    // Both get signal, and both are asked. Nothing was thrown away.
    for (final phone in [ben, anna, ben]) {
      phone.service.noSignal = false;
      await phone.pickUp(tester);
      await waitForSignal(tester);
      await tapOn(tester, 'Work');
      if (phone == anna) expect(find.text('Where is Group 2?'), findsOneWidget);
    }
    expect(find.text('Where is Group 2?'), findsOneWidget);
    // Each moved it from the camp where they last knew it, not from the camp of the other.
    await tester.scrollUntilVisible(
      find.text('All earlier work'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('from Valley'), findsNWidgets(2));
    await tester.scrollUntilVisible(
      find.text('Where is Group 2?'),
      -100,
      scrollable: find.byType(Scrollable).first,
    );
    await tapOn(tester, 'Where is Group 2?');
    await tapOn(tester, 'Ridge');
    await tapOn(tester, 'Save the answer');
    expect(find.text('Where is Group 2?'), findsNothing);
    final his = _told(openFarm(tester).farm);

    // Anna sees his answer, also after her app was closed.
    await anna.pickUp(tester);
    await waitForSignal(tester);
    await anna.pickUp(tester);
    await tapOn(tester, 'Work');
    expect(find.text('Where is Group 2?'), findsNothing);
    final farm = openFarm(tester).farm;
    expect(_told(farm), his);
    expect(farm.campName(farm.groups.firstWhere((group) => group.name == '2').camp), 'Ridge');
  });
}

/// Everything a farm knows, so that two phones can be compared. A record that came twice shows too.
List<String> _told(Farm farm) => [
  for (final record in farm.records) '${record.toLine()}',
  for (final group in farm.groups)
    '${group.name} in ${farm.campName(group.camp)}: ${[for (final animal in group.cattle) animal.tag]}',
  for (final person in farm.people) '${farm.personName(person)} ${farm.profileOf(person)}',
];
