import 'dart:convert';
import 'dart:typed_data';

import 'farm.dart';
import 'farm_book.dart';
import 'people.dart';
import 'photo_file.dart';
import 'problems.dart';
import 'record.dart';

/// Photos of cattle, of the farm and of people. Everything that keeps a photo with something uses this.
///
/// A photo stands in a record of its own, so it works without signal, reaches the other phones the same way as
/// everything else, and never holds up a weight or a dose: `sharing/` sends it last.
const photoAdded = 'photo-added', photoRemoved = 'photo-removed';

/// As many characters as one photo may have in the diary, so that it can still be sent to another phone.
const largestPhoto = 900 * 1000;

class FarmPhoto {
  const FarmPhoto(this.record);

  final Record record;

  Uint8List get bytes => _bytes[record] ??= base64Decode(record.data['photo']! as String);

  /// The same photo always gives the same list, so that a page doesn't have to draw it anew.
  static final _bytes = Expando<Uint8List>();
}

extension Photos on Farm {
  /// The photos of an animal, the farm or a person, the newest first.
  List<FarmPhoto> photosOf(String thing) => worked(('photos', thing), () {
    final photos = <FarmPhoto>[];
    for (final record in history(thing)) {
      if (record.kind == photoRemoved) photos.clear();
      final counts = record.kind == photoAdded && record.corrects == null && !wasTakenBack(record);
      // A newer app may keep the photo somewhere else. This one then doesn't show it.
      if (counts && record.data['photo'] is String) photos.add(FarmPhoto(record));
    }
    return photos.reversed.toList();
  });

  /// The photo that stands for the farm or a person now.
  FarmPhoto? facePhoto(String thing) => photosOf(thing).firstOrNull;

  /// The farmer's own photo of the farm. Null while the app shows its own.
  FarmPhoto? get farmPhoto => switch (all(Type.farm).firstOrNull) {
    final farm? => facePhoto(farm),
    null => null,
  };
}

extension PhotoActions on FarmBook {
  /// Keeps a photo with an animal, the farm, or the person who is writing. Where it was taken is left out.
  Future<Record> addPhoto(String of, Uint8List photo) async => save(_actFor(of), (farm) {
    if (!farm.has(of)) throw FarmProblem.gone;
    final text = base64Encode(withoutPlace(photo));
    if (text.length > largestPhoto) throw FarmProblem.photoTooLarge;
    return Entry(photoAdded, about: [of], data: {'photo': text});
  });

  /// Goes back to no photo, for the farm or the person who is writing. One photo of an animal is taken back
  /// instead, see `undo.dart`.
  Future<Record> removePhotos(String of) async => save(_actFor(of), (farm) {
    if (farm.now(of, What.type) == Type.animal) throw ArgumentError(of);
    if (farm.photosOf(of).isEmpty) throw FarmProblem.alreadyDone;
    return Entry(photoRemoved, about: [of]);
  });

  /// Everyone may add a photo of an animal, as with other work. The photo of the farm goes with its name.
  Act _actFor(String of) => switch (farm.now(of, What.type)) {
    Type.farm => Act.changeHerd,
    Type.person => of == me.person ? Act.own : throw FarmProblem.notAllowed,
    _ => Act.recordWork,
  };
}
