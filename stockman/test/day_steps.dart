import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/screens/look/number_pad.dart';

/// Taps what a person can see and reach: these words, or this part. It scrolls down to it when needed. When
/// it is nowhere, the test says what there is.
Future<void> tapOn(WidgetTester tester, Object what) async {
  final found = what is Finder ? what : find.text(what as String);
  if (found.evaluate().isEmpty) await _scrollTo(tester, found);
  if (found.evaluate().isNotEmpty) await tester.ensureVisible(found.last);
  await tester.pumpAndSettle();
  final here = found.hitTestable();
  if (here.evaluate().isEmpty) {
    final words = [
      for (final text in find.byType(Text).hitTestable().evaluate())
        (text.widget as Text).data ?? (text.widget as Text).textSpan?.toPlainText(),
      for (final sign in find.byType(Tooltip).evaluate()) '(${(sign.widget as Tooltip).message})',
    ];
    fail('$what is not here. There is: ${words.join(', ')}');
  }
  await tester.tap(here.last);
  await tester.pumpAndSettle();
}

/// A list only builds the rows that are in sight.
Future<void> _scrollTo(WidgetTester tester, Finder found) async {
  final lists = find.byWidgetPredicate(
    (part) => part is Scrollable && axisDirectionToAxis(part.axisDirection) == Axis.vertical,
  );
  for (var i = 0; i < 40 && found.evaluate().isEmpty && lists.evaluate().isNotEmpty; i++) {
    await tester.drag(lists.last, const Offset(0, -150), warnIfMissed: false);
    await tester.pump();
  }
}

/// Types on StockMan's own keys.
Future<void> typeKeys(WidgetTester tester, String keys) async {
  for (final key in keys.split('')) {
    await tester.tap(find.descendant(of: find.byType(NumberPad), matching: find.text(key)).last);
  }
  await tester.pumpAndSettle();
}

/// The back button of the phone.
Future<void> goBack(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
}
