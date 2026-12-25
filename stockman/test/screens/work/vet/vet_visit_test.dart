import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/treatment.dart';
import 'package:stockman/farm/vet_visit.dart';
import 'package:stockman/screens/farm_scope.dart';
import 'package:stockman/screens/work/vet/report_photo.dart';

import '../../../pictures.dart';
import '../../app_test.dart' show openApp;
import '../../farm/open_farm.dart' show bookOf, storeOf, tapOn;

/// A visit from the Work page, the way a farmer writes it down. The vet and the report are invented.
void main() {
  setUpAll(loadFonts);

  final photo = File('test/screens/work/vet/report.png').readAsBytesSync();
  Future<void> tap(WidgetTester tester, String words) => tapOn(tester, find.text(words).last);
  Finder button(String words) => find.widgetWithText(FilledButton, words);
  bool isOff(WidgetTester tester, String words) =>
      tester.widget<FilledButton>(button(words)).onPressed == null;

  Future<void> fill(FarmBook book) async {
    await book.addCattle([
      const NewAnimal(tag: '0011', colour: 'blue', kind: 'cow'),
      const NewAnimal(tag: '0017', colour: 'blue', kind: 'cow'),
      const NewAnimal(tag: '17', colour: 'yellow', kind: 'heifer'),
    ]);
    final animal = book.farm.cattle.singleWhere((one) => one.tag == '17').id;
    await book.treat(animal, problem: 'Lame', medicine: 'Sample LA', given: 1000, noSlaughter: 28);
  }

  Future<void> open(
    WidgetTester tester, {
    double width = 360,
    double height = 780,
    double text = 1,
    TakePhoto? takePhoto,
  }) async {
    onPhone(tester, width: width, height: height, text: text);
    await openApp(tester, fill: fill, takePhoto: takePhoto);
    await tester.tap(find.text('Work').last);
    await tester.pumpAndSettle();
    await tap(tester, 'Vet\'s visit');
  }

  /// A photo needs real time before it can be drawn.
  Future<void> drawPhotos(WidgetTester tester) async {
    await tester.runAsync(
      () => precacheImage(MemoryImage(photo), tester.element(find.byType(Scaffold).first)),
    );
    await tester.pumpAndSettle();
  }

  Future<void> typeIn(WidgetTester tester, String hint, String words) async {
    final field = find.widgetWithText(TextField, hint);
    await tester.ensureVisible(field);
    await tester.enterText(field, words);
    await tester.pumpAndSettle();
  }

  for (final (width, height, text) in const [(360.0, 780.0, 1.0), (320.0, 600.0, 1.3)]) {
    testWidgets('a visit with medicine, $width wide with letters $text', (tester) async {
      Future<void> picture(String name) =>
          savePicture(tester, 'vet-visit-$name${width == 360 ? '' : '-${width.round()}'}');
      await open(
        tester,
        width: width,
        height: height,
        text: text,
        takePhoto: ({required camera, required longest}) async => photo,
      );

      // The button always says what is still missing.
      expect(isOff(tester, 'Who was the vet?'), isTrue);
      await picture('empty');
      await typeIn(tester, 'Name of the vet', 'Dr Sample');
      expect(isOff(tester, 'Choose what was done'), isTrue);
      await tap(tester, 'Blood test');
      await tap(tester, 'Advice');
      await tap(tester, 'Advice');
      expect(find.text('Medicine given'), findsNothing);
      await tap(tester, 'Choose');
      await tapOn(tester, find.text('0011').last);
      await tapOn(tester, find.text('0017').last);
      await picture('cattle');
      await tap(tester, 'Use 2 cattle');
      await typeIn(tester, 'In a few words', 'Rest for a week');
      await tap(tester, 'Comes later');
      expect(isOff(tester, 'Save the visit for 2 cattle'), isFalse);

      // The days of a medicine that the farm knows are filled in, and can be changed.
      await tap(tester, 'Sample LA');
      expect(find.widgetWithText(TextField, '28'), findsOneWidget);
      await tap(tester, 'Other');
      expect(isOff(tester, 'Type the medicine'), isTrue);
      await typeIn(tester, 'Name on the bottle', 'Sample Vet');
      expect(isOff(tester, 'Enter the days no slaughter'), isTrue);
      await tester.enterText(find.byType(TextField).last, '14');
      await tester.pumpAndSettle();
      await picture('page');

      // Medicine is only written down after its own yes.
      await tap(tester, 'Save the visit for 2 cattle');
      final book = bookOf(tester);
      expect(book.farm.vetVisits, isEmpty);
      expect(find.text('Medicine given to 2 cattle?'), findsOneWidget);
      await picture('medicine');
      await tap(tester, 'Not yet');
      expect(book.farm.vetVisits, isEmpty);
      await tap(tester, 'Save the visit for 2 cattle');
      await tap(tester, 'Yes, save the visit');

      expect(find.text('Visit of Dr Sample saved'), findsOneWidget);
      final until = {for (final animal in book.farm.cattle) animal.tag: animal.noSlaughterUntil?.text};
      expect(until, {'0011': '2027-01-18', '0017': '2027-01-18', '17': '2027-02-01'});
      expect(find.text('Report from Dr Sample'), findsOneWidget);
      await picture('work');
      await tester.pump(const Duration(seconds: 11));
      await tester.pumpAndSettle();

      // The report comes, and then stands on the animal too.
      await tap(tester, 'Report from Dr Sample');
      await picture('add');
      await tap(tester, 'Add the report');
      await tap(tester, 'Take a photo');
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(find.text('Report from Dr Sample'), findsNothing);
      expect(book.farm.vetVisits.single.report, VetReport.photo);
      await tap(tester, 'Herd');
      await tapOn(tester, find.text('0017').last);
      expect(find.text('Sample Vet given'), findsOneWidget);
      await picture('card');
      await tapOn(tester, find.widgetWithText(OutlinedButton, 'Report'));
      await drawPhotos(tester);
      expect(find.byType(ReportPhoto), findsOneWidget);
      await picture('report');
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('undo right after saving takes everything back', (tester) async {
    await open(tester);
    await typeIn(tester, 'Name of the vet', 'Dr Sample');
    await tap(tester, 'Advice');
    await tap(tester, 'No report');
    await tap(tester, 'Save the visit');
    expect(bookOf(tester).farm.vetVisits, hasLength(1));
    await tap(tester, 'Undo');
    expect(bookOf(tester).farm.vetVisits, isEmpty);
    expect(find.text('Vet\'s visit, Dr Sample'), findsNothing);
  });

  testWidgets('a full phone keeps the page with everything on it, and the next visit knows the vet', (
    tester,
  ) async {
    await open(tester, takePhoto: ({required camera, required longest}) async => photo);
    await typeIn(tester, 'Name of the vet', 'Dr Sample');
    await tap(tester, 'Bull test');
    await tap(tester, 'Take a photo');
    await tap(tester, 'Choose one on this phone');
    await drawPhotos(tester);
    await savePicture(tester, 'vet-visit-photo');
    storeOf(tester).fails = true;
    await tap(tester, 'Save the visit');
    expect(find.text('Not saved. Try again.'), findsOneWidget);
    expect(find.byType(ReportPhoto), findsOneWidget);
    storeOf(tester).fails = false;
    await tap(tester, 'Save the visit');
    expect(bookOf(tester).farm.vetVisits.single.photo, photo);
    await tester.pump(const Duration(seconds: 11));
    await tester.pumpAndSettle();
    await tap(tester, 'Vet\'s visit');
    expect(find.text('Dr Sample'), findsOneWidget);
    await tap(tester, 'Dr Sample');
    expect(isOff(tester, 'Choose what was done'), isTrue);
  });

  testWidgets('without a photo after all, nothing changes', (tester) async {
    await open(tester);
    await tap(tester, 'Take a photo');
    await tap(tester, 'Take a photo');
    expect(find.byType(ReportPhoto), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
