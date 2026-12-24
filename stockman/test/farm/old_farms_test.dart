import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/breed.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/jobs/vaccinate.dart';
import 'package:stockman/farm/jobs/weigh.dart';
import 'package:stockman/farm/medicine.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/farm/record.dart';
import 'package:stockman/farm/sessions.dart';
import 'package:stockman/storage/farm_files.dart';

import '../stand_ins.dart';

/// Farms as older versions of the app saved them. Every version that someone got has one file in
/// `test/old_farms/`, with each kind of record that it could write. Such a file is never changed again.
///
/// Until version 1 is given to someone, its file may be made anew:
/// `STOCKMAN_OLD_FARM=v1 flutter test test/farm/old_farms_test.dart`
void main() {
  const weigh = Weigh(), vaccinate = Vaccinate();
  final folder = Directory('test/old_farms');
  final making = Platform.environment['STOCKMAN_OLD_FARM'];

  if (making != null) {
    test('make $making', () async {
      final store = MemoryStore();
      await _everythingOnce(store);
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
    expect((Vaccinate.bottleOf(dose).batch, dose[Vaccinate.given]), ('8', 2500));
    expect(tagged('17').noSlaughterUntil, const Day('2027-01-25'));
    expect(farm.records.map((record) => record.kind).toSet(), _kinds);
  });

  test('every kind of record of this version is in the newest file', () async {
    final store = MemoryStore();
    await _everythingOnce(store);
    expect(store.own.map((record) => record.kind).toSet(), _kinds);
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
  await book.record(session, idOf('0017'), vaccinate, Vaccinate.dataOf(bottle));
  await book.takeBack(session, idOf('0017'), vaccinate, reason: 'Wrong animal');
  await book.skip(session, idOf('17'), const [weigh], reason: 'Animal absent');
  await book.saveProduct(id: product, name: 'Sample', label: byWeight);
  final next = Bottle(product: product, name: 'Sample', batch: '8', expires: '2028-01', label: byWeight);
  await book.changeBottle(session, vaccinate, next);
  await book.record(session, idOf('17'), vaccinate, Vaccinate.dataOf(next, given: 2500));
  await book.finishSession(session, reason: 'Needs review');

  await book.moveGroup(one, camp: await book.addCamp('River'), stay: [idOf('18')], stayInNew: '3');
  await book.changeTag(idOf('18'), tag: '181', colour: 'blue');
  await book.changeTag(idOf('0017'), tag: '0018', colour: 'orange', reason: 'Lost');
}
