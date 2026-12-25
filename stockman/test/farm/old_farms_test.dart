import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/attention.dart';
import 'package:stockman/farm/breed.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/details.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/in_and_out.dart';
import 'package:stockman/farm/jobs/brand.dart';
import 'package:stockman/farm/jobs/castrate.dart';
import 'package:stockman/farm/jobs/condition.dart';
import 'package:stockman/farm/jobs/dehorn.dart';
import 'package:stockman/farm/jobs/deworm.dart';
import 'package:stockman/farm/jobs/dose.dart';
import 'package:stockman/farm/jobs/ear_tag.dart';
import 'package:stockman/farm/jobs/inspect.dart';
import 'package:stockman/farm/jobs/job.dart' hide Asks;
import 'package:stockman/farm/jobs/once.dart';
import 'package:stockman/farm/jobs/pregnancy.dart';
import 'package:stockman/farm/jobs/vaccinate.dart';
import 'package:stockman/farm/jobs/weigh.dart';
import 'package:stockman/farm/list/list_animal.dart';
import 'package:stockman/farm/list/list_check.dart';
import 'package:stockman/farm/list/load_list.dart';
import 'package:stockman/farm/list/loads.dart';
import 'package:stockman/farm/list/old_weights.dart';
import 'package:stockman/farm/medicine.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/farm/photo_file.dart';
import 'package:stockman/farm/photos.dart';
import 'package:stockman/farm/record.dart';
import 'package:stockman/farm/records_out.dart';
import 'package:stockman/farm/sessions.dart';
import 'package:stockman/farm/treatment.dart';
import 'package:stockman/farm/undo.dart';
import 'package:stockman/farm/vet_visit.dart';
import 'package:stockman/farm/weaning.dart';
import 'package:stockman/farm/whole_group.dart';
import 'package:stockman/storage/farm_files.dart';

import '../stand_ins.dart';
import 'list/lists.dart';

