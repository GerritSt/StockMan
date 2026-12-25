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

  const button = 'Continue with Google';

  Future<StandInAccount> open(WidgetTester tester, {bool google = true}) async {
    final account = StandInAccount()..google = google;
    await openStockMan(tester, files: MemoryFiles(), account: account);
    return account;
  }

  testWidgets('one tap and the farmer is in', (tester) async {
    await open(tester);
    await tap(tester, button);
    expect(find.text('Welcome, Dora'), findsOneWidget);
    // Someone new can use the code of an invite right away.
    expect(find.text('Join a farm'), findsOneWidget);
  });

  testWidgets('without Google the button is not there, and email works', (tester) async {
    await open(tester, google: false);
    expect(find.text(button), findsNothing);
    await tap(tester, 'Create an account');
    expect(find.text('Email'), findsOneWidget);
  });

  testWidgets('coming back without choosing is said, and can be tried again', (tester) async {
    onPhone(tester);
    final account = await open(tester);
    final chosen = account.chosen;
    account.chosen = null;
    await tap(tester, button);
    expect(find.text('You did not choose a Google account.'), findsOneWidget);
    await savePicture(tester, 'google-sign-in-not-chosen');
    account
      ..chosen = chosen
      ..problem = AccountProblem.noSignal;
    await tap(tester, button);
    expect(find.text('This needs signal. Try again.'), findsOneWidget);
    account.problem = null;
    await tap(tester, button);
    expect(find.text('Welcome, Dora'), findsOneWidget);
  });

  testWidgets('while it waits, a second tap does nothing and email still works', (tester) async {
    final account = await open(tester);
    account.answer = Completer();
    await tester.tap(find.text(button));
    await tester.pump();
    expect(mainButton(tester), ('One moment', false));
    await tap(tester, 'Sign in');
    expect(find.text('Password'), findsOneWidget);
    account.answer!.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('the other buttons do not move when the button comes', (tester) async {
    onPhone(tester);
    await open(tester, google: false);
    final without = tester.getRect(find.byType(OutlinedButton));
    await open(tester);
    expect(tester.getRect(find.byType(OutlinedButton)), without);
  });

  for (final (width, height, text) in phones) {
    testWidgets('it fits at $width wide with text $text times', (tester) async {
      onPhone(tester, width: width, height: height, text: text);
      final account = await open(tester);
      await tester.runAsync(
        () => precacheImage(
          const AssetImage('assets/images/google_g.png'),
          tester.element(find.byType(Scaffold).first),
        ),
      );
      await tester.pumpAndSettle();
      if (width == 360 && text == 1) await savePicture(tester, 'google-sign-in-welcome');
      account.problem = AccountProblem.googleNotReady;
      await tap(tester, button);
      expect(find.text('Google does not work here yet. Use your email.').hitTestable(), findsOneWidget);
      expect(find.text('Sign in').hitTestable(), findsOneWidget);
      if (width == 320 && text == 1.3) await savePicture(tester, 'google-sign-in-small');
    });
  }
}
