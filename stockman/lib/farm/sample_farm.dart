import 'breed.dart';
import 'cattle.dart';
import 'farm_book.dart';
import 'groups.dart';
import 'in_and_out.dart';
import 'jobs/condition.dart';
import 'jobs/dose.dart';
import 'jobs/pregnancy.dart';
import 'jobs/vaccinate.dart';
import 'jobs/weigh.dart';
import 'medicine.dart';
import 'sessions.dart';
import 'treatment.dart';

/// A farm to play with: 100 invented cattle, 6 groups, and half a year of history.
///
/// It is made with the same actions that a farmer uses, on earlier days, and saved in one go.
extension SampleFarm on FarmBook {
  Future<void> addSampleHerd() {
    final now = clock();
    var moment = now;
    void daysAgo(int days) => moment = now.subtract(Duration(days: days));

    return saveTogether(clock: () => moment, (book) async {
      daysAgo(200);
      final camps = {
        for (final name in ['Dam', 'Hill', 'House', 'North', 'Ridge', 'River', 'South', 'Valley'])
          name: await book.addCamp(name),
      };
      final groups = [
        for (final (index, camp) in ['South', 'Hill', 'River', 'Dam', 'North', 'House'].indexed)
          await book.addGroup('${index + 1}', camp: camps[camp]),
      ];
      await book.addCattle([
        for (final one in _herd)
          NewAnimal(
            tag: one.tag,
            colour: one.colour,
            kind: one.kind,
            breed: _breeds[one.breed],
            group: one.group == 0 ? null : groups[one.group - 1],
            born: one.kind == 'calf' ? book.today.plus(-90) : null,
          ),
      ]);
      final byTag = {for (final animal in book.farm.cattle) animal.tag: animal.id};

      Future<void> weighAll(int Function(_One one) kg) async {
        final session = await book.startSession(groups: groups, jobs: const [Weigh()]);
        for (final one in _herd.where((one) => one.group != 0)) {
          await book.record(session, byTag[one.tag]!, const Weigh(), {Weigh.grams: kg(one) * 1000});
        }
        await book.finishSession(session);
      }

      daysAgo(176);
      await weighAll((one) => one.kg - 3 * one.gain);

      daysAgo(112);
      const label = Label(job: 'vaccinate', dose: 2000, youngest: 3, noSlaughter: 21);
      final bottle = Bottle(
        product: await book.saveProduct(name: 'Sample Vaccine', label: label),
        name: 'Sample Vaccine',
        batch: '007',
        expires: book.today.plus(500).text.substring(0, 7),
        label: label,
      );
      for (final (name, label) in _otherMedicine) {
        await book.saveProduct(name: name, label: label);
      }
      final session = await book.startSession(
        groups: groups,
        jobs: const [Vaccinate()],
        bottles: {'vaccinate': bottle},
      );
      for (final one in _herd.where((one) => one.group != 0)) {
        await book.record(session, byTag[one.tag]!, const Vaccinate(), Dose.dataOf(bottle));
      }
      await book.finishSession(session);

      daysAgo(70);
      final checked = await book.startSession(groups: [groups[4]], jobs: const [Condition(), Pregnancy()]);
      for (final (index, one) in _herd.where((one) => one.group == 5).indexed) {
        final due = book.today.plus(120 + index % 3 * 30).text.substring(0, 7);
        await book.recordAll(checked, byTag[one.tag]!, {
          const Condition(): {Condition.score: 2 + index % 3},
          const Pregnancy(): index % 4 == 3
              ? {Pregnancy.state: Pregnancy.notPregnant}
              : {Pregnancy.state: Pregnancy.pregnant, Pregnancy.due: due},
        });
      }
      await book.finishSession(checked);

      daysAgo(42);
      await weighAll((one) => one.kg);

      Future<void> move(int group, String camp) => book.moveGroup(groups[group - 1], camp: camps[camp]!);
      daysAgo(30);
      await move(6, 'South');
      daysAgo(21);
      await move(1, 'Ridge');
      daysAgo(18);
      await book.recordBirth(byTag['0305']!, const [NewCalf(sex: NewCalf.female, tag: '0340', grams: 34000)]);
      daysAgo(16);
      await book.sellCattle([byTag[_sold.tag]!], to: 'auction', buyer: 'Sample Auction');
      daysAgo(14);
      await move(2, 'Valley');
      daysAgo(9);
      await move(4, 'Hill');
      // Its check is today, so a new farmer sees what waiting work looks like.
      daysAgo(3);
      await book.treat(
        byTag['0203']!,
        problem: 'Lame',
        medicine: 'Sample LA',
        given: 8500,
        noSlaughter: 14,
        checkAfter: 3,
      );
    });
  }
}

