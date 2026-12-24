import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/screens/app.dart';
import 'package:stockman/screens/farm_scope.dart';

import '../../stand_ins.dart';

/// Helpers for the pages about groups. The app is open already, with `openApp` from `app_test.dart`.

BuildContext _farm(WidgetTester tester) => tester.element(find.byType(FarmPages, skipOffstage: false));

FarmBook bookOf(WidgetTester tester) => FarmScope.of(_farm(tester)).book;

/// What the phone has written down. Set its `fails` to try a phone that can't write.
MemoryStore storeOf(WidgetTester tester) =>
    (AppScope.of(_farm(tester)).phone.files as MemoryFiles).stores.values.single;

/// Scrolls to it when needed, and taps it.
Future<void> tapOn(WidgetTester tester, Finder finder) async {
  // A list only builds the rows that are in sight.
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(finder, 120, scrollable: find.byType(Scrollable).hitTestable().first);
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}
