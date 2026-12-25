import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/farm/photo_file.dart';
import 'package:stockman/farm/photos.dart';
import 'package:stockman/farm/problems.dart';
import 'package:stockman/farm/record_store.dart';
import 'package:stockman/farm/undo.dart';
import 'package:stockman/screens/herd/animal_history.dart';
import 'package:stockman/screens/people/records/everything_else.dart';

import '../screens/herd/on_farm.dart' show becomeWorker;
import '../stand_ins.dart';

Uint8List photoFile(String name) => File('test/farm/photos/$name').readAsBytesSync();

void main() {
  final herd = photoFile('herd-with-place.jpg'), side = photoFile('on-its-side.jpg');
  late MemoryStore store;
  late FarmBook book;
  setUp(() async => book = await smallFarm(store = MemoryStore()));
  String idOf(String tag) => book.farm.cattle.singleWhere((animal) => animal.tag == tag).id;

  group('a photo is kept without what the phone wrote beside it', () {
    Future<ui.Image> draw(Uint8List photo) async =>
        (await (await ui.instantiateImageCodec(photo)).getNextFrame()).image;

    for (final name in ['herd-with-place.jpg', 'on-its-side.jpg', 'screen.png']) {
      test('$name, and it looks the same', () async {
        final before = photoFile(name), after = withoutPlace(before);
        final text = latin1.decode(before), left = latin1.decode(after);
        expect(text, anyOf(contains('SamplePhone'), contains('33.44S')));
        for (final trace in ['SamplePhone', '2027:01:04', '33.44S', 'river']) {
          expect(left, isNot(contains(trace)));
        }
        final one = await draw(before), two = await draw(after);
        expect((two.width, two.height), (one.width, one.height), reason: 'the same side is up');
        final [a, b] = [
          for (final image in [one, two]) (await image.toByteData())!.buffer.asUint8List(),
        ];
        expect(b, a);
        expect(withoutPlace(after), after);
      });
    }

    test('the photo on its side does say which side is up', () async {
      final image = await draw(side);
      expect(image.height, lessThan(image.width));
    });

    test('something else, or half a photo, is refused', () async {
      for (final bytes in [
        Uint8List(0),
        utf8.encode('Not a photo'),
        herd.sublist(0, 40),
        herd.sublist(0, 9000),
        photoFile('screen.png').sublist(0, 900),
      ]) {
        expect(() => withoutPlace(bytes), throwsA(FarmProblem.photoNotRead));
        await expectLater(book.addPhoto(idOf('0017'), bytes), throwsA(FarmProblem.photoNotRead));
      }
      expect(book.farm.photosOf(idOf('0017')), isEmpty);
    });
  });

  test('an animal has many photos, the newest first, also after the app was closed', () async {
    final cow = idOf('0017');
    await book.addPhoto(cow, herd);
    await book.addPhoto(cow, side);
    book = await openBook(store);
    expect(
      [for (final photo in book.farm.photosOf(cow)) photo.bytes],
      [withoutPlace(side), withoutPlace(herd)],
    );
    expect(book.farm.photosOf(idOf('17')), isEmpty);
    // The same list each time, so that a page doesn't draw it again.
    final first = book.farm.photosOf(cow).first.bytes;
    await book.addCamp('Dam');
    expect(identical(book.farm.photosOf(cow).first.bytes, first), isTrue);
  });

  test('a photo is taken back, also an older one, and put back without sending it twice', () async {
    final cow = idOf('0017'), older = await book.addPhoto(cow, herd);
    await book.addPhoto(cow, side);
    await book.takeBackLater(older, reason: 'Photo removed');
    expect(book.farm.photosOf(cow).single.bytes, withoutPlace(side));
    AnimalEvent told() =>
        historyOf(book.farm, cow, book.today).firstWhere((one) => one.title == 'Photo added');
    expect(told().undone, 'Taken back, photo removed');

    await book.putBack(older);
    expect(book.farm.photosOf(cow), hasLength(2));
    expect(told().undone, isNull);
    expect(jsonEncode(store.own.last.toLine()).length, lessThan(1000));
    await book.undo(book.farm.original(older));
    expect(book.farm.photosOf(cow), hasLength(1));
  });

  test('the farm and a person show their last photo, and none after it is removed', () async {
    expect(book.farm.farmPhoto, isNull);
    for (final of in ['farm', 'anna']) {
      await expectLater(book.removePhotos(of), throwsA(FarmProblem.alreadyDone));
      await book.addPhoto(of, herd);
      await book.addPhoto(of, side);
      expect(book.farm.facePhoto(of)!.bytes, withoutPlace(side));
      await book.removePhotos(of);
      expect(book.farm.facePhoto(of), isNull);
      await book.addPhoto(of, herd);
      expect(book.farm.facePhoto(of)!.bytes, withoutPlace(herd));
    }
    expect(book.farm.farmPhoto!.bytes, withoutPlace(herd));
  });

  test('a worker adds photos of cattle and of themselves, and takes back only their own of today', () async {
    final cow = idOf('0017'), annas = await book.addPhoto(cow, herd);
    expect(book.mayTakeBack(annas), isTrue);
    final ben = await openBook(store, device: 'phone-ben', person: 'ben');
    await ben.joinFarm(personName: 'Ben', profile: Profile.worker);
    expect(ben.mayTakeBack(annas), isFalse);
    expect(ben.mayTakeBack(await ben.addPhoto(cow, side)), isTrue);
    await ben.addPhoto('ben', side);
    await expectLater(ben.addPhoto('anna', side), throwsA(FarmProblem.notAllowed));
    await expectLater(ben.addPhoto('farm', side), throwsA(FarmProblem.notAllowed));
    await expectLater(ben.removePhotos('farm'), throwsA(FarmProblem.notAllowed));

    book = await openBook(store);
    await becomeWorker(book);
    await expectLater(book.addPhoto('farm', herd), throwsA(FarmProblem.notAllowed));
  });

  test('a photo that is too large, or of an animal that is gone, is not saved', () async {
    final large = Uint8List.fromList([
      ...herd.sublist(0, herd.length - 2),
      ...List.filled(largestPhoto, 7),
      ...herd.sublist(herd.length - 2),
    ]);
    final before = store.own.length;
    await expectLater(book.addPhoto(idOf('0017'), large), throwsA(FarmProblem.photoTooLarge));
    await expectLater(book.addPhoto('nobody', herd), throwsA(FarmProblem.gone));
    store.fails = true;
    await expectLater(book.addPhoto(idOf('0017'), herd), throwsA(FarmProblem.notSaved));
    expect(store.own, hasLength(before));
    expect(book.farm.photosOf(idOf('0017')), isEmpty);
  });

  test('the file with all records says nothing of photos', () async {
    final before = everythingElse(book.farm).rows.length;
    await book.addPhoto(idOf('0017'), herd);
    await book.addPhoto('farm', herd);
    await book.removePhotos('farm');
    expect(everythingElse(book.farm).rows, hasLength(before));
  });

  test('two phones that both added a photo without signal keep both', () async {
    final cow = idOf('0017'), received = MemoryStore();
    final farm = await openBook(received, device: 'phone-c', person: 'cara');
    final ben = await openBook(MemoryStore(), device: 'phone-ben', person: 'ben');
    final shared = [for (final (index, one) in store.own.indexed) Received(index + 1, one)];
    await ben.receive(shared);
    final hers = await book.addPhoto(cow, herd), his = await ben.addPhoto(cow, side);
    await farm.receive([...shared, Received(shared.length + 1, his), Received(shared.length + 2, hers)]);
    expect(farm.farm.photosOf(cow), hasLength(2));
  });
}
