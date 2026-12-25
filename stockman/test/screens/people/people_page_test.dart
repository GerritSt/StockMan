import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/jobs/weigh.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/farm/sessions.dart';
import 'package:stockman/sharing/farm_service.dart';

import '../../pictures.dart';
import '../../sharing/stand_in_service.dart';
import '../start/open_app.dart';
import 'two_phones.dart';

void main() {
  setUpAll(loadFonts);

  /// Anna on her sample farm with the People page open. Nobody was invited yet.
  Future<Someone> alone(WidgetTester tester) async {
    final anna = await Someone.withPhone('Anna', Online());
    await anna.pickUp(tester);
    await tap(tester, 'Try a sample farm');
    await openPeoplePage(tester);
    return anna;
  }

  testWidgets('a farmer makes a code, sees that nobody used it yet, and can take it back', (tester) async {
    onPhone(tester);
    final anna = await alone(tester);
    expect(find.text('Anna, you'), findsOneWidget);
    await tap(tester, 'Invite someone');
    expect(mainButton(tester), ('Choose one', false));
    await savePicture(tester, 'profiles-and-joining-pick');
    await tap(tester, 'Foreman');
    await tap(tester, 'Make a code');
    expect(find.text('Code for a foreman'), findsOneWidget);
    await savePicture(tester, 'profiles-and-joining-code');
    final code = shownCode(tester);
    await tap(tester, 'Close');
    expect(find.text('Not joined yet'), findsOneWidget);
    expect(find.text(code), findsOneWidget);

    // Inviting again shows the same code, because nobody used it.
    await tap(tester, 'Invite someone');
    expect(shownCode(tester), code);
    await tap(tester, 'Take the code back');
    expect(find.text('Not joined yet'), findsNothing);
    expect(anna.service.calls, contains('cancelInvite'));
  });

  testWidgets('a code that was taken back does not let anybody in', (tester) async {
    final online = Online();
    final anna = await Someone.withPhone('Anna', online), ben = await Someone.withPhone('Ben', online);
    await anna.pickUp(tester);
    await tap(tester, 'Try a sample farm');
    final code = await makeCode(tester, 'Worker');
    await tap(tester, 'Invite someone');
    await tap(tester, 'Take the code back');
    await ben.pickUp(tester);
    await join(tester, code);
    expect(find.text('This code does not work. Ask for a new one.'), findsOneWidget);
    expect(await ben.files.of(ben.account.user!.id), isEmpty);
  });

  testWidgets('a code is shown for one day, as long as it works', (tester) async {
    final anna = await alone(tester);
    final code = await makeCode(tester, 'Worker');
    await anna.pickUp(tester, clock: () => DateTime(2027, 1, 5, 7));
    await openPeoplePage(tester);
    expect(find.text(code), findsOneWidget);
    await anna.pickUp(tester, clock: () => DateTime(2027, 1, 5, 12));
    await openPeoplePage(tester);
    expect(find.text(code), findsNothing);
  });

  testWidgets('without signal there is no code, and it can be tried again', (tester) async {
    final anna = await alone(tester);
    anna.service.noSignal = true;
    await tap(tester, 'Invite someone');
    await tap(tester, 'Worker');
    await tap(tester, 'Make a code');
    expect(find.text('This needs signal. Try again.'), findsOneWidget);
    anna.service.noSignal = false;
    await tap(tester, 'Make a code');
    expect(find.text('Code for a worker'), findsOneWidget);
  });

  testWidgets('the code goes to the phone to be sent, and can be sent again', (tester) async {
    onPhone(tester);
    final anna = await alone(tester);
    await tap(tester, 'Invite someone');
    await tap(tester, 'Worker');
    await tap(tester, 'Make a code');
    expect(mainButton(tester), ('Send the code', true));
    await tap(tester, 'Send the code');
    expect(anna.sent, [
      'Join Sample Farm in StockMan. Create an account, choose Join a farm and type ${shownCode(tester)}. '
          'The code works once, until tomorrow.',
    ]);
    // The code stays, because nobody can know whether it arrived.
    await tap(tester, 'Send the code');
    expect(anna.sent, hasLength(2));
  });

  testWidgets('the code can be copied and put in a message', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') copied = (call.arguments as Map)['text'] as String;
      return null;
    });
    await alone(tester);
    await tap(tester, 'Invite someone');
    await tap(tester, 'Worker');
    await tap(tester, 'Make a code');
    await tap(tester, 'Copy the code');
    expect(copied, contains(shownCode(tester)));
    expect(copied, contains('Join a farm'));
    expect(find.text('Copied. Paste it in a message'), findsOneWidget);
  });

  testWidgets('who joined stands in the list, and the code is gone', (tester) async {
    onPhone(tester);
    await farmOfTwo(tester, profile: Profile.foreman);
    await openPeoplePage(tester);
    expect(find.text('Ben'), findsOneWidget);
    expect(find.text('Foreman'), findsOneWidget);
    expect(find.text('Not joined yet'), findsNothing);
    await savePicture(tester, 'profiles-and-joining-people');
  });

  testWidgets('a changed profile reaches the other phone at its next contact', (tester) async {
    onPhone(tester);
    final (anna, ben) = await farmOfTwo(tester);
    await openPeoplePage(tester);
    await tap(tester, 'Ben');
    expect(mainButton(tester), ('Nothing changed', false));
    await tap(tester, 'Foreman');
    await savePicture(tester, 'profiles-and-joining-change');
    await tap(tester, 'Make Ben a foreman');
    expect(find.text('Foreman'), findsOneWidget);
    // Anna's phone sends it, and only then Ben's phone fetches it.
    await tester.pump(const Duration(seconds: 16));

    await ben.pickUp(tester);
    expect(find.text('Farm'), findsOneWidget);
    expect(openFarm(tester).profile, Profile.foreman);
    final members = await anna.service.people(openFarm(tester).me.farm);
    expect(members.map((one) => one.profile), [Profile.farmer, Profile.foreman]);
  });

  testWidgets('without signal nobody is changed or taken off', (tester) async {
    final (anna, _) = await farmOfTwo(tester);
    anna.service.noSignal = true;
    await openPeoplePage(tester);
    await tap(tester, 'Ben');
    await tap(tester, 'Foreman');
    await tap(tester, 'Make Ben a foreman');
    expect(find.text('This needs signal. Try again.'), findsOneWidget);
    await tap(tester, 'Take Ben off the farm');
    await tap(tester, 'Take Ben off');
    expect(find.text('This needs signal. Try again.'), findsOneWidget);
    final farm = openFarm(tester).farm;
    expect(farm.people.map(farm.profileOf), [Profile.farmer, Profile.worker]);
  });

  testWidgets('the only farmer stays farmer, also when a foreman tries', (tester) async {
    onPhone(tester);
    final (_, ben) = await farmOfTwo(tester, profile: Profile.foreman);
    await ben.pickUp(tester);
    await openPeoplePage(tester);
    await tap(tester, 'Anna');
    await tap(tester, 'Worker');
    expect(mainButton(tester), ('Make Anna a worker', false));
    expect(find.text('A farm needs a farmer. Make someone else farmer first.'), findsOneWidget);
    await tap(tester, 'Take Anna off the farm');
    expect(find.text('Take Anna off'), findsNothing);
    expect(find.text('A farm needs a farmer. Make someone else farmer first.'), findsOneWidget);
    await tap(tester, 'Cancel');

    // With a second farmer it works.
    await openFarm(tester).changeProfile(openFarm(tester).me.person, Profile.farmer);
    await tester.pumpAndSettle();
    await tap(tester, 'Anna');
    await tap(tester, 'Worker');
    expect(mainButton(tester), ('Make Anna a worker', true));
  });

  testWidgets('two farmers who take each other off at once leave one', (tester) async {
    final (anna, ben) = await farmOfTwo(tester, profile: Profile.farmer);
    final book = openFarm(tester), farm = book.me.farm;
    final other = book.farm.people.firstWhere((one) => one != book.me.person);
    // Ben was faster, and Anna's phone doesn't know it yet.
    await ben.service.changePerson(farm, other, Profile.worker);
    await openPeoplePage(tester);
    await tap(tester, 'Ben');
    await tap(tester, 'Take Ben off the farm');
    await tap(tester, 'Take Ben off');
    expect((await anna.service.people(farm)).where((one) => one.profile == Profile.farmer), hasLength(1));
  });

  testWidgets('the page follows the service when the app was closed between its two steps', (tester) async {
    final (anna, _) = await farmOfTwo(tester);
    final book = openFarm(tester);
    final ben = book.farm.people.firstWhere((one) => one != book.me.person);
    await anna.service.changePerson(book.me.farm, ben, Profile.foreman);
    await openPeoplePage(tester);
    expect(find.text('Foreman'), findsOneWidget);
    await backToFarm(tester);
    await anna.service.changePerson(book.me.farm, ben, null);
    await openPeoplePage(tester);
    expect(find.text('Ben'), findsNothing);
  });

  testWidgets('taking off someone who is busy says what stays', (tester) async {
    onPhone(tester);
    final (anna, ben) = await farmOfTwo(tester);
    await ben.pickUp(tester);
    final book = openFarm(tester);
    final group = book.farm.groups.first;
    final session = await book.startSession(groups: [group.id], jobs: [const Weigh()]);
    await book.record(session, book.farm.session(session)!.animals.first, const Weigh(), {
      Weigh.grams: 285500,
    });
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 16));

    await anna.pickUp(tester);
    await openPeoplePage(tester);
    await tap(tester, 'Ben');
    await tap(tester, 'Take Ben off the farm');
    expect(
      find.textContaining('It stops with the 1 of ${group.cattle.length} that arrived.'),
      findsOneWidget,
    );
    await savePicture(tester, 'profiles-and-joining-take-off');
    await tap(tester, 'Take Ben off anyway');
    expect(find.text('Ben'), findsNothing);
    final farm = openFarm(tester).farm;
    expect(farm.session(session)!.open, true);
    await expectLater(
      ben.service.fetch(openFarm(tester).me.farm, after: 0),
      throwsA(ServiceProblem.notOnFarm),
    );
  });

  for (final (width, height, text) in phones) {
    testWidgets('people and codes fit at $width wide with text $text times', (tester) async {
      onPhone(tester, width: width, height: height, text: text);
      await farmOfTwo(tester);
      await makeCode(tester, 'Foreman');
      await tap(tester, 'Invite someone');
      if (width == 320 && text > 1) await savePicture(tester, 'profiles-and-joining-code-small');
      await tap(tester, 'Close');
      await tap(tester, 'Ben');
      await tap(tester, 'Take Ben off the farm');
      await tap(tester, 'Cancel');
      expect(find.byType(FilledButton), findsOneWidget);
    });
  }
}
