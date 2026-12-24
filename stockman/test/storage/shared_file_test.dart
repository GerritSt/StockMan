import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/record_store.dart';
import 'package:stockman/storage/shared_file.dart';

import '../stand_ins.dart';

void main() {
  late Directory folder;
  late File file;
  late List<Received> received;
  setUp(() async {
    folder = await Directory.systemTemp.createTemp('stockman');
    file = File('${folder.path}/shared.jsonl');
    final store = MemoryStore();
    await smallFarm(store);
    received = [for (final (index, record) in store.own.indexed) Received(index + 1, record)];
  });
  tearDown(() => folder.delete(recursive: true));

  Future<SharedFile> opened() async {
    final shared = SharedFile(file);
    await shared.read();
    return shared;
  }

  Future<List<int>> numbers() async => [for (final one in await SharedFile(file).read()) one.number];

  test('records come back with their numbers, as they were', () async {
    await (await opened()).add(received);
    final again = await SharedFile(file).read();
    expect([for (final one in again) one.number], [1, 2, 3, 4, 5, 6]);
    expect([for (final one in again) one.record.toLine()], [for (final one in received) one.record.toLine()]);
  });

  test('a phone that stops at any point keeps whole records only, and goes on from there', () async {
    await (await opened()).add(received.take(3).toList());
    final whole = await file.readAsBytes();
    final lineEnds = [
      for (final (index, byte) in whole.indexed)
        if (byte == 10) index + 1,
    ];
    for (var length = 0; length <= whole.length; length += 7) {
      await file.writeAsBytes(whole.sublist(0, length));
      final kept = lineEnds.where((end) => end <= length).length;
      final shared = SharedFile(file);
      expect(await shared.read(), hasLength(kept));
      await shared.add(received.skip(kept).toList());
      expect(await numbers(), [1, 2, 3, 4, 5, 6]);
    }
  });

  test('after a failed save it first looks what is there, so nothing stands in the file twice', () async {
    final shared = await opened();
    // The save arrived on the phone, but the app heard that it failed.
    await (await opened()).add(received.take(2).toList());
    await expectLater(shared.add(received.take(2).toList()), throwsStateError);
    await shared.add(received);
    expect(await numbers(), [1, 2, 3, 4, 5, 6]);
  });
}