/// Farms as older versions of the app saved them. Every version that someone got has one file in
/// `test/old_farms/`, with each kind of record that it could write. Such a file is never changed again.
///
/// Until version 5 is given to someone, its file may be made anew:
/// `STOCKMAN_OLD_FARM=v5 flutter test test/farm/old_farms_test.dart`
void main() {
  const weigh = Weigh(), vaccinate = Vaccinate();
  final folder = Directory('test/old_farms');
  final making = Platform.environment['STOCKMAN_OLD_FARM'];

  if (making != null) {
    test('make $making', () async {
      final store = MemoryStore();
      await const {
        'v1': _everythingOnce,
        'v2': _otherJobsOnce,
        'v3': _putRightOnce,
        'v4': _oldWeightsOnce,
        'v5': _photosOnce,
      }[making]!(store);
      final lines = [for (final record in store.own) '${jsonEncode(record.toLine())}\n'];
      File('${folder.path}/$making.jsonl').writeAsStringSync(lines.join());
    });
  }

  Future<FarmBook> open(File file) async {
    final phone = Directory.systemTemp.createTempSync('stockman');
    addTearDown(() => phone.deleteSync(recursive: true));
    file.copySync('${phone.path}/records.jsonl');
    return openBook(FarmFile(phone));
  }

  final files = folder.listSync().whereType<File>().where((file) => file.path.endsWith('.jsonl'));
  for (final file in files) {
    test('${file.uri.pathSegments.last} opens, stays as it was, and can be added to', () async {
      final book = await open(file), farm = book.farm;
      expect(
        [for (final record in farm.records) record.toLine()],
        [for (final line in file.readAsLinesSync()) jsonDecode(line)],
      );
      expect(farm.cattle, isNotEmpty);
      for (final session in farm.sessions) {
        for (final animal in session.animals) {
          for (final job in session.jobs) {
            session.result(animal, job)?.data;
          }
        }
      }
      await book.addCamp('A new camp');
      expect(book.farm.records, hasLength(farm.records.length));
    });
  }

  test('version 1 says what it said when it was made', () async {
    final farm = (await open(File('${folder.path}/v1.jsonl'))).farm;
    Animal tagged(String tag) => farm.cattle.singleWhere((animal) => animal.tag == tag);

    expect([for (final animal in farm.cattle) animal.tag], ['17', '0018', '30', '181', '204', '0451']);
    expect(
      [for (final group in farm.groups) (group.name, farm.campName(group.camp), group.cattle.length)],
      [('1', 'River', 3), ('3', 'High Hill', 1), ('Bulls', 'Valley', 1)],
    );
    expect(
      (farm.farmName, farm.personName('anna'), farm.profileOf('ben')),
      ('Play farm', 'Anne', Profile.foreman),
    );
    expect(farm.tagColours.last, 'orange');
    expect(tagged('30').breed!.name, 'Bonsmara × Angus');

    final weight = farm.lastWeight(tagged('0018').id)!;
    expect((weight.data[Weigh.grams], weight.earlier.single.data[Weigh.grams]), (348500, 438500));
    expect(farm.campName(farm.placeThen(weight.latest, tagged('0018').id).camp), 'High Hill');
    final session = farm.sessions.single;
    expect(session.result(tagged('0018').id, vaccinate), isNull, reason: 'it was taken back');
    expect(session.skip(tagged('17').id, weigh)!.reason, 'Animal absent');
    final dose = session.result(tagged('17').id, vaccinate)!.data;
    expect((Dose.bottleOf(dose).batch, dose[Dose.given]), ('8', 2500));
    expect(tagged('17').noSlaughterUntil, const Day('2027-01-25'));
    expect(farm.records.map((record) => record.kind).toSet(), _kinds);
  });

  test('version 2 says what it said when it was made', () async {
    final farm = (await open(File('${folder.path}/v2.jsonl'))).farm;
    Animal tagged(String tag) => [...farm.cattle, ...farm.gone].singleWhere((animal) => animal.tag == tag);
    const today = Day('2027-01-04');

    expect([for (final animal in farm.gone) animal.tag], ['18']);
    expect(
      [for (final one in farm.attention(const Day('2027-01-07'))) (one.waits, one.words, one.on?.text)],
      [
        (Waits.check, 'Lame', '2027-01-07'),
        (Waits.missing, '12/1/2027', '2027-01-04'),
        (Waits.reminder, 'Phone the vet', '2027-01-05'),
        (Waits.wrongCount, '', '2027-01-04'),
      ],
    );
    expect(
      farm.attentionOf(tagged('17').id).where((one) => one.waits == Waits.reminder).single.time,
      '14:30',
    );
    final calf = tagged('C-1');
    expect((calf.sex, calf.mother, calf.father), ('female', tagged('0017').id, tagged('204').id));
    expect(tagged('0017').noSlaughterUntil, today.plus(28), reason: 'the dewormer, not the treatment or dip');
    final session = farm.sessions.single;
    Object? result(Job job) => session.result(tagged('0017').id, job)?.data;
    expect(result(const CheckEarTag()), {'state': 'damaged'});
    expect(result(const Condition()), {'score': 2});
    expect(result(const Pregnancy()), {'state': 'pregnant', 'due': '2027-06'});
    expect(result(const Inspect()), {'state': 'check-again', 'part': 'hoof', 'note': 'Limps'});
    expect(session.skip(tagged('18').id, const Condition())!.reason, 'Died');
    expect(farm.records.map((record) => record.kind).toSet(), containsAll(_newInVersion2));
  });

  test('version 3 says what it said when it was made', () async {
    final farm = (await open(File('${folder.path}/v3.jsonl'))).farm;
    Animal tagged(String tag) => farm.cattle.singleWhere((animal) => animal.tag == tag);
    final cow = tagged('0017'), heifer = tagged('17');

    expect(
      [for (final detail in Detail.values) farm.detail(cow.id, detail)],
      ['heifer', Breed.pure('Angus').toData(), '2021-09', tagged('18').id, tagged('204').id, 'white'],
    );
    expect((cow.noSlaughterUntil, heifer.noSlaughterUntil), (null, const Day('2027-01-18')));
    final moved = farm.records.singleWhere((record) => farm.movedFrom(record) != null);
    expect((moved.about.first, farm.movedFrom(moved)!.animal), (heifer.id, cow.id));
    expect(farm.latest(farm.movedFrom(moved)!.first).reason, wrongAnimal);
    expect(tagged('18').noSlaughterUntil, const Day('2027-01-11'), reason: 'taken back, and put back');
    expect(farm.vetVisits.single.cattle, 1);
    final bull = tagged('204'), session = farm.sessions.single;
    expect(
      (bull.kind, farm.lastMark!.text, '${session.result(bull.id, const Brand())!.data}'),
      ('steer', 'KB3', '{mark: KB3}'),
    );
    expect(session.left(const Castrate()), 0);
    final weaned = tagged('062');
    expect((weaned.kind, farm.lastWeight(weaned.id)!.data[Weigh.grams]), ('heifer', 214500));
    expect(farm.records.map((record) => record.kind).toSet(), containsAll(_newInVersion3));
  });

  test('version 4 says what it said when it was made', () async {
    final farm = (await open(File('${folder.path}/v4.jsonl'))).farm;
    List<String> weights(String tag) => [
      for (final one in farm.weightsOut(farm.cattle.singleWhere((animal) => animal.tag == tag).id))
        '${one.record.on.text} ${one.grams}',
    ];
    expect(weights('70'), ['2026-06-20 431500', '2026-03-14 402000', '2025-11-12 380000']);
    expect(weights('71'), ['2026-03-14 330000'], reason: 'one was found wrong');
    final load = farm.loads.single;
    expect((load.file, load.weights, load.cattle.length), ('beeste.xlsx', 4, 2));
    expect([for (final one in load.check.unanswered) one.key], ['odd:Koeie:3:gewig 2026 06 20']);
    expect(farm.records.map((record) => record.kind).toSet(), containsAll(_newInVersion4));
  });

  test('version 5 says what it said when it was made', () async {
    final farm = (await open(File('${folder.path}/v5.jsonl'))).farm;
    final cow = farm.cattle.singleWhere((animal) => animal.tag == '0017').id;
    final photo = withoutPlace(_photo);
    expect(farm.photosOf(cow).single.bytes, photo);
    expect(farm.facePhoto('anna')!.bytes, photo);
    expect(farm.farmPhoto, isNull);
    expect(farm.records.map((record) => record.kind).toSet(), containsAll(_newInVersion5));
  });

  test('every kind of record of this version is in the newest files', () async {
    final store = MemoryStore();
    await _everythingOnce(store);
    expect(store.own.map((record) => record.kind).toSet(), _kinds);
    final other = MemoryStore();
    await _otherJobsOnce(other);
    expect(other.own.map((record) => record.kind).toSet(), containsAll(_newInVersion2));
    final third = MemoryStore();
    await _putRightOnce(third);
    expect(third.own.map((record) => record.kind).toSet(), containsAll(_newInVersion3));
    final latest = MemoryStore();
    await _oldWeightsOnce(latest);
    expect(latest.own.map((record) => record.kind).toSet(), containsAll(_newInVersion4));
    final photos = MemoryStore();
    await _photosOnce(photos);
    expect(photos.own.map((record) => record.kind).toSet(), containsAll(_newInVersion5));
  });
}

