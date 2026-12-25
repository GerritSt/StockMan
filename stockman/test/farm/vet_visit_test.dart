import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/medicine.dart';
import 'package:stockman/farm/news.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/farm/problems.dart';
import 'package:stockman/farm/record.dart';
import 'package:stockman/farm/record_store.dart';
import 'package:stockman/farm/treatment.dart';
import 'package:stockman/farm/undo.dart';
import 'package:stockman/farm/vet_visit.dart';
import 'package:stockman/farm/work_done.dart';
import 'package:stockman/screens/herd/animal_history.dart';
import 'package:stockman/screens/words/news_words.dart';

import '../stand_ins.dart';

void main() {
  late MemoryStore store;
  late FarmBook book;
  setUp(() async => book = await smallFarm(store = MemoryStore()));

  const today = Day('2027-01-04');
  final photo = Uint8List.fromList([1, 2, 3]);
  Animal animal(String tag) => book.farm.cattle.singleWhere((one) => one.tag == tag);
  String? until(String tag) => animal(tag).noSlaughterUntil?.text;

  Future<Record> visit({
    String vet = 'Dr Sample',
    List<String> tags = const ['0017', '18'],
    String medicine = 'Sample LA',
    int noSlaughter = 28,
    VetReport report = VetReport.later,
    Uint8List? photo,
    Day? on,
  }) => book.saveVisit(
    vet: vet,
    done: {VetWork.advice, VetWork.blood},
    cattle: [for (final tag in tags) animal(tag).id],
    said: 'Rest for a week',
    medicine: medicine,
    noSlaughter: noSlaughter,
    report: report,
    photo: photo,
    on: on,
  );

  test('a visit is there after the app was closed, with everything that was typed', () async {
    await visit();
    book = await openBook(store);
    final one = book.farm.vetVisits.single;
    expect((one.vet, one.cattle, one.said, one.medicine), ('Dr Sample', 2, 'Rest for a week', 'Sample LA'));
    expect(one.done, [VetWork.blood, VetWork.advice]);
    expect(one.report, VetReport.later);
    expect(book.farm.vets, ['Dr Sample']);
    expect(book.farm.workDone.first.record.id, one.id);
  });

  test(
    'medicine of the vet keeps only these cattle from slaughter, and never makes a date earlier',
    () async {
      await book.treat(
        animal('18').id,
        problem: 'Lame',
        medicine: 'Sample Strong',
        given: 1000,
        noSlaughter: 60,
      );
      await visit();
      expect((until('0017'), until('18'), until('17')), ('2027-02-01', '2027-03-05', null));
      // The medicine can be picked the next time.
      expect([for (final one in book.farm.productsTo(Use.treat)) one.name], contains('Sample LA'));
    },
  );

  test('a visit that is written down later counts from its own day', () async {
    await visit(on: const Day('2026-12-30'));
    expect(until('0017'), '2027-01-27');
    expect(book.farm.vetVisits.single.on.text, '2026-12-30');
  });

  test('a visit for advice has no cattle and no medicine', () async {
    await visit(tags: const [], report: VetReport.none);
    final one = book.farm.vetVisits.single;
    expect((one.cattle, one.medicine, one.noSlaughter), (0, '', 0));
  });

  test('undo takes the visit back with its slaughter date, and it stays in the history', () async {
    final record = await visit();
    await book.undo(record);
    expect(book.farm.vetVisits, isEmpty);
    expect(until('0017'), isNull);
    expect(book.farm.workDone.where((one) => one.record.kind == 'vet-visited'), isEmpty);
    final told = historyOf(book.farm, animal('0017').id, today).last;
    expect((told.title, told.undone, told.visit), ('Vet\'s visit', 'Undone', null));
  });

  test('the report comes later, once', () async {
    final record = await visit();
    await book.addReport(record.id, photo);
    book = await openBook(store);
    expect(book.farm.vetVisits.single.report, VetReport.photo);
    expect(book.farm.vetVisits.single.photo, photo);
    await expectLater(book.addReport(record.id, photo), throwsA(FarmProblem.alreadyDone));

    final other = await visit(vet: 'Dr Other', tags: const ['17']);
    await book.addReport(other.id, null);
    expect(book.farm.vetVisit(other.id)!.report, VetReport.none);
    expect(book.farm.vets, ['Dr Other', 'Dr Sample']);
  });

  test(
    'nothing is saved without a vet, without work, with a lost photo or with one that is too large',
    () async {
      final before = store.own.length;
      await expectLater(visit(vet: ' '), throwsA(FarmProblem.empty));
      await expectLater(visit(report: VetReport.photo), throwsA(FarmProblem.empty));
      await expectLater(
        visit(report: VetReport.photo, photo: Uint8List(800 * 1000)),
        throwsA(FarmProblem.photoTooLarge),
      );
      await expectLater(
        book.saveVisit(vet: 'Dr Sample', done: const {}, report: VetReport.none),
        throwsA(FarmProblem.empty),
      );
      expect(store.own, hasLength(before));
    },
  );

  test('the history of the animal tells it, and the others read it in the news', () async {
    final record = await visit();
    final told = historyOf(book.farm, animal('0017').id, today).last;
    expect(told.title, 'Vet\'s visit');
    expect(told.visit, record.id);
    expect(told.lines.take(4), [
      'Dr Sample, blood test, advice',
      'Rest for a week',
      'Sample LA given',
      'No slaughter up to and including 1 Feb',
    ]);
    expect(doneWords(book.farm, Done(record), today: today), (
      'Vet\'s visit, Dr Sample',
      'Blood test, advice, 2 cattle',
    ));
    final report = await book.addReport(record.id, photo);
    expect(doneWords(book.farm, Done(report), today: today).$1, 'Report from Dr Sample added');
  });

  test('two phones without signal that both answer keep the photo', () async {
    final record = await visit(), service = <Received>[];
    Future<void> connect(FarmBook book) async {
      for (final record in book.unsent) {
        service.add(Received(service.length + 1, record));
      }
      await book.receive([...service]);
    }

    await connect(book);
    final other = await openBook(MemoryStore(), device: 'phone-ben', person: 'ben');
    await connect(other);
    // A worker may write down a visit, the same as a treatment.
    await other.joinFarm(personName: 'Ben', profile: Profile.worker);
    await connect(other);
    await connect(book);
    await book.addReport(record.id, photo);
    await other.addReport(record.id, null);
    for (final one in [other, book, other]) {
      await connect(one);
    }
    for (final one in [book, other]) {
      expect(one.farm.vetVisits.single.photo, photo, reason: 'the photo is not lost');
    }
  });
}
