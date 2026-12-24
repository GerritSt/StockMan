import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/problems.dart';
import 'package:stockman/screens/look/look.dart';
import 'package:stockman/screens/look/save_button.dart';

void main() {
  Future<void> show(WidgetTester tester, Future<void> Function()? onSave) => tester.pumpWidget(
    MaterialApp(
      theme: farmTheme(),
      home: Scaffold(body: SaveButton('Add Dam', onSave: onSave)),
    ),
  );

  testWidgets('two quick taps save once', (tester) async {
    final saving = Completer<void>();
    var saves = 0;
    await show(tester, () {
      saves++;
      return saving.future;
    });
    await tester.tap(find.text('Add Dam'));
    await tester.tap(find.text('Add Dam'));
    await tester.pump();
    await tester.tap(find.text('Add Dam'), warnIfMissed: false);
    expect(saves, 1);

    saving.complete();
    await tester.pump();
    await tester.tap(find.text('Add Dam'));
    expect(saves, 2);
  });

  testWidgets('says why it was not saved, and can be tapped again', (tester) async {
    var works = false;
    await show(tester, () async {
      if (!works) throw FarmProblem.notSaved;
    });
    await tester.tap(find.text('Add Dam'));
    await tester.pumpAndSettle();
    expect(find.text('Not saved. Try again.'), findsOneWidget);

    works = true;
    await tester.tap(find.text('Add Dam'));
    await tester.pumpAndSettle();
    expect(find.text('Not saved. Try again.'), findsNothing);
  });

  testWidgets('can\'t be tapped while something is missing', (tester) async {
    await show(tester, null);
    expect(tester.widget<FilledButton>(find.byType(FilledButton)).onPressed, isNull);
  });
}