/// The kinds of record in version 1. A new kind goes in the file of the version that brings it.
const _kinds = {
  'farm-started', 'farm-renamed', 'person-joined', 'person-renamed', 'photo-changed', 'profile-changed', //
  'person-removed', 'camp-added', 'camp-renamed', 'camp-removed', 'group-added', 'group-renamed', //
  'group-moved', 'group-removed', 'cattle-added', 'cattle-sorted', 'breed-added', 'tag-changed', //
  'tag-colour-added', 'product-added', 'product-changed', 'product-removed', 'session-started', //
  'session-animal-added', 'bottle-changed', 'weigh', 'vaccinate', 'skipped', 'session-finished', //
  'session-discarded',
};

/// Version 2 brought the other common jobs.
const _newInVersion2 = {
  'ear-tag', 'condition', 'pregnancy', 'inspect', 'deworm', 'session-jobs-added', 'treated', //
  'check-answered', 'missing', 'found', 'reminder-set', 'attention-done', 'died', 'returned', 'sold', //
  'bought', 'born', 'dipped', 'counted',
};

/// Version 3 brought the vet's visit, what puts an animal and its history right, and the jobs that are done once.
const _newInVersion3 = {
  'vet-visited',
  'vet-report-added',
  'details-fixed',
  'products-kept',
  'mark-changed',
  'brand',
  'castrate',
  'weaned', //
  'dehorn',
};

