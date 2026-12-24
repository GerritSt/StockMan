import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/jobs/vaccinate.dart';
import 'package:stockman/farm/jobs/weigh.dart';
import 'package:stockman/farm/medicine.dart';
import 'package:stockman/farm/problems.dart';
import 'package:stockman/farm/record.dart';
import 'package:stockman/farm/sessions.dart';

import '../stand_ins.dart';

void main() {
  const vaccinate = Vaccinate();
  const today = Day('2027-01-04');
  const label = Label(job: 'vaccinate', dose: 2000, youngest: 3, noSlaughter: 21);
  late MemoryStore store;
  late FarmBook book;
  setUp(() async => book = await smallFarm(store = MemoryStore()));

  String idOf(String tag) => book.farm.cattle.singleWhere((animal) => animal.tag == tag).id;
  Future<Bottle> bottle(String name, {Label label = label, String batch = '007'}) async => Bottle(
    product: await book.saveProduct(name: name, label: label),
    name: name,
    batch: batch,
    expires: '2027-06',
    label: label,
  );
  Future<String> start(Bottle bottle) => book.startSession(
    groups: [book.farm.groups.first.id],
    jobs: const [vaccinate],
    bottles: {vaccinate.id: bottle},
  );
  Day? until(String tag) => book.farm.animal(idOf(tag))!.noSlaughterUntil;

  test('a label is typed once, and the last bottle is offered again', () async {
    final first = await bottle('Sample'), second = await bottle('Another');
    await start(second);
    book = await openBook(store);
    final [another, sample] = book.farm.productsFor(vaccinate);
    expect((another.name, another.lastBottle!.batch, another.lastUsed), ('Another', '007', today));
    expect((sample.name, sample.lastBottle), ('Sample', null));
    expect(sample.label.toData(), label.toData());
    expect(book.farm.productsFor(const Weigh()), isEmpty);
    await expectLater(book.saveProduct(name: 'sample', label: label), throwsA(FarmProblem.nameInUse));
    await book.removeProduct(first.product);
    expect(book.farm.productsFor(vaccinate).map((product) => product.name), ['Another']);
  });

  test('days without slaughter count from the dose, and go when it is taken back', () async {
    final session = await start(await bottle('Sample'));
    await book.record(session, idOf('0017'), vaccinate, Vaccinate.dataOf(_picked(book, session)));
    expect((until('0017'), until('17')), (const Day('2027-01-25'), null));
    final animal = book.farm.animal(idOf('0017'))!;
    expect(animal.mayNotBeSlaughtered(const Day('2027-01-25')), isTrue);
    expect(animal.mayNotBeSlaughtered(const Day('2027-01-26')), isFalse);
    await book.takeBack(session, idOf('0017'), vaccinate, reason: 'Wrong animal');
    expect(until('0017'), isNull);
    expect(book.farm.history(idOf('0017')).where((record) => record.kind == 'vaccinate'), hasLength(2));
  });

  test('of two doses the latest day counts, also when the shorter one came last', () async {
    final long = await start(await bottle('Long'));
    await book.record(long, idOf('0017'), vaccinate, Vaccinate.dataOf(_picked(book, long)));
    await book.finishSession(long, reason: 'Animal absent');
    final short = await start(await bottle('Short', label: const Label(job: 'vaccinate', noSlaughter: 3)));
    await book.record(short, idOf('0017'), vaccinate, Vaccinate.dataOf(_picked(book, short)));
    expect(until('0017'), const Day('2027-01-25'));
    await book.takeBack(long, idOf('0017'), vaccinate, reason: 'Wrong animal');
    expect(until('0017'), const Day('2027-01-07'));
  });

  test('a label without days of no slaughter keeps nothing from slaughter', () async {
    final session = await start(await bottle('Sample', label: const Label(job: 'vaccinate')));
    await book.record(session, idOf('0017'), vaccinate, Vaccinate.dataOf(_picked(book, session)));
    expect(until('0017'), isNull);
  });

  test('a dose keeps its own bottle when the bottle or the label changes', () async {
    final session = await start(await bottle('Sample'));
    final old = book.farm.session(session)!.bottle(vaccinate)!;
    await book.record(session, idOf('0017'), vaccinate, Vaccinate.dataOf(old));
    const other = Label(job: 'vaccinate', dose: 5000);
    await book.saveProduct(id: old.product, name: 'Sample', label: other);
    final fresh = Bottle(product: old.product, name: 'Sample', batch: '8', expires: '2028-01', label: other);
    await book.changeBottle(session, vaccinate, fresh);
    await book.record(session, idOf('17'), vaccinate, Vaccinate.dataOf(fresh, given: 4500));

    final now = book.farm.session(session)!;
    final first = now.result(idOf('0017'), vaccinate)!.data, next = now.result(idOf('17'), vaccinate)!.data;
    expect((Vaccinate.bottleOf(first).batch, Vaccinate.bottleOf(first).label.dose), ('007', 2000));
    expect((Vaccinate.bottleOf(next).batch, next[Vaccinate.given]), ('8', 4500));
    expect(book.farm.product(old.product)!.lastBottle!.batch, '8');
  });

  test('a bottle may be used until the end of its month', () async {
    final sample = await bottle('Sample');
    expect(sample.expired(const Day('2027-06-30')), isFalse);
    expect(sample.expired(const Day('2027-07-01')), isTrue);
  });

  test('a session that vaccinates needs a bottle', () {
    expect(
      book.startSession(groups: [book.farm.groups.first.id], jobs: const [vaccinate]),
      throwsA(FarmProblem.empty),
    );
  });

  test('a dose is read with a comma or a point', () {
    expect(['2', '0,5', '1.25', ' 10 ', '0', '', '2 ml', '-1'].map(Label.doseFrom), [
      2000,
      500,
      1250,
      10000,
      null,
      null,
      null,
      null,
    ]);
  });
}

Bottle _picked(FarmBook book, String session) => book.farm.session(session)!.bottle(const Vaccinate())!;
