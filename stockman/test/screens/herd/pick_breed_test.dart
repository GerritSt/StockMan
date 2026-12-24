import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/breed.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/screens/herd/eighths.dart';
import 'package:stockman/screens/herd/pick_breed.dart';

import '../../pictures.dart';
import '../../stand_ins.dart';
import 'on_farm.dart';

void main() {
  setUpAll(loadFonts);

  group('the eight parts', () {
    test('the first breed gets all, and the next one half of the largest', () {
      final eighths = Eighths()..add('Bonsmara');
      expect(eighths.value, {'Bonsmara': 8});
      eighths.add('Angus');
      expect(eighths.value, {'Bonsmara': 4, 'Angus': 4});
      eighths.add('Nguni');
      expect(eighths.value, {'Bonsmara': 2, 'Angus': 4, 'Nguni': 2});
      eighths.add(null);
      expect(eighths.value, {'Bonsmara': 2, 'Angus': 2, 'Nguni': 2, null: 2});
      eighths.add('Brahman');
      expect(eighths.value, hasLength(4), reason: 'four breeds at most');
    });

    test('they always make one whole, whatever is tapped', () {
      final eighths = Eighths()
        ..add('Bonsmara')
        ..add('Angus')
        ..add('Nguni');
      for (var i = 0; i < 40 && eighths.value.length > 1; i++) {
        final breed = eighths.value.keys.elementAt(i % eighths.value.length);
        i.isEven ? eighths.more(breed) : eighths.less(breed);
        expect(eighths.value.values.reduce((a, b) => a + b), 8);
        expect(eighths.value.values, everyElement(greaterThan(0)));
      }
    });

    test('a breed that was picked before comes back, and nothing is not the same as not sure', () {
      final mixed = Breed.eighths({'Angus': 3, 'Bonsmara': 5});
      expect(Eighths.of(mixed).value, {'Bonsmara': 5, 'Angus': 3});
      expect(Eighths.of(null).breed, isNull);
      expect(Eighths.of(Breed.notSure).breed!.isNotSure, isTrue);
      final sixteenths = Breed.ofCalf(mixed, Breed.pure('Nguni'));
      expect(Eighths.of(sixteenths).value, isEmpty, reason: 'it does not fit, so it starts empty');
    });
  });

  group('the sheet', () {
    late FarmBook book;
    Breed? picked;

    Future<void> open(WidgetTester tester, {double height = 780, double text = 1}) async {
      picked = null;
      book = await smallFarm(MemoryStore());
      await book.addCattle([
        for (final (index, breed) in ['Bonsmara', 'Bonsmara', 'Angus', 'Nguni'].indexed)
          NewAnimal(tag: '${300 + index}', colour: 'blue', kind: 'cow', breed: Breed.pure(breed)),
      ]);
      await openOnFarm(tester, book, height: height, text: text, (context) async {
        picked = await pickBreed(context);
      });
    }

    testWidgets('makes five eighths Bonsmara and three eighths Angus', (tester) async {
      await open(tester);
      expect(isOff(tester, 'Tap a breed'), isTrue);
      await savePicture(tester, 'add-by-tag-breed-1');
      await tapOn(tester, 'Bonsmara');
      await tapOn(tester, 'Angus');
      await tapOn(tester, find.byTooltip('More Bonsmara'));
      expect(find.text('⅝'), findsOneWidget);
      await savePicture(tester, 'add-by-tag-breed-2');
      await tapOn(tester, 'Use ⅝ Bonsmara, ⅜ Angus');
      expect(picked!.toData(), Breed.eighths({'Bonsmara': 5, 'Angus': 3}).toData());
    });

    testWidgets('can say not sure, start again, and cancel', (tester) async {
      await open(tester);
      await tapOn(tester, 'Not sure');
      await tapOn(tester, 'Clear');
      expect(isOff(tester, 'Tap a breed'), isTrue);
      await tapOn(tester, 'Cancel');
      expect(picked, isNull);

      await tapOn(tester, 'Open');
      await tapOn(tester, 'Not sure');
      await tapOn(tester, 'Save as not sure');
      expect(picked!.isNotSure, isTrue);
    });

    testWidgets('takes a breed that is typed, and does not make the same one twice', (tester) async {
      await open(tester, text: 1.3);
      await tapOn(tester, 'Another');
      expect(find.text('Bonsmara'), findsOneWidget, reason: 'it is offered on the sheet below already');
      await tester.enterText(find.byType(TextField), ' bonsmara ');
      await tapOn(tester, 'Use');
      expect(find.text('Use Bonsmara'), findsOneWidget);
      await tapOn(tester, 'Clear');
      await tapOn(tester, 'Another');
      await tester.enterText(find.byType(TextField), 'tuli');
      await tapOn(tester, 'Use');
      await tapOn(tester, 'Use Tuli');
      expect(picked!.name, 'Tuli');
    });

    testWidgets('fits on a small phone with large text', (tester) async {
      await open(tester, height: 640, text: 1.6);
      for (final breed in ['Bonsmara', 'Angus', 'Nguni', 'Not known']) {
        await tapOn(tester, breed);
      }
      expect(find.textContaining('not known'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
