import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/account/account.dart';

import '../../account/stand_in_account.dart';
import '../../pictures.dart';
import '../../stand_ins.dart';
import 'open_app.dart';

void main() {
  setUpAll(loadFonts);

  Future<StandInAccount> open(WidgetTester tester) async {
    final account = StandInAccount();
    await openStockMan(tester, files: MemoryFiles(), account: account);
    return account;
  }

  Future<void> fillIn(WidgetTester tester) async {
    await type(tester, 'Your name', 'Anna');
    await type(tester, 'Email', 'anna@example.com');
    await type(tester, 'Password', 'sample-pass');
  }

  testWidgets('the button says what is still missing, and then makes the account', (tester) async {
    onPhone(tester);
    final account = await open(tester);
    await tap(tester, 'Create an account');
    expect(mainButton(tester), ('Enter your name', false));
    await type(tester, 'Your name', 'Anna');
    expect(mainButton(tester), ('Enter your email', false));
    await type(tester, 'Email', 'anna');
    expect(mainButton(tester), ('Check the email', false));
    await type(tester, 'Email', 'anna@example.com');
    expect(mainButton(tester), ('Enter a password', false));
    await type(tester, 'Password', '12345');
    expect(mainButton(tester), ('3 more characters', false));
    await savePicture(tester, 'sign-in-and-people-create');
    await type(tester, 'Password', '1234567');
    expect(mainButton(tester), ('1 more character', false));
    await type(tester, 'Password', '12345678');
    expect(mainButton(tester), ('Create account', true));

    await tap(tester, 'Create account');
    expect(find.text('Welcome, Anna'), findsOneWidget);
    expect(account.user!.email, 'anna@example.com');
  });

  for (final (problem, words) in [
    (AccountProblem.noSignal, 'This needs signal. Try again.'),
    (AccountProblem.emailInUse, 'This email already has an account.'),
    (AccountProblem.emailRefused, 'This email can\'t be used. Check it.'),
    (AccountProblem.tooManyTries, 'Too many tries. Wait a few minutes.'),
    (AccountProblem.serviceDown, 'Signing in does not work right now. Try again later.'),
    (AccountProblem.notReady, 'Signing in is not set up in this app.'),
    (AccountProblem.unknown, 'Something went wrong. Try again.'),
  ]) {
    testWidgets('${problem.name} is said in words, and what was typed stays', (tester) async {
      final account = await open(tester);
      await tap(tester, 'Create an account');
      await fillIn(tester);
      account.problem = problem;
      await tap(tester, 'Create account');
      expect(find.text(words), findsOneWidget);
      for (final typed in ['Anna', 'anna@example.com', 'sample-pass']) {
        expect(find.text(typed), findsOneWidget);
      }
      account.problem = null;
      await tap(tester, 'Create account');
      expect(find.text('Welcome, Anna'), findsOneWidget);
    });
  }

  testWidgets('signing in with a wrong password, and then with the right one', (tester) async {
    onPhone(tester);
    final account = await open(tester);
    await account.register(name: 'Anna', email: 'anna@example.com', password: 'sample-pass');
    await account.signOut();
    await tester.pumpAndSettle();

    await tap(tester, 'Sign in');
    expect(find.text('Your name'), findsNothing);
    await type(tester, 'Email', 'anna@example.com');
    await type(tester, 'Password', 'wrong');
    expect(mainButton(tester), ('Sign in', true));
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(find.text('The email or password is wrong.'), findsOneWidget);
    await savePicture(tester, 'sign-in-and-people-wrong-password');

    await type(tester, 'Password', 'sample-pass');
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(find.text('Welcome, Anna'), findsOneWidget);
  });

  testWidgets('a wrong password reminds of Google, where that works', (tester) async {
    onPhone(tester, width: 320, height: 600, text: 1.3);
    final account = await open(tester);
    account.google = true;
    await tap(tester, 'Sign in');
    await type(tester, 'Email', 'dora@example.com');
    await type(tester, 'Password', 'something');
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'The email or password is wrong. If you used Google before, go back and choose Continue with Google.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('what was typed stays when someone has an account already', (tester) async {
    await open(tester);
    await tap(tester, 'Create an account');
    await fillIn(tester);
    await tap(tester, 'I already have an account');
    expect(mainButton(tester), ('Sign in', true));
    expect(find.text('anna@example.com'), findsOneWidget);
    await tap(tester, 'Create an account');
    expect(find.text('Anna'), findsOneWidget);
  });

  testWidgets('the password is hidden until someone wants to see it', (tester) async {
    await open(tester);
    await tap(tester, 'Sign in');
    bool hidden() => tester.widgetList<TextField>(find.byType(TextField)).last.obscureText;
    expect(hidden(), isTrue);
    await tap(tester, 'Show');
    expect(hidden(), isFalse);
    await tap(tester, 'Hide');
    expect(hidden(), isTrue);
  });

  testWidgets('with a weak signal it asks once and can be left', (tester) async {
    final account = await open(tester);
    await tap(tester, 'Create an account');
    await fillIn(tester);
    account.answer = Completer();
    await tester.tap(find.text('Create account'));
    await tester.pump();
    expect(mainButton(tester), ('One moment', false));
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Your herd, on your phone.'), findsOneWidget);
    account.answer!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Welcome, Anna'), findsOneWidget);
  });

  for (final (width, height, text) in phones) {
    testWidgets('it fits at $width wide with text $text times, above the keyboard', (tester) async {
      onPhone(tester, width: width, height: height, text: text);
      final account = await open(tester);
      if (width == 360 && text == 1) await savePicture(tester, 'sign-in-and-people-welcome');
      await tap(tester, 'Create an account');
      await fillIn(tester);
      tester.view.viewInsets = const FakeViewPadding(bottom: 270 * 2);
      account.problem = AccountProblem.serviceDown;
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Create account'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Create account'));
      await tester.pumpAndSettle();
      expect(find.textContaining('does not work right now').hitTestable(), findsOneWidget);
      final button = tester.getRect(find.byType(FilledButton));
      expect(button.bottom, lessThanOrEqualTo(height - 270));
      expect(find.text('Create account').hitTestable(), findsOneWidget);
      if (width == 320 && text == 1.3) await savePicture(tester, 'sign-in-and-people-small');
    });
  }
}
