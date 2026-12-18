import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:powersync/powersync.dart';
import 'package:stockman_sync_proof/lab.dart';

import 'sync_test.dart' show connect, fixture, openDb, until;

const west = '00000000-0000-4000-8000-000000000004';
const read = 'lab_weights?select=id,farm_id,animal_id,actor_id,observed_utc,'
    'local_day,grams&order=id';

// Deliberately equal animal, time and value on both clients. Only IDs and
// authenticated actors distinguish the two observations.
List<Row> events(Client c, int prefix, int n) => List.generate(n, (i) => {
  'id': '${prefix}0000000-0000-4000-8000-${i.toString().padLeft(12, '0')}',
  'farm_id': 'west',
  'animal_id': west,
  'actor_id': c.userId,
  'observed_utc': DateTime.utc(2026, 12, 18, 12, i).toIso8601String(),
  'local_day': '2026-12-18',
  'grams': 350000 + i * 10,
});

Future<void> offline(PowerSyncDatabase db, List<Row> expected) async {
  expect(await rows(db), expected);
  expect((await db.getAll('SELECT id FROM lab_animals')).single['id'], west);
  final pending = (await db.getCrudBatch(limit: 100))!.crud;
  expect(pending.map((op) => op.id), expected.map((row) => row['id']));
}

Future<void> settled(PowerSyncDatabase db, Client client, List<Row> expected) async {
  await until('local drain and peer delivery', () async =>
      await db.getCrudBatch() == null && (await rows(db)).length == expected.length);
  expect(await rows(db), expected);
  expect(await client.api(read), expected);
  expect(await db.getAll('SELECT * FROM review'), isEmpty);
}

void main() {
  test('two writers restart offline and reconcile in stages', () async {
    final a = fixture('alice'), b = fixture('bob');
    addTearDown(() => a.http.close(force: true));
    addTearDown(() => b.http.close(force: true));
    expect(a.userId, isNot(b.userId));
    final left = await openDb('alice'), right = await openDb('bob');
    final one = events(a, 2, 51), two = events(b, 3, 51);
    if (Platform.environment['LAB_STEP'] == 'prime') {
      await Future.wait([connect(left, a), connect(right, b)]);
      await Future.wait([left.disconnect(), right.disconnect()]);
      for (var i = 0; i < 20; i++) {
        await Future.wait([save(left, one[i]), save(right, two[i])]);
      }
      await offline(left, one.take(20).toList());
      await offline(right, two.take(20).toList());
      expect(await a.api(read), isEmpty);
      print('Pair offline: 20 + 20 pending, 0 on server');
      return;
    }
    await offline(left, one.take(20).toList());
    await offline(right, two.take(20).toList());
    for (var i = 20; i < 50; i++) {
      await Future.wait([save(left, one[i]), save(right, two[i])]);
    }
    final first = one.take(50).toList(), second = two.take(50).toList();
    await offline(left, first);
    await offline(right, second);
    expect(await a.api(read), isEmpty);
    final time = Stopwatch()..start();
    await connect(left, a);
    await settled(left, a, first);
    await offline(right, second);
    await left.disconnect();
    print('A alone: 50 committed, B still has 50 private writes');
    final both = [...first, ...second];
    await connect(right, b);
    await settled(right, b, both);
    expect(await rows(left), first);
    await connect(left, a);
    await settled(left, a, both);
    print('Staged reconnect: 100 exact events on each and server, '
        'elapsed_ms=${time.elapsedMilliseconds}');
    await Future.wait([left.disconnect(), right.disconnect()]);
    await Future.wait([save(left, one.last), save(right, two.last)]);
    time.reset();
    await Future.wait([connect(right, b), connect(left, a)]);
    await Future.wait([settled(left, a, [...one, ...two]),
        settled(right, b, [...one, ...two])]);
    expect(a.created, 51);
    expect(b.created, 51);
    final outsider = fixture('other');
    addTearDown(() => outsider.http.close(force: true));
    expect(await outsider.api(read), isEmpty);
    print('Concurrent rejoin: 102 exact events, 2 empty queues, '
        '0 foreign events, elapsed_ms=${time.elapsedMilliseconds}');
  });
}
