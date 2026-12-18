import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:powersync/powersync.dart';

const schema = Schema([
  Table('lab_animals', [Column.text('farm_id'), Column.text('tag')]),
  Table('lab_weights', [
    Column.text('farm_id'),
    Column.text('animal_id'),
    Column.text('actor_id'),
    Column.text('observed_utc'),
    Column.text('local_day'),
    Column.integer('grams'),
  ]),
]);

const north = '00000000-0000-4000-8000-000000000001';
final dir = Platform.environment['LAB_DIR']!;
final clients = jsonDecode(File('$dir/clients.json').readAsStringSync());
typedef Row = Map<String, dynamic>;

Row weight(int i) => {
  'id': '10000000-0000-4000-8000-${i.toString().padLeft(12, '0')}',
  'farm_id': 'north',
  'animal_id': north,
  'actor_id': clients['operator']['id'],
  'observed_utc': DateTime.utc(2026, 12, 17, 22, i).toIso8601String(),
  'local_day': '2026-12-18',
  'grams': 348500 + (i % 7) * 250,
};

Future<void> capture(PowerSyncDatabase db, int i) async {
  final e = weight(i);
  await db.execute(
    'INSERT INTO lab_weights (${e.keys.join(',')}) VALUES (?,?,?,?,?,?,?)',
    e.values.toList(),
  );
}

class Client extends PowerSyncBackendConnector {
  Client(this.role);
  final String role;
  final http = HttpClient();
  int replays = 0;
  int created = 0;
  String get token => clients[role]['token'];

  @override
  Future<PowerSyncCredentials> fetchCredentials() async =>
      PowerSyncCredentials(
        endpoint: Platform.environment['LAB_STEP'] == 'capacity'
            ? 'http://127.0.0.1:18081'
            : 'http://127.0.0.1:18080',
        token: token,
      );

  Future<dynamic> api(String route, [Row? event]) async {
    final req = await http.openUrl(event == null ? 'GET' : 'POST',
        Uri.parse('http://127.0.0.1:54321/rest/v1/$route'));
    req.headers.set('apikey', clients['key']);
    req.headers.set('Authorization', 'Bearer $token');
    if (event != null) {
      req.headers.contentType = ContentType.json;
      req.write(jsonEncode({'event': event}));
    }
    final res = await req.close();
    final json = jsonDecode(await utf8.decoder.bind(res).join());
    if (res.statusCode == 403 && json['code'] == '42501') return 'denied';
    if (res.statusCode == 400 && json['code'] == '23514') return 'invalid';
    if (res.statusCode != 200) {
      throw StateError('PostgREST ${res.statusCode}, code ${json["code"]}');
    }
    return json;
  }

  Future<String> send(CrudEntry op) async {
    if (op.table != 'lab_weights' || op.op != UpdateType.put) {
      throw StateError('Only append-only weights are supported');
    }
    return await api('rpc/lab_submit', {...op.opData!, 'id': op.id});
  }

  @override
  Future<void> uploadData(PowerSyncDatabase database) async {
    final batch = await database.getCrudBatch(limit: 100);
    if (batch == null) return;
    for (final op in batch.crud) {
      final result = await send(op);
      switch (result) {
        case 'accepted':
          created++;
        case 'replay':
          replays++;
        case 'invalid':
        case 'conflict':
          // A permanent failure must survive before we advance the queue.
          // Repeating this step after a crash is safe for this insert-only fixture.
          await database.execute(
            'INSERT OR IGNORE INTO review(id, reason, event) VALUES (?,?,?)',
            [op.id, result, jsonEncode({...op.opData!, 'id': op.id})],
          );
        default:
          throw StateError('Upload requires attention: $result');
      }
    }
    await batch.complete();
  }
}

Future<PowerSyncDatabase> openDb(String name) async {
  final db = PowerSyncDatabase(schema: schema, path: '$dir/$name.sqlite');
  await db.initialize();
  addTearDown(() => db.close());
  return db;
}

Future<void> connect(PowerSyncDatabase db, Client client) async {
  await db.connect(connector: client);
  await db.waitForFirstSync().timeout(const Duration(seconds: 60));
}

Future<void> until(String label, Future<bool> Function() condition) async {
  final clock = Stopwatch()..start();
  while (!await condition()) {
    if (clock.elapsed.inSeconds > 60) throw StateError('Timeout: $label');
    await Future<void>.delayed(const Duration(milliseconds: 100));
  }
}

Future<List<Row>> rows(PowerSyncDatabase db) async =>
    (await db.getAll('SELECT * FROM lab_weights ORDER BY id'))
        .map((row) => Row.from(row)).toList();

