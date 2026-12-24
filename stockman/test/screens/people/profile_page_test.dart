import 'two_phones.dart';
import 'package:stockman/sharing/farm_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/farm/record.dart';
import 'package:stockman/screens/app.dart';

import '../../account/stand_in_account.dart';
import '../../pictures.dart';
import '../../stand_ins.dart';
import '../start/open_app.dart';

void main() {
  setUpAll(loadFonts);

  Future<void> openProfile(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Your profile'));
    await tester.pumpAndSettle();
  }

  /// Anna on her sample farm, with her profile open.
  Future<StandInAccount> open(WidgetTester tester, {MemoryFiles? files}) async {
    final account = await anna();
    await openStockMan(tester, files: files ?? MemoryFiles(), account: account);
    await tap(tester, 'Try a sample farm');
    await openProfile(tester);
    return account;
  }

  testWidgets('it shows who I am and changes my name, also on what I recorded', (tester) async {
    onPhone(tester);
    await open(tester);
    expect(find.text('anna@example.com'), findsOneWidget);
    expect(find.text('Farmer'), findsOneWidget);
    await savePicture(tester, 'sign-in-and-people-profile');

    await tap(tester, 'Change');
    await savePicture(tester, 'sign-in-and-people-name');
    await tester.enterText(find.byType(TextField), ' ');
    await tester.pump();
    expect(mainButton(tester), ('Save', false));
    await tester.enterText(find.byType(TextField), 'Anna Botha');
    await tester.pump();
    await tap(tester, 'Save');
    expect(find.byType(TextField), findsNothing);
    expect(find.text('Anna Botha'), findsOneWidget);
    final farm = openFarm(tester).farm;
    expect({for (final record in farm.records) farm.personName(record.person)}, {'Anna Botha'});
  });

  testWidgets('the same name again saves nothing', (tester) async {
    await open(tester);
    final before = openFarm(tester).farm.records.length;
    await tap(tester, 'Change');
    await tap(tester, 'Save');
    expect(find.byType(TextField), findsNothing);
    expect(openFarm(tester).farm.records, hasLength(before));
  });

  testWidgets('a name that is not saved stays in the field', (tester) async {
    final files = MemoryFiles();
    await open(tester, files: files);
    files.stores.values.single.fails = true;
    await tap(tester, 'Name of the farm');
    await tester.enterText(find.byType(TextField), 'Rietvlei');
    await tap(tester, 'Save');
    expect(find.text('Not saved. Try again.'), findsOneWidget);
    expect(find.text('Rietvlei'), findsOneWidget);

    files.stores.values.single.fails = false;
    await tap(tester, 'Save');
    expect(openFarm(tester).farm.farmName, 'Rietvlei');
  });

  testWidgets('the sample farm and my own farm stay apart, and I can go back', (tester) async {
    final files = MemoryFiles();
    final account = await open(tester, files: files);
    await openFarm(tester).renameMe('Anna Botha');
    await tester.pumpAndSettle();
    await tap(tester, 'Go to my own farm');
    await type(tester, 'Name of your farm', 'Doornhoek');
    await tap(tester, 'Start');
    expect((openFarm(tester).farm.farmName, openFarm(tester).farm.cattle.length), ('Doornhoek', 0));
    expect(lastRecorder(tester), 'Anna Botha');
    await openFarm(tester).addCattle([const NewAnimal(tag: '0450', colour: 'blue', kind: 'cow')]);
    await tester.pumpAndSettle();

    await openProfile(tester);
    await tap(tester, 'Go to the sample farm');
    expect(openFarm(tester).farm.cattle, hasLength(100));
    await openProfile(tester);
    await tap(tester, 'Go to my own farm');
    expect(openFarm(tester).farm.cattle.single.tag, '0450');
    expect(await files.of(account.user!.id), hasLength(2));
  });

  testWidgets('signing out asks first, and shows nothing of the farm', (tester) async {
    onPhone(tester);
    final files = MemoryFiles();
    final account = await open(tester, files: files);
    final farm = openFarm(tester).me.farm;
    await tap(tester, 'Sign out');
    await savePicture(tester, 'sign-in-and-people-sign-out');
    await tap(tester, 'Cancel');
    expect(account.user, isNotNull);

    await tap(tester, 'Sign out');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign out'));
    await tester.pumpAndSettle();
    expect(account.user, isNull);
    expect(find.text('Your herd, on your phone.'), findsOneWidget);
    expect(find.byType(FarmPages), findsNothing);

    await tap(tester, 'Sign in');
    await type(tester, 'Email', 'anna@example.com');
    await type(tester, 'Password', 'sample-pass');
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(openFarm(tester).me.farm, farm);
  });

  testWidgets('it says where the records are', (tester) async {
    await open(tester);
    await scrollTo(tester, 'Only on this phone');
    expect(find.text('Only on this phone'), findsOneWidget);
    await tap(tester, 'Where are my records?');
    expect(find.textContaining('Another phone starts empty'), findsOneWidget);
    await tap(tester, 'Close');
  });

  testWidgets('a worker can not rename the farm', (tester) async {
    onPhone(tester);
    await open(tester);
    final me = openFarm(tester).me.person;
    await openFarm(tester).save(
      Act.changePeople,
      (_) => Entry('profile-changed', changes: [Change(me, What.profile, Profile.worker.name)]),
    );
    await tester.pumpAndSettle();
    expect(find.text('Worker'), findsOneWidget);
    await tap(tester, 'Name of the farm');
    expect(find.byType(TextField), findsNothing);
    await tap(tester, 'Change');
    expect(find.byType(TextField), findsOneWidget);
  });

  for (final (width, height, text) in phones) {
    testWidgets('it fits at $width wide with text $text times', (tester) async {
      onPhone(tester, width: width, height: height, text: text);
      await open(tester);
      await openFarm(tester).renameFarm('Farm with a very long name 123');
      await tester.pumpAndSettle();
      for (final row in ['Change', 'Name of the farm']) {
        await tap(tester, row);
        tester.view.viewInsets = const FakeViewPadding(bottom: 270 * 2);
        await tester.pumpAndSettle();
        expect(find.text('Save').hitTestable(), findsOneWidget);
        tester.view.viewInsets = FakeViewPadding.zero;
        await tap(tester, 'Cancel');
      }
      for (final row in ['Where are my records?', 'Sign out']) {
        await tap(tester, row);
        await tap(tester, row == 'Sign out' ? 'Cancel' : 'Close');
      }
      if (width == 320 && text == 1.3) await savePicture(tester, 'sign-in-and-people-profile-small');
    });
  }

  testWidgets('it says when nothing is sent any more because the sign-in was refused', (tester) async {
    onPhone(tester);
    final (anna, _) = await farmOfTwo(tester);
    await openProfile(tester);
    expect(find.text('On this phone and online'), findsOneWidget);
    anna.service.problems.addAll({
      for (final function in ['send', 'fetch']) function: ServiceProblem.notSignedIn,
    });
    await tester.pump(const Duration(seconds: 16));
    await tester.pumpAndSettle();
    expect(find.text('Not sent any more. Sign out and in again.'), findsOneWidget);
    await savePicture(tester, 'profiles-and-joining-not-sent');
  });
}
