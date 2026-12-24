import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/breed.dart';

void main() {
  final bonsmara = Breed.pure('Bonsmara');
  final half = Breed.eighths({'Bonsmara': 4, 'Angus': 4});
  String shares(Breed breed) =>
      [for (final part in breed.parts) '${part.share}/${part.of} ${part.name ?? '?'}'].join(', ');

  test('eighths make one whole, the largest first', () {
    expect(shares(Breed.eighths({'Angus': 3, 'Bonsmara': 5})), '5/8 Bonsmara, 3/8 Angus');
    expect(shares(Breed.eighths({'Bonsmara': 8})), '1/1 Bonsmara');
    expect(() => Breed.eighths({'Bonsmara': 5, 'Angus': 2}), throwsArgumentError);
    expect(() => Breed.eighths({'Bonsmara': 9, 'Angus': -1}), throwsArgumentError);
  });

  test('a part that is not known is a part', () {
    expect(shares(Breed.eighths({'Nguni': 4, null: 4})), '1/2 Nguni, 1/2 ?');
  });

  test('not sure is something else than nothing filled in', () {
    expect(Breed.fromData(null), isNull);
    expect(Breed.fromData(Breed.notSure.toData())!.isNotSure, isTrue);
    expect(bonsmara.isNotSure, isFalse);
  });

  test('a calf has half of each parent', () {
    expect(shares(Breed.ofCalf(bonsmara, bonsmara)!), '1/1 Bonsmara');
    expect(shares(Breed.ofCalf(half, Breed.pure('Nguni'))!), '1/2 Nguni, 1/4 Angus, 1/4 Bonsmara');
    expect(shares(Breed.ofCalf(half, null)!), '1/2 ?, 1/4 Angus, 1/4 Bonsmara');
    expect(Breed.ofCalf(null, Breed.notSure), isNull);
  });

  test('two mixed parents give a calf with exact shares, also after many generations', () {
    final mother = Breed.eighths({'Bonsmara': 5, 'Angus': 3});
    final father = Breed.eighths({'Bonsmara': 1, 'Nguni': 4, 'Brahman': 2, null: 1});
    expect(shares(Breed.ofCalf(mother, father)!), '3/8 Bonsmara, 1/4 Nguni, 3/16 Angus, 1/8 Brahman, 1/16 ?');
    var calf = mother;
    for (var i = 0; i < 20; i++) {
      calf = Breed.ofCalf(calf, father)!;
    }
    // Breed refuses parts that don't make exactly one, so coming here proves it.
    expect(calf.parts, hasLength(5));
  });

  test('it is the same after a trip through the file', () {
    for (final breed in [
      bonsmara,
      half,
      Breed.notSure,
      Breed.eighths({'Nguni': 3, null: 5}),
    ]) {
      expect(shares(Breed.fromData(breed.toData())!), shares(breed));
    }
  });

  test('one short name for lists and files', () {
    expect(
      [
        bonsmara,
        Breed.eighths({'Bonsmara': 5, 'Angus': 3}),
        Breed.eighths({'Nguni': 3, null: 5}),
        Breed.eighths({'Bonsmara': 5, 'Angus': 2, 'Nguni': 1}),
        Breed.notSure,
      ].map((breed) => breed.name),
      ['Bonsmara', 'Bonsmara × Angus', 'not known × Nguni', 'Bonsmara cross', 'Mixed'],
    );
  });
}
