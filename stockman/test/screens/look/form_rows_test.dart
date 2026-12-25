import 'package:flutter/material.dart' hide FormField;
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/problems.dart';
import 'package:stockman/farm/record.dart';
import 'package:stockman/screens/look/choices.dart';
import 'package:stockman/screens/look/form_rows.dart';
import 'package:stockman/screens/look/undo_bar.dart';

import '../../pictures.dart';
import 'parts_test.dart' show showPage;

/// The lines that every form is made of, and Undo after saving.
void main() {
  setUpAll(loadFonts);
  const today = Day('2027-01-04');

  testWidgets('a day is today, yesterday or an earlier one that then stands on the button', (tester) async {
    onPhone(tester);
    var day = today;
    await showPage(
      tester,
      body: StatefulBuilder(
        builder: (context, again) => Column(
          children: [
            WhenLine(today: today, day: day, onDay: (picked) => again(() => day = picked)),
            FormField('Buyer', TextEditingController(text: 'A neighbour'), hint: 'Name'),
            FormField('Price', TextEditingController(), unit: 'rand', number: true, note: 'Not needed'),
            FormLine(
              'Cause',
              warning: 'Pick one',
              child: Choices<int>(const {1: 'Illness', 2: 'Injury'}, picked: null, onPicked: (_) {}),
            ),
          ],
        ),
      ),
    );
    await tester.tap(find.text('Yesterday'));
    await tester.pumpAndSettle();
    expect(day, const Day('2027-01-03'));

    await tester.tap(find.text('Earlier'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.chevron_left));
    await tester.pumpAndSettle();
    await tester.tap(find.text('14'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(day, const Day('2026-12-14'));
    expect(find.text('14 Dec'), findsOneWidget);
    expect(find.text('Earlier'), findsNothing);
    await savePicture(tester, 'other-jobs-record-form');
  });

  testWidgets('undo works once from the bar, and says why when it can not', (tester) async {
    var undone = 0;
    await showPage(
      tester,
      open: (context) async => showUndo(ScaffoldMessenger.of(context), '0017 treated', () async => undone++),
    );
    expect(find.text('0017 treated'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect((undone, find.text('Undone').evaluate().length), (1, 1));

    await showPage(
      tester,
      open: (context) async =>
          showUndo(ScaffoldMessenger.of(context), '0017 sold', () => throw FarmProblem.notSaved),
    );
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Not saved. Try again.'), findsOneWidget);
  });
}
