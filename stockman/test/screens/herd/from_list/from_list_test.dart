import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/list/loads.dart';
import 'package:stockman/screens/farm_scope.dart';

import '../../../pictures.dart';
import '../../app_test.dart' show openApp;
import '../../farm/open_farm.dart' show bookOf, storeOf, tapOn;

/// From the Farm page to the herd with a list, the way a farmer does it. The files are invented.
void main() {
  setUpAll(loadFonts);

  PickFile file(String name) => () async {
    // Widget tests have their own time, so the file is read in one go.
    return (name: name, bytes: File('test/input/lists/$name').readAsBytesSync());
  };

  Future<void> tap(WidgetTester tester, String words) => tapOn(tester, find.text(words).last);

  /// Taps the name above a column. The tags stay in view, so a column that is just in view stands behind them.
  Future<void> tapName(WidgetTester tester, String words) async {
    await tester.ensureVisible(find.text(words).last);
    await tester.pumpAndSettle();
    await tester.drag(find.text(words).last, const Offset(160, 0), warnIfMissed: false);
    await tester.pumpAndSettle();
    await tester.tap(find.text(words).last);
    await tester.pumpAndSettle();
  }

  FilledButton bottom(WidgetTester tester, String words) =>
      tester.widget<FilledButton>(find.widgetWithText(FilledButton, words));

  /// To the page where the file is chosen, on an empty farm.
  Future<void> open(
    WidgetTester tester,
    PickFile pick, {
    double width = 360,
    double height = 780,
    double text = 1,
    Future<void> Function(FarmBook book)? fill,
  }) async {
    onPhone(tester, width: width, height: height, text: text);
    await openApp(tester, pickFile: pick, fill: fill);
    await tester.tap(find.text('Herd').last);
    await tester.pumpAndSettle();
    await tapOn(tester, find.byTooltip('Add cattle'));
    await savePicture(tester, 'load-excel-list-add-${width.round()}');
    await tap(tester, 'From an Excel list');
  }

  for (final (width, height, text) in const [(360.0, 780.0, 1.0), (320.0, 600.0, 1.3), (412.0, 900.0, 1.0)]) {
    testWidgets('an Afrikaans list of 100, $width wide with letters $text', (tester) async {
      Future<void> picture(String name) =>
          savePicture(tester, 'load-excel-list-$name${width == 360 ? '' : '-${width.round()}'}');

      await open(tester, file('beeste-2026.xlsx'), width: width, height: height, text: text);
      await picture('file');
      await tap(tester, 'Choose a file on this phone');

      // The sheet of sold cattle is off by itself.
      expect(find.text('Which sheets?'), findsOneWidget);
      expect(bottom(tester, 'Read 101 rows').onPressed, isNotNull);
      await picture('sheets');
      await tap(tester, 'Read 101 rows');

      // The app asks about the column without a heading.
      expect(find.text('What is in the column without a name?'), findsOneWidget);
      expect(bottom(tester, '1 column to answer').onPressed, isNull);
      await picture('columns');
      await tap(tester, 'Give it my own name');
      await picture('own-name');
      await tester.enterText(find.byType(TextField), 'Dipped');
      await tester.pumpAndSettle();
      await tap(tester, 'Use this name');
      // The heading of the weights is Gewig 12/11, and the app doesn't fill in the year.
      expect(find.text('When was Gewig 12/11 weighed?'), findsOneWidget);
      await tap(tester, '12 Nov 2026');
      expect(find.text('Everything has an answer'), findsOneWidget);
      await picture('columns-done');
      await tapName(tester, 'Cow, bull or calf');
      await picture('field');
      await tap(tester, 'Cancel');
      await tap(tester, 'The columns are right');

      // Nothing is saved yet, and nothing disappears without a word.
      expect(find.text('Before you load'), findsOneWidget);
      expect(bookOf(tester).farm.cattle, isEmpty);
      await picture('before');
      await tapOn(tester, find.text('2 rows are crossed out'));
      await picture('crossed-out');
      await tap(tester, 'They are gone');
      await tapOn(tester, find.text('0042 is in the file twice'));
      await picture('twice');
      await tap(tester, 'Two different animals');
      await tester.drag(find.byType(ListView).last, const Offset(0, -380));
      await tester.pumpAndSettle();
      await picture('also-read');
      await tap(tester, 'Load 92 cattle and 64 old weights');

      // Two calves without a tag can wait.
      final book = bookOf(tester);
      expect(book.farm.cattle, hasLength(92));
      expect(find.text('92 cattle and 64 old weights loaded'), findsWidgets);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await tap(tester, 'Work');
      expect(find.text('2 questions about your file'), findsOneWidget);
      await picture('work');
      await tap(tester, '2 questions about your file');
      await picture('questions');
      await tapOn(tester, find.textContaining('No tag in row').first);
      await picture('no-tag');
      await tap(tester, 'Load it without a tag');
      expect(book.farm.cattle, hasLength(93));
      await tapOn(tester, find.textContaining('No tag in row').first);
      await tap(tester, 'Leave it out');
      expect(find.text('Questions'), findsNothing);
      expect(find.textContaining('about your file'), findsNothing);
      expect(book.farm.cattle, hasLength(93));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('the card of an animal shows what the list said', (tester) async {
    await open(tester, file('beeste-2026.xlsx'));
    await tap(tester, 'Choose a file on this phone');
    await tap(tester, 'Read 101 rows');
    await tap(tester, 'Give it my own name');
    await tester.enterText(find.byType(TextField), 'Dipped');
    await tester.pumpAndSettle();
    await tap(tester, 'Use this name');
    // The day of the weights can wait.
    await tap(tester, 'Go on, 1 can wait');
    await tap(tester, 'Load 90 cattle');
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tap(tester, '0014');
    expect(find.textContaining('Joined the herd'), findsOneWidget);
    expect(find.text('From beeste-2026.xlsx, Koeie, row 5'), findsOneWidget);
    expect(find.textContaining('Dipped'), findsOneWidget);
    await savePicture(tester, 'load-excel-list-card');
  });

  testWidgets('an English CSV list, and taking it back', (tester) async {
    await open(tester, file('herd-report.csv'));
    await tap(tester, 'Choose a file on this phone');
    // A CSV has one sheet and every heading is known, so the app asks nothing.
    expect(find.text('Every column has a name'), findsOneWidget);
    await savePicture(tester, 'load-excel-list-english');
    await tap(tester, 'The columns are right');
    await tap(tester, 'Load 33 cattle');
    final book = bookOf(tester);
    expect(book.farm.cattle, hasLength(33));
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tapOn(tester, find.byTooltip('Add cattle'));
    await tap(tester, 'From an Excel list');
    await savePicture(tester, 'load-excel-list-loaded');
    await tap(tester, 'Take it back');
    await savePicture(tester, 'load-excel-list-back');
    await tap(tester, 'Take it back');
    expect(book.farm.cattle, isEmpty);
    expect(book.farm.loads, isEmpty);
    expect(find.text('Loaded'), findsNothing);
  });

  testWidgets('a full phone loads nothing and says so, and trying again works', (tester) async {
    await open(tester, file('herd-report.csv'));
    await tap(tester, 'Choose a file on this phone');
    await tap(tester, 'The columns are right');
    storeOf(tester).fails = true;
    await tap(tester, 'Load 33 cattle');
    expect(find.text('Before you load'), findsOneWidget);
    expect(bookOf(tester).farm.cattle, isEmpty);
    storeOf(tester).fails = false;
    await tap(tester, 'Load 33 cattle');
    expect(bookOf(tester).farm.cattle, hasLength(33));
  });

  testWidgets('without a column of tags nothing is loaded', (tester) async {
    await open(
      tester,
      () async => (name: 'a.csv', bytes: File('test/input/lists/herd-report.csv').readAsBytesSync()),
    );
    await tap(tester, 'Choose a file on this phone');
    await tap(tester, 'Tag number');
    await tap(tester, 'Leave it out');
    await tap(tester, 'The columns are right');
    expect(find.text('Before you load'), findsNothing);
    expect(find.textContaining('Which column has the tag number?'), findsOneWidget);
  });

  testWidgets('a file that can\'t be read says why, and closing the window of the phone does nothing', (
    tester,
  ) async {
    var picks = 0;
    await open(
      tester,
      () async => ++picks == 1
          ? null
          : (
              name: 'photo.pdf',
              bytes: File('test/input/lists/make_lists.py').readAsBytesSync()..setAll(0, '%PDF'.codeUnits),
            ),
    );
    await tap(tester, 'Choose a file on this phone');
    expect(find.text('Choose the file'), findsOneWidget);
    await tap(tester, 'Choose a file on this phone');
    expect(find.text('This is a PDF'), findsOneWidget);
    await savePicture(tester, 'load-excel-list-wrong-file');
  });

  testWidgets('cattle that are in the herd already are not loaded again', (tester) async {
    await open(
      tester,
      file('herd-report.csv'),
      fill: (book) => book.addCattle([const NewAnimal(tag: '0017', colour: 'blue', kind: 'cow')]),
    );
    await tap(tester, 'Choose a file on this phone');
    await tap(tester, 'The columns are right');
    expect(find.widgetWithText(FilledButton, 'Load 32 cattle'), findsOneWidget);
    await tapOn(tester, find.text('Already in the herd'));
  });
}