/// Version 4 brought the old weights of a farmer's list.
const _newInVersion4 = {'weights-loaded', 'old-weights', 'old-weight-wrong'};

/// Version 5 brought photos of cattle, the farm and people.
const _newInVersion5 = {photoAdded, photoRemoved};

final _photo = File('test/farm/photos/screen.png').readAsBytesSync();

Future<void> _photosOnce(MemoryStore store) async {
  final book = await smallFarm(store);
  final cow = book.farm.cattle.singleWhere((animal) => animal.tag == '0017').id;
  await book.addPhoto(cow, _photo);
  await book.takeBackLater(await book.addPhoto(cow, _photo), reason: 'Photo removed');
  await book.addPhoto(book.me.person, _photo);
  await book.addPhoto(book.me.farm, _photo);
  await book.removePhotos(book.me.farm);
}

/// A small farm with old weights: loaded with their cattle, answered later, left out and found wrong.
Future<void> _oldWeightsOnce(MemoryStore store) async {
  final book = await smallFarm(store);
  const list = '''
    Oormerk | Geslag | Ras | Gewig 12/11/2025 | Gewig Mrt 2026 | Gewig 2026-06-20 | Speengewig
    70 | Koei | Angus | 380 | 402 | 431,5 | 190
    71 | Koei | Angus | 350 | 330 | 3300 | 185''';
  final table = tableOf(list), plan = planOf(table);
  final load = await book.loadList(
    readAnimals(table, plan, today: book.today),
    file: 'beeste.xlsx',
    plan: plan,
    answers: {'day:speengewig': Says.leaveOut},
  );
  ListQuestion ask(Asks about) =>
      book.farm.loads.single.check.unanswered.singleWhere((one) => one.about == about);
  await book.answerList(load, ask(Asks.day), '2026-03-14');
  final cow = book.farm.cattle.singleWhere((animal) => animal.tag == '71').id;
  final wrong = book.farm.weightsOut(cow).last.record;
  await book.takeBackOldWeight(wrong, cow, reason: 'Filled in wrong');
}

