import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/attention.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/in_and_out.dart';
import 'package:stockman/farm/list/list_check.dart';
import 'package:stockman/farm/list/load_list.dart';
import 'package:stockman/farm/list/loads.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/farm/problems.dart';
import 'package:stockman/farm/questions.dart';
import 'package:stockman/farm/record.dart';
import 'package:stockman/farm/record_store.dart';
import 'package:stockman/farm/treatment.dart';
import 'package:stockman/farm/undo.dart';
import 'package:stockman/farm/vet_visit.dart';

import '../stand_ins.dart';
import 'list/lists.dart';

/// Lists and visits of the vet between the other jobs, on two phones without signal and in any order.
void main() {
  final table = tableOf('''
    Oormerk | Ras | Geslag
    17 | Angus | Koei
    300 | Angus | Koei
    301 | Nguni | Vers
    301 | Nguni | Koei
     | Angus | Kalf
    ~302 | Angus | Koei
    303 | Angus | Koei''');
  final plan = planOf(table);
  final rows = rowsOf('''
    Oormerk | Ras | Geslag
    17 | Angus | Koei
    300 | Angus | Koei
    301 | Nguni | Vers
    301 | Nguni | Koei
     | Angus | Kalf
    ~302 | Angus | Koei
    303 | Angus | Koei''');

  test('a sold animal in a list stays out, and its load can\'t be taken back any more', () async {
    final book = await smallFarm(MemoryStore());
    final sold = book.farm.cattle.firstWhere((one) => one.tag == '17').id;
    await book.sellCattle([sold], to: 'farmer', buyer: 'A neighbour');
    final check = ListCheck(book.farm, rows);
    expect([for (final row in check.leftHerd) row.tag], ['17']);
    final load = await book.loadList(rows, file: 'a.csv', plan: plan);
    await book.sellCattle(
      [book.farm.cattle.firstWhere((one) => one.tag == '300').id],
      to: 'farmer',
      buyer: 'A neighbour',
    );
    expect(book.farm.loads.single.canTakeBack, isFalse);
    await expectLater(book.takeBackLoad(load), throwsA(FarmProblem.inUse));
  });

  test('120 farms on two phones, with lists, visits, sales and undo in any order, end the same', () async {
    for (var farm = 0; farm < 120; farm++) {
      final random = Random(farm), service = <Received>[], done = [<Record>[], <Record>[]];
      Future<void> connect(FarmBook book) async {
        for (final record in book.unsent) {
          service.add(Received(service.length + 1, record));
        }
        await book.receive([...service]);
      }

      final stores = [MemoryStore(), MemoryStore()];
      final books = [await smallFarm(stores[0])];
      await connect(books[0]);
      books.add(await openBook(stores[1], device: 'phone-b', person: 'ben'));
      await connect(books[1]);
      await books[1].joinFarm(personName: 'Ben', profile: Profile.foreman);
      await connect(books[1]);
      await connect(books[0]);

      T one<T>(List<T> of) => of[random.nextInt(of.length)];
      for (var step = 0; step < 40; step++) {
        final phone = random.nextInt(2), book = books[phone], herd = book.farm.cattle;
        final animal = herd.isEmpty ? null : one(herd).id;
        try {
          switch (random.nextInt(10)) {
            case 0:
              await book.loadList(rows, file: 'a.csv', plan: plan);
            case 1 when book.farm.loads.isNotEmpty:
              final load = one(book.farm.loads), open = load.check.unanswered.toList();
              if (open.isEmpty) break;
              final question = one(open);
              await book.answerList(load.id, question, one([Says.load, Says.leaveOut, Says.bothAreRight]));
            case 2 when book.farm.loads.isNotEmpty:
              await book.takeBackLoad(one(book.farm.loads).id);
            case 3 when animal != null:
              done[phone].add(
                await book.saveVisit(
                  vet: one(['Dr Sample', 'Dr Other']),
                  done: {one(VetWork.values)},
                  cattle: [animal],
                  medicine: one(['', 'Sample LA']),
                  noSlaughter: 14,
                  report: one([VetReport.later, VetReport.none]),
                ),
              );
            case 4:
              final open = book.farm.vetVisits.where((one) => one.report == VetReport.later).toList();
              if (open.isNotEmpty) await book.addReport(one(open).id, null);
            case 5 when animal != null:
              done[phone].add(await book.sellCattle([animal], to: 'farmer', buyer: 'A neighbour'));
            case 6 when animal != null:
              done[phone].add(await book.treat(animal, problem: 'Lame', checkAfter: 3));
            case 7 when done[phone].isNotEmpty:
              await book.undo(done[phone].removeLast());
            case 8:
              await connect(book);
            case 9:
              final last = stores[phone];
              books[phone] = await openBook(
                last,
                device: phone == 0 ? 'phone-a' : 'phone-b',
                person: phone == 0 ? 'anna' : 'ben',
              );
          }
        } on FarmProblem {
          // Refused, such as undo after something else. Nothing may be half done.
        }
      }
      for (final book in [...books, ...books]) {
        await connect(book);
      }
      String told(FarmBook book) => [
        for (final id in [...book.farm.ever(Type.animal)]..sort())
          '$id ${book.farm.now(id, What.tag)} ${book.farm.now(id, What.left)} ${book.farm.has(id)} '
              '${book.farm.animal(id)?.noSlaughterUntil?.text} ${book.farm.detailsOf(id)}',
        for (final visit in book.farm.vetVisits) '${visit.id} ${visit.vet} ${visit.report}',
        for (final load in book.farm.loads)
          '${load.id} ${load.cattle.length} ${load.canTakeBack} ${load.check.unanswered.length}',
        book.farm.questions.length,
        book.farm.groups.length,
        book.farm.attention(listDay).length,
      ].join('\n');
      expect(told(books[1]), told(books[0]), reason: 'farm $farm');
      expect(
        books[0].farm.records.map((one) => one.id).toSet(),
        hasLength(service.length),
        reason: 'farm $farm',
      );
      final again = await openBook(stores[0]);
      expect(told(again), told(books[0]), reason: 'farm $farm after closing the app');
    }
  });
}
