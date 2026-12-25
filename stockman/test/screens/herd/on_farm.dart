import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/farm/record.dart';
import 'package:stockman/screens/farm_scope.dart';
import 'package:stockman/screens/look/look.dart';
import 'package:stockman/screens/look/number_pad.dart';
import 'package:stockman/sharing/farm_service.dart';
import 'package:stockman/sharing/farm_sharing.dart';

import '../../pictures.dart';

/// Opens one page or sheet on the farm of [book], without the pages before it.
Future<void> openOnFarm(
  WidgetTester tester,
  FarmBook book,
  Future<void> Function(BuildContext context) open, {
  double width = 360,
  double height = 780,
  double text = 1,
}) async {
  onPhone(tester, width: width, height: height, text: text);
  await tester.pumpWidget(
    MaterialApp(
      key: UniqueKey(),
      debugShowCheckedModeBanner: false,
      theme: farmTheme(),
      builder: (_, pages) =>
          OpenFarm(book: book, sharing: FarmSharing(book, const NoService()), child: pages!),
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(onPressed: () => open(context), child: const Text('Open')),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Open'));
  await tester.pumpAndSettle();
}

/// Taps the keys of the number pad. They count without waiting for the page to be drawn again.
Future<void> type(WidgetTester tester, String tag) async {
  for (final key in tag.split('')) {
    await tester.tap(find.descendant(of: find.byType(NumberPad), matching: find.text(key)));
  }
}

Finder button(String words) => find.widgetWithText(FilledButton, words);

Future<void> tapOn(WidgetTester tester, Object what) async {
  final finder = what is Finder ? what : find.text(what as String).last;
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

bool isOff(WidgetTester tester, String words) => tester.widget<FilledButton>(button(words)).onPressed == null;

/// Makes the person who holds the phone a worker.
Future<void> becomeWorker(FarmBook book) => book.save(
  Act.changePeople,
  (_) => Entry('profile-changed', changes: [Change(book.me.person, What.profile, Profile.worker.name)]),
);
