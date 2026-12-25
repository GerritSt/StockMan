import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/jobs/weigh.dart';
import 'package:stockman/farm/record.dart';
import 'package:stockman/farm/sessions.dart';
import 'package:stockman/farm/work_done.dart';

import '../stand_ins.dart';

void main() {
  const weigh = Weigh();
  late MemoryStore store;
  late FarmBook book;
  late String one, valley;
  setUp(() async {
    book = await smallFarm(store = MemoryStore());
    one = book.farm.groups.first.id;
    valley = book.farm.camps.last;
  });

  String idOf(String tag) => book.farm.cattle.singleWhere((animal) => animal.tag == tag).id;
  List<String> kinds() => [for (final work in book.farm.workDone) work.record.kind];

  Future<String> weighGroupOne() async {
    final id = await book.startSession(groups: [one], jobs: const [weigh]);
    for (final animal in book.farm.session(id)!.animals) {
      await book.record(id, animal, weigh, {Weigh.grams: 400000});
    }
    return id;
  }

  test(
    'a session is done when it is finished, and a small change to one animal is not in the list',
    () async {
      final id = await weighGroupOne();
      await book.changeTag(idOf('18'), tag: '19', colour: 'blue');
      expect(kinds(), ['cattle-added']);

      await book.finishSession(id);
      final last = book.farm.workDone.first;
      expect((last.session, last.day), (id, const Day('2027-01-04')));
      expect((await openBook(store)).farm.workDone.first.session, id);
    },
  );

  test('a session that was thrown away is not in the list', () async {
    await book.discardSession(await weighGroupOne(), reason: 'Mistake');
    expect(kinds(), ['cattle-added']);
  });

  test('a move of last week that is written down today stands at last week', () async {
    await book.finishSession(await weighGroupOne());
    await book.moveGroup(one, camp: valley, on: const Day('2026-12-28'));
    expect(kinds(), ['session-finished', 'cattle-added', 'group-moved']);
    expect(book.farm.workDone.last.group, one);
  });

  test('tags that are put in one after another are one line, until something else is done', () async {
    NewAnimal cow(String tag) => NewAnimal(tag: tag, colour: 'yellow', kind: 'cow');
    await book.moveGroup(one, camp: valley);
    for (final tag in ['501', '502', '503']) {
      await book.addCattle([cow(tag)]);
    }
    expect((kinds().first, book.farm.workDone.first.cattle), ('cattle-added', 3));

    await book.sortInto(one, [idOf('501'), idOf('502')]);
    await book.addCattle([cow('504')]);
    expect(kinds(), ['cattle-added', 'cattle-sorted', 'cattle-added', 'group-moved', 'cattle-added']);
    expect([for (final work in book.farm.workDone) work.cattle], [1, 2, 3, 0, 4]);

    await book.undoAdding(idOf('504'));
    expect(kinds(), ['cattle-sorted', 'cattle-added', 'group-moved', 'cattle-added']);
  });

  test('cattle that came in to two groups in one go are not said to be in one of them', () async {
    await book.addCattle([
      for (final (index, group) in book.farm.groups.indexed)
        NewAnimal(tag: '60$index', colour: 'yellow', kind: 'cow', group: group.id),
    ]);
    // The cattle that the farm started with were in two groups too, so it is one line of six.
    final work = book.farm.workDone.single;
    expect((work.cattle, work.group), (6, null));

    await book.moveGroup(one, camp: valley);
    await book.addCattle([
      NewAnimal(tag: '610', colour: 'yellow', kind: 'cow', group: one),
      const NewAnimal(tag: '611', colour: 'yellow', kind: 'cow'),
    ]);
    expect((book.farm.workDone.first.cattle, book.farm.workDone.first.group), (2, null));
  });

  test('an unknown tag during a session is part of that session', () async {
    final id = await weighGroupOne();
    await book.addCattleInSession(id, const NewAnimal(tag: '900', colour: 'yellow', kind: 'cow'));
    expect(kinds(), ['cattle-added']);
  });
}
