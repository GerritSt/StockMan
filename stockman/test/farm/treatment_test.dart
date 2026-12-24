import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/attention.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/checks.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/in_and_out.dart';
import 'package:stockman/farm/jobs/weigh.dart';
import 'package:stockman/farm/medicine.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/farm/problems.dart';
import 'package:stockman/farm/record.dart';
import 'package:stockman/farm/sessions.dart';
import 'package:stockman/farm/treatment.dart';
import 'package:stockman/farm/undo.dart';

import '../stand_ins.dart';

/// Treating one animal, what waits afterwards, and undoing it.
void main() {
  late FarmBook book;
  late DateTime now;

  setUp(() async {
    now = DateTime(2027, 1, 4, 8);
    book = await FarmBook.open(
      MemoryStore(),
      me: const Me(farm: 'farm', person: 'anna', device: 'a'),
      clock: () => now,
      newId: easyIds(),
    );
    await book.startFarm(name: 'Sample farm', personName: 'Anna');
    await book.addCattle([
      for (final tag in ['0017', '17', '18']) NewAnimal(tag: tag, colour: 'blue', kind: 'cow'),
    ]);
  });

  void day(int day) => now = DateTime(2027, 1, day, 8);
  String idOf(String tag) => book.farm.cattle.singleWhere((animal) => animal.tag == tag).id;
  Animal animal(String tag) => book.farm.animal(idOf(tag))!;

  /// Everything that waits today, such as "check 0017 Lame".
  List<String> waits() => [
    for (final one in book.farm.attention(book.today))
      [one.waits.name, book.farm.animal(one.of)?.tag ?? 'group', one.words].join(' ').trim(),
  ];

  test('a treatment keeps its own product, dose and slaughter date, and leaves 17 alone', () async {
    await book.treat(idOf('0017'), problem: ' Lame ', medicine: 'New LA', given: 6200, noSlaughter: 14);
    final record = book.farm.history(idOf('0017')).last;
    expect((record.data['problem'], record.data['name'], record.data['given']), ('Lame', 'New LA', 6200));
    expect(animal('0017').noSlaughterUntil, const Day('2027-01-18'));
    expect(animal('17').noSlaughterUntil, isNull);

    final product = book.farm.productsTo(Use.treat).single;
    expect(
      (product.name, product.label.noSlaughter, product.lastUsed),
      ('New LA', 14, const Day('2027-01-04')),
    );
    await book.treat(idOf('17'), problem: 'Eye', medicine: 'new la', given: 5000);
    expect(book.farm.productsTo(Use.treat), hasLength(1), reason: 'the same name is the same product');
  });

  test('a later treatment never makes the slaughter date earlier', () async {
    await book.treat(idOf('17'), problem: 'Eye', medicine: 'Long', given: 5000, noSlaughter: 28);
    final short = await book.treat(
      idOf('17'),
      problem: 'Eye',
      medicine: 'Short',
      given: 5000,
      noSlaughter: 3,
    );
    expect(animal('17').noSlaughterUntil, const Day('2027-02-01'));
    await book.undo(short);
    expect(animal('17').noSlaughterUntil, const Day('2027-02-01'));
    expect(book.farm.productsTo(Use.treat).map((product) => product.name), [
      'Long',
    ], reason: 'it came with it');
  });

  test('a treatment without medicine needs no dose, but medicine does', () async {
    await expectLater(book.treat(idOf('17'), problem: 'Eye', medicine: 'New'), throwsA(FarmProblem.empty));
    await expectLater(book.treat(idOf('17'), problem: ' '), throwsA(FarmProblem.empty));
    await book.treat(idOf('17'), problem: 'Eye');
    expect(book.farm.history(idOf('17')).last.data, {'problem': 'Eye'});
  });

  test('a dose far from the label is typed twice, and the dose for its weight is offered', () async {
    const byWeight = Label(job: Use.treat, dose: 1000, perKg: 50, noSlaughter: 14);
    final id = await book.saveProduct(name: 'LA', label: byWeight);
    final session = await book.startSession(groups: const [], withoutGroup: true, jobs: const [Weigh()]);
    await book.record(session, idOf('17'), const Weigh(), {Weigh.grams: 312000});

    List<Check> checks(int? given) => checkTreatment(
      book.farm,
      animal: idOf('17'),
      product: book.farm.product(id)!,
      given: given,
      today: book.today,
    );
    expect(checks(null).single.facts['dose'], 6000, reason: '312 kg at 1 ml for 50 kg, to half a ml');
    for (final (given, twice) in const [(4000, true), (5000, false), (7000, false), (8000, true)]) {
      expect(checks(given).any((check) => check.typeAgain), twice, reason: '$given');
    }

    await book.treat(idOf('17'), problem: 'Lame', medicine: 'LA', given: 6500, noSlaughter: 14);
    day(9);
    expect(checks(null).map((check) => check.about), contains(Looks.givenBefore));
  });

  test('a check waits from its day until it is answered', () async {
    await book.treat(idOf('0017'), problem: 'Lame', checkAfter: 3);
    expect(waits(), isEmpty, reason: 'it is not due yet');
    expect(book.farm.attentionOf(idOf('0017')).single.on, const Day('2027-01-07'));
    day(7);
    expect(waits(), ['check 0017 Lame']);
    await book.answerCheck(idOf('0017'), now: 'same', checkAfter: 1);
    expect(waits(), isEmpty);
    day(9);
    expect(waits(), ['check 0017 Lame']);
    await book.answerCheck(idOf('0017'), now: 'better');
    expect(waits(), isEmpty);
    await expectLater(book.answerCheck(idOf('0017'), now: 'better'), throwsA(FarmProblem.alreadyDone));
  });

  test('reminders, missing cattle and cattle without a tag wait until someone deals with them', () async {
    final born = await book.recordBirth(idOf('0017'), const [NewCalf(sex: NewCalf.female)]);
    final noTag = born.about.last;
    await book.remind(idOf('18'), 'Phone the vet', on: const Day('2027-01-05'), time: '14:30');
    await book.markMissing([idOf('17')], since: const Day('2027-01-02'), caseNumber: '12/1/2027');
    expect(waits(), ['missing 17 12/1/2027', 'noTag']);
    day(5);
    expect(waits(), ['missing 17 12/1/2027', 'reminder 18 Phone the vet', 'noTag']);

    await book.attentionDone(idOf('18'), Waits.reminder);
    await book.attentionDone(idOf('17'), Waits.missing);
    await book.attentionDone(noTag, Waits.noTag);
    expect(waits(), isEmpty);
    expect(animal('17').isMissing, isTrue, reason: 'it is still missing, nobody is asked any more');
    expect(book.farm.attentionOf(idOf('17')).single.quiet, isTrue);

    await book.markFound(idOf('17'));
    expect(animal('17').isMissing, isFalse);
  });

  group('undo', () {
    test('takes back the last thing once, and both stay in the history', () async {
      final treated = await book.treat(idOf('17'), problem: 'Lame', noSlaughter: 0, checkAfter: 0);
      expect(waits(), ['check 17 Lame']);
      await book.undo(treated);
      expect(waits(), isEmpty);
      expect(book.farm.wasTakenBack(treated), isTrue);
      expect(book.farm.history(idOf('17')).where((record) => record.kind == 'treated'), hasLength(2));
      await expectLater(book.undo(treated), throwsA(FarmProblem.alreadyDone));
    });

    test('brings back what was there before', () async {
      await book.remind(idOf('17'), 'First', on: book.today);
      final second = await book.remind(idOf('17'), 'Second', on: book.today);
      await book.undo(second);
      expect(waits(), ['reminder 17 First']);
    });

    test('is refused when something came after it', () async {
      final first = await book.remind(idOf('17'), 'First', on: book.today);
      await book.remind(idOf('17'), 'Second', on: book.today);
      await expectLater(book.undo(first), throwsA(FarmProblem.inUse));
    });

    test('gives an old tag back, unless another animal got it meanwhile', () async {
      final one = idOf('17');
      final change = await book.changeTag(one, tag: '99', colour: 'green', reason: 'Lost');
      await book.undo(change);
      expect((animal('17').id, animal('17').colour), (one, 'blue'));

      final again = await book.changeTag(one, tag: '99', colour: 'green', reason: 'Lost');
      await book.changeTag(idOf('18'), tag: '17', colour: 'green', reason: 'Lost');
      await expectLater(book.undo(again), throwsA(FarmProblem.tagInUse));
    });

    test('asks the profile that the work itself asks', () async {
      final group = await book.addGroup('1');
      await book.sortInto(group, [idOf('17')]);
      final sorted = book.farm.records.last;
      await book.save(
        Act.changePeople,
        (farm) => Entry(
          'test',
          changes: [
            const Change('ben', What.type, Type.person),
            Change('ben', What.profile, Profile.farmer.name),
            Change('anna', What.profile, Profile.worker.name),
          ],
        ),
      );
      await expectLater(book.undo(sorted), throwsA(FarmProblem.notAllowed));
      await book.undo(await book.treat(idOf('17'), problem: 'Lame'));
    });
  });
}
