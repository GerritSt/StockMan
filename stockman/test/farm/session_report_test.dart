import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/breed.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/jobs/dose.dart';
import 'package:stockman/farm/jobs/vaccinate.dart';
import 'package:stockman/farm/jobs/weigh.dart';
import 'package:stockman/farm/medicine.dart';
import 'package:stockman/farm/session_report.dart';
import 'package:stockman/farm/sessions.dart';

import '../stand_ins.dart';

void main() {
  const weigh = Weigh(), vaccinate = Vaccinate();
  const label = Label(job: 'vaccinate', dose: 2000);
  late FarmBook book;
  late String id;
  late Bottle bottle;

  setUp(() async {
    book = await smallFarm(MemoryStore());
    final product = await book.saveProduct(name: 'Sample', label: label);
    bottle = Bottle(product: product, name: 'Sample', batch: '007', expires: '2027-06', label: label);
    id = await book.startSession(
      groups: [book.farm.groups.first.id],
      jobs: const [weigh, vaccinate],
      bottles: {vaccinate.id: bottle},
    );
  });

  String idOf(String tag) => book.farm.cattle.singleWhere((animal) => animal.tag == tag).id;
  Future<void> weighs(String tag, int grams) => book.record(id, idOf(tag), weigh, {Weigh.grams: grams});
  Future<void> doses(String tag, [Bottle? from]) =>
      book.record(id, idOf(tag), vaccinate, Dose.dataOf(from ?? bottle));
  SessionReport report() => SessionReport.of(book.farm, id);
  ReportRow row(String tag) => report().rows.singleWhere((row) => row.tag == tag);

  /// One result as text: what became of it, its value, the batch, the reason, and what stood there before.
  String said(ReportResult one) => [
    one.outcome.name,
    ?one.value,
    ?one.bottle?.batch,
    ?one.reason,
    if (one.earlier.isNotEmpty) 'was ${one.earlier.join(', ')}',
  ].join(' · ');

  test('the known answers of the rehearsal', () async {
    await weighs('0017', 348500);
    await weighs('17', 312000);
    await book.skip(id, idOf('17'), const [vaccinate], reason: 'Needs review');
    expect(row('0017').results.map(said), ['done · 348.5', 'left']);
    expect(row('17').results.map(said), ['done · 312.0', 'skipped · Needs review']);

    await doses('0017');
    expect(row('0017').results.map(said), ['done · 348.5', 'done · 007']);
    expect(row('18').results.map(said), ['left', 'left'], reason: 'what is not done yet is shown');
  });

  test('a dose keeps how much was typed, and never takes it from the label', () async {
    await book.record(id, idOf('0017'), vaccinate, Dose.dataOf(bottle, given: 6500));
    await doses('17');
    expect((row('0017').results.last.given, row('17').results.last.given), (6500, null));
    await book.takeBack(id, idOf('0017'), vaccinate, reason: 'Not given');
    expect((row('0017').results.last.outcome, row('0017').results.last.given), (Outcome.left, null));
  });

  test('its top says where, when, who and with which bottle', () async {
    await doses('0017');
    final now = report();
    expect((now.farm, now.day.text), ('Sample farm', '2027-01-04'));
    expect(
      [now.groups, now.camps, now.people],
      [
        ['1'],
        ['Hill'],
        ['Anna'],
      ],
    );
    expect(now.jobs.map((job) => (job.job, job.unit)), [('weigh', 'kg'), ('vaccinate', null)]);
    expect(now.bottles.map((one) => (one.product, one.batch, one.expires)), [('Sample', '007', '2027-06')]);
    expect(now.rows.map((row) => row.tag), ['17', '0017', '18']);
  });

  test('a row says what kind of animal it is, and its breed when that is known', () async {
    await book.addBreed(idOf('17'), Breed.eighths({'Bonsmara': 5, 'Angus': 3}));
    expect(report().rows.map((row) => (row.kind, row.breed)), [
      ('heifer', 'Bonsmara × Angus'),
      ('cow', ''),
      ('cow', ''),
    ]);
  });

  test('a corrected value stands with its reasons and all older ones', () async {
    await weighs('0017', 438500);
    await book.correct(id, idOf('0017'), weigh, {Weigh.grams: 338500}, reason: 'Misread');
    await book.correct(id, idOf('0017'), weigh, {Weigh.grams: 348500}, reason: 'Again');
    expect(said(row('0017').results.first), 'done · 348.5 · Misread, Again · was 438.5, 338.5');
  });

  test('a value that was taken back is not hidden, also after finishing', () async {
    await weighs('0017', 348500);
    await book.takeBack(id, idOf('0017'), weigh, reason: 'Wrong animal');
    expect(said(row('0017').results.first), 'left · Wrong animal · was 348.5');
    await book.finishSession(id, reason: 'Animal absent');
    expect(said(row('0017').results.first), 'skipped · Wrong animal, Animal absent · was 348.5');
    expect(report().rows.expand((row) => row.results).map((one) => one.outcome).toSet(), {Outcome.skipped});
  });

  test('two bottles in one session both stand there', () async {
    await doses('0017');
    final next = Bottle(
      product: bottle.product,
      name: 'Sample',
      batch: '8',
      expires: '2028-01',
      label: label,
    );
    await book.changeBottle(id, vaccinate, next);
    await doses('17', next);
    expect(report().bottles.map((one) => one.batch), unorderedEquals(['007', '8']));
    expect((said(row('0017').results.last), said(row('17').results.last)), ('done · 007', 'done · 8'));
  });

  test('an old report keeps the group and camp of its day', () async {
    await weighs('0017', 348500);
    await book.finishSession(id, reason: 'Animal absent');
    final [one, two] = [for (final group in book.farm.groups) group.id];
    await book.moveGroup(one, camp: book.farm.camps.last);
    await book.sortInto(two, [idOf('0017')]);
    expect((row('0017').group, row('0017').camp, report().camps.single), ('1', 'Hill', 'Hill'));
    await book.changeTag(idOf('0017'), tag: '0018', colour: 'blue');
    expect(row('0018').results.first.value, 348.5, reason: 'the animal is found by its tag of today');
  });

  test('an animal that joined during the session has its group too', () async {
    final group = book.farm.groups.first.id;
    await book.addCattleInSession(id, NewAnimal(tag: '16', colour: 'blue', kind: 'cow', group: group));
    expect(row('16').group, '1');
    expect(row('16').results.map(said), ['left', 'left']);
    await weighs('16', 200000);
    expect((row('16').group, row('16').camp), ('1', 'Hill'));
  });
}
