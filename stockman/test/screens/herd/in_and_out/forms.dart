import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/farm_book.dart';

/// Types in the field of this line of a form. With two such lines on screen it takes the lower one.
Future<void> fillIn(WidgetTester tester, String line, String words) async {
  final named = find.byWidgetPredicate((one) => one is Semantics && one.properties.label == line).last;
  final field = find.descendant(of: named, matching: find.byType(TextField));
  await tester.ensureVisible(field);
  await tester.enterText(field, words);
  await tester.pumpAndSettle();
}

/// The animal with this tag. The test fails when there are two.
Animal tagged(FarmBook book, String tag) => book.farm.cattle.singleWhere((animal) => animal.tag == tag);

/// Taps Undo in the message at the bottom.
Future<void> undoIt(WidgetTester tester) async {
  await tester.tap(find.text('Undo'));
  await tester.pumpAndSettle();
  expect(find.text('Undone'), findsOneWidget);
}
