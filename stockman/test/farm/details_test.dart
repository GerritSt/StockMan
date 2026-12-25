import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/breed.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/details.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/in_and_out.dart';
import 'package:stockman/farm/jobs/weigh.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/farm/problems.dart';
import 'package:stockman/farm/record.dart';
import 'package:stockman/farm/sessions.dart';
import 'package:stockman/farm/undo.dart';
import 'package:stockman/screens/words/detail_words.dart';

import '../screens/herd/on_farm.dart' show becomeWorker;
import '../stand_ins.dart';

void main() {
  late MemoryStore store;
  late FarmBook book;
  setUp(() async => book = await smallFarm(store = MemoryStore()));

  String idOf(String tag) => book.farm.cattle.singleWhere((animal) => animal.tag == tag).id;
  Object? now(String animal, Detail detail) => book.farm.detail(animal, detail);
  Map<Detail, Object?> all(String animal) => {
    for (final detail in Detail.values) detail: now(animal, detail),
  };

  test(
    'each detail is put right on its own animal, stays after reopening, and Undo brings the old one back',
    () async {
      final cow = idOf('0017'), other = idOf('17');
      final to = <Detail, Object>{
        Detail.kind: 'heifer',
        Detail.breed: Breed.pure('Angus').toData(),
        Detail.born: '2021-09-03',
        Detail.mother: idOf('18'),
        Detail.father: idOf('204'),
        Detail.colour: 'white',
      };
      expect(to.keys, Detail.values, reason: 'a new detail belongs here too');
      final before = all(cow), untouched = all(other);
      for (final MapEntry(key: detail, :value) in to.entries) {
        final record = await book.fixDetail(cow, detail, value);
        expect(all(cow), {...before, detail: value}, reason: detail.name);
        final again = await openBook(store);
        expect(again.farm.detail(cow, detail), value);
        expect(all(other), untouched);
        await book.undo(record);
        expect(all(cow), before, reason: detail.name);
      }
    },
  );

  test('a calf is a heifer calf, a bull calf or a steer calf', () async {
    final cow = idOf('17');
    await book.fixDetail(cow, Detail.kind, bullCalf);
    expect((book.farm.animal(cow)!.kind, book.farm.animal(cow)!.sex), ('calf', NewCalf.male));
    expect(now(cow, Detail.kind), bullCalf);
    await book.fixDetail(cow, Detail.kind, heiferCalf);
    expect(book.farm.animal(cow)!.sex, NewCalf.female);
    await book.fixDetail(cow, Detail.kind, 'steer');
    expect(book.farm.animal(cow)!.sex, NewCalf.steer);
    await book.fixDetail(cow, Detail.kind, steerCalf);
    expect((book.farm.animal(cow)!.kind, now(cow, Detail.kind)), ('calf', steerCalf));
  });

  test('a year or a month is enough for a birth date, and no day is made up', () async {
    final cow = idOf('0017');
    await book.fixDetail(cow, Detail.born, '2021');
    expect((now(cow, Detail.born), book.farm.animal(cow)!.born), ('2021', null));
    await book.fixDetail(cow, Detail.born, '2021-09');
    expect(detailWords(book.farm, Detail.born, now(cow, Detail.born)), 'Sep 2021');
    await book.fixDetail(cow, Detail.born, '2021-09-03');
    expect((now(cow, Detail.born), book.farm.animal(cow)!.born), ('2021-09-03', const Day('2021-09-03')));
    final year = await book.fixDetail(cow, Detail.born, '2020');
    expect((now(cow, Detail.born), book.farm.animal(cow)!.born), ('2020', null));
    await book.undo(year);
    expect(now(cow, Detail.born), '2021-09-03');
    await book.fixDetail(cow, Detail.born, null);
    expect(now(cow, Detail.born), isNull);
    for (final late in ['2027-01-05', '2027-02', '2028']) {
      await expectLater(book.fixDetail(cow, Detail.born, late), throwsA(FarmProblem.empty), reason: late);
    }
  });

  test('an animal is never its own mother, nor the calf of its own calf', () async {
    final cow = idOf('0017'), heifer = idOf('17'), bull = idOf('204');
    await expectLater(book.fixDetail(cow, Detail.mother, cow), throwsA(FarmProblem.gone));
    await book.fixDetail(heifer, Detail.mother, cow);
    await expectLater(book.fixDetail(cow, Detail.mother, heifer), throwsA(FarmProblem.gone));
    expect(book.farm.parentsFor(cow, Detail.mother).map((one) => one.tag), ['18']);
    expect(book.farm.parentsFor(cow, Detail.father).map((one) => one.tag), ['204']);
    await expectLater(book.fixDetail(cow, Detail.father, heifer), throwsA(FarmProblem.gone));
    expect(book.farm.calvesOf(cow), [heifer]);
    await book.fixDetail(heifer, Detail.father, bull);
    expect(book.farm.calvesOf(bull), [heifer]);
  });

  test('the same, nothing, and an animal that left are refused', () async {
    final cow = idOf('0017');
    await expectLater(book.fixDetail(cow, Detail.kind, 'cow'), throwsA(FarmProblem.alreadyDone));
    await expectLater(book.fixDetail(cow, Detail.breed, null), throwsA(FarmProblem.alreadyDone));
    await expectLater(book.fixDetail(cow, Detail.kind, null), throwsA(FarmProblem.empty));
    await book.recordDeath(cow, cause: 'unknown');
    await expectLater(book.fixDetail(cow, Detail.kind, 'bull'), throwsA(FarmProblem.gone));
  });

  test('a worker does not change what an animal is', () async {
    await becomeWorker(book);
    await expectLater(book.fixDetail(idOf('0017'), Detail.kind, 'bull'), throwsA(FarmProblem.notAllowed));
  });

  test('a detail that was changed again since is not undone', () async {
    final cow = idOf('0017'), first = await book.fixDetail(cow, Detail.kind, 'heifer');
    final second = await book.fixDetail(cow, Detail.kind, 'steer');
    await expectLater(book.undo(first), throwsA(FarmProblem.inUse));
    await book.undo(second);
    await book.undo(first);
    expect(now(cow, Detail.kind), 'cow');
  });

  test('older weights stay with the animal when its kind changes', () async {
    final cow = idOf('0017');
    final session = await book.startSession(groups: [book.farm.groups.first.id], jobs: const [Weigh()]);
    await book.record(session, cow, const Weigh(), {Weigh.grams: 348500});
    await book.fixDetail(cow, Detail.kind, 'heifer');
    expect(book.farm.session(session)!.result(cow, const Weigh())!.data[Weigh.grams], 348500);
  });

  test('it warns about what does not fit, and stops nothing', () async {
    final cow = idOf('0017'), heifer = idOf('17'), other = idOf('18');
    List<String> odd(String animal, Detail detail, Object? to) => oddDetails(book.farm, animal, detail, to);
    await book.fixDetail(cow, Detail.born, '2020-03');
    await book.fixDetail(heifer, Detail.born, '2024');
    await book.fixDetail(heifer, Detail.mother, cow);
    expect(odd(cow, Detail.kind, 'bull'), ['It is the mother of 17']);
    expect(odd(cow, Detail.kind, 'heifer'), isEmpty);
    expect(odd(cow, Detail.born, '2025'), ['Its calf 17 was born earlier']);
    expect(odd(cow, Detail.born, '2024-05'), isEmpty, reason: 'only the year of the calf is known');
    expect(odd(heifer, Detail.born, '2019-12-31'), ['0017 was born later']);
    await book.fixDetail(other, Detail.born, '2025-01-01');
    expect(odd(heifer, Detail.mother, other), ['18 was born later']);
    expect(odd(heifer, Detail.colour, 'white'), isEmpty);
    expect(may(Profile.foreman, Act.changeHerd), isTrue);
  });
}
