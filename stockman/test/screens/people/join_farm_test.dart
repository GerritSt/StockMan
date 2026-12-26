import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/screens/app.dart';
import 'package:stockman/sharing/farm_service.dart';

import '../../pictures.dart';
import '../../sharing/stand_in_service.dart';
import '../start/open_app.dart';
import 'two_phones.dart';

void main() {
  setUpAll(loadFonts);

  /// Anna made a code for this profile, and Ben has his phone in his hand.
  Future<(Someone anna, Someone ben, String code)> invited(WidgetTester tester, String profile) async {
    final online = Online();
    final anna = await Someone.withPhone('Anna', online), ben = await Someone.withPhone('Ben', online);
    await anna.pickUp(tester);
    await tap(tester, 'Try a sample farm');
    final code = await makeCode(tester, profile);
    await ben.pickUp(tester);
    return (anna, ben, code);
  }

  String typed(WidgetTester tester) => tester.widget<TextField>(find.byType(TextField)).controller!.text;

  testWidgets('someone new types the code and sees the whole herd', (tester) async {
    onPhone(tester);
    final (anna, ben, code) = await invited(tester, 'Foreman');
    await tap(tester, 'Join a farm');
    expect(mainButton(tester), ('Type the code', false));
    await type(tester, 'Code', '482');
    expect(mainButton(tester), ('5 more digits', false));
    await type(tester, 'Code', code);
    await savePicture(tester, 'profiles-and-joining-type');
    await tap(tester, 'Join the farm');
    expect(find.text('You are on Sample Farm'), findsOneWidget);
    expect(find.text('Foreman'), findsOneWidget);
    expect(find.text('100'), findsOneWidget);
    await savePicture(tester, 'profiles-and-joining-joined');
    await tap(tester, 'Open the farm');

    final book = openFarm(tester);
    expect(book.farm.cattle, hasLength(100));
    expect((book.farm.personName(book.me.person), book.profile), ('Ben', Profile.foreman));
    await tester.pump(const Duration(seconds: 2));
    await anna.pickUp(tester);
    final farm = openFarm(tester).farm;
    expect(farm.people.map(farm.personName), ['Anna', 'Ben']);

    // The farm opens by itself the next time, also without signal.
    ben.service.noSignal = true;
    await ben.pickUp(tester);
    expect(openFarm(tester).farm.cattle, hasLength(100));
  });

  testWidgets('closing the last sheet opens the farm too', (tester) async {
    final (_, _, code) = await invited(tester, 'Worker');
    await join(tester, code);
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();
    expect(openFarm(tester).profile, Profile.worker);
  });

  testWidgets('the code is written as four and four, however it is typed', (tester) async {
    await invited(tester, 'Worker');
    await tap(tester, 'Join a farm');
    await type(tester, 'Code', '48291357');
    expect(typed(tester), '4829 1357');
    await type(tester, 'Code', 'code 4829-1357, ok');
    expect(typed(tester), '4829 1357');
    await type(tester, 'Code', '4829');
    expect(typed(tester), '4829');
  });

  testWidgets('a wrong code and too many wrong codes each say what to do', (tester) async {
    onPhone(tester);
    final (_, ben, _) = await invited(tester, 'Worker');
    await join(tester, '99999999');
    expect(find.text('This code does not work. Ask for a new one.'), findsOneWidget);
    expect(typed(tester), '9999 9999');
    ben.service.problems['joinFarm'] = ServiceProblem.tooManyCodes;
    await tap(tester, 'Join the farm');
    expect(find.text('Too many wrong codes. Wait an hour, then ask for a new code.'), findsOneWidget);
    await savePicture(tester, 'profiles-and-joining-too-many');
    expect(find.byType(FarmPages), findsNothing);
  });

  testWidgets('when it stops halfway nothing half is opened, and the same code works again', (tester) async {
    final (_, ben, code) = await invited(tester, 'Worker');
    ben.service.problems['fetch'] = ServiceProblem.noSignal;
    await join(tester, code);
    expect(find.text('This needs signal. Try again.'), findsOneWidget);
    expect(await ben.files.of(ben.account.user!.id), isEmpty);
    ben.service.problems.clear();
    await tap(tester, 'Join the farm');
    await tap(tester, 'Open the farm');
    expect(openFarm(tester).farm.cattle, hasLength(100));
    expect(openFarm(tester).farm.people, hasLength(2));
  });

  testWidgets('someone with a farm of their own keeps it, and joins under the name they use there', (
    tester,
  ) async {
    final (_, ben, code) = await invited(tester, 'Foreman');
    await tap(tester, 'Start with my own cattle');
    await type(tester, 'Name of your farm', 'Doornhoek');
    await tap(tester, 'Start');
    await openFarm(tester).renameMe('Ben Botha');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tap(tester, 'Another farm');
    await join(tester, code);
    await tap(tester, 'Open the farm');
    final book = openFarm(tester);
    expect((book.farm.farmName, book.farm.personName(book.me.person)), ('Sample Farm', 'Ben Botha'));
    expect(await ben.files.of(ben.account.user!.id), hasLength(2));

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tap(tester, 'Another farm');
    await tap(tester, 'Go to my own farm');
    expect(openFarm(tester).farm.farmName, 'Doornhoek');
  });

  testWidgets('a code for the farm that is open just goes back to it', (tester) async {
    final (anna, _, code) = await invited(tester, 'Worker');
    await anna.pickUp(tester);
    final book = openFarm(tester);
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tap(tester, 'Another farm');
    await join(tester, code);
    expect(openFarm(tester), same(book));
    expect(book.profile, Profile.farmer);
    expect(find.byType(BackButton), findsNothing);
    expect(find.text('Sample Farm').hitTestable(), findsOneWidget);
  });

  for (final (width, height, text) in phones) {
    testWidgets('joining fits at $width wide with text $text times', (tester) async {
      onPhone(tester, width: width, height: height, text: text);
      final (_, _, code) = await invited(tester, 'Worker');
      await join(tester, code);
      await tap(tester, 'Open the farm');
      expect(find.byType(FarmPages), findsOneWidget);
    });
  }
}
