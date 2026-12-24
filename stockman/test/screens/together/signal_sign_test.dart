import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/news.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/screens/look/header.dart';
import 'package:stockman/screens/look/look.dart';
import 'package:stockman/sharing/farm_service.dart';

import '../../pictures.dart';
import 'two_phones.dart';

void main() {
  setUpAll(loadFonts);

  final cloud = find.byIcon(Icons.cloud_off_outlined).hitTestable();

  testWidgets('a page before a farm is open has no cloud', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: farmTheme(),
        home: const Scaffold(appBar: FarmHeader('Your farms')),
      ),
    );
    expect(find.text('Your farms'), findsOneWidget);
    expect(cloud, findsNothing);
  });

  testWidgets('the cloud stands there only without signal, and counts what waits', (tester) async {
    final two = await TwoPhones.start(), anna = two.anna;
    await two.show(tester, anna);
    expect(cloud, findsNothing);

    await two.loseSignal();
    await tester.pumpAndSettle();
    expect(find.byTooltip('No signal').hitTestable(), findsOneWidget);

    await anna.book.moveGroup(anna.group('1').id, camp: anna.camp('Valley'));
    await anna.book.addCamp('River');
    await tester.pumpAndSettle();
    expect(find.byTooltip('No signal, 2 saved on this phone').hitTestable(), findsOneWidget);

    await tapOn(tester, cloud);
    expect(find.text('2 saved on this phone'), findsOneWidget);
    expect(
      find.text('Ben can\'t see these yet. They go out by themselves once there is signal.'),
      findsOneWidget,
    );
    expect(find.text('Group 1 moved to Valley'), findsOneWidget);
    expect(find.text('River added'), findsOneWidget);
    expect(find.text('Last news from the farm'), findsOneWidget);

    // Signal comes back while the sheet is open.
    await two.connect();
    await tester.pumpAndSettle();
    expect(find.text('Signal is back. Everything is sent.'), findsOneWidget);
    await tapOn(tester, 'Close');
    expect(cloud, findsNothing);
    expect(anna.book.waiting, isEmpty);
    await two.end(tester);
  });

  testWidgets('without anything waiting it says that you can go on', (tester) async {
    final two = await TwoPhones.start();
    await two.loseSignal();
    await two.show(tester, two.anna);
    await tapOn(tester, cloud);
    expect(find.text('You can keep working. Everything is saved on this phone.'), findsOneWidget);
    await two.end(tester);
  });

  testWidgets('a long day without signal still fits, also on a small phone', (tester) async {
    final two = await TwoPhones.start(), anna = two.anna;
    await two.loseSignal();
    for (var i = 1; i <= 9; i++) {
      await anna.book.addCamp('Far camp behind the river $i');
    }
    await two.show(tester, anna, width: 320, height: 560, text: 1.3);
    await tapOn(tester, cloud);
    expect(find.text('9 saved on this phone'), findsOneWidget);
    expect(find.text('and 3 more'), findsOneWidget);
    await two.end(tester);
  });

  testWidgets('when it is not the signal, it says what is wrong', (tester) async {
    final two = await TwoPhones.start(), anna = two.anna;
    anna.service.problems['send'] = ServiceProblem.refused;
    await anna.book.addCamp('River');
    await two.lookFor(anna);
    await two.show(tester, anna);
    await tapOn(tester, cloud);
    expect(find.text('Something went wrong. Try again.'), findsNothing, reason: 'there is nothing to try');
    expect(find.text('Not sent yet. The app keeps trying.'), findsOneWidget);
    await two.end(tester);
  });

  testWidgets('a farm on one phone never shows it', (tester) async {
    final two = TwoPhones();
    await two.alone();
    await two.show(tester, two.anna);
    await two.anna.book.addCamp('River');
    // Not even when the signal went while Anna invited someone.
    two.anna.service.problems['send'] = ServiceProblem.noSignal;
    await expectLater(two.anna.sharing.invite(Profile.worker), throwsA(ServiceProblem.noSignal));
    expect(two.anna.sharing.state.problem, isNotNull);
    await tester.pumpAndSettle();
    expect(cloud, findsNothing);
    await two.end(tester);
  });
}
