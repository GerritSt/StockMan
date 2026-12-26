import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/in_and_out.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/farm/photo_file.dart';
import 'package:stockman/farm/photos.dart';
import 'package:stockman/farm/undo.dart';
import 'package:stockman/screens/herd/animal_card.dart';
import 'package:stockman/screens/look/header.dart';
import 'package:stockman/screens/look/land_photo.dart';
import 'package:stockman/screens/photos/photo_box.dart';

import '../../pictures.dart';
import '../app_test.dart' show designFarm, openApp;
import '../farm/open_farm.dart';
import '../herd/on_farm.dart' show becomeWorker;
import '../people/two_phones.dart' show openFarmPart;

/// The three places for a photo, the way someone uses them. The photos are of nobody and of no real farm.
void main() {
  setUpAll(loadFonts);

  final herd = File('test/farm/photos/herd-with-place.jpg').readAsBytesSync();
  final side = File('test/farm/photos/on-its-side.jpg').readAsBytesSync();
  Future<void> tap(WidgetTester tester, String words) => tapOn(tester, find.text(words).last);

  /// A photo needs real time before it can be drawn.
  Future<void> drawPhotos(WidgetTester tester) async {
    final farm = bookOf(tester).farm, page = tester.element(find.byType(Scaffold).first);
    await tester.runAsync(() async {
      for (final thing in [
        farm.cattle.map((one) => one.id),
        farm.people,
        const ['farm'],
      ].expand((all) => all)) {
        for (final photo in farm.photosOf(thing)) {
          await precacheImage(MemoryImage(photo.bytes), page);
        }
      }
      await precacheImage(LandPhoto.standard, page);
    });
    await tester.pumpAndSettle();
  }

  /// What the phone gives, and what it was asked for.
  late Uint8List? next;
  late List<(bool camera, int longest)> asked;
  Future<void> open(WidgetTester tester, {double width = 360, double height = 780, double text = 1}) async {
    next = herd;
    asked = [];
    onPhone(tester, width: width, height: height, text: text);
    await openApp(
      tester,
      fill: designFarm,
      takePhoto: ({required camera, required longest}) async {
        asked.add((camera, longest));
        return next;
      },
    );
  }

  Future<void> openCard(WidgetTester tester, String tag) async {
    final farm = bookOf(tester).farm;
    final id = [...farm.cattle, ...farm.gone].singleWhere((one) => one.tag == tag).id;
    unawaited(openAnimal(tester.element(find.byType(Scaffold).first), id));
    await tester.pumpAndSettle();
  }

  for (final (width, height, text) in const [(360.0, 780.0, 1.0), (320.0, 600.0, 1.3)]) {
    final small = width == 320 ? '-small' : '';

    testWidgets('the farm gets its own photo on the first page, $width wide', (tester) async {
      await open(tester, width: width, height: height, text: text);
      await savePicture(tester, 'photos-farm-before$small');
      // Nothing stands on the photo. A tap opens it large, and there it can be added.
      expect(find.text('Add your photo'), findsNothing);
      await tap(tester, 'Sample Farm');
      await drawPhotos(tester);
      expect(find.text('Photo of the farm'), findsOneWidget);
      expect(find.text('Remove photo'), findsNothing);
      await savePicture(tester, 'photos-farm-large-first$small');
      await tap(tester, 'Add your photo');
      await savePicture(tester, 'photos-ask$small');
      await tap(tester, 'Cancel');
      expect(bookOf(tester).farm.farmPhoto, isNull);

      await tap(tester, 'Sample Farm');
      await tap(tester, 'Add your photo');
      await tap(tester, 'Choose one on this phone');
      expect(asked, [(false, 1200)]);
      expect(find.text('The photo is saved'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await drawPhotos(tester);
      expect(bookOf(tester).farm.farmPhoto!.bytes, withoutPlace(herd));
      await savePicture(tester, 'photos-farm-after$small');

      await tap(tester, 'Sample Farm');
      expect(find.text('Photo of the farm'), findsOneWidget);
      expect(find.text('Added today by Anna'), findsOneWidget);
      expect(find.text('Add your photo'), findsNothing);
      await drawPhotos(tester);
      await savePicture(tester, 'photos-farm-large$small');
      next = side;
      await tap(tester, 'Change photo');
      await tap(tester, 'Take a photo');
      expect(asked.last, (true, 1200));
      expect(bookOf(tester).farm.farmPhoto!.bytes, withoutPlace(side));

      await waitForMessages(tester);
      await tap(tester, 'Sample Farm');
      await tap(tester, 'Remove photo');
      expect(bookOf(tester).farm.farmPhoto, isNull);
      expect(find.text('The photo is removed'), findsOneWidget);
      expect(find.text('Remove photo'), findsNothing);
    });

    testWidgets('a person has a photo in the place of the letter, $width wide', (tester) async {
      await open(tester, width: width, height: height, text: text);
      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
      await tap(tester, 'Your details');
      expect(find.text('Not yet'), findsOneWidget);
      await tapOn(tester, find.bySemanticsLabel('Add photo'));
      expect(find.text('Photo of you'), findsOneWidget);
      await tap(tester, 'Take a photo');
      expect(asked, [(true, 400)]);
      await waitForMessages(tester);
      await drawPhotos(tester);
      expect(find.text('On this farm'), findsOneWidget);
      Future<void> toTheTop() async {
        await tester.drag(find.byType(ListView), const Offset(0, 2000));
        await tester.pumpAndSettle();
      }

      await toTheTop();
      await savePicture(tester, 'photos-profile$small');
      expect(tester.widget<PersonSign>(find.byType(PersonSign)).photo, withoutPlace(herd));

      await openFarmPart(tester, 'People on the farm');
      expect(tester.widget<PersonSign>(find.byType(PersonSign).last).photo, isNotNull);
      await savePicture(tester, 'photos-people$small');
      for (var page = 0; page < 2; page++) {
        await tester.pageBack();
        await tester.pumpAndSettle();
      }

      await toTheTop();
      await tapOn(tester, find.bySemanticsLabel('Change photo'));
      expect(find.byType(InteractiveViewer), findsOneWidget);
      await savePicture(tester, 'photos-person-open$small');
      await tap(tester, 'Remove photo');
      expect(find.text('Not yet'), findsOneWidget);
      await toTheTop();
      expect(tester.widget<PersonSign>(find.byType(PersonSign)).photo, isNull);
    });

    testWidgets('an animal has its photos on its card, $width wide', (tester) async {
      await open(tester, width: width, height: height, text: text);
      await openCard(tester, '0017');
      await savePicture(tester, 'photos-card-before$small');
      await tap(tester, 'Add photo');
      expect(find.text('Photo of 0017'), findsOneWidget);
      await tap(tester, 'Take a photo');
      expect(asked, [(true, 900)]);
      expect(find.text('The photo is saved'), findsOneWidget);
      next = side;
      await tap(tester, 'Add photo');
      await tap(tester, 'Choose one on this phone');
      await drawPhotos(tester);
      expect(find.byType(PhotoBox), findsNWidgets(2));
      await savePicture(tester, 'photos-card$small');

      final book = bookOf(tester), cow = book.farm.cattle.singleWhere((one) => one.tag == '0017').id;
      await tapOn(tester, find.byType(PhotoBox).first);
      expect(find.text('Added today by Anna'), findsOneWidget);
      expect(find.text('Change photo'), findsNothing);
      expect(find.byType(InteractiveViewer), findsOneWidget);
      await savePicture(tester, 'photos-animal-open$small');
      await tap(tester, 'Remove photo');
      expect(book.farm.photosOf(cow).single.bytes, withoutPlace(herd));
      expect(find.text('The photo is removed'), findsOneWidget);
      await tap(tester, 'Undo');
      expect(book.farm.photosOf(cow), hasLength(2));
    });
  }

  testWidgets('a wide photo opens larger than on the first page, slides to its edges and shows whole', (
    tester,
  ) async {
    await open(tester);
    Rect photo() {
      // The whole photo is as wide as the phone, so this is where its edges are.
      final box = tester.getRect(find.bySemanticsLabel('Photo of the farm').last);
      return Rect.fromCenter(center: box.center, width: box.width, height: box.width * 464 / 820);
    }

    final home = tester.getSize(find.byType(LandPhoto)).height;
    await tap(tester, 'Sample Farm');
    await drawPhotos(tester);
    expect(photo().height, greaterThan(home * 1.3));
    final middle = photo().center.dy;

    // Further than the photo goes, and down as well.
    await tester.drag(find.byType(InteractiveViewer), const Offset(2000, 300));
    await tester.pumpAndSettle();
    expect(photo().left, closeTo(0, 1));
    expect(photo().center.dy, closeTo(middle, 1));
    await tester.drag(find.byType(InteractiveViewer), const Offset(-4000, 0));
    await tester.pumpAndSettle();
    expect(photo().right, closeTo(360, 1));

    Future<void> twice() async {
      await tester.tap(find.byType(InteractiveViewer));
      await tester.pump(const Duration(milliseconds: 80));
      await tester.tap(find.byType(InteractiveViewer));
      await tester.pumpAndSettle();
    }

    await twice();
    expect(photo().width, closeTo(360, 1));
    await twice();
    expect(photo().height, greaterThan(home * 1.3));

    // Turned on its side, and back out with the button of the phone.
    tester.view.physicalSize = const Size(780, 360) * 2;
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(InteractiveViewer), findsNothing);
    expect(find.byType(LandPhoto), findsOneWidget);
  });

  testWidgets('Undo right after adding takes the photo away again', (tester) async {
    await open(tester);
    await openCard(tester, '17');
    await tap(tester, 'Add photo');
    await tap(tester, 'Take a photo');
    await tap(tester, 'Undo');
    expect(find.byType(PhotoBox), findsNothing);
  });

  testWidgets('when it goes wrong the card says why, and nothing is kept', (tester) async {
    await open(tester);
    await openCard(tester, '0017');
    final book = bookOf(tester), before = book.farm.records.length;
    next = null;
    await tap(tester, 'Add photo');
    await tap(tester, 'Take a photo');
    next = Uint8List.fromList(const [1, 2, 3]);
    await tap(tester, 'Add photo');
    await tap(tester, 'Take a photo');
    expect(find.text('This photo can\'t be used. Choose another one.'), findsOneWidget);
    next = herd;
    storeOf(tester).fails = true;
    await tap(tester, 'Add photo');
    await tap(tester, 'Take a photo');
    expect(find.text('Not saved. Try again.'), findsOneWidget);
    expect(book.farm.records, hasLength(before));
    storeOf(tester).fails = false;
    await tap(tester, 'Add photo');
    await tap(tester, 'Take a photo');
    expect(find.text('Not saved. Try again.'), findsNothing);
    expect(find.byType(PhotoBox), findsOneWidget);

    // Removing it can go wrong as well. The card is there again and says so.
    storeOf(tester).fails = true;
    await tapOn(tester, find.byType(PhotoBox));
    await tap(tester, 'Remove photo');
    expect(find.text('Not saved. Try again.'), findsOneWidget);
    expect(find.byType(PhotoBox), findsOneWidget);
  });

  testWidgets('a worker adds a photo of an animal, and leaves the farm and the work of others', (
    tester,
  ) async {
    await open(tester);
    final book = bookOf(tester), cow = book.farm.cattle.singleWhere((one) => one.tag == '0017').id;
    await book.addPhoto('farm', herd);
    await becomeWorker(book);
    await tester.pumpAndSettle();
    // A worker has no first page of the farm, so there is no photo to change.
    expect(find.byType(LandPhoto), findsNothing);
    final record = await book.addPhoto(cow, side);
    expect(book.mayTakeBack(record), isTrue);
  });

  testWidgets('an animal that was sold keeps its photos, without a button to add one', (tester) async {
    await open(tester);
    final book = bookOf(tester), cow = book.farm.cattle.singleWhere((one) => one.tag == '0017').id;
    await book.addPhoto(cow, herd);
    await book.sellCattle([cow], to: 'auction', buyer: 'An auction');
    await openCard(tester, '0017');
    expect(find.byType(PhotoBox), findsOneWidget);
    expect(find.text('Add photo'), findsNothing);
  });
}

Future<void> waitForMessages(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 11));
  await tester.pumpAndSettle();
}
