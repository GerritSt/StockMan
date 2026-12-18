import 'dart:convert';
import 'dart:io';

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

typedef Row = Map<String, dynamic>;

class Client extends PowerSyncBackendConnector {
  Client(this.userId, this.token, this.key, this.apiBase, this.syncBase);
  final String userId;
  final String token;
  final String key;
  final String apiBase;
  final String syncBase;
  final http = HttpClient();
  int replays = 0;
  int created = 0;

  @override
  Future<PowerSyncCredentials> fetchCredentials() async =>
      PowerSyncCredentials(
        endpoint: syncBase,
        token: token,
      );

  Future<dynamic> api(String route, [Row? event]) async {
    final req = await http.openUrl(event == null ? 'GET' : 'POST',
        Uri.parse('$apiBase/rest/v1/$route'));
    req.headers.set('apikey', key);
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

Future<void> prepare(PowerSyncDatabase db) async {
  await db.initialize();
  await db.execute('CREATE TABLE IF NOT EXISTS review('
      'id TEXT PRIMARY KEY, reason TEXT NOT NULL, event TEXT NOT NULL)');
}

Future<void> save(PowerSyncDatabase db, Row event) async {
  await db.execute(
    'INSERT INTO lab_weights '
    '(id,farm_id,animal_id,actor_id,observed_utc,local_day,grams) '
    'VALUES (?,?,?,?,?,?,?)',
    [for (final k in const ['id','farm_id','animal_id','actor_id',
      'observed_utc','local_day','grams']) event[k]],
  );
}

Future<List<Row>> rows(PowerSyncDatabase db) async =>
    (await db.getAll('SELECT * FROM lab_weights ORDER BY id'))
        .map((row) => Row.from(row)).toList();
