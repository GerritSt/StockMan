import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/checks.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/jobs/dose.dart';
import 'package:stockman/farm/jobs/vaccinate.dart';
import 'package:stockman/farm/jobs/weigh.dart';
import 'package:stockman/farm/medicine.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/farm/record.dart';
import 'package:stockman/farm/sessions.dart';
import 'package:stockman/screens/words/check_words.dart';

import '../stand_ins.dart';

void main() {
  const weigh = Weigh(), vaccinate = Vaccinate();
  late FarmBook book;
  late DateTime now;
  late String one;

  /// Twenty cattle, 1 to 20, in one group. The clock can be set.
  setUp(() async {
    now = DateTime(2027, 1, 4, 8);
    book = await FarmBook.open(
      MemoryStore(),
      me: const Me(farm: 'farm', person: 'anna', device: 'a'),
      clock: () => now,
      newId: easyIds(),
    );
    await book.startFarm(name: 'Sample farm', personName: 'Anna');
    one = await book.addGroup('1');
    await book.addCattle([
      for (var i = 1; i <= 20; i++) NewAnimal(tag: '$i', colour: 'blue', kind: 'cow', group: one),
    ]);
  });

  String idOf(String tag) => book.farm.cattle.singleWhere((animal) => animal.tag == tag).id;
  void daysAgo(int days) => now = DateTime(2027, 1, 4 - days, 8);

  /// Weighs animals in a session of their own. [kg] is what each tag weighs.
  Future<String> weighed(Map<int, num> kg, {bool finish = true}) async {
    final id = await book.startSession(groups: [one], jobs: const [weigh]);
    for (final MapEntry(key: tag, :value) in kg.entries) {
      await book.record(id, idOf('$tag'), weigh, {Weigh.grams: (value * 1000).round()});
    }
    if (finish) await book.finishSession(id, reason: 'Animal absent');
    return id;
  }

  List<Check> checkWeight(String session, String tag, num kg) => checkResult(
    book.farm,
    session: session,
    animal: idOf(tag),
    job: weigh,
    data: {Weigh.grams: (kg * 1000).round()},
  );

  group('an unusual weight', () {
    test('a first weight is typed twice only when it is very heavy', () async {
      final id = await weighed({}, finish: false);
      expect(checkWeight(id, '20', 1500), isEmpty);
      final check = checkWeight(id, '20', 1500.5).single;
      expect((check.about, check.typeAgain), (Looks.unusualWeight, true));
      expect(checkWords(check), 'That is very heavy. Read the scale again.');
    });

    // The agreed limits, each tried just inside and just outside, up and down.
    for (final (days, withFewer, withTen) in [
      (1, 17, 12),
      (30, 17, 12),
      (31, 27, 17),
      (60, 27, 17),
      (61, 49, 26),
      (120, 49, 26),
      (121, 49, 49),
    ]) {
      test('$days days after the last weighing', () async {
        daysAgo(days);
        await weighed({for (var tag = 1; tag <= 20; tag++) tag: 300});
        daysAgo(0);
        void limitIs(String id, int percent, num expected) {
          for (final sign in [1, -1]) {
            num kg(num part) => expected * (1 + sign * part / 100);
            expect(checkWeight(id, '20', kg(percent - 0.1)), isEmpty, reason: '$sign $percent');
            final check = checkWeight(id, '20', kg(percent + 0.1)).single;
            expect((check.about, check.typeAgain), (Looks.unusualWeight, true));
            expect(check.facts['last'], 300000);
          }
        }

        final nine = await weighed({for (var tag = 1; tag <= 9; tag++) tag: 330}, finish: false);
        limitIs(nine, withFewer, 300);
        // With the tenth, all gained 10%, so this one is expected to have gained that too.
        await book.record(nine, idOf('10'), weigh, {Weigh.grams: 330000});
        limitIs(nine, withTen, 330);
      });
    }

    test(
      'the weight before is the one of the latest day, also when an older one was saved after it',
      () async {
        daysAgo(20);
        await weighed({for (var tag = 1; tag <= 20; tag++) tag: 300});
        daysAgo(400);
        await weighed({for (var tag = 1; tag <= 20; tag++) tag: 150});
        daysAgo(0);
        final last = book.farm.lastWeight(idOf('20'))!;
        expect((last.data[Weigh.grams], last.latest.on), (300000, const Day('2026-12-15')));
        final id = await weighed({}, finish: false);
        expect(checkWeight(id, '20', 320), isEmpty);
        expect(checkWeight(id, '20', 170).single.facts['last'], 300000);
      },
    );

    test('one wrong weight among the ten hardly moves what is expected', () async {
      daysAgo(20);
      await weighed({for (var tag = 1; tag <= 20; tag++) tag: 300});
      daysAgo(0);
      final id = await weighed({1: 900, for (var tag = 2; tag <= 10; tag++) tag: 300}, finish: false);
      expect(checkWeight(id, '20', 320), isEmpty);
    });

    test('only animals that were last weighed about as long ago count', () async {
      daysAgo(100);
      await weighed({for (var tag = 1; tag <= 10; tag++) tag: 200});
      daysAgo(20);
      await weighed({for (var tag = 11; tag <= 20; tag++) tag: 300});
      daysAgo(0);
      final id = await weighed({for (var tag = 1; tag <= 10; tag++) tag: 260}, finish: false);
      expect(checkWeight(id, '20', 349), isEmpty, reason: 'still the wide limit of the last weight');
      expect(checkWeight(id, '20', 352), hasLength(1));
    });

    test('animals weighed after it say nothing about a weight that is corrected', () async {
      daysAgo(20);
      await weighed({for (var tag = 1; tag <= 20; tag++) tag: 300});
      daysAgo(0);
      final id = await weighed({20: 31, for (var tag = 1; tag <= 10; tag++) tag: 360}, finish: false);
      expect(checkWeight(id, '20', 310), isEmpty);
      expect(checkWeight(id, '19', 310), hasLength(1));
    });

    test('a corrected weight is compared with the weighing before, not with itself', () async {
      daysAgo(20);
      await weighed({20: 300});
      daysAgo(0);
      final id = await weighed({20: 30}, finish: false);
      expect(checkWeight(id, '20', 305), isEmpty);
    });
  });

  test('a tag that looks alike is named, and the same tag is not', () async {
    await book.addCattle(const [
      NewAnimal(tag: '0017', colour: 'blue', kind: 'cow'),
      NewAnimal(tag: 'b-04', colour: 'blue', kind: 'cow'),
    ]);
    List<Object?> alike(String tag) => [for (final check in checkTag(book.farm, tag)) check.facts['tags']];
    expect(alike('017'), [
      ['17', '0017'],
    ]);
    expect(alike('17'), [
      ['0017'],
    ]);
    expect(alike('B-04'), [
      ['b-04'],
    ]);
    expect([alike('170'), alike('71'), alike(''), alike('000')], everyElement(isEmpty));
  });

  group('a dose', () {
    late String product;
    setUp(
      () async => product = await book.saveProduct(
        name: 'Sample',
        label: const Label(job: 'vaccinate'),
      ),
    );

    Bottle bottle({Label label = const Label(job: 'vaccinate'), String expires = '2027-01'}) =>
        Bottle(product: product, name: 'Sample', batch: '007', expires: expires, label: label);

    Future<String> session([Bottle? from]) =>
        book.startSession(groups: [one], jobs: const [vaccinate], bottles: {vaccinate.id: from ?? bottle()});

    Future<Map<Looks, Data>> checks(String animal, Bottle from) async {
      final id = await session(from);
      final found = checkResult(
        book.farm,
        session: id,
        animal: animal,
        job: vaccinate,
        data: Dose.dataOf(from),
      );
      expect(found.any((check) => check.typeAgain), isFalse);
      await book.discardSession(id, reason: 'Only a look');
      return {for (final check in found) check.about: check.facts};
    }

    test('from an ordinary bottle has nothing to look at', () async {
      expect(await checks(idOf('20'), bottle()), isEmpty);
    });

    test('from a bottle that expired', () async {
      expect((await checks(idOf('20'), bottle(expires: '2026-12'))).keys, [Looks.bottleExpired]);
    });

    test('the same product within 14 days', () async {
      daysAgo(14);
      final id = await session();
      await book.record(id, idOf('20'), vaccinate, Dose.dataOf(bottle()));
      await book.finishSession(id, reason: 'Animal absent');
      daysAgo(0);
      expect((await checks(idOf('20'), bottle()))[Looks.givenBefore]!['on'], '2026-12-21');
      expect(await checks(idOf('19'), bottle()), isEmpty);
      daysAgo(-1);
      expect(await checks(idOf('20'), bottle()), isEmpty);
      daysAgo(0);
      await book.takeBack(id, idOf('20'), vaccinate, reason: 'Wrong animal');
      expect(await checks(idOf('20'), bottle()), isEmpty);
    });

    test('for an animal that is too young, or of which the age is not known', () async {
      const label = Label(job: 'vaccinate', youngest: 3);
      final [young, old, unknown] = await book.addCattle(const [
        NewAnimal(tag: '31', colour: 'blue', kind: 'calf', born: Day('2026-10-05')),
        NewAnimal(tag: '32', colour: 'blue', kind: 'calf', born: Day('2026-10-04')),
        NewAnimal(tag: '33', colour: 'blue', kind: 'calf'),
      ]);
      expect((await checks(young, bottle(label: label)))[Looks.tooYoung], {'youngest': 3, 'months': 2});
      expect(await checks(old, bottle(label: label)), isEmpty);
      expect((await checks(unknown, bottle(label: label)))[Looks.tooYoung], {'youngest': 3, 'months': null});
      expect(await checks(idOf('20'), bottle(label: label)), isEmpty, reason: 'a cow is not that young');
    });

    test('by weight is worked out with the last weight', () async {
      const label = Label(job: 'vaccinate', dose: 1000, perKg: 50);
      expect((await checks(idOf('20'), bottle(label: label)))[Looks.doseForAnimal], isEmpty);
      daysAgo(5);
      await weighed({20: 334, 19: 88});
      daysAgo(0);
      final facts = (await checks(idOf('20'), bottle(label: label)))[Looks.doseForAnimal]!;
      expect((facts['dose'], facts['grams'], facts['on']), (6500, 334000, '2026-12-30'));
      final small = (await checks(idOf('19'), bottle(label: label)))[Looks.doseForAnimal]!;
      expect(small['dose'], 1800);
    });
  });

  test('each check is one short sentence', () {
    String words(Looks about, Data facts) =>
        checkWords(Check(about, facts: {'on': '2027-01-03', 'today': '2027-01-04', ...facts}));
    expect(words(Looks.unusualWeight, {'last': 348500}), 'Far from 348.5 kg. Read the scale again.');
    expect(
      words(Looks.doseForAnimal, {'dose': 6500, 'grams': 334000}),
      '6.5 ml for 334 kg, weighed yesterday',
    );
    expect(
      words(Looks.doseForAnimal, {'dose': 6000, 'grams': 300000, 'on': '2027-01-01'}),
      '6 ml for 300 kg, weighed 1 Jan',
    );
    expect(
      checkWords(const Check(Looks.doseForAnimal)),
      'No weight yet to work out the dose. Read the label.',
    );
    expect(
      words(Looks.tooYoung, {'youngest': 3, 'months': 2}),
      'The label says from 3 months. This one is 2.',
    );
    expect(
      words(Looks.tooYoung, {'youngest': 1, 'months': null}),
      'The label says from 1 month. The age is not known.',
    );
    expect(words(Looks.givenBefore, {'product': 'Sample'}), 'Already had Sample yesterday');
    expect(
      words(Looks.givenBefore, {'product': 'Sample', 'on': '2026-12-21'}),
      'Already had Sample on 21 Dec',
    );
    expect(words(Looks.bottleExpired, {'expires': '2026-12'}), 'This bottle expired in Dec 2026');
    expect(
      words(Looks.similarTag, {
        'tags': ['0017'],
      }),
      '0017 is also in the herd',
    );
  });
}