/// A small farm where everything was put right at least once.
Future<void> _putRightOnce(MemoryStore store) async {
  final book = await smallFarm(store);
  String idOf(String tag) => book.farm.cattle.singleWhere((animal) => animal.tag == tag).id;
  final cow = idOf('0017'), other = idOf('18');
  await book.fixDetail(cow, Detail.kind, 'heifer');
  await book.fixDetail(cow, Detail.breed, Breed.pure('Angus').toData());
  await book.fixDetail(cow, Detail.born, '2021-09');
  await book.fixDetail(cow, Detail.mother, other);
  await book.fixDetail(cow, Detail.father, idOf('204'));
  await book.fixDetail(cow, Detail.colour, 'white');

  final wrong = await book.treat(cow, problem: 'Lame', medicine: 'Sample LA', given: 9000, noSlaughter: 14);
  await book.moveTreatment(wrong, to: idOf('17'));
  final right = await book.treat(other, problem: 'Eye', medicine: 'Drops', given: 1000, noSlaughter: 7);
  await book.takeBackLater(right, reason: 'Did not happen');
  await book.putBack(right);

  final visit = await book.saveVisit(
    vet: 'Dr Sample',
    done: {VetWork.advice},
    cattle: [cow],
    report: VetReport.later,
  );
  await book.addReport(visit.id, null);

  final session = await book.startSession(
    groups: [book.farm.groups.last.id],
    jobs: const [Brand(), Castrate(), Dehorn()],
    mark: Mark.typed('KB8', tattoo: true),
  );
  await book.changeMark(session, Mark.typed('KB3', tattoo: false)!);
  final bull = idOf('204');
  await book.record(session, bull, const Brand(), book.farm.session(session)!.mark!.toData());
  await book.record(session, bull, const Castrate(), OnceJob.done);
  await book.record(session, bull, const Dehorn(), OnceJob.done);

  final herd = book.farm.groups.first.id, weaners = await book.addGroup('Weaners');
  await book.addCattle([NewAnimal(tag: '61', colour: 'blue', kind: 'cow', group: herd)]);
  await book.recordBirth(idOf('61'), const [NewCalf(sex: NewCalf.female, tag: '062')]);
  await book.wean([WeanedCalf(idOf('062'), grams: 214500)], from: herd, to: weaners);
}

/// A small farm where every action of the other jobs was done at least once.
Future<void> _otherJobsOnce(MemoryStore store) async {
  final book = await smallFarm(store);
  String idOf(String tag) => book.farm.cattle.singleWhere((animal) => animal.tag == tag).id;
  final [one, two] = [for (final group in book.farm.groups) group.id];
  final cow = idOf('0017'), heifer = idOf('17');

  const label = Label(job: 'deworm', dose: 1000, perKg: 50, noSlaughter: 28);
  final product = await book.saveProduct(name: 'Sample Wormer', label: label);
  final wormer = Bottle(
    product: product,
    name: 'Sample Wormer',
    batch: '007',
    expires: '2027-06',
    label: label,
  );
  final session = await book.startSession(groups: [one], jobs: const [CheckEarTag(), Condition()]);
  await book.addJobs(session, const [Pregnancy(), Inspect(), Deworm()], bottles: {'deworm': wormer});
  await book.recordAll(session, cow, {
    const CheckEarTag(): {CheckEarTag.state: CheckEarTag.damaged},
    const Condition(): {Condition.score: 2},
    const Pregnancy(): {Pregnancy.state: Pregnancy.pregnant, Pregnancy.due: '2027-06'},
    const Inspect(): {Inspect.state: Inspect.checkAgain, Inspect.part: 'hoof', Inspect.note: 'Limps'},
    const Deworm(): Dose.dataOf(wormer, given: 9000),
  });
  await book.recordDeath(idOf('18'), cause: 'predator', note: 'Near the river');
  await book.finishSession(session, reason: 'Animal absent');

  await book.treat(cow, problem: 'Lame', medicine: 'Sample LA', given: 9000, noSlaughter: 14, checkAfter: 1);
  await book.answerCheck(cow, now: 'same', checkAfter: 3);
  await book.recordBirth(
    cow,
    const [
      NewCalf(sex: NewCalf.female, tag: 'C-1', colour: 'green', grams: 34000),
      NewCalf(sex: NewCalf.male, bornDead: true),
    ],
    father: idOf('204'),
    note: 'Helped',
  );

  await book.remind(heifer, 'Look at the hoof', on: book.today);
  await book.attentionDone(heifer, Waits.reminder);
  await book.remind(heifer, 'Phone the vet', on: book.today.plus(1), time: '14:30');
  await book.markMissing([heifer]);
  await book.markFound(heifer);
  await book.markMissing([heifer], caseNumber: '12/1/2027');

  const bought = NewAnimal(tag: '901', colour: 'blue', kind: 'heifer');
  final [animal] = (await book.buyCattle([bought], from: 'A neighbour', cents: 1450000)).about;
  await book.sellCattle([animal], to: 'auction', buyer: 'An auction', cents: 1500000);
  await book.returnToHerd(animal);
  await book.dip([one, two], medicine: 'Sample Dip', noSlaughter: 7, notDipped: [idOf('C-1')]);
  await book.undo(await book.countGroup(one, 9));
  await book.countGroup(two, 3);
}

