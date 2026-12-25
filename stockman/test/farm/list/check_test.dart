import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/farm/list/list_animal.dart';
import 'package:stockman/farm/list/list_check.dart';

import '../../stand_ins.dart';
import 'lists.dart';

void main() {
  late FarmBook book;
  setUp(() async => book = await smallFarm(MemoryStore()));

  List<String> tags(Iterable<ListAnimal> rows) => [for (final row in rows) row.tag];
  ListCheck check(List<ListAnimal> rows, [Map<String, String> answers = const {}]) =>
      ListCheck(book.farm, rows, answers: answers);

  /// No row may be lost without a word.
  void expectAllThere(List<ListAnimal> rows, ListCheck check) => expect(
    [
      ...check.ready, ...check.waiting, ...check.leftOut, ...check.leftOutBefore, ...check.inHerd, //
      ...check.leftHerd, ...check.gone, ...check.noAnimal,
    ].map((row) => row.id).toSet(),
    {for (final row in rows) row.id},
  );

  test('0017 and 17 are two animals, and cattle that are in the herd stay out', () async {
    final empty = await openBook(MemoryStore());
    await empty.startFarm(name: 'Sample farm', personName: 'Anna', sample: true);
    final rows = rowsOf('Oormerk | Ras\n0017 | Angus\n17 | Angus\n 18 | Angus');
    expect(tags(ListCheck(empty.farm, rows).ready), ['0017', '17', '18']);

    final here = check(rowsOf('Oormerk | Ras\n0017 | Angus\n00017 | Angus\n0018 | Angus\nb-1 | Angus'));
    expect(tags(here.inHerd), ['0017']);
    expect(tags(here.ready), ['00017', '0018', 'b-1']);
  });

  test('crossed out rows, double tags and rows without a tag wait for the farmer', () {
    final rows = rowsOf('''
      Oormerk | Ras | Geslag
      50 | Angus | Koei
      ~51 | Angus | Koei
      ~52 | Angus | Koei
      C-01 | Angus | Koei
      c-01 | Nguni | Vers
       | Angus | Kalf''');
    final open = check(rows);
    expect(tags(open.ready), ['50']);
    expect(
      [for (final one in open.questions) (one.about, one.rows.length)],
      [(Asks.struck, 2), (Asks.twice, 2), (Asks.noTag, 1)],
    );
    expectAllThere(rows, open);

    final [struck, twice, noTag] = open.questions;
    final done = check(rows, {struck.key: Says.leaveOut, twice.key: rows[4].id, noTag.key: Says.load});
    expect([for (final row in done.ready) row.row], [2, 6, 7]);
    expect([for (final row in done.leftOut) row.row], [3, 4, 5]);
    expect(done.unanswered, isEmpty);
    expectAllThere(rows, done);
  });

  test('crossed out cattle that are still here can bring a double tag', () {
    final rows = rowsOf('Oormerk | Ras\n60 | Angus\n~60 | Angus\n~61 | Angus');
    final kept = check(rows, {'struck': Says.load});
    expect(tags(kept.ready), ['61']);
    expect(kept.unanswered.single.about, Asks.twice);
    final both = check(rows, {'struck': Says.load, 'twice:60': Says.bothAreRight});
    expect([for (final row in both.ready) row.row], [2, 3, 4]);
    expect(both.withoutTag, {rows[1].id});
  });

  test('sold cattle, a total and a loose remark stay out', () {
    final rows = rowsOf('''
      Oormerk | Ras | Geslag | Status
      50 | Angus | Koei | Verkoop
      51 | Angus | Koei | Vrek
      52 | Angus | Koei | Aktief
      Totaal | 3 | |
       | Onthou die inenting | |''');
    final sorted = check(rows);
    expect(tags(sorted.ready), ['52']);
    expect(tags(sorted.gone), ['50', '51']);
    expect([for (final row in sorted.noAnimal) row.row], [5, 6]);
    expectAllThere(rows, sorted);
  });

  test('what StockMan can\'t read keeps the words of the farmer', () {
    final rows = rowsOf('''
      Oormerk | Kleur | Geslag | Gebore | Ou nommer
      50 | Blou | Koei | 2016 | 7
      51 | Blou | Koei | einde winter |
      52 | pienkerig | Vroulik | 5/3/2024 |
      53 | Blou | Koei | 5/3/2084 |
      54 | Blou | Koei | 5/3/2020 | ''');
    expect(rows[0].details, {Kept.born: '2016', Kept.oldTag: '7'});
    expect(rows[1].details, {Kept.born: 'einde winter'});
    expect(rows[2].details, {Kept.colour: 'pienkerig', Kept.kind: 'Vroulik'});
    expect((rows[2].kind, rows[2].colour, rows[2].born!.text), ('', '', '2024-03-05'));
    // A birth day that is still to come can't be right.
    expect(rows[3].born, isNull);
    expect(rows[3].details, {Kept.born: '5/3/2084'});
    expect(rows[4].details, isEmpty);
  });

  test('the name of a sheet says the kind when no column does', () {
    expect(rowsOf('Nr | Ras\nC-1 | Angus', name: 'Kalwers 2026').single.kind, 'calf');
    expect(rowsOf('Nr | Ras\nC-1 | Angus', name: 'Lys').single.kind, '');
  });

  test('a list of the farm itself brings nothing new', () {
    final rows = rowsOf(
      'Tag | Breed\n${[for (final one in book.farm.cattle) '${one.tag} | Angus'].join('\n')}',
    );
    final again = check(rows);
    expect((again.ready.length, again.inHerd.length), (0, 4));
  });
}
