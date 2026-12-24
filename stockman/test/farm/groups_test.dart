import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/jobs/weigh.dart';
import 'package:stockman/farm/problems.dart';
import 'package:stockman/farm/record.dart';
import 'package:stockman/farm/sessions.dart';

import '../stand_ins.dart';

void main() {
  const weigh = Weigh();
  late MemoryStore store;
  late FarmBook book;
  late String hill, valley, one, two;
  setUp(() async {
    book = await smallFarm(store = MemoryStore());
    [hill, valley] = book.farm.camps;
    [one, two] = [for (final group in book.farm.groups) group.id];
  });

  String idOf(String tag) => book.farm.cattle.singleWhere((animal) => animal.tag == tag).id;
  List<String> tagsIn(String group) => [for (final animal in book.farm.group(group)!.cattle) animal.tag];

  test('a result from before the move still says Hill', () async {
    final id = await book.startSession(groups: [one], jobs: const [weigh]);
    await book.record(id, idOf('0017'), weigh, {Weigh.grams: 348500});
    await book.moveGroup(one, camp: valley);
    await book.record(id, idOf('17'), weigh, {Weigh.grams: 312000});
    await book.sortInto(two, [idOf('0017')]);

    for (final farm in [book.farm, (await openBook(store)).farm]) {
      final before = farm.lastWeight(idOf('0017'))!.latest, after = farm.lastWeight(idOf('17'))!.latest;
      expect(farm.placeThen(before, idOf('0017')), (group: one, camp: hill));
      expect(farm.placeThen(after, idOf('17')), (group: one, camp: valley));
      expect(farm.group(one)!.camp, valley);
    }
  });

  test('cattle that stay behind go to another group in the same go', () async {
    final before = store.own.length;
    await book.moveGroup(one, camp: valley, stay: [idOf('17')], stayInNew: '3');
    expect(store.own, hasLength(before + 1));
    final three = book.farm.groups.last;
    expect((three.name, three.camp), ('3', hill));
    expect(
      [tagsIn(three.id), tagsIn(one)],
      [
        ['17'],
        ['0017', '18'],
      ],
    );

    await book.moveGroup(one, camp: hill, stay: [idOf('18')], stayIn: two, on: const Day('2027-01-02'));
    expect(
      [tagsIn(two), tagsIn(one)],
      [
        ['18', '204'],
        ['0017'],
      ],
    );
    expect(book.farm.group(one)!.since, const Day('2027-01-02'));
    expect(
      () => book.moveGroup(one, camp: valley, stay: [idOf('0017')]),
      throwsA(FarmProblem.empty),
      reason: 'nobody said where it goes',
    );
  });

  test('a new name keeps the cattle and the camp', () async {
    await book.renameGroup(one, ' Heifers ');
    expect(book.farm.group(one)!.name, 'Heifers');
    expect(tagsIn(one), ['17', '0017', '18']);
    await book.renameGroup(one, 'Heifers');
    await book.renameCamp(hill, 'High Hill');
    expect(book.farm.campName(book.farm.group(one)!.camp), 'High Hill');
  });

  test('a name is used once and never empty', () async {
    await expectLater(book.addGroup('2'), throwsA(FarmProblem.nameInUse));
    await expectLater(book.renameGroup(one, '2'), throwsA(FarmProblem.nameInUse));
    await expectLater(book.addCamp('Hill'), throwsA(FarmProblem.nameInUse));
    await expectLater(book.addCamp(' '), throwsA(FarmProblem.empty));
    await book.addCamp('1');
  });

  test('only an empty group or camp can go', () async {
    await expectLater(book.removeGroup(two), throwsA(FarmProblem.notEmpty));
    await expectLater(book.removeCamp(valley), throwsA(FarmProblem.notEmpty));
    await book.sortInto(one, [idOf('204')]);
    await book.removeGroup(two);
    await book.removeCamp(valley);
    expect(book.farm.camps, [hill]);
    await expectLater(book.sortInto(two, [idOf('17')]), throwsA(FarmProblem.gone));
    expect(book.farm.nextGroupName, '2');
  });

  test('groups stand in the order of their numbers', () async {
    await book.addGroup('10');
    await book.addGroup('Weaners');
    await book.addGroup('3');
    expect(book.farm.groups.map((group) => group.name), ['1', '2', '3', '10', 'Weaners']);
  });
}
