import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/attention.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/in_and_out.dart';
import 'package:stockman/farm/jobs/weigh.dart';
import 'package:stockman/farm/medicine.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/farm/problems.dart';
import 'package:stockman/farm/record.dart';
import 'package:stockman/farm/record_store.dart';
import 'package:stockman/farm/sessions.dart';
import 'package:stockman/farm/treatment.dart';
import 'package:stockman/farm/undo.dart';
import 'package:stockman/farm/whole_group.dart';
import 'package:stockman/screens/herd/animal_history.dart';

import '../screens/herd/on_farm.dart' show becomeWorker;
import '../stand_ins.dart';

void main() {
  late MemoryStore store;
  late FarmBook book;
  setUp(() async => book = await smallFarm(store = MemoryStore()));

  String idOf(String tag) => book.farm.cattle.singleWhere((animal) => animal.tag == tag).id;
  String? until(String tag) => book.farm.animal(idOf(tag))!.noSlaughterUntil?.text;
  String waits(String tag) => book.farm.attentionOf(idOf(tag)).map((one) => one.waits.name).join();
  AnimalEvent last(String tag) => historyOf(book.farm, idOf(tag), book.today).last;
  Future<Record> treat(String tag, {String medicine = 'Sample LA', int days = 14, int? check}) => book.treat(
    idOf(tag),
    problem: 'Lame',
    medicine: medicine,
    given: 9000,
    noSlaughter: days,
    checkAfter: check,
  );

  test('a treatment is taken back with its reason, its date goes, and an older date stays', () async {
    await treat('0017', medicine: 'Older', days: 7);
    final record = await treat('0017', check: 3);
    expect((until('0017'), waits('0017')), ('2027-01-18', Waits.check.name));

    await book.takeBackLater(record, reason: 'Did not happen');
    expect((until('0017'), waits('0017')), ('2027-01-11', ''));
    expect((last('0017').title, last('0017').undone), ('Treated, lame', 'Taken back, did not happen'));
    expect(book.farm.latest(record).reason, 'Did not happen');
    final again = await openBook(store);
    expect(again.farm.wasTakenBack(record), isTrue);
    await expectLater(book.takeBackLater(record, reason: 'Entered twice'), throwsA(FarmProblem.alreadyDone));

    await book.putBack(record);
    expect((until('0017'), waits('0017')), ('2027-01-18', Waits.check.name));
    expect((last('0017').undone, last('0017').lines.first), (null, '9 ml Sample LA'));
    // It can be taken back once more.
    await book.takeBackLater(book.farm.original(record), reason: 'Entered twice');
    expect(until('0017'), '2027-01-11');
  });

  test('a treatment moves to the right animal with its date and its check, and Undo moves it back', () async {
    final record = await treat('0017', check: 3), products = book.farm.productsTo(Use.treat).length;
    final moved = await book.moveTreatment(record, to: idOf('17'));
    expect((until('0017'), until('17')), (null, '2027-01-18'));
    expect((waits('0017'), waits('17')), ('', Waits.check.name));
    expect(moved.on, record.on);
    expect(last('0017').undone, 'Moved to 17, wrong animal');
    expect(last('17').lines, contains('First put on 0017 by mistake'));
    expect(book.farm.productsTo(Use.treat), hasLength(products), reason: 'the medicine stays in the list');
    expect(book.farm.movedTo(record)!.id, moved.id);

    await book.putBack(record);
    expect((until('0017'), until('17')), ('2027-01-18', null));
    expect((last('0017').undone, last('17').undone), (null, 'Undone'));
    expect(book.farm.productsTo(Use.treat), hasLength(products));
  });

  test('a treatment without medicine moves too', () async {
    final record = await book.treat(idOf('0017'), problem: 'Lame');
    await book.moveTreatment(record, to: idOf('17'));
    expect(last('17').title, 'Treated, lame');
  });

  test('it moves only to another animal in the herd', () async {
    final record = await treat('0017');
    await expectLater(book.moveTreatment(record, to: idOf('0017')), throwsA(FarmProblem.gone));
    final sold = idOf('18');
    await book.recordDeath(sold, cause: 'unknown');
    await expectLater(book.moveTreatment(record, to: sold), throwsA(FarmProblem.gone));
    expect(until('0017'), '2027-01-18', reason: 'nothing was saved');
  });

  test('a medicine that was typed for it stays when something else used it since', () async {
    final first = await treat('0017'), second = await treat('17');
    await book.takeBackLater(first, reason: 'Entered twice');
    expect(book.farm.productsTo(Use.treat).map((one) => one.name), contains('Sample LA'));
    expect((until('0017'), until('17')), (null, '2027-01-18'));
    await book.takeBackLater(second, reason: 'Entered twice');
    expect(until('17'), isNull);
  });

  test('a failed save leaves the treatment where it was', () async {
    final record = await treat('0017');
    store.fails = true;
    await expectLater(book.moveTreatment(record, to: idOf('17')), throwsA(FarmProblem.notSaved));
    expect((until('0017'), until('17')), ('2027-01-18', null));
  });

  test('a birth can only be taken back while nothing happened to the calf', () async {
    final birth = await book.recordBirth(idOf('0017'), const [
      NewCalf(sex: NewCalf.female, tag: 'C-1', colour: 'blue'),
    ]);
    expect(book.whyNotTakeBack(birth), isNull);
    final session = await book.startSession(groups: [book.farm.groups.first.id], jobs: const [Weigh()]);
    await book.record(session, idOf('C-1'), const Weigh(), {Weigh.grams: 34000});
    expect(book.whyNotTakeBack(birth), FarmProblem.inUse);
    await expectLater(book.takeBackLater(birth, reason: 'Did not happen'), throwsA(FarmProblem.inUse));
  });

  test('a dip goes for everyone, and comes back for everyone', () async {
    final dip = await book.dip([book.farm.groups.first.id], medicine: 'Sample Dip', noSlaughter: 7);
    await book.takeBackLater(dip, reason: 'Did not happen');
    expect([until('0017'), until('17'), until('18')], everyElement(isNull));
    await book.putBack(dip);
    expect([until('0017'), until('17'), until('18')], everyElement('2027-01-11'));
  });

  test('what changed since is not put back over it', () async {
    final cow = idOf('0017'), record = await book.changeTag(cow, tag: '99', colour: 'blue');
    await book.takeBackLater(record, reason: 'Filled in wrong');
    expect(book.farm.animal(cow)!.tag, '0017');
    await book.changeTag(cow, tag: '100', colour: 'blue');
    await expectLater(book.putBack(record), throwsA(FarmProblem.inUse));
    expect(book.farm.animal(cow)!.tag, '100');
  });

  test('a tag does not go back to one that another animal wears by now', () async {
    final record = await book.changeTag(idOf('0017'), tag: '99', colour: 'blue');
    await book.addCattle([const NewAnimal(tag: '0017', colour: 'blue', kind: 'cow')]);
    expect(book.whyNotTakeBack(record), FarmProblem.tagInUse);
  });

  test('a worker takes back only their own work of today', () async {
    final annas = await treat('0017');
    await book.save(
      Act.changePeople,
      (farm) => const Entry(
        'person-joined',
        changes: [Change('ben', What.type, Type.person), Change('ben', What.profile, 'worker')],
      ),
    );
    final ben = await openBook(store, device: 'phone-b', person: 'ben');
    final own = await ben.treat(idOf('17'), problem: 'Lame');
    expect((ben.mayTakeBack(annas), ben.mayTakeBack(own)), (false, true));
    await expectLater(ben.takeBackLater(annas, reason: wrongAnimal), throwsA(FarmProblem.notAllowed));
    await expectLater(ben.moveTreatment(annas, to: idOf('17')), throwsA(FarmProblem.notAllowed));
    await ben.moveTreatment(own, to: idOf('18'));

    final tomorrow = await FarmBook.open(
      store,
      me: const Me(farm: 'farm', person: 'ben', device: 'phone-c'),
      clock: () => DateTime(2027, 1, 5, 8),
      newId: easyIds('c'),
    );
    final again = await ben.treat(idOf('17'), problem: 'Eye');
    final next = await FarmBook.open(
      store,
      me: const Me(farm: 'farm', person: 'ben', device: 'phone-d'),
      clock: () => DateTime(2027, 1, 5, 8),
      newId: easyIds('d'),
    );
    expect(tomorrow.mayTakeBack(own), isFalse);
    expect(next.mayTakeBack(again), isFalse, reason: 'it was yesterday');
  });

  test('a worker may not take back what changed the herd', () async {
    await book.moveGroup(book.farm.groups.first.id, camp: book.farm.camps.last);
    final record = book.farm.records.last;
    expect(record.kind, 'group-moved');
    expect(book.mayTakeBack(record), isTrue);
    await becomeWorker(book);
    expect(book.mayTakeBack(record), isFalse);
  });

  group('on two phones', () {
    late List<Received> service;
    late FarmBook ben;

    Future<void> connect(FarmBook one) async {
      for (final record in one.unsent) {
        service.add(Received(service.length + 1, record));
      }
      await one.receive([...service]);
    }

    setUp(() async {
      service = [];
      await connect(book);
      ben = await openBook(MemoryStore(), device: 'phone-b', person: 'ben');
      await connect(ben);
      await ben.joinFarm(personName: 'Ben', profile: Profile.foreman);
      await connect(ben);
      await connect(book);
    });

    for (final annaFirst in [true, false]) {
      test('both see a moved treatment once, ${annaFirst ? 'Anna' : 'Ben'} first', () async {
        final record = await treat('0017');
        await connect(book);
        await connect(ben);
        await book.moveTreatment(record, to: idOf('17'));
        // Without signal Ben treats the same cow for real.
        await ben.treat(idOf('0017'), problem: 'Eye', medicine: 'Drops', given: 1000, noSlaughter: 2);
        for (final one in annaFirst ? [book, ben, book] : [ben, book, ben]) {
          await connect(one);
        }
        for (final farm in [book.farm, ben.farm]) {
          expect(farm.animal(idOf('17'))!.noSlaughterUntil, const Day('2027-01-18'));
          expect(farm.animal(idOf('0017'))!.noSlaughterUntil, const Day('2027-01-06'));
          expect(farm.wasTakenBack(record), isTrue);
        }
      });
    }
  });
}
