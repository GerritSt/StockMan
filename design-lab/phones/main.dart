import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart' hide Row;
import 'package:path_provider/path_provider.dart';
import 'package:powersync/powersync.dart';

import 'lab.dart';

const driven = bool.fromEnvironment('LAB_DRIVER');

String eventId() {
  final random = Random.secure();
  final b = List.generate(16, (_) => random.nextInt(256));
  b[6] = (b[6] & 15) | 64;
  b[8] = (b[8] & 63) | 128;
  final hex = b.map((n) => n.toRadixString(16).padLeft(2, '0')).join();
  return [hex.substring(0, 8), hex.substring(8, 12), hex.substring(12, 16),
    hex.substring(16, 20), hex.substring(20)].join('-');
}

class Weighing {
  Weighing(this.db, this.client);
  final PowerSyncDatabase db;
  final Client client;
  bool enabled = false;

  Future<void> link(bool on) async {
    if (on == enabled) return;
    if (on) {
      await db.connect(connector: client);
    } else {
      await db.disconnect();
    }
    enabled = on;
  }

  Future<void> record(int grams) async {
    if (grams <= 0 || grams > 3000000) throw ArgumentError('Weight');
    final animal = (await db.getAll('SELECT * FROM lab_animals')).single;
    final now = DateTime.now().toUtc();
    final day = now.add(const Duration(hours: 2)).toIso8601String().substring(0, 10);
    await save(db, {
      'id': eventId(), 'farm_id': animal['farm_id'], 'animal_id': animal['id'],
      'actor_id': client.userId, 'observed_utc': now.toIso8601String(),
      'local_day': day, 'grams': grams,
    });
  }

  Future<Row> snapshot() async {
    final batch = await db.getCrudBatch(limit: 200);
    return {
      'connected': db.currentStatus.connected,
      'herd': (await db.getAll('SELECT * FROM lab_animals')).map((a) => Row.from(a)).toList(),
      'rows': await rows(db),
      'pending': batch?.crud.map((op) => op.id).toList() ?? [],
      'review': (await db.getAll('SELECT id FROM review')).length,
    };
  }
}

// Only present in the disposable driver build. Commands and results live inside
// this app's private storage. No network listener, credentials or SQL in results.
Future<void> drive(Directory dir, Weighing w) async {
  final request = File('${dir.path}/request');
  final response = File('${dir.path}/reply');
  while (true) {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    if (!await request.exists()) continue;
    Row result;
    try {
      final command = (await request.readAsString()).trim();
      await request.delete();
      switch (command) {
        case 'connect':
          await w.link(true);
        case 'disconnect':
          await w.link(false);
        case 'twenty':
          for (var i = 0; i < 20; i++) {
            await w.record(348500 + 10 * i);
          }
        case 'thirty':
          for (var i = 20; i < 50; i++) {
            await w.record(348500 + 10 * i);
          }
        case 'one':
          await w.record(348500);
        case 'state':
          break;
        default:
          throw StateError('Unknown command');
      }
      result = await w.snapshot();
    } catch (e) {
      result = {'error': e.runtimeType.toString()};
    }
    final temp = File('${dir.path}/reply.tmp');
    await temp.writeAsString(jsonEncode(result), flush: true);
    await temp.rename(response.path);
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final dir = await getApplicationSupportDirectory();
    final config = jsonDecode(await File('${dir.path}/lab.json').readAsString());
    final uid = config['id'] as String;
    if (!RegExp(r'^[a-f0-9-]{36}$').hasMatch(uid)) throw FormatException();
    final client = Client(uid, config['token'], config['key'],
        'http://10.0.2.2:54321', 'http://10.0.2.2:18080');
    final db = PowerSyncDatabase(schema: schema, path: '${dir.path}/$uid.sqlite');
    await prepare(db);
    final w = Weighing(db, client);
    runApp(MaterialApp(debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: const Color(0xff21594b)),
        home: ScalePage(w)));
    if (driven) await drive(dir, w);
  } catch (e) {
    debugPrint('WeighLab startup failed: ${e.runtimeType}');
    runApp(const MaterialApp(home: Scaffold(body: Center(
        child: Text('Weighing lab unavailable. Check the test fixture.')))));
  }
}

class ScalePage extends StatefulWidget {
  const ScalePage(this.w, {super.key});
  final Weighing w;
  @override
  State<ScalePage> createState() => _ScalePageState();
}

class _ScalePageState extends State<ScalePage> {
  final field = TextEditingController();
  Timer? timer;
  Row? current;
  String message = '';
  bool busy = false;
  bool reading = false;

  @override
  void initState() {
    super.initState();
    refresh();
    timer = Timer.periodic(const Duration(seconds: 1), (_) => refresh());
  }

  Future<void> refresh() async {
    if (reading) return;
    reading = true;
    try {
      final value = await widget.w.snapshot();
      if (mounted) setState(() => current = value);
    } catch (_) {
      if (mounted) setState(() => message = 'Unable to read this device.');
    } finally {
      reading = false;
    }
  }

  Future<void> act(bool weighing) async {
    if (busy) return;
    setState(() { busy = true; message = ''; });
    try {
      if (weighing) {
        final input = field.text.trim().replaceAll(',', '.');
        if (!RegExp(r'^\d{1,4}(\.\d{1,3})?$').hasMatch(input)) {
          throw ArgumentError();
        }
        await widget.w.record((double.parse(input) * 1000).round());
        field.clear();
        message = 'Saved on this device';
      } else {
        await widget.w.link(!widget.w.enabled);
      }
    } on ArgumentError {
      message = 'Enter a positive weight up to 3,000 kg with at most 3 decimals.';
    } catch (_) {
      message = 'Action failed. Check history before retrying.';
    } finally {
      if (mounted) setState(() => busy = false);
    }
    await refresh();
  }

  @override
  void dispose() {
    timer?.cancel();
    field.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final herd = current?['herd'] as List? ?? [];
    final history = current?['rows'] as List? ?? [];
    final pending = current?['pending'] as List? ?? [];
    final state = !widget.w.enabled ? 'Offline' :
        current?['connected'] == true ? 'Connected' : 'Connecting';
    final locked = busy || driven;
    final ordered = history.toList()..sort((a,b) =>
        (b['observed_utc'] as String).compareTo(a['observed_utc']));
    return Scaffold(appBar: AppBar(title: const Text('StockMan  /  Weighing lab')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Text('$state   ·   ${pending.length} pending   ·   ${current?['review'] ?? 0} for review'),
        OutlinedButton(onPressed: locked ? null : () => act(false),
            child: Text(widget.w.enabled ? 'Work offline' : 'Connect and sync')),
        const SizedBox(height: 16),
        Text(herd.length == 1 ? 'Tag ${herd.single['tag']}  ·  ${herd.single['farm_id']}' :
            'Connect to load the test animal', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 16),
        TextField(controller: field, enabled: !locked && herd.length == 1,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(border: OutlineInputBorder(),
              labelText: 'Weight', suffixText: 'kg')),
        FilledButton(onPressed: locked || herd.length != 1 ? null : () => act(true),
            child: const Text('Save weight')),
        Text(message, semanticsLabel: message),
        const Divider(),
        Text('${history.length} observations', style: Theme.of(context).textTheme.titleMedium),
        for (final row in ordered.take(10))
          ListTile(title: Text('${(row['grams'] / 1000).toStringAsFixed(3)} kg'),
              subtitle: Text(row['actor_id'] == widget.w.client.userId ? 'You' : 'Other operator'),
              trailing: Text(pending.contains(row['id']) ? 'Pending' : 'History')),
      ]));
  }
}