/// Invented as well, so that nobody takes a dose from it.
const _otherMedicine = [
  ('Sample Wormer', Label(job: 'deworm', dose: 1000, perKg: 50, noSlaughter: 28)),
  ('Sample LA', Label(job: Use.treat, dose: 1000, perKg: 50, noSlaughter: 14)),
  ('Sample Eye', Label(job: Use.treat, dose: 5000, noSlaughter: 3)),
  ('Sample Dip', Label(job: Use.dip, noSlaughter: 7)),
  ('Sample Pour-on', Label(job: Use.dip)),
];

/// [kg] is the last weight, and [gain] about what it gains in six weeks. Group 0 is no group yet.
typedef _One = ({String tag, String breed, String kind, String colour, int group, int kg, int gain});

final _breeds = <String, Breed?>{
  'bonsmara': Breed.pure('Bonsmara'),
  'angus': Breed.pure('Angus'),
  'nguni': Breed.pure('Nguni'),
  'mostly bonsmara': Breed.eighths({'Bonsmara': 5, 'Angus': 3}),
  'half known': Breed.eighths({'Nguni': 4, null: 4}),
  'not sure': Breed.notSure,
  'not filled in': null,
};

const _few = <_One>[
  (tag: '0008', breed: 'bonsmara', kind: 'cow', colour: 'blue', group: 1, kg: 452, gain: 6),
  (tag: '0011', breed: 'bonsmara', kind: 'cow', colour: 'blue', group: 1, kg: 438, gain: 5),
  (tag: '0014', breed: 'mostly bonsmara', kind: 'heifer', colour: 'green', group: 1, kg: 318, gain: 9),
  (tag: '0017', breed: 'bonsmara', kind: 'cow', colour: 'blue', group: 1, kg: 334, gain: 8),
  (tag: '17', breed: 'angus', kind: 'heifer', colour: 'yellow', group: 1, kg: 305, gain: 11),
  (tag: '0021', breed: 'bonsmara', kind: 'cow', colour: 'blue', group: 1, kg: 467, gain: 4),
  (tag: '0023', breed: 'half known', kind: 'cow', colour: 'blue', group: 1, kg: 421, gain: 6),
  (tag: '0034', breed: 'bonsmara', kind: 'cow', colour: 'blue', group: 1, kg: 449, gain: 5),
  (tag: '0051', breed: 'angus', kind: 'cow', colour: 'yellow', group: 1, kg: 449, gain: 5),
  (tag: '31', breed: 'angus', kind: 'cow', colour: 'yellow', group: 1, kg: 476, gain: 4),
  (tag: 'B-04', breed: 'bonsmara', kind: 'bull', colour: 'blue', group: 1, kg: 690, gain: 14),
  (tag: '0042', breed: 'bonsmara', kind: 'heifer', colour: 'blue', group: 2, kg: 281, gain: 11),
  (tag: '44', breed: 'angus', kind: 'steer', colour: 'green', group: 2, kg: 377, gain: 13),
  (tag: 'A-27', breed: 'not sure', kind: 'steer', colour: 'green', group: 2, kg: 385, gain: 13),
  (tag: 'N-02', breed: 'nguni', kind: 'cow', colour: 'yellow', group: 2, kg: 366, gain: 5),
  (tag: 'N-05', breed: 'not filled in', kind: 'cow', colour: 'yellow', group: 2, kg: 352, gain: 5),
  (tag: '0029', breed: 'bonsmara', kind: 'heifer', colour: 'green', group: 3, kg: 301, gain: 9),
  (tag: '0063', breed: 'bonsmara', kind: 'cow', colour: 'blue', group: 3, kg: 431, gain: 6),
  (tag: '22', breed: 'angus', kind: 'heifer', colour: 'yellow', group: 3, kg: 298, gain: 10),
  (tag: '38', breed: 'angus', kind: 'cow', colour: 'yellow', group: 3, kg: 462, gain: 5),
  (tag: 'B-07', breed: 'nguni', kind: 'bull', colour: 'blue', group: 3, kg: 604, gain: 10),
  (tag: 'C-11', breed: 'bonsmara', kind: 'calf', colour: 'green', group: 3, kg: 140, gain: 21),
  (tag: 'C-14', breed: 'angus', kind: 'calf', colour: 'green', group: 3, kg: 133, gain: 20),
];

/// It was sold, so the herd has one that left.
const _One _sold = (tag: '0126', breed: 'nguni', kind: 'cow', colour: 'green', group: 4, kg: 405, gain: 2);

/// The few with a story of their own, then cows to make it a real herd.
final List<_One> _herd = [
  ..._few,
  _sold,
  for (final (group, first, count) in const [(4, 101, 25), (5, 201, 24), (6, 301, 22), (0, 401, 5)])
    for (var i = 0; i < count; i++)
      (
        tag: '0${first + i}',
        breed: const ['bonsmara', 'angus', 'nguni'][i % 3],
        kind: 'cow',
        colour: const ['blue', 'yellow', 'green'][i % 3],
        group: group,
        kg: 410 + i * 7 % 60,
        gain: 8,
      ),
];
