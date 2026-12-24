import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/screens/app.dart';
import 'package:stockman/screens/people/feedback.dart';

import '../../pictures.dart';
import '../../stand_ins.dart';
import '../start/open_app.dart';

void main() {
  setUpAll(loadFonts);

  /// Anna on her sample farm, with the sheet open. [sent] gets what goes to the phone.
  Future<void> open(WidgetTester tester, Future<bool> Function(String text) sent) async {
    await tester.pumpWidget(
      StockMan(
        key: UniqueKey(),
        phone: testPhone(account: await anna(), sendText: sent),
      ),
    );
    await tester.pumpAndSettle();
    await tap(tester, 'Try a sample farm');
    await tester.tap(find.byTooltip('Your profile'));
    await tester.pumpAndSettle();
    await tap(tester, 'Send feedback');
  }

  testWidgets('it sends only what was typed and the version, and stays when they change their mind', (
    tester,
  ) async {
    onPhone(tester);
    final sent = <String>[];
    var goes = false;
    await open(tester, (text) async {
      sent.add(text);
      return goes;
    });
    expect(mainButton(tester), ('Send', false));
    await savePicture(tester, 'profile-extras-feedback');

    await tap(tester, 'I miss something');
    await type(tester, 'Your feedback', ' A list of bulls ');
    await tap(tester, 'Send');
    expect(sent, ['I miss something\n\nA list of bulls\n\nStockMan $appVersion']);
    expect(find.text(' A list of bulls '), findsOneWidget);

    // A second tap on the kind takes it off again.
    goes = true;
    await tap(tester, 'I miss something');
    await tap(tester, 'Send');
    expect(sent.last, 'A list of bulls\n\nStockMan $appVersion');
    expect(find.text('Say it in your own words'), findsNothing);
    expect(find.text('Where are my records?'), findsOneWidget);
  });

  testWidgets('when the phone can\'t send, it says so and keeps the words', (tester) async {
    await open(tester, (_) async => throw const FileSystemException('no app'));
    await type(tester, 'Your feedback', 'It is slow');
    await tap(tester, 'Send');
    expect(find.text('Something went wrong. Try again.'), findsOneWidget);
    expect(find.text('It is slow'), findsOneWidget);
  });

  for (final (width, height, text) in phones) {
    testWidgets('it fits at $width by $height with text $text times', (tester) async {
      onPhone(tester, width: width, height: height, text: text);
      await open(tester, (_) async => true);
      expect(tester.takeException(), isNull);
      if (width == 320 && text > 1) await savePicture(tester, 'profile-extras-feedback-small');
    });
  }

  test('the version is the one of this app', () {
    expect(File('pubspec.yaml').readAsStringSync(), contains('\nversion: $appVersion\n'));
  });
}
