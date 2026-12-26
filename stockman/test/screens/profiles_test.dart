import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/jobs/weigh.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/farm/sessions.dart';
import 'package:stockman/screens/look/ear_tag.dart';

import '../day_steps.dart';
import '../pictures.dart';
import 'people/two_phones.dart';
import 'start/open_app.dart';

/// What farmer, foreman and worker see on each page. Everything is done on two phones that share a farm.
void main() {
  setUpAll(loadFonts);

  /// The button of this page at the bottom. The number of things that wait is read out before its name.
  Finder pageButton(String name) => find.bySemanticsLabel(RegExp('^(\\d+\n)?$name\$'));

  /// The names of the pages at the bottom, from left to right.
  List<String> pages(WidgetTester tester) {
    final names = {
      for (final name in ['Farm', 'Work', 'Herd']) name: pageButton(name),
    };
    double left(String name) => tester.getTopLeft(names[name]!.last).dx;
    return [
      for (final name in names.keys)
        if (names[name]!.evaluate().isNotEmpty) name,
    ]..sort((a, b) => left(a).compareTo(left(b)));
  }

  Future<void> goTo(WidgetTester tester, String page) async {
    await tester.tap(pageButton(page).last);
    await tester.pumpAndSettle();
  }

  /// Someone with this [profile], with their own phone in their hand.
  Future<(Someone anna, Someone ben)> holding(WidgetTester tester, Profile profile) async {
    onPhone(tester);
    final (anna, ben) = await farmOfTwo(tester, profile: profile);
    await ben.pickUp(tester);
    return (anna, ben);
  }

  final changesHerd = [
    find.byTooltip('Add cattle'),
    find.byTooltip('Groups and camps'),
    find.text('Put in a group'),
    find.text('Add your cattle'),
  ];

  for (final (profile, order) in [
    (Profile.farmer, ['Farm', 'Work', 'Herd']),
    (Profile.foreman, ['Work', 'Herd', 'Farm']),
    (Profile.worker, ['Work', 'Herd']),
  ]) {
    testWidgets('a ${profile.name} gets the pages for their work, the first one open', (tester) async {
      await holding(tester, profile);
      expect(pages(tester), order);
      expect(find.text(order.first == 'Farm' ? 'Sample Farm' : 'Start new session'), findsOneWidget);
      await savePicture(tester, 'profiles-and-joining-${profile.name}');
    });

    testWidgets('a ${profile.name} sees on every page only what they may use', (tester) async {
      await holding(tester, profile);
      final may = profile != Profile.worker;
      for (final page in order) {
        await goTo(tester, page);
        if (page == 'Work') expect(find.text('Start new session'), findsOneWidget);
        if (page == 'Herd') {
          expect(find.byTooltip('Add cattle'), may ? findsOneWidget : findsNothing);
          expect(find.byTooltip('Groups and camps'), may ? findsOneWidget : findsNothing);
          await savePicture(tester, 'profiles-and-joining-${profile.name}-herd');
        }
        if (!may) {
          for (final button in changesHerd) {
            expect(button, findsNothing, reason: '$button on $page');
          }
        }
      }

      // The card of an animal.
      await goTo(tester, 'Herd');
      await tester.tap(find.byType(EarTag).hitTestable().first);
      await tester.pumpAndSettle();
      for (final words in ['Change', 'Move', 'Move to another group', 'Put in a group']) {
        if (!may) expect(find.text(words), findsNothing);
      }
      await tester.tap(find.byTooltip('Close').last);
      await tester.pumpAndSettle();

      await goTo(tester, 'Work');
      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
      await tapOn(tester, may ? 'Photo, people and medicine' : 'People and medicine');
      for (final line in ['Name of the farm', 'Photo of the farm']) {
        expect(find.text(line), may ? findsOneWidget : findsNothing);
      }
      if (may) {
        await tap(tester, 'Name of the farm');
        expect(find.text('Save'), findsOneWidget);
        await tap(tester, 'Cancel');
      }
      await tap(tester, 'People on the farm');
      expect(find.text('Invite someone'), may ? findsOneWidget : findsNothing);
      await tap(tester, 'Anna');
      expect(find.text('Take Anna off the farm'), may ? findsOneWidget : findsNothing);
    });
  }

  testWidgets('a worker starts a session and works through it', (tester) async {
    final (anna, _) = await holding(tester, Profile.worker);
    await tap(tester, 'Start new session');
    expect(find.text('Start new session'), findsNothing);
    await savePicture(tester, 'profiles-and-joining-worker-session');
    await tester.pageBack();
    await tester.pumpAndSettle();

    final book = openFarm(tester);
    final group = book.farm.groups.reduce((a, b) => a.cattle.length < b.cattle.length ? a : b);
    final id = await book.startSession(groups: [group.id], jobs: [const Weigh()]);
    for (final animal in book.farm.session(id)!.animals) {
      await book.record(id, animal, const Weigh(), {Weigh.grams: 300000});
    }
    await tester.pumpAndSettle();
    expect(find.text('Continue'), findsOneWidget);
    await tester.pump(const Duration(seconds: 16));

    // The farmer sees all of it, under Ben's name.
    await anna.pickUp(tester);
    final farm = openFarm(tester).farm, session = farm.session(id)!;
    expect(session.left(const Weigh()), 0);
    expect(farm.personName(session.recorder), 'Ben');
  });

  testWidgets('who becomes a worker while the farm is open loses the Farm page', (tester) async {
    final (anna, _) = await holding(tester, Profile.foreman);
    await goTo(tester, 'Farm');
    expect(find.text('Sample Farm'), findsOneWidget);
    final book = openFarm(tester);
    // Anna's phone, without showing it.
    await anna.service.changePerson(book.me.farm, book.me.person, Profile.worker);
    await book.changeProfile(book.me.person, Profile.worker);
    await tester.pumpAndSettle();
    expect(pages(tester), ['Work', 'Herd']);
    expect(find.text('Start new session'), findsOneWidget);
  });

  testWidgets('someone who was taken off sees one clear page, also after days without signal', (
    tester,
  ) async {
    final (anna, ben) = await farmOfTwo(tester);
    onPhone(tester);
    final account = ben.account.user!.id;
    ben.service.noSignal = true;
    await ben.pickUp(tester);
    await openFarm(tester).renameMe('Ben Botha');
    await tester.pumpAndSettle();
    final farm = openFarm(tester).me.farm, person = openFarm(tester).me.person;
    await anna.service.changePerson(farm, person, null);
    // Without signal he can't know it, so the farm still opens.
    await ben.pickUp(tester);
    expect(find.text('Start new session'), findsOneWidget);
    await tap(tester, 'Start new session');

    ben.service.noSignal = false;
    await tester.pump(const Duration(minutes: 2));
    await tester.pumpAndSettle();
    expect(find.text('You were taken off Sample Farm'), findsOneWidget);
    expect(find.textContaining('1 thing you saved had not been sent'), findsOneWidget);
    expect(find.byType(BackButton), findsNothing);
    await savePicture(tester, 'profiles-and-joining-taken-off');
    expect(await ben.files.of(account), isEmpty);

    // From now on it doesn't open any more, also without signal.
    ben.service.noSignal = true;
    await ben.pickUp(tester);
    expect(find.text('Start new session'), findsNothing);
    ben.service.noSignal = false;
    await tap(tester, 'Try again');
    expect(find.text('How do you want to start?'), findsOneWidget);
  });

  testWidgets('someone who was taken off goes on with the other farm on their phone, or joins again', (
    tester,
  ) async {
    final (anna, ben) = await farmOfTwo(tester);
    await ben.pickUp(tester);
    final farm = openFarm(tester).me.farm, person = openFarm(tester).me.person;
    await anna.service.changePerson(farm, person, null);
    await ben.pickUp(tester);
    await tester.pumpAndSettle();
    await tap(tester, 'OK');
    expect(find.text('How do you want to start?'), findsOneWidget);

    await anna.pickUp(tester);
    final code = await makeCode(tester, 'Foreman');
    await ben.pickUp(tester);
    await join(tester, code);
    await tap(tester, 'Open the farm');
    expect((openFarm(tester).me.person, openFarm(tester).profile), (person, Profile.foreman));
    expect(openFarm(tester).farm.people, hasLength(2));
  });
}
