import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/farm/record_store.dart';
import 'package:stockman/storage/farm_files.dart';

import '../stand_ins.dart';

void main() {
  late Directory folder;
  setUp(() async => folder = await Directory.systemTemp.createTemp('stockman'));
  tearDown(() => folder.delete(recursive: true));

  const sample = FarmOnPhone(farm: 'sample', person: 'p1', device: 'd1');
  const own = FarmOnPhone(farm: 'own', person: 'p2', device: 'd2');

  test('each account sees its own farms, the last one opened at the end', () async {
    final files = FarmFiles(folder);
    expect(await files.of('anna'), isEmpty);
    await files.remember('anna', sample);
    await files.remember('anna', own);
    await files.remember('anna', sample);
    expect((await FarmFiles(folder).of('anna')).map((farm) => farm.farm), ['own', 'sample']);
    expect((await files.of('anna')).last.person, 'p1');
    expect(await files.of('ben'), isEmpty);
  });

  test('two farms on one phone never share a record', () async {
    final files = FarmFiles(folder);
    final one = await openBook(await files.open(sample));
    await one.startFarm(name: 'Sample farm', personName: 'Anna', sample: true);
    await one.addGroup('1');
    final two = await openBook(await files.open(own));
    expect(two.farm.records, isEmpty);
    expect((await openBook(await FarmFiles(folder).open(sample))).farm.groups, hasLength(1));
  });

  test('the choice for the file with all records stays on the phone, for each farm its own', () async {
    final files = FarmFiles(folder);
    await files.open(sample);
    expect(await files.fileChoice(sample), isNull);
    await files.keepFileChoice(sample, {
      'Cattle': {'out': true},
    });
    await files.keepFileChoice(sample, {
      'Weights': {'out': true},
    });
    expect(await FarmFiles(folder).fileChoice(sample), {
      'Weights': {'out': true},
    });
    expect(await files.fileChoice(own), isNull);
    // It is no part of the farm itself.
    expect((await (await files.open(sample)).read()).own, isEmpty);
  });

  test('what came from the service is kept with its numbers', () async {
    final store = await FarmFiles(folder).open(sample);
    final book = await openBook(store);
    await book.startFarm(name: 'Sample farm', personName: 'Anna');
    await book.receive([Received(7, book.farm.records.single)]);
    final again = await openBook(await FarmFiles(folder).open(sample));
    expect(again.receivedUpTo, 7);
    expect(again.farm.records, hasLength(1));
    expect(again.unsent, isEmpty);
  });

  test('a farm that someone left goes off the list, and none of its records go', () async {
    final files = FarmFiles(folder);
    await files.remember('anna', own);
    await files.remember('anna', sample);
    await (await openBook(await files.open(sample))).startFarm(name: 'Sample farm', personName: 'Anna');
    await files.forget('anna', sample);
    expect((await FarmFiles(folder).of('anna')).map((farm) => farm.farm), ['own']);
    expect((await openBook(await FarmFiles(folder).open(sample))).farm.records, hasLength(1));

    // Joining again puts it back.
    await files.remember('anna', const FarmOnPhone(farm: 'sample', person: 'p1', device: 'd3'));
    expect((await FarmFiles(folder).of('anna')).last.device, 'd3');
  });
}