Future<void> revoke(String role) async {
  final id = clients[role]['id'] as String;
  if (!RegExp(r'^[0-9a-f-]{36}$').hasMatch(id)) throw StateError('Invalid ID');
  final result = await Process.run('docker', [
    'exec', Platform.environment['LAB_DB']!, 'psql', '-U', 'postgres', '-X',
    '-v', 'ON_ERROR_STOP=1', '-c', "delete from lab_access where user_id='$id'",
  ]);
  expect(result.exitCode, 0);
  expect(result.stdout, contains('DELETE 1'));
}

Future<void> measureHerd() async {
  final client = Client('other');
  addTearDown(() => client.http.close(force: true));
  final db = await openDb('large');
  final timer = Stopwatch()..start();
  await connect(db, client);
  Future<int> count(String table) async =>
      (await db.get('SELECT count(*) AS n FROM $table'))['n'] as int;
  await until('100k weights', () async => await count('lab_weights') == 100000);
  expect(await count('lab_animals'), 10000);
  await db.disconnect();
  final coldMs = timer.elapsedMilliseconds;
  final meter = File('$dir/downstream');
  final coldBytes = int.parse(await meter.readAsString());
  expect(coldBytes, greaterThan(0));
  final lookups = <int>[];
  for (var i = 1; i <= 100; i++) {
    final tag = 'E${(i * 97).toString().padLeft(5, '0')}';
    timer.reset();
    final animal = await db.get(
        'SELECT id FROM lab_animals WHERE farm_id = ? AND tag = ?',
        ['east', tag]);
    lookups.add(timer.elapsedMicroseconds);
    expect(animal['id'], isNotNull);
  }
  lookups.sort();
  print('10000 cattle 100000 weights cold_ms=$coldMs downstream_bytes=$coldBytes '
      'lookup_n=100 p95_us=${lookups[94]} max_us=${lookups.last}');

  // Change 50 records while the client is away. Count only downstream data
  // for rejoining the same database, including protocol framing.
  final animal = (await db.get("SELECT id FROM lab_animals WHERE tag='0017'"))['id'];
  for (var i = 100; i < 150; i++) {
    final result = await client.api('rpc/lab_submit', {
      ...weight(i), 'farm_id': 'east', 'actor_id': clients['other']['id'],
      'animal_id': animal,
    });
    expect(result, 'accepted');
  }
  timer.reset();
  await connect(db, client);
  await until('delta', () async => await count('lab_weights') == 100050);
  await db.disconnect();
  final extra = int.parse(await meter.readAsString()) - coldBytes;
  expect(extra, greaterThan(0));
  print('50 new weights resume_ms=${timer.elapsedMilliseconds} delta_bytes=$extra');
}

