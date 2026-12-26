import 'two_phones.dart';
import 'package:stockman/sharing/farm_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/account/account.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/farm/record.dart';
import 'package:stockman/screens/app.dart';

import '../../account/stand_in_account.dart';
import '../../day_steps.dart';
import '../../pictures.dart';
import '../../stand_ins.dart';
import '../start/open_app.dart';

void main() {
  setUpAll(loadFonts);

  Future<void> openSettings(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
  }

  /// Anna on her sample farm, with the settings open.
  Future<StandInAccount> open(WidgetTester tester, {MemoryFiles? files}) async {
    final account = await anna();
    await openStockMan(tester, files: files ?? MemoryFiles(), account: account);
    await tap(tester, 'Try a sample farm');
    await openSettings(tester);
    return account;
  }

  testWidgets('it shows who I am and changes my name, also on what I recorded', (tester) async {
    onPhone(tester);
    await open(tester);
    expect(find.text('Anna'), findsOneWidget);
    expect(find.text('Sample Farm'), findsOneWidget);
    expect(find.text('anna@example.com'), findsNothing);
    await savePicture(tester, 'settings');

    await tap(tester, 'Your details');
    expect(find.text('anna@example.com'), findsOneWidget);
    await savePicture(tester, 'account-page-open');
    await tester.tap(find.bySemanticsLabel('Change name'));
    await tester.pumpAndSettle();
    expect(mainButton(tester), ('Type another name', false));
    await tester.enterText(find.byType(TextField), ' ');
    await tester.pump();
    expect(mainButton(tester), ('Type another name', false));
    await tester.enterText(find.byType(TextField), 'Anna Botha ');
    await tester.pump();
    await savePicture(tester, 'account-page-name');
    await tap(tester, 'Call me Anna Botha');
    expect(find.byType(TextField), findsNothing);
    expect(find.text('Your name is Anna Botha'), findsOneWidget);
    final farm = openFarm(tester).farm;
    expect({for (final record in farm.records) farm.personName(record.person)}, {'Anna Botha'});
  });

  Future<void> openPassword(WidgetTester tester) async {
    await tap(tester, 'Your details');
    await tester.tap(find.bySemanticsLabel('Change password'));
    await tester.pumpAndSettle();
  }

  const fresh = 'New password, at least 8 characters';

  testWidgets('a new password works from then on, and the farm stays open', (tester) async {
    onPhone(tester);
    final account = await open(tester);
    await openPassword(tester);
    expect(mainButton(tester), ('Enter the old password', false));
    await type(tester, 'Old password', 'sample-pass');
    expect(mainButton(tester), ('Enter a new password', false));
    await type(tester, fresh, 'sample-pass');
    expect(mainButton(tester), ('Choose another password', false));
    await type(tester, fresh, 'another');
    expect(mainButton(tester), ('1 more character', false));
    await savePicture(tester, 'account-page-password');
    await type(tester, fresh, 'another-pass');
    expect(tester.widgetList<TextField>(find.byType(TextField)).map((one) => one.obscureText), [true, true]);
    await tap(tester, 'Show the passwords');
    expect(tester.widgetList<TextField>(find.byType(TextField)).map((one) => one.obscureText), [
      false,
      false,
    ]);
    await tap(tester, 'Change the password');
    expect(find.text('Your password is changed'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    expect(openFarm(tester).farm.cattle, hasLength(100));

    await account.signOut();
    await expectLater(
      account.signIn(email: 'anna@example.com', password: 'sample-pass'),
      throwsA(AccountProblem.wrongPassword),
    );
    await account.signIn(email: 'anna@example.com', password: 'another-pass');
  });

  testWidgets('when it does not work it says why, and keeps what was typed', (tester) async {
    onPhone(tester);
    final account = await open(tester);
    await openPassword(tester);
    await type(tester, 'Old password', 'not-this-one');
    await type(tester, fresh, 'another-pass');
    await tap(tester, 'Change the password');
    expect(find.text('The old password is wrong.'), findsOneWidget);

    account.problem = AccountProblem.noSignal;
    await type(tester, 'Old password', 'sample-pass');
    await tap(tester, 'Change the password');
    expect(find.text('This needs signal. Try again.'), findsOneWidget);

    account
      ..problem = null
      ..losesAnswer = true;
    await tap(tester, 'Change the password');
    expect(find.textContaining('No answer came'), findsOneWidget);
    expect(account.user!.name, 'Anna');
    await tap(tester, 'Change the password');
    expect(find.text('Your password is changed'), findsOneWidget);
  });

  testWidgets('someone who came with Google sees that, and no password', (tester) async {
    onPhone(tester);
    final account = StandInAccount();
    await account.signInWithGoogle();
    await openStockMan(tester, files: MemoryFiles(), account: account);
    await tap(tester, 'Try a sample farm');
    await openSettings(tester);
    await tap(tester, 'Your details');
    expect(find.text('Google'), findsOneWidget);
    expect(find.text('Password'), findsNothing);
    await tap(tester, 'Your details');
    expect(find.text('Google'), findsNothing);
  });

  testWidgets('a name that is not saved stays in the field', (tester) async {
    final files = MemoryFiles();
    await open(tester, files: files);
    files.stores.values.single.fails = true;
    await tapOn(tester, 'Photo, people and medicine');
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
    await tap(tester, 'Another farm');
    await tap(tester, 'Go to my own farm');
    await type(tester, 'Name of your farm', 'Doornhoek');
    await tap(tester, 'Start');
    expect((openFarm(tester).farm.farmName, openFarm(tester).farm.cattle.length), ('Doornhoek', 0));
    expect(lastRecorder(tester), 'Anna Botha');
    await openFarm(tester).addCattle([const NewAnimal(tag: '0450', colour: 'blue', kind: 'cow')]);
    await tester.pumpAndSettle();

    await openSettings(tester);
    await tap(tester, 'Another farm');
    await tap(tester, 'Go to the sample farm');
    expect(openFarm(tester).farm.cattle, hasLength(100));
    await openSettings(tester);
    await tap(tester, 'Another farm');
    await tap(tester, 'Go to my own farm');
    expect(openFarm(tester).farm.cattle.single.tag, '0450');
    expect(await files.of(account.user!.id), hasLength(2));
  });

  testWidgets('signing out asks first, and shows nothing of the farm', (tester) async {
    onPhone(tester);
    final files = MemoryFiles();
    final account = await open(tester, files: files);
    final farm = openFarm(tester).me.farm;
    await tap(tester, 'Your details');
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
    expect(find.text('Only on this phone'), findsOneWidget);
    await tap(tester, 'My records');
    expect(find.textContaining('Another phone starts empty'), findsOneWidget);
    await tap(tester, 'Close');

    await tap(tester, 'StockMan 1.0.0');
    expect(find.textContaining('U.S. Department of Agriculture, CC BY 2.0'), findsOneWidget);
  });

  testWidgets('a second quick tap in a sheet does not close the page below it', (tester) async {
    onPhone(tester);
    await open(tester);
    await tap(tester, 'My records');
    final excel = find.text('Get my records in Excel');
    await tester.tap(excel);
    await tester.tap(excel, warnIfMissed: false);
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Your details'), findsOneWidget);
  });

  testWidgets('a worker can not rename the farm', (tester) async {
    onPhone(tester, height: 900);
    await open(tester);
    final me = openFarm(tester).me.person;
    await openFarm(tester).save(
      Act.changePeople,
      (_) => Entry('profile-changed', changes: [Change(me, What.profile, Profile.worker.name)]),
    );
    await tester.pumpAndSettle();
    await tapOn(tester, 'People and medicine');
    expect(find.text('You are a worker'), findsOneWidget);
    expect(find.text('Name of the farm'), findsNothing);
    expect(find.text('Photo of the farm'), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tap(tester, 'Your details');
    await tester.tap(find.bySemanticsLabel('Change name'));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsOneWidget);
  });

  for (final (width, height, text) in phones) {
    testWidgets('it fits at $width wide with text $text times', (tester) async {
      onPhone(tester, width: width, height: height, text: text);
      await open(tester);
      await openFarm(tester).renameFarm('Farm with a very long name 123');
      await tester.pumpAndSettle();
      await openPassword(tester);
      if (width == 320) await savePicture(tester, 'account-page-small');
      tester.view.viewInsets = const FakeViewPadding(bottom: 270 * 2);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Enter the old password'));
      await tester.pumpAndSettle();
      expect(find.text('Enter the old password').hitTestable(), findsOneWidget);
      tester.view.viewInsets = FakeViewPadding.zero;
      await tester.pumpAndSettle();
      await tap(tester, 'Sign out');
      await tap(tester, 'Cancel');
      await tapOn(tester, 'Photo, people and medicine');
      await tap(tester, 'Name of the farm');
      tester.view.viewInsets = const FakeViewPadding(bottom: 270 * 2);
      await tester.pumpAndSettle();
      expect(find.text('Save').hitTestable(), findsOneWidget);
      tester.view.viewInsets = FakeViewPadding.zero;
      await tap(tester, 'Cancel');
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView), const Offset(0, 2000));
      await tester.pumpAndSettle();
      await tap(tester, 'Your details');
      if (width == 320 && text == 1.3) await savePicture(tester, 'settings-small');
      await tap(tester, 'My records');
      await tap(tester, 'Close');
    });
  }

  testWidgets('it says when nothing is sent any more because the sign-in was refused', (tester) async {
    onPhone(tester, height: 900);
    final (anna, _) = await farmOfTwo(tester);
    await openSettings(tester);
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
