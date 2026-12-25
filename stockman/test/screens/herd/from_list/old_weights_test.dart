import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/list/loads.dart';
import 'package:stockman/farm/records_out.dart';
import 'package:stockman/screens/herd/from_list/sheet_table.dart';

import '../../../pictures.dart';
import '../../app_test.dart' show openApp;
import '../../farm/open_farm.dart' show bookOf, tapOn;
import '../../small_phone_test.dart' show cutWords;

/// The old weights of a farmer's list, asked about on their own sheet. The list is invented.
void main() {
  setUpAll(loadFonts);

  Future<({String name, Uint8List bytes})?> list() async =>
      (name: 'Beeste 2026.xlsx', bytes: File('test/input/lists/gewigte-2026.xlsx').readAsBytesSync());

  Future<void> tap(WidgetTester tester, String words) => tapOn(tester, find.text(words).last);

  /// To the farmer's own sheet, on an empty farm.
  Future<void> open(
    WidgetTester tester, {
    double width = 360,
    double height = 780,
    double text = 1,
    Future<void> Function(FarmBook book)? fill,
  }) async {
    onPhone(tester, width: width, height: height, text: text);
    await openApp(tester, pickFile: list, fill: fill);
    await tester.tap(find.text('Herd').last);
    await tester.pumpAndSettle();
    await tapOn(tester, find.byTooltip('Add cattle'));
    await tap(tester, 'From an Excel list');
    await tap(tester, 'Choose a file on this phone');
    await tester.tap(find.byType(FilledButton).last);
    await tester.pumpAndSettle();
  }

  List<String> weights(FarmBook book, String tag) => [
    for (final one in book.farm.weightsOut(book.farm.cattle.singleWhere((one) => one.tag == tag).id))
      '${one.record.on.text} ${one.grams / 1000}',
  ];

  /// Whether the words are on the part of the phone that can be seen, and not behind the tags.
  void seen(WidgetTester tester, String words) => expect(find.text(words).hitTestable(), findsWidgets);

  /// Moves the sheet until a cell can be seen beside the tags, as a farmer does, and taps it.
  Future<void> tapCell(WidgetTester tester, String words) async {
    final cell = find.text(words), at = tester.getRect(find.byType(SheetTable));
    for (var tries = 0; cell.hitTestable().evaluate().isEmpty && tries < 40; tries++) {
      final isBuilt = cell.evaluate().isNotEmpty;
      final right = isBuilt && tester.getCenter(cell).dx > at.right;
      await tester.dragFrom(
        Offset(at.center.dx, at.bottom - 20),
        isBuilt ? Offset(right ? -60 : 60, 0) : const Offset(0, -40),
      );
      await tester.pumpAndSettle();
      if (isBuilt && tester.getCenter(cell).dy > at.bottom - 20) {
        await tester.dragFrom(Offset(at.center.dx, at.bottom - 20), const Offset(0, -40));
        await tester.pumpAndSettle();
      }
    }
    await tester.tap(cell);
    await tester.pumpAndSettle();
  }

  Future<void> pickDay(WidgetTester tester, String day) async {
    await tap(tester, 'Pick the day');
    await tester.tap(find.text(day).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
  }

  for (final (width, height, text) in const [
    (360.0, 780.0, 1.0),
    (320.0, 600.0, 1.3),
    (320.0, 640.0, 1.0),
    (412.0, 900.0, 1.3),
  ]) {
    testWidgets('six questions on the sheet, $width by $height with letters $text', (tester) async {
      Future<void> picture(String name) => savePicture(
        tester,
        'old-weights-$name${width == 360 ? '' : '-${width.round()}${text == 1 ? '' : '-$text'}'}',
      );
      // Whatever is asked, the tag of that row is beside it.
      void tagBeside(String tag, String cell) {
        final left = tester.getRect(find.text(tag).hitTestable().first);
        final right = tester.getRect(find.text(cell).hitTestable().first);
        expect(left.right, lessThan(right.left), reason: '$tag beside $cell');
        expect((left.center.dy - right.center.dy).abs(), lessThan(3));
        expect(right.right, lessThanOrEqualTo(width));
      }

      await open(tester, width: width, height: height, text: text);
      expect(find.text('Question 1 of 6'), findsOneWidget);
      expect(find.text('When was Speengewig weighed?'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Go on, 6 can wait'), findsOneWidget);
      await picture('no-day');
      await tap(tester, 'Keep as a note');

      expect(find.text('When was Gewig Mrt 2026 weighed?'), findsOneWidget);
      await picture('month');
      await tap(tester, 'Pick the day');
      await picture('calendar');
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      await pickDay(tester, '14');

      expect(find.text('Did 0023 weigh 3420 kg?'), findsOneWidget);
      await picture('odd');
      tagBeside('0023', '3420');
      expect(cutWords(tester, find.byType(FilledButton).last), isEmpty);
      await tap(tester, 'Leave it out');

      expect(find.text('Did 0034 weigh 43 kg?'), findsOneWidget);
      await picture('odd-2');
      tagBeside('0034', '43');
      await tap(tester, 'Load it as it is');

      // The next two are on the other sheet, and it opens by itself.
      expect(find.text('17 has two weights on 14 Aug 2024'), findsOneWidget);
      await picture('same-day');
      tagBeside('17', '268');
      await tap(tester, '268 kg');
      expect(find.text('0061 is not in your herd'), findsOneWidget);
      await picture('not-in-herd');
      tagBeside('0061', '352');
      await tap(tester, 'Add 0061 as an animal');
      expect(find.text('Everything has an answer'), findsOneWidget);
      await picture('done');

      // An answer can be changed where it stands.
      await tapOn(tester, find.text('Beeste'));
      await tapCell(tester, '43');
      expect(find.textContaining(', loaded'), findsOneWidget);
      await tap(tester, 'Leave it out');
      expect(find.text('Everything has an answer'), findsOneWidget);

      await tap(tester, 'The columns are right');
      await picture('before');
      await tapOn(tester, find.text('Weights that stay out'));
      await picture('stays-out');
      await tap(tester, 'Load 25 cattle and 91 old weights');
      final book = bookOf(tester);
      expect(weights(book, '0017'), hasLength(5));
      expect(weights(book, '0017')[1], startsWith('2026-03-14'));
      expect(weights(book, '17').last, '2024-08-14 268.0');
      expect(weights(book, '0061'), hasLength(2));
      expect(weights(book, '0034').first, startsWith('2026-03-14'));
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await picture('herd');

      // An old weight on the card says where it comes from, and one that is wrong goes alone.
      await tap(tester, '0017');
      expect(find.text('From your list, Beeste 2026.xlsx'), findsWidgets);
      await tapOn(tester, find.text('Fix history'));
      await picture('card');
      await tapOn(tester, find.text('Wrong').hitTestable().first);
      await tap(tester, 'Filled in wrong');
      expect(find.textContaining('it goes for all of them'), findsNothing);
      await tap(tester, 'Take this back for 0017');
      expect(weights(book, '0017'), hasLength(4));
      await picture('card-back');
      await tap(tester, 'Undo');
      expect(weights(book, '0017'), hasLength(5));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('the tags stay in view however far the sheet moves', (tester) async {
    await open(tester, width: 320, height: 640);
    await tester.drag(find.text('0011'), const Offset(-900, 0), warnIfMissed: false);
    await tester.pumpAndSettle();
    for (final words in ['Tag number', '0011', '0014', '3', '4', 'Ras']) {
      seen(tester, words);
    }
    await tester.dragFrom(tester.getCenter(find.byType(SheetTable)), const Offset(0, -300));
    await tester.pumpAndSettle();
    seen(tester, 'Tag number');
  });

  testWidgets('questions wait on the Work page, and an answer adds its weights', (tester) async {
    await open(tester);
    await tap(tester, 'Go on, 6 can wait');
    await savePicture(tester, 'old-weights-before-waiting');
    await tap(tester, 'Load 24 cattle and 65 old weights');
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tap(tester, 'Work');
    final done = find.text('24 cattle and 65 old weights loaded');
    await tester.scrollUntilVisible(done, 200, scrollable: find.byType(Scrollable).hitTestable().first);
    expect(done, findsOneWidget);
    await tester.drag(done, const Offset(0, 2000));
    await tester.pumpAndSettle();
    await tap(tester, '6 questions about your file');
    await savePicture(tester, 'old-weights-questions');
    await tap(tester, 'When was Gewig Mrt 2026 weighed?');
    await savePicture(tester, 'old-weights-question');
    await pickDay(tester, '14');
    expect(find.text('23 old weights added'), findsOneWidget);
    expect(find.text('When was Gewig Mrt 2026 weighed?'), findsNothing);
    await tap(tester, 'Did 0023 weigh 3420 kg?');
    await savePicture(tester, 'old-weights-question-odd');
    await tap(tester, 'Leave it out');
    await tap(tester, '0061 is not in your herd');
    await tap(tester, 'Add 0061 as an animal');
    expect(bookOf(tester).farm.cattle, hasLength(25));
    expect(weights(bookOf(tester), '0061'), hasLength(2));
  });

  testWidgets('only the old weights go back, and loading again brings only them', (tester) async {
    await open(tester);
    await tap(tester, 'Go on, 6 can wait');
    await tap(tester, 'Load 24 cattle and 65 old weights');
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tapOn(tester, find.byTooltip('Add cattle'));
    await tap(tester, 'From an Excel list');
    expect(find.text('24 cattle and 65 old weights, today'), findsOneWidget);
    await tap(tester, 'Take it back');
    await savePicture(tester, 'old-weights-back');
    await tap(tester, 'Only the 65 old weights');
    final book = bookOf(tester);
    expect((book.farm.cattle.length, book.farm.loads.single.weights), (24, 0));
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tap(tester, 'Choose a file on this phone');
    await tester.tap(find.byType(FilledButton).last);
    await tester.pumpAndSettle();
    await tap(tester, 'Go on, 6 can wait');
    await savePicture(tester, 'old-weights-only');
    await tap(tester, 'Load 65 old weights');
    expect(book.farm.cattle, hasLength(24));
    expect(weights(book, '0017'), hasLength(4));
  });

  testWidgets('another day can be given to a column that has one', (tester) async {
    await open(tester);
    for (final _ in [1, 2]) {
      await tap(tester, 'Leave these out');
    }
    await tapCell(tester, 'Gewig 12/11/2025');
    expect(find.text('Weighed on 12 Nov 2025'), findsOneWidget);
    await savePicture(tester, 'old-weights-column');
    await tap(tester, 'Another day');
    await tester.tap(find.text('13').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('13 Nov 2025'), findsWidgets);
  });

  testWidgets('cattle that were typed before get only their weights', (tester) async {
    await open(
      tester,
      fill: (book) => book.addCattle([const NewAnimal(tag: '0011', colour: 'blue', kind: 'cow')]),
    );
    await tap(tester, 'Go on, 6 can wait');
    await tap(tester, 'Load 23 cattle and 65 old weights');
    expect(weights(bookOf(tester), '0011'), hasLength(4));
  });
}
