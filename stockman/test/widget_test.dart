import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/src/Pages/Activities/activities_page.dart';

void main() {
  testWidgets('activities lists field jobs without a backend', (tester) async {
    await tester.pumpWidget(MaterialApp(home: ActivitiesPage()));
    expect(find.text('Weigh'), findsOneWidget);
    expect(find.text('Treatment'), findsOneWidget);
  });
}
