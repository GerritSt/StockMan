import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/list/farm_list.dart';
import 'package:stockman/farm/list/list_animal.dart';
import 'package:stockman/farm/list/list_check.dart';
import 'package:stockman/farm/list/list_table.dart';
import 'package:stockman/farm/list/load_list.dart';
import 'package:stockman/farm/list/loads.dart';
import 'package:stockman/farm/list/old_weights.dart';
import 'package:stockman/farm/news.dart';
import 'package:stockman/farm/records_out.dart';
import 'package:stockman/screens/people/records/farm_sheets.dart';
import 'package:stockman/screens/words/news_words.dart';
import 'package:stockman/words/words.dart';

import '../../../farm/list/lists.dart';
import '../../../stand_ins.dart';

/// What old weights look like in the file with all records, and in the news of another phone.
void main() {
  tearDown(() => language = Language.english);

  const list = '''
    Oormerk | Geslag | Ras | Gewig 12/11/2025 | Gewig 2026-06-20
    70 | Koei | Angus | 380 | 431,5
    71 | Koei | Angus | 350 | 372''';

  late FarmBook book;
  late String load;
  setUp(() async {
    book = await smallFarm(MemoryStore());
    final table = tableOf(list), plan = planOf(table);
    load = await book.loadList(
      readAnimals(table, plan, today: listDay),
      file: 'beeste.xlsx',
      plan: plan,
    );
  });

  List<List<Object>> sheet(String name) => farmSheets(book.farm).singleWhere((one) => one.name == name).rows;
  List<String> news() => [
    for (final one in book.farm.summed(
      book.farm.records.where((one) => loadOf(one) != null || one.corrects != null),
    ))
      doneWords(book.farm, one, today: listDay).$1,
  ];

  test('they stand on the sheet with weights, and nobody is named as the one who weighed', () {
    expect(sheet('Weights'), [
      ['70', '2026-06-20', 431.5, 51.5, 'From your list'],
      ['70', '2025-11-12', 380.0, '', 'From your list'],
      ['71', '2026-06-20', 372.0, 22.0, 'From your list'],
      ['71', '2025-11-12', 350.0, '', 'From your list'],
    ]);
    final cow = sheet('Cattle').singleWhere((row) => row.first == '70');
    expect(cow, containsAllInOrder([431.5, '2026-06-20']));
    // One line says that they were loaded.
    final other = [for (final row in sheet('Everything else')) '${row[0]} ${row[2]}'];
    expect(other.where((line) => line.contains('weigh')), [' 4 old weights loaded']);
  });

  test('one that was found wrong is told with its reason', () async {
    final cow = book.farm.cattle.singleWhere((one) => one.tag == '70').id;
    await book.takeBackOldWeight(book.farm.weightsOut(cow).first.record, cow, reason: 'Filled in wrong');
    expect(sheet('Weights'), hasLength(3));
    final told = sheet('Everything else').singleWhere((row) => row[0] == '70' && row[2] == 'Weighed');
    expect(told[1], '2026-06-20');
    expect(told[3], 'Taken back, filled in wrong. 431.5 kg. From your list, beeste.xlsx');
  });

  test('the other phone reads one line about them, and one when they went back', () async {
    expect(news(), ['4 old weights loaded', '2 cattle loaded']);
    await book.takeBackWeights(load);
    expect(news(), ['4 old weights loaded, taken back', '4 old weights loaded', '2 cattle loaded']);
    expect(sheet('Weights'), isEmpty);
  });

  for (final spoken in Language.values) {
    test(
      'the sheet with weights of StockMan\'s own file loads back as the same weights, in ${spoken.title}',
      () async {
        language = spoken;
        final columns = farmSheets(book.farm).singleWhere((one) => one.id == 'Weights');
        final own = ListSheet(columns.name, [
          ListRow(1, [for (final column in columns.columns) column.heading]),
          for (final (at, row) in columns.rows.indexed) ListRow(at + 2, [for (final cell in row) '$cell']),
        ]);
        await book.takeBackWeights(load);
        final table = ListTable([own]), plan = planOf(table);
        final check = ListCheck(book.farm, readAnimals(table, plan, today: listDay));
        expect((check.weights.ready.length, check.questions.length), (4, 0));
      },
    );
  }
}