void main() {
  test('two process offline weighing', () async {
    // Deliberately stop only the throwaway Linux test process. Never arm
    // this in the product, on developer machines or in a normal test run.
    if (Platform.environment['LAB_STEP'] == 'interrupted') {
      if (!Platform.isLinux ||
          Platform.environment['RUNNER_ENVIRONMENT'] != 'github-hosted') {
        fail('Expected the isolated Linux runner');
      }
      final db = await openDb('interrupted');
      for (var i = 0; i < 20; i++) {
        await capture(db, i);
      }
      final next = weight(20);
      await db.writeTransaction((tx) async {
        await tx.execute(
          'INSERT INTO lab_weights (${next.keys.join(',')}) VALUES (?,?,?,?,?,?,?)',
          next.values.toList(),
        );
        File('$dir/in-transaction').writeAsStringSync('20 committed', flush: true);
        Process.killPid(pid, ProcessSignal.sigkill);
        await Future<void>.delayed(const Duration(seconds: 3));
        fail('Test process unexpectedly survived');
      });
      fail('Interrupted transaction unexpectedly returned');
    }
    if (Platform.environment['LAB_STEP'] == 'recovery') {
      final db = await openDb('interrupted');
      expect(await rows(db), List.generate(20, weight));
      final pending = (await db.getCrudBatch())!.crud;
      expect(pending.map((op) => op.id).toList(),
          List.generate(20, (i) => weight(i)['id']));
      await capture(db, 20);
      expect(await rows(db), List.generate(21, weight));
      expect((await db.getCrudBatch())!.crud, hasLength(21));
      print('Abrupt stop recovered 20 matching weights and queue IDs, '
          'rolled back unfinished save, retry produced exactly 21');
      return;
    }
    if (Platform.environment['LAB_STEP'] == 'capacity') {
      await measureHerd();
      return;
    }
    final op = Client('operator');
    addTearDown(() => op.http.close(force: true));
    final db = await openDb('operator');
    await db.execute('CREATE TABLE IF NOT EXISTS review('
        'id TEXT PRIMARY KEY, reason TEXT NOT NULL, event TEXT NOT NULL)');
    if (Platform.environment['LAB_STEP'] == 'capture') {
      await connect(db, op);
      expect((await db.getAll('SELECT id FROM lab_animals')).single['id'], north);
      await db.disconnect();
      for (var i = 0; i < 20; i++) {
        await capture(db, i);
      }
      expect((await db.getCrudBatch())!.crud, hasLength(20));
      print('Offline first process queued 20 weights');
      return;
    }
    // Fresh VM and database connection. Stay disconnected until the queue is verified.
    expect(await rows(db), List.generate(20, weight));
    expect((await db.getCrudBatch())!.crud, hasLength(20));
    final times = <int>[];
    for (var i = 20; i < 50; i++) {
      final clock = Stopwatch()..start();
      await capture(db, i);
      times.add(clock.elapsedMicroseconds);
    }
    times.sort();
    print('Offline save n=30 p95_us=${times[28]} max_us=${times.last}');
    final intended = List.generate(50, weight);
    expect(await rows(db), intended);
    final reader = Client('reader');
    final other = Client('other');
    addTearDown(() => reader.http.close(force: true));
    addTearDown(() => other.http.close(force: true));
    final peer = await openDb('reader');
    final east = await openDb('other');
    await connect(peer, reader);
    await connect(east, other);
    expect((await east.getAll('SELECT farm_id FROM lab_animals')).single['farm_id'], 'east');
    expect(await rows(peer), isEmpty);

    // Server commits all 50. Simulate lost acknowledgements by never completing
    // this batch. Reconnect the SDK and let its uploader redeliver the same IDs.
    final batch = (await db.getCrudBatch())!;
    expect(batch.crud, hasLength(50));
    final clock = Stopwatch()..start();
    for (final opEntry in batch.crud) {
      expect(await op.send(opEntry), 'accepted');
    }
    await until('reader replication', () async => (await rows(peer)).length == 50);
    print('First submit to all 50 visible on peer ms=${clock.elapsedMilliseconds}');
    expect(await rows(peer), intended);
    await connect(db, op);
    await until('drain', () async => await db.getCrudBatch() == null);
    expect(op.replays, 50);
    expect(await reader.api('lab_weights?select=id,farm_id,animal_id,actor_id,observed_utc,local_day,grams&order=id'), intended);
    expect(await other.api('lab_weights'), isEmpty);
    expect(await rows(east), isEmpty);
    print('50 inserts + 50 SDK retries, 50 exact matches, 0 foreign rows');

    expect(await op.api('rpc/lab_submit', {...weight(0), 'grams': 1}), 'conflict');
    final repeat = {...weight(0), 'id': weight(50)['id']};
    expect(await op.api('rpc/lab_submit', repeat), 'accepted');
    await until('repeat', () async => (await rows(peer)).length == 51);
    expect(await rows(peer), [...intended, repeat]);
    // Restore a normal connection after queuing a bad value between valid ones.
    await db.disconnect();
    await capture(db, 52);
    final invalid = {...weight(53), 'grams': 0};
    await db.execute(
      'INSERT INTO lab_weights (${invalid.keys.join(',')}) VALUES (?,?,?,?,?,?,?)',
      invalid.values.toList(),
    );
    await capture(db, 54);
    await connect(db, op);
    await until('ordinary upload', () async => await db.getCrudBatch() == null);
    await until('peer after rejection', () async => (await rows(peer)).length == 53);
    expect(op.created, 2);
    expect(await rows(peer), [...intended, repeat, weight(52), weight(54)]);
    final held = (await db.getAll('SELECT * FROM review')).single;
    expect(held['reason'], 'invalid');
    expect(jsonDecode(held['event']), invalid);
    print('Ordinary SDK delivery kept both valid weights and isolated one invalid weight');
    await revoke('reader');
    await until('withdraw history', () async => (await rows(peer)).isEmpty &&
        (await peer.getAll('SELECT * FROM lab_animals')).isEmpty);
    expect(await reader.api('lab_weights'), isEmpty);
    await db.disconnect();
    await capture(db, 51);
    await revoke('operator');
    final pending = (await db.getCrudBatch())!.crud.single;
    expect(await op.send(pending), 'denied');
    expect((await db.getCrudBatch())!.crud.single.id, weight(51)['id']);
    print('Conflict rejected, repeat retained, reader cleared, revoked write denied and pending');
  });
}
