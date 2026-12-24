import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/farm.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/jobs/weigh.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/farm/problems.dart';
import 'package:stockman/farm/record.dart';
import 'package:stockman/farm/record_store.dart';
import 'package:stockman/farm/sample_farm.dart';
import 'package:stockman/farm/sessions.dart';

import '../stand_ins.dart';

void main() {
  const weigh = Weigh();
  late MemoryStore store;
  late FarmBook book;

  setUp(() async {
    store = MemoryStore();
    book = await openBook(store);
    await book.startFarm(name: 'Sample farm', personName: 'Anna', sample: true);
    await book.addSampleHerd();
  });

  String idOf(String tag) => book.farm.cattle.singleWhere((animal) => animal.tag == tag).id;
  Future<String> session() => book.startSession(groups: [book.farm.groups.first.id], jobs: [weigh]);

  test('a weight stays with its own animal and is there after reopening', () async {
    final id = await session();
    await book.record(id, idOf('0017'), weigh, {Weigh.grams: 348500});

    final again = await openBook(store);
    for (final farm in [book.farm, again.farm]) {
      expect(farm.session(id)!.result(idOf('0017'), weigh)!.data, {Weigh.grams: 348500});
      expect(farm.session(id)!.result(idOf('17'), weigh), isNull);
      expect(farm.session(id)!.left(weigh), 2);
    }
    final record = store.own.last;
    expect((record.person, record.device, record.n, record.on.text), ('anna', 'phone-a', 8, '2027-01-04'));
  });

  test('a record is the same after a trip through the file', () {
    for (final record in store.own) {
      expect(Record.fromLine(record.toLine()).toLine(), record.toLine());
    }
  });

  test('a failed save changes nothing and can be tried again', () async {
    final id = await session();
    final before = store.own.length;
    store.fails = true;
    await expectLater(
      book.record(id, idOf('0017'), weigh, {Weigh.grams: 348500}),
      throwsA(FarmProblem.notSaved),
    );
    expect(book.farm.session(id)!.result(idOf('0017'), weigh), isNull);
    store.fails = false;
    await book.record(id, idOf('0017'), weigh, {Weigh.grams: 348500});
    expect(store.own, hasLength(before + 1));
    expect(store.own.last.n, before + 1, reason: 'no number is skipped');
  });

  test('two taps at once give one weight', () async {
    final id = await session();
    final taps = [
      for (var i = 0; i < 2; i++)
        book
            .record(id, idOf('0017'), weigh, {Weigh.grams: 348500})
            .then<Object?>((_) => null, onError: (Object e) => e),
    ];
    expect(await Future.wait(taps), [null, FarmProblem.alreadyDone]);
  });

  test('a tag in the herd is refused, also when two are added at once', () async {
    const cow = NewAnimal(tag: '0451', colour: 'yellow', kind: 'cow');
    final adds = [
      for (var i = 0; i < 2; i++) book.addCattle([cow]).then<Object?>((_) => null, onError: (Object e) => e),
    ];
    expect(await Future.wait(adds), [null, FarmProblem.tagInUse]);
    expect(book.farm.find('17').map((animal) => animal.tag), ['17', '0017']);
  });

  test('a worker works in sessions and leaves the herd alone', () async {
    await book.save(
      Act.changePeople,
      (farm) => Entry(
        'person-joined',
        changes: [
          const Change('ben', What.type, Type.person),
          Change('ben', What.profile, Profile.worker.name),
        ],
      ),
    );
    final ben = await openBook(store, device: 'phone-b', person: 'ben');
    await expectLater(ben.addGroup('3'), throwsA(FarmProblem.notAllowed));
    expect(await ben.startSession(groups: [ben.farm.groups.first.id], jobs: [weigh]), isNotEmpty);
  });

  group('what counts', () {
    Record record(int n, List<Change> changes, {String kind = 'x', String? corrects, String? answers}) =>
        Record(
          id: '$n',
          farm: 'farm',
          person: 'anna',
          device: 'a',
          n: n,
          seen: const {},
          on: const Day('2027-01-04'),
          at: DateTime.utc(2027, 1, 4),
          kind: kind,
          v: 1,
          about: const ['g'],
          changes: changes,
          corrects: corrects,
          answers: answers,
        );
    const group = Change('g', What.type, Type.group);

    test('a kind of record that this app does not know still changes the farm', () {
      final farm = Farm([
        record(1, [group, const Change('g', What.camp, 'hill')], kind: 'from-next-year'),
      ]);
      expect(farm.now('g', What.camp), 'hill');
      expect(farm.history('g'), hasLength(1));
    });

    test('a correction takes the place of the old record, not of a later one', () {
      final farm = Farm([
        record(1, [group, const Change('g', What.camp, 'hill')]),
        record(2, [const Change('g', What.camp, 'valley')]),
        record(3, [group, const Change('g', What.camp, 'river')], corrects: '1'),
      ]);
      expect(farm.changes('g', What.camp).map((one) => one.to), ['river', 'valley']);
      expect(farm.history('g'), hasLength(3), reason: 'the old one stays in the history');
    });

    test('a record that is taken back changes nothing any more', () {
      final farm = Farm([
        record(1, [group]),
        record(2, const [], corrects: '1'),
      ]);
      expect(farm.has('g'), isFalse);
      expect(farm.all(Type.group), isEmpty);
    });

    test('the first answer counts', () {
      final farm = Farm([
        record(1, [group]),
        record(2, [const Change('g', What.camp, 'hill')], answers: 'q'),
        record(3, [const Change('g', What.camp, 'river')], answers: 'q'),
      ]);
      expect(farm.now('g', What.camp), 'hill');
      expect(farm.answer('q')!.id, '2');
    });
  });

  test('what the service numbered comes first, then what still waits', () async {
    final first = store.own.first;
    final other = Record(
      id: 'b-1',
      farm: 'farm',
      person: 'ben',
      device: 'phone-b',
      n: 1,
      seen: {'phone-a': first.n},
      on: const Day('2027-01-04'),
      at: DateTime.utc(2027, 1, 4),
      kind: 'camp-added',
      v: 1,
      changes: const [Change('c', What.type, Type.camp), Change('c', What.name, 'River')],
    );
    await book.receive([Received(1, first), Received(2, other)]);
    await book.receive([Received(2, other)]);
    expect(book.farm.records.take(3).map((record) => record.id), [first.id, 'b-1', store.own[1].id]);
    expect(book.unsent, hasLength(store.own.length - 1));

    await book.addGroup('3');
    expect(store.own.last.seen, {'phone-b': 1}, reason: 'it now knows of the other phone');
    expect((await openBook(store)).farm.records.map((r) => r.id), book.farm.records.map((r) => r.id));
  });

  test('1,000 records open within a second', () async {
    final id = await session();
    for (var i = 0; i < 1000; i++) {
      await book.save(Act.recordWork, (farm) => Entry('note', about: [idOf('17')], session: id));
    }
    final watch = Stopwatch()..start();
    final again = await openBook(store);
    expect(again.farm.cattle, hasLength(4));
    expect(watch.elapsedMilliseconds, lessThan(1000));
  });
}
