import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/jobs/dose.dart';
import 'package:stockman/farm/jobs/vaccinate.dart';
import 'package:stockman/farm/jobs/weigh.dart';
import 'package:stockman/farm/medicine.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/farm/problems.dart';
import 'package:stockman/farm/record_store.dart';
import 'package:stockman/farm/sessions.dart';

import '../stand_ins.dart';

void main() {
  const weigh = Weigh(), vaccinate = Vaccinate();
  const label = Label(job: 'vaccinate', dose: 2000, noSlaughter: 21);
  late MemoryStore store;
  late FarmBook book;
  late String id;
  late Bottle bottle;

  setUp(() async {
    book = await smallFarm(store = MemoryStore());
    final product = await book.saveProduct(name: 'Sample', label: label);
    bottle = Bottle(product: product, name: 'Sample', batch: '007', expires: '2027-06', label: label);
    id = await book.startSession(
      groups: [book.farm.groups.first.id],
      jobs: const [weigh, vaccinate],
      bottles: {vaccinate.id: bottle},
    );
  });

  String idOf(String tag) => book.farm.cattle.singleWhere((animal) => animal.tag == tag).id;
  Session session() => book.farm.session(id)!;
  Future<void> weighs(String tag, int grams) => book.record(id, idOf(tag), weigh, {Weigh.grams: grams});

  test('a session has the cattle of its groups at the start, in the order of their tags', () async {
    await book.sortInto(book.farm.groups.first.id, [idOf('204')]);
    expect(session().animals, ['17', '0017', '18'].map(idOf));
    await book.addToSession(id, idOf('204'));
    expect(session().animals.last, idOf('204'));
    await expectLater(book.addToSession(id, idOf('204')), throwsA(FarmProblem.alreadyDone));
  });

  test('cattle without a group come along when that is asked, also on a farm without groups', () async {
    const alone = NewAnimal(tag: '900', colour: 'blue', kind: 'Cow');
    await book.addCattle(const [alone]);
    final one = book.farm.groups.first.id;
    Future<List<String>> tags({required List<String> groups, bool withoutGroup = false}) async {
      final id = await book.startSession(groups: groups, withoutGroup: withoutGroup, jobs: const [weigh]);
      return [for (final id in book.farm.session(id)!.animals) book.farm.animal(id)!.tag];
    }

    expect(await tags(groups: [one]), ['17', '0017', '18']);
    expect(await tags(groups: [one], withoutGroup: true), ['17', '0017', '18', '900']);
    expect(await tags(groups: [], withoutGroup: true), ['900']);
    await expectLater(tags(groups: []), throwsA(FarmProblem.empty));
  });

  test('a skip keeps its reason, and the job can still be done after all', () async {
    await book.skip(id, idOf('17'), const [weigh, vaccinate], reason: 'Needs review');
    expect(session().skip(idOf('17'), weigh)!.reason, 'Needs review');
    expect((session().left(weigh), session().result(idOf('17'), weigh)), (2, null));

    await weighs('17', 312000);
    expect(session().skip(idOf('17'), weigh), isNull);
    expect(session().skip(idOf('17'), vaccinate), isNotNull);
    await expectLater(
      book.skip(id, idOf('17'), const [weigh], reason: 'Animal absent'),
      throwsA(FarmProblem.alreadyDone),
    );
    await expectLater(book.skip(id, idOf('18'), const [weigh], reason: ' '), throwsA(FarmProblem.empty));
  });

  test('a weight corrected twice shows both older values, on the day it was weighed', () async {
    await weighs('0017', 348500);
    await book.correct(id, idOf('0017'), weigh, {Weigh.grams: 438500}, reason: 'Misread');
    await book.correct(id, idOf('0017'), weigh, {Weigh.grams: 338500}, reason: 'Misread again');
    for (final farm in [book.farm, (await openBook(store)).farm]) {
      final result = farm.session(id)!.result(idOf('0017'), weigh)!;
      expect(result.data[Weigh.grams], 338500);
      expect(result.earlier.map((record) => record.data[Weigh.grams]), [348500, 438500]);
      expect((result.latest.reason, result.latest.on.text), ('Misread again', '2027-01-04'));
      expect(farm.results(idOf('0017'), weigh), hasLength(1));
      expect(farm.lastWeight(idOf('0017'))!.data[Weigh.grams], 338500);
    }
  });

  test('a weight that is taken back is to do again', () async {
    await weighs('0017', 348500);
    await book.takeBack(id, idOf('0017'), weigh, reason: 'Wrong animal');
    expect((session().left(weigh), book.farm.lastWeight(idOf('0017'))), (3, null));
    expect(session().lastResult(idOf('0017'), weigh)!.earlier.single.data[Weigh.grams], 348500);
    await expectLater(
      book.takeBack(id, idOf('0017'), weigh, reason: 'Wrong animal'),
      throwsA(FarmProblem.alreadyDone),
    );
    await weighs('0017', 350000);
    expect(book.farm.lastWeight(idOf('0017'))!.data[Weigh.grams], 350000);

    // What was taken back stays before it, with the reason.
    final earlier = session().lastResult(idOf('0017'), weigh)!.earlier;
    expect(earlier.map((record) => (record.data[Weigh.grams], record.reason)), [
      (348500, null),
      (null, 'Wrong animal'),
    ]);
  });

  test('a change needs a reason and something to change', () async {
    await weighs('0017', 348500);
    final data = {Weigh.grams: 1000};
    await expectLater(book.correct(id, idOf('0017'), weigh, data, reason: ''), throwsA(FarmProblem.empty));
    await expectLater(book.correct(id, idOf('17'), weigh, data, reason: 'x'), throwsA(FarmProblem.gone));
    await expectLater(book.record(id, idOf('17'), weigh, const {}), throwsA(FarmProblem.empty));
    await expectLater(book.record(id, idOf('204'), weigh, data), throwsA(FarmProblem.gone));
  });

  test('finishing skips what is left with one reason, in one record', () async {
    await weighs('0017', 348500);
    await expectLater(book.finishSession(id), throwsA(FarmProblem.empty));
    final before = store.own.length;
    await book.finishSession(id, reason: 'Animal absent');
    expect(store.own, hasLength(before + 1));
    expect((session().open, session().left(weigh), session().left(vaccinate)), (false, 0, 0));
    expect(session().skip(idOf('17'), weigh)!.reason, 'Animal absent');
    expect(session().skip(idOf('0017'), weigh), isNull);

    await expectLater(weighs('17', 300000), throwsA(FarmProblem.notYours));
    await expectLater(book.finishSession(id), throwsA(FarmProblem.notYours));
    await book.correct(id, idOf('0017'), weigh, {Weigh.grams: 349000}, reason: 'Misread');
    expect(book.farm.lastWeight(idOf('0017'))!.data[Weigh.grams], 349000);
  });

  test('a discarded session counts for nothing and stays in the history', () async {
    await weighs('0017', 348500);
    await book.record(id, idOf('0017'), vaccinate, Dose.dataOf(bottle));
    expect(book.farm.animal(idOf('0017'))!.noSlaughterUntil, isNotNull);
    await book.discardSession(id, reason: 'Wrong group');
    expect(book.farm.sessions, isEmpty);
    expect((session().discarded, session().open), (true, false));
    expect(book.farm.lastWeight(idOf('0017')), isNull);
    expect(book.farm.animal(idOf('0017'))!.noSlaughterUntil, isNull);
    expect(book.farm.history(idOf('0017')), hasLength(3));
    await expectLater(weighs('17', 300000), throwsA(FarmProblem.gone));
  });

  test('only the one who records in a session writes in it', () async {
    final ben = await openBook(store, device: 'phone-b', person: 'ben');
    await ben.joinFarm(personName: 'Ben', profile: Profile.farmer);
    final data = {Weigh.grams: 348500};
    await expectLater(ben.record(id, idOf('0017'), weigh, data), throwsA(FarmProblem.notYours));
    await expectLater(ben.finishSession(id, reason: 'x'), throwsA(FarmProblem.notYours));
    await expectLater(ben.discardSession(id, reason: 'x'), throwsA(FarmProblem.notYours));
  });

  test('a result that arrives from another phone stands in the same table', () async {
    await weighs('0017', 348500);
    final other = MemoryStore();
    final ben = await openBook(other, device: 'phone-b', person: 'ben');
    await ben.receive([for (final (n, record) in store.own.indexed) Received(n + 1, record)]);
    expect(ben.farm.session(id)!.result(idOf('0017'), weigh)!.data[Weigh.grams], 348500);
    await ben.joinFarm(personName: 'Ben', profile: Profile.worker);
    await book.receive([
      for (final (n, record) in store.own.indexed) Received(n + 1, record),
      Received(store.own.length + 1, other.own.single),
    ]);
    expect(book.farm.people, ['anna', 'ben']);
    expect(book.unsent, isEmpty);
  });
}
