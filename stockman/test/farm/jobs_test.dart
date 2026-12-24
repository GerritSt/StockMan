import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/checks.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/in_and_out.dart';
import 'package:stockman/farm/jobs/all_jobs.dart';
import 'package:stockman/farm/jobs/condition.dart';
import 'package:stockman/farm/jobs/deworm.dart';
import 'package:stockman/farm/jobs/dose.dart';
import 'package:stockman/farm/jobs/ear_tag.dart';
import 'package:stockman/farm/jobs/inspect.dart';
import 'package:stockman/farm/jobs/job.dart';
import 'package:stockman/farm/jobs/pregnancy.dart';
import 'package:stockman/farm/jobs/vaccinate.dart';
import 'package:stockman/farm/jobs/weigh.dart';
import 'package:stockman/farm/medicine.dart';
import 'package:stockman/farm/problems.dart';
import 'package:stockman/farm/record.dart';
import 'package:stockman/farm/session_report.dart';
import 'package:stockman/farm/sessions.dart';
import 'package:stockman/farm/undo.dart';
import 'package:stockman/farm/attention.dart';
import 'package:stockman/screens/words/job_words.dart';

import '../stand_ins.dart';

void main() {
  const weigh = Weigh(), tag = CheckEarTag(), condition = Condition(), pregnancy = Pregnancy();
  const inspect = Inspect(), deworm = Deworm(), vaccinate = Vaccinate();
  late MemoryStore store;
  late FarmBook book;
  late Bottle wormer, vaccine;
  late String id;

  Future<Bottle> bottle(String job, String name, int noSlaughter) async {
    final label = Label(job: job, dose: 1000, noSlaughter: noSlaughter);
    final product = await book.saveProduct(name: name, label: label);
    return Bottle(product: product, name: name, batch: '007', expires: '2027-06', label: label);
  }

  setUp(() async {
    store = MemoryStore();
    book = await smallFarm(store);
    wormer = await bottle('deworm', 'Wormer', 28);
    vaccine = await bottle('vaccinate', 'Vaccine', 21);
    id = await book.startSession(
      groups: [for (final group in book.farm.groups) group.id],
      jobs: allJobs,
      bottles: {'deworm': wormer, 'vaccinate': vaccine},
    );
  });

  String idOf(String tag) => book.farm.cattle.singleWhere((animal) => animal.tag == tag).id;
  Session session() => book.farm.session(id)!;

  test('the seven jobs stand in the order of the crush, and are read back after reopening', () async {
    final done = <Job, Data>{
      weigh: {Weigh.grams: 312000},
      tag: {CheckEarTag.state: CheckEarTag.damaged},
      condition: {Condition.score: 2},
      pregnancy: {Pregnancy.state: Pregnancy.pregnant, Pregnancy.due: '2027-06'},
      inspect: {Inspect.state: Inspect.checkAgain, Inspect.part: 'hoof', Inspect.note: 'Limps'},
      deworm: Dose.dataOf(wormer),
      vaccinate: Dose.dataOf(vaccine),
    };
    expect(session().jobs, done.keys);
    await book.recordAll(id, idOf('17'), done);

    book = await openBook(store);
    for (final MapEntry(key: job, value: data) in done.entries) {
      expect(session().result(idOf('17'), job)!.data, data, reason: job.id);
    }
    expect(
      [for (final MapEntry(key: job, value: data) in done.entries) resultShort(job, data)],
      ['312', 'Damaged', '2', 'Pregnant, due Jun 2027', 'Check again, hoof, Limps', null, null],
    );
    expect(book.farm.animal(idOf('17'))!.noSlaughterUntil, const Day('2027-02-01'), reason: 'the latest');
  });

  test('several jobs of one animal are saved together or not at all', () async {
    final before = store.own.length;
    store.fails = true;
    final two = {
      condition: {Condition.score: 3},
      tag: {CheckEarTag.state: CheckEarTag.readable},
    };
    await expectLater(book.recordAll(id, idOf('17'), two), throwsA(FarmProblem.notSaved));
    store.fails = false;
    final half = {...two, inspect: <String, Object?>{}};
    await expectLater(book.recordAll(id, idOf('17'), half), throwsA(FarmProblem.empty));
    expect(store.own, hasLength(before));
    expect(session().result(idOf('17'), condition), isNull);

    await book.recordAll(id, idOf('17'), two);
    expect(store.own, hasLength(before + 2), reason: 'each job is its own record');
    await expectLater(book.recordAll(id, idOf('17'), two), throwsA(FarmProblem.alreadyDone));
  });

  test('a pregnancy check is never to do for a bull', () async {
    expect((session().toDo(idOf('204'), pregnancy), session().left(pregnancy)), (false, 3));
    await book.finishSession(id, reason: 'Animal absent');
    final report = SessionReport.of(book.farm, id);
    final bull = report.rows.singleWhere((row) => row.tag == '204');
    expect(bull.results[allJobs.indexOf(pregnancy)].outcome, Outcome.notAsked);
    expect(session().skip(idOf('204'), pregnancy), isNull);
  });

  test('the due month and the body part are only asked where they belong', () {
    List<String> asked(Job job, Data data) => [for (final part in job.asked(data)) part.name];
    expect(asked(pregnancy, {Pregnancy.state: Pregnancy.notPregnant}), ['state']);
    expect(asked(pregnancy, {Pregnancy.state: Pregnancy.pregnant}), ['state', 'due']);
    expect(pregnancy.isComplete({Pregnancy.state: Pregnancy.pregnant}), isTrue, reason: 'it may be unknown');
    expect(inspect.isComplete({Inspect.state: Inspect.ok}), isTrue);
    expect(inspect.isComplete({Inspect.state: Inspect.checkAgain}), isFalse, reason: 'where?');
  });

  test('a job can be added to an open session', () async {
    final other = await book.startSession(
      groups: [book.farm.groups.first.id],
      jobs: const [vaccinate, weigh],
      bottles: {'vaccinate': vaccine},
    );
    await expectLater(book.addJobs(other, const [deworm]), throwsA(FarmProblem.empty), reason: 'no bottle');
    await expectLater(book.addJobs(other, const [weigh]), throwsA(FarmProblem.alreadyDone));
    await book.addJobs(other, const [deworm, tag], bottles: {'deworm': wormer});
    final now = book.farm.session(other)!;
    expect(now.jobs, const [weigh, tag, deworm, vaccinate]);
    expect((now.left(tag), now.bottle(deworm)!.name), (3, 'Wormer'));
  });

  test('two dewormings close to each other are worth a look, a vaccine in between is not', () async {
    await book.record(id, idOf('17'), deworm, Dose.dataOf(wormer));
    await book.record(id, idOf('18'), vaccinate, Dose.dataOf(vaccine));
    final next = await book.startSession(
      groups: [book.farm.groups.first.id],
      jobs: const [deworm],
      bottles: {'deworm': wormer},
    );
    List<Looks> looks(String tag) => [
      for (final check in checkResult(
        book.farm,
        session: next,
        animal: idOf(tag),
        job: deworm,
        data: Dose.dataOf(wormer),
      ))
        check.about,
    ];
    expect(looks('17'), [Looks.givenBefore]);
    expect(looks('18'), isEmpty);
  });

  test('what leaves the farm is not to do any more, until that is undone', () async {
    await book.record(id, idOf('17'), weigh, {Weigh.grams: 312000});
    final death = await book.recordDeath(idOf('17'), cause: 'unknown');
    final gone = book.farm.gone.single.id;
    expect(session().animals.any((animal) => animal == gone && session().toDo(animal, condition)), isFalse);
    expect(session().skip(gone, condition)!.reason, 'Died');
    expect(session().result(gone, weigh), isNotNull, reason: 'what was done stays');

    await book.undo(death);
    expect(session().toDo(gone, condition), isTrue);

    await book.markMissing([idOf('18')]);
    expect(session().skip(idOf('18'), weigh)!.reason, 'Missing');
    final next = await book.startSession(groups: [book.farm.groups.first.id], jobs: const [weigh]);
    expect(book.farm.session(next)!.animals, isNot(contains(idOf('18'))));
    await book.addToSession(next, idOf('18'));
    expect(book.farm.animal(idOf('18'))!.isMissing, isFalse, reason: 'it stands in the crush');
  });
}