/// A small farm where every action was done at least once.
Future<void> _everythingOnce(MemoryStore store) async {
  const weigh = Weigh(), vaccinate = Vaccinate();
  var book = await smallFarm(store);
  String idOf(String tag) => book.farm.cattle.singleWhere((animal) => animal.tag == tag).id;
  final [one, two] = [for (final group in book.farm.groups) group.id];
  final [hill, _] = book.farm.camps;

  for (final (person, name) in [('ben', 'Ben'), ('cara', 'Cara')]) {
    final other = await openBook(store, device: 'phone-$person', person: person);
    await other.joinFarm(personName: name, profile: Profile.worker);
  }
  book = await openBook(store);
  await book.changeProfile('ben', Profile.foreman);
  await book.removePerson('cara');
  await book.renameFarm('Play farm');
  await book.renameMe('Anne');
  await book.changeMyPhoto('me.jpg');

  await book.renameCamp(hill, 'High Hill');
  await book.renameGroup(two, 'Bulls');
  await book.removeCamp(await book.addCamp('Dam'));
  await book.removeGroup(await book.addGroup('9'));
  await book.addTagColour('orange');
  await book.undoAdding(
    (await book.addCattle([const NewAnimal(tag: '31', colour: 'blue', kind: 'cow')])).single,
  );
  final [animal] = await book.addCattle([
    const NewAnimal(tag: '30', colour: 'orange', kind: 'calf', born: Day('2026-10-01')),
  ]);
  await book.addBreed(animal, Breed.notSure);
  await book.addBreed(animal, Breed.eighths({'Bonsmara': 5, 'Angus': 3}));
  await book.sortInto(one, [animal]);

  const label = Label(job: 'vaccinate', dose: 2000, youngest: 3, noSlaughter: 21);
  const byWeight = Label(job: 'vaccinate', dose: 1000, perKg: 125, noSlaughter: 21);
  final product = await book.saveProduct(name: 'Sample', label: label);
  await book.removeProduct(await book.saveProduct(name: 'Old', label: label));
  final bottle = Bottle(product: product, name: 'Sample', batch: '007', expires: '2027-06', label: label);
  await book.discardSession(
    await book.startSession(groups: [two], jobs: const [weigh]),
    reason: 'Mistake',
  );
  final session = await book.startSession(
    groups: [one],
    jobs: const [weigh, vaccinate],
    bottles: {'vaccinate': bottle},
  );
  await book.addToSession(session, idOf('204'));
  await book.addCattleInSession(session, const NewAnimal(tag: '0451', colour: 'blue', kind: 'cow'));
  await book.record(session, idOf('0017'), weigh, {Weigh.grams: 438500});
  await book.correct(session, idOf('0017'), weigh, {Weigh.grams: 348500}, reason: 'Misread');
  await book.record(session, idOf('0017'), vaccinate, Dose.dataOf(bottle));
  await book.takeBack(session, idOf('0017'), vaccinate, reason: 'Wrong animal');
  await book.skip(session, idOf('17'), const [weigh], reason: 'Animal absent');
  await book.saveProduct(id: product, name: 'Sample', label: byWeight);
  final next = Bottle(product: product, name: 'Sample', batch: '8', expires: '2028-01', label: byWeight);
  await book.changeBottle(session, vaccinate, next);
  await book.record(session, idOf('17'), vaccinate, Dose.dataOf(next, given: 2500));
  await book.finishSession(session, reason: 'Needs review');

  await book.moveGroup(one, camp: await book.addCamp('River'), stay: [idOf('18')], stayInNew: '3');
  await book.changeTag(idOf('18'), tag: '181', colour: 'blue');
  await book.changeTag(idOf('0017'), tag: '0018', colour: 'orange', reason: 'Lost');
}
