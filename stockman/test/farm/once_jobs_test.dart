import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/details.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/jobs/brand.dart';
import 'package:stockman/farm/jobs/castrate.dart';
import 'package:stockman/farm/jobs/dehorn.dart';
import 'package:stockman/farm/jobs/job.dart';
import 'package:stockman/farm/jobs/once.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/farm/problems.dart';
import 'package:stockman/farm/record_store.dart';
import 'package:stockman/farm/session_report.dart';
import 'package:stockman/farm/sessions.dart';
import 'package:stockman/farm/take_over.dart';
import 'package:stockman/screens/herd/animal_history.dart';

import '../stand_ins.dart';

void main() {
  const brand = Brand(), castrate = Castrate(), dehorn = Dehorn();
  const all = <Job>[brand, castrate, dehorn];
  final kb3 = Mark.typed('kb3', tattoo: false)!;
  late MemoryStore store;
  late FarmBook book;
  late String calves;

  String idOf(String tag) => book.farm.cattle.singleWhere((animal) => animal.tag == tag).id;
  Session session([String? id]) => id == null ? book.farm.sessions.first : book.farm.session(id)!;
  Future<String> start({Mark? mark, List<Job> jobs = all}) =>
      book.startSession(groups: [calves], jobs: jobs, mark: mark ?? kb3);
  Future<void> does(String id, String tag, OnceJob job) =>
      book.record(id, idOf(tag), job, job is Brand ? session(id).mark!.toData() : OnceJob.done);
  List<String> jobsOf(String id, String tag) => [for (final job in session(id).jobsOf(idOf(tag))) job.id];
  String kind(String tag) => book.farm.detail(idOf(tag), Detail.kind)! as String;

  /// 31 is a heifer calf, 032 a bull calf, of 033 nobody knows it, 204 is a bull and 0014 a cow.
  setUp(() async {
    book = await openBook(store = MemoryStore());
    await book.startFarm(name: 'Sample farm', personName: 'Anna', sample: true);
    calves = await book.addGroup('3', camp: await book.addCamp('Hill'));
    await book.addCattle([
      for (final (tag, kind) in const [
        ('31', 'calf'), ('032', 'calf'), ('033', 'calf'), ('204', 'bull'), ('0014', 'cow'), //
      ])
        NewAnimal(tag: tag, colour: 'yellow', kind: kind, group: calves),
    ]);
    await book.fixDetail(idOf('31'), Detail.kind, heiferCalf);
    await book.fixDetail(idOf('032'), Detail.kind, bullCalf);
  });

  test('a mark has one to three letters or symbols', () {
    expect(Mark.typed(' kb3 ', tattoo: false)!.text, 'KB3');
    expect(Mark.typed('♥1', tattoo: true)!.toData(), {'mark': '♥1', 'tattoo': true});
    for (final wrong in ['', '  ', 'KB34']) {
      expect(Mark.typed(wrong, tattoo: false), isNull);
    }
  });

  test('each animal is only asked for what can be done to it', () async {
    final id = await start();
    expect(jobsOf(id, '31'), ['brand', 'dehorn']);
    expect(jobsOf(id, '032'), ['brand', 'castrate', 'dehorn']);
    expect(jobsOf(id, '033'), ['brand', 'castrate', 'dehorn']);
    expect(jobsOf(id, '204'), ['brand', 'castrate', 'dehorn']);
    expect(jobsOf(id, '0014'), ['brand']);
  });

  test('branding needs a mark, and the last one is remembered', () async {
    await expectLater(book.startSession(groups: [calves], jobs: const [brand]), throwsA(FarmProblem.empty));
    expect(book.farm.lastMark, isNull);
    final id = await start(jobs: const [dehorn], mark: kb3);
    await expectLater(book.addJobs(id, const [brand]), throwsA(FarmProblem.empty));
    await book.addJobs(id, const [brand], mark: Mark.typed('KB4', tattoo: true));
    expect((session(id).mark!.text, book.farm.lastMark!.tattoo), ('KB4', true));
    expect((await openBook(store)).farm.lastMark, Mark.typed('KB4', tattoo: true));
  });

  test('an animal keeps the mark it got when another one is typed', () async {
    final id = await start(mark: Mark.typed('KB8', tattoo: false));
    await does(id, '31', brand);
    await expectLater(book.changeMark(id, session(id).mark!), throwsA(FarmProblem.alreadyDone));
    await book.changeMark(id, kb3);
    await does(id, '032', brand);
    String mark(String tag) => Mark.fromData(session(id).result(idOf(tag), brand)!.data).text;
    expect((mark('31'), mark('032'), session(id).done(brand)), ('KB8', 'KB3', 2));
    // The wrong one is taken back, and done again.
    await book.takeBack(id, idOf('31'), brand, reason: 'Tapped by mistake');
    expect(session(id).toDo(idOf('31'), brand), isTrue);
    await does(id, '31', brand);
    expect(mark('31'), 'KB3');
  });

  test('a castrated bull is a steer, a castrated calf stays a calf, and both stand as done', () async {
    final id = await start();
    for (final tag in ['204', '032', '033']) {
      await does(id, tag, castrate);
    }
    expect([kind('204'), kind('032'), kind('033')], ['steer', steerCalf, steerCalf]);
    expect(session(id).result(idOf('204'), castrate), isNotNull, reason: 'it stays in its column');
    expect((session(id).done(castrate), session(id).left(castrate)), (3, 0));

    await book.takeBack(id, idOf('204'), castrate, reason: 'Wrong animal');
    await book.takeBack(id, idOf('032'), castrate, reason: 'Wrong animal');
    await book.takeBack(id, idOf('033'), castrate, reason: 'Wrong animal');
    expect([kind('204'), kind('032'), book.farm.animal(idOf('033'))!.sex], ['bull', bullCalf, null]);
    expect(session(id).left(castrate), 3);
  });

  test('what was done once is not asked again, and what was skipped is', () async {
    final id = await start();
    await does(id, '032', brand);
    await does(id, '032', castrate);
    await does(id, '032', dehorn);
    await book.skip(id, idOf('31'), const [dehorn], reason: 'Later');
    await book.finishSession(id, reason: 'Rain');
    final next = await start();
    expect(jobsOf(next, '032'), isEmpty);
    expect(jobsOf(next, '31'), ['brand', 'dehorn']);
    // The first session still says what it said.
    expect(jobsOf(id, '032'), ['brand', 'castrate', 'dehorn']);
    await does(next, '31', dehorn);
    expect(session(id).skip(idOf('31'), dehorn)!.reason, 'Later');

    await expectLater(does(next, '032', dehorn), throwsA(FarmProblem.alreadyDone));
  });

  test('a session that was thrown away branded nobody', () async {
    final id = await start();
    await does(id, '204', castrate);
    await does(id, '204', brand);
    await book.discardSession(id, reason: 'Only trying it out');
    expect(kind('204'), 'bull');
    expect(jobsOf(await start(), '204'), ['brand', 'castrate', 'dehorn']);
  });

  test('two fast taps save it once', () async {
    final id = await start();
    final taps = [
      for (var i = 0; i < 2; i++)
        does(id, '204', castrate).then<Object?>((_) => null, onError: (Object e) => e),
    ];
    expect(await Future.wait(taps), [null, FarmProblem.alreadyDone]);
    expect(book.farm.results(idOf('204'), castrate), hasLength(1));
  });

  test('the history says it in plain words', () async {
    final id = await start(mark: Mark.typed('KB3', tattoo: true));
    await does(id, '204', brand);
    await does(id, '204', castrate);
    await does(id, '204', dehorn);
    await book.takeBack(id, idOf('204'), dehorn, reason: 'Wrong animal');
    final told = historyOf(book.farm, idOf('204'), book.today).map((one) => one.title).toList();
    expect(told, containsAllInOrder(['Tattooed', 'Castrated', 'Not dehorned after all']));
  });

  test('the files say who was branded, and leave out what is not asked', () async {
    final id = await start();
    await does(id, '31', brand);
    final report = SessionReport.of(book.farm, id);
    final row = report.rows.singleWhere((row) => row.tag == '31');
    expect([for (final one in row.results) one.outcome], [Outcome.done, Outcome.notAsked, Outcome.left]);
    expect(row.results.first.value, {'mark': 'KB3'});
  });

  for (final annaFirst in [true, false]) {
    test('two phones that brand the same calf keep both, ${annaFirst ? 'Anna' : 'Ben'} first', () async {
      final service = <Received>[];
      Future<void> connect(FarmBook one) async {
        for (final record in one.unsent) {
          service.add(Received(service.length + 1, record));
        }
        await one.receive([...service]);
      }

      await connect(book);
      final ben = await openBook(MemoryStore(), device: 'phone-b', person: 'ben');
      await connect(ben);
      await ben.joinFarm(personName: 'Ben', profile: Profile.foreman);
      await connect(ben);
      await connect(book);
      final here = await start();
      final there = await ben.startSession(groups: [calves], jobs: const [brand], mark: kb3);
      await does(here, '31', brand);
      await ben.record(there, idOf('31'), brand, kb3.toData());
      for (final one in annaFirst ? [book, ben, book] : [ben, book, ben]) {
        await connect(one);
      }
      for (final farm in [book.farm, ben.farm]) {
        for (final id in [here, there]) {
          expect(farm.session(id)!.result(idOf('31'), brand), isNotNull);
        }
        expect(farm.results(idOf('31'), brand), hasLength(2));
      }
      expect(book.sessionToRecordIn(here).open, isTrue);
    });
  }
}
