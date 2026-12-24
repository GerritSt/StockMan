import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/breed.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/jobs/weigh.dart';
import 'package:stockman/farm/problems.dart';
import 'package:stockman/farm/record.dart';
import 'package:stockman/farm/sessions.dart';

import '../stand_ins.dart';

void main() {
  late FarmBook book;
  setUp(() async => book = await smallFarm(MemoryStore()));

  String idOf(String tag) => book.farm.cattle.singleWhere((animal) => animal.tag == tag).id;
  List<String> tags() => [for (final animal in book.farm.cattle) animal.tag];
  NewAnimal cow(String tag) => NewAnimal(tag: tag, colour: 'blue', kind: 'cow');

  test('tags stay exactly as typed, in the order of their numbers', () async {
    await book.addCattle([cow('9'), cow(' 0451 '), cow('B-04')]);
    expect(tags(), ['9', '17', '0017', '18', '204', '0451', 'B-04']);
  });

  test('one tag that is not free stops the whole go', () async {
    await expectLater(book.addCattle([cow('30'), cow('0017')]), throwsA(FarmProblem.tagInUse));
    await expectLater(book.addCattle([cow('30'), cow('30')]), throwsA(FarmProblem.tagInUse));
    await expectLater(book.addCattle([cow('30'), cow(' ')]), throwsA(FarmProblem.empty));
    expect(tags(), isNot(contains('30')));
  });

  test('adding is undone in one go, until something is recorded', () async {
    final added = await book.addCattle([cow('30'), cow('31')]);
    await book.undoAdding(added.first);
    expect(tags(), ['17', '0017', '18', '204']);
    expect(book.farm.animal(added.first), isNull);
    await book.addCattle([cow('30')]);

    await book.sortInto(book.farm.groups.first.id, [idOf('30')]);
    await expectLater(book.undoAdding(idOf('30')), throwsA(FarmProblem.inUse));
    await book.startSession(groups: [book.farm.groups.first.id], jobs: const [Weigh()]);
    await expectLater(book.undoAdding(idOf('0017')), throwsA(FarmProblem.inUse));
    expect(tags(), contains('30'));
  });

  test('an unknown tag in a session joins the herd and the session, and can be undone', () async {
    final id = await book.startSession(groups: [book.farm.groups.first.id], jobs: const [Weigh()]);
    final found = await book.addCattleInSession(id, cow('16'));
    expect(book.farm.session(id)!.animals.first, found, reason: 'listed by tag');
    await book.undoAdding(found);
    expect(book.farm.session(id)!.animals, isNot(contains(found)));
    expect(tags(), isNot(contains('16')));
  });

  test('cattle without a group are sorted, and an animal changes group', () async {
    final [one, two] = book.farm.groups;
    await book.addCattle([cow('30'), cow('31')]);
    expect(book.farm.withoutGroup.map((animal) => animal.tag), ['30', '31']);
    await book.sortInto(two.id, [idOf('30'), idOf('17')]);
    expect(book.farm.withoutGroup.map((animal) => animal.tag), ['31']);
    expect(book.farm.group(one.id)!.cattle.map((animal) => animal.tag), ['0017', '18']);
    expect(book.farm.group(two.id)!.cattle.map((animal) => animal.tag), ['17', '30', '204']);
  });

  test('a breed is added once, also where somebody was not sure', () async {
    expect(book.farm.animal(idOf('17'))!.breed, isNull);
    await book.addBreed(idOf('17'), Breed.notSure);
    await book.addBreed(idOf('17'), Breed.pure('Angus'));
    await expectLater(book.addBreed(idOf('17'), Breed.pure('Nguni')), throwsA(FarmProblem.breedKnown));
    expect(book.farm.animal(idOf('17'))!.breed!.name, 'Angus');
    expect(book.farm.breeds, ['Angus']);
  });

  test('an animal can be taken out of a group again', () async {
    await book.sortInto(null, [idOf('17')]);
    expect(book.farm.animal(idOf('17'))!.group, isNull);
    expect(book.farm.withoutGroup.map((animal) => animal.tag), contains('17'));
  });

  test('a new tag keeps the animal and its history, and must be free', () async {
    final id = idOf('0017');
    await expectLater(book.changeTag(id, tag: '18', colour: 'blue'), throwsA(FarmProblem.tagInUse));
    await book.changeTag(id, tag: '0018', colour: 'orange', reason: 'Lost');
    expect((book.farm.animal(id)!.tag, book.farm.animal(id)!.colour), ('0018', 'orange'));
    expect(book.farm.changes(id, What.tag).map((one) => one.to), ['0017', '0018']);
    await book.addCattle([cow('0017')]);
    expect(idOf('0017'), isNot(id));
  });

  test('an added colour stays, and is saved once', () async {
    await book.addTagColour('orange');
    final before = book.farm.records.length;
    await book.addTagColour('orange');
    await book.addTagColour('blue');
    expect(book.farm.records, hasLength(before));
    expect(book.farm.tagColours, ['blue', 'yellow', 'green', 'white', 'orange']);
  });

  test('the exact tag comes first in a search', () {
    expect(book.farm.find('17').map((animal) => animal.tag), ['17', '0017']);
    expect(book.farm.find('0017').map((animal) => animal.tag), ['0017']);
  });
}
