import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/attention.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/jobs/pregnancy.dart';
import 'package:stockman/farm/jobs/vaccinate.dart';
import 'package:stockman/farm/jobs/weigh.dart';
import 'package:stockman/farm/medicine.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/farm/problems.dart';
import 'package:stockman/farm/record.dart';
import 'package:stockman/farm/sample_farm.dart';
import 'package:stockman/farm/sessions.dart';

import '../stand_ins.dart';

void main() {
  late MemoryStore store;
  late FarmBook book;
  setUp(() async {
    book = await openBook(store = MemoryStore());
    await book.startFarm(name: 'Sample farm', personName: 'Anna', sample: true);
    await book.addSampleHerd();
  });

  Animal tagged(String tag) => book.farm.cattle.singleWhere((animal) => animal.tag == tag);

  test('it has 100 cattle in 6 groups, and 5 that still have to be sorted', () {
    expect(book.farm.cattle, hasLength(100));
    expect(book.farm.groups.map((group) => group.cattle.length), [11, 5, 7, 25, 24, 23]);
    expect(book.farm.groups.map((group) => book.farm.campName(group.camp)), [
      'Ridge',
      'Valley',
      'River',
      'Hill',
      'North',
      'South',
    ]);
    expect(book.farm.withoutGroup, hasLength(5));
    expect(tagged('0017').group, tagged('17').group, reason: 'they are easy to mix up at the crush');
  });

  test('it has two weighings and one vaccine used before', () {
    final weights = book.farm.results(tagged('0017').id, const Weigh());
    expect(weights.map((one) => one.data[Weigh.grams]), [310000, 334000]);
    expect(weights.last.latest.on.daysUntil(book.today), 42);
    expect(book.farm.sessions.map((session) => session.open), [false, false, false, false]);
    final vaccine = book.farm.productsFor(const Vaccinate()).single;
    expect((vaccine.name, vaccine.lastBottle!.batch), ('Sample Vaccine', '007'));
  });

  test('it shows the other jobs as well: one to check today, a birth, a sale and calves on their way', () {
    final [waiting] = book.farm.attention(book.today);
    expect((waiting.waits, waiting.of), (Waits.check, tagged('0203').id));
    expect(
      [
        for (final animal in book.farm.cattle)
          if (animal.mayNotBeSlaughtered(book.today)) animal.tag,
      ],
      ['0203'],
    );
    expect(tagged('0340').mother, tagged('0305').id);
    expect(book.farm.gone.single.tag, '0126');
    final checked = book.farm.sessions.firstWhere((session) => session.jobs.contains(const Pregnancy()));
    expect(checked.animals, hasLength(24));
    expect(checked.left(const Pregnancy()), 0);
  });

  test('its breeds are pure, mixed, partly known, not sure and not filled in', () {
    expect(
      [
        for (final tag in ['0017', '0014', '0023', 'A-27', 'N-05']) tagged(tag).breed?.name,
      ],
      ['Bonsmara', 'Bonsmara × Angus', 'Nguni × not known', 'Mixed', null],
    );
  });

  test('Group 2 was on Hill when it was weighed, and is in Valley now', () {
    final animal = tagged('N-02'), weighed = book.farm.lastWeight(animal.id)!.latest;
    expect(book.farm.campName(book.farm.placeThen(weighed, animal.id).camp), 'Hill');
    expect(book.farm.campName(book.farm.group(animal.group!)!.camp), 'Valley');
  });

  test('every record is as real as one of a farmer', () async {
    expect([for (final record in store.own) record.n], [for (var n = 1; n <= store.own.length; n++) n]);
    expect(store.own.map((record) => record.id).toSet(), hasLength(store.own.length));
    expect(store.own.every((record) => record.farm == 'farm' && record.person == 'anna'), isTrue);
    expect((await openBook(store)).farm.cattle, hasLength(100));
  });

  test('a phone that is full gets no half a sample farm', () async {
    final full = MemoryStore(), fresh = await openBook(full);
    await fresh.startFarm(name: 'Sample farm', personName: 'Anna', sample: true);
    full.fails = true;
    await expectLater(fresh.addSampleHerd(), throwsA(FarmProblem.notSaved));
    expect((full.own.length, fresh.farm.cattle.length), (1, 0));
  });

  test('it opens within a second', () async {
    final watch = Stopwatch()..start();
    final again = await openBook(store);
    expect(again.farm.sessions.first.left(const Weigh()), 0);
    expect(again.farm.now('farm', What.name), 'Sample farm');
    expect(watch.elapsedMilliseconds, lessThan(1000));
  });
}
