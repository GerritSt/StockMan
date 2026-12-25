import 'dart:io';
import 'dart:typed_data';

import 'package:stockman/account/account.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/jobs/all_jobs.dart';
import 'package:stockman/farm/jobs/once.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/farm/record.dart';
import 'package:stockman/farm/record_store.dart';
import 'package:stockman/screens/farm_scope.dart';
import 'package:stockman/sharing/farm_service.dart';
import 'package:stockman/storage/farm_files.dart';

import 'account/stand_in_account.dart';
import 'sharing/stand_in_service.dart';

/// Stand-ins for the phone and the internet, for every test that needs them.

/// The jobs that are done again and again. Those that are done once, such as branding, have tests of their own.
final everydayJobs = [
  for (final job in allJobs)
    if (job is! OnceJob) job,
];

/// Keeps records in memory. Set [fails] to try a phone that can't write.
class MemoryStore implements RecordStore {
  final own = <Record>[];
  final received = <Received>[];
  bool fails = false;

  @override
  Future<SavedRecords> read() async => SavedRecords(own: [...own], received: [...received]);

  @override
  Future<void> add(List<Record> records) async {
    if (fails) throw const FileSystemException('No space left');
    own.addAll(records);
  }

  @override
  Future<void> addReceived(List<Received> more) async {
    if (fails) throw const FileSystemException('No space left');
    received.addAll(more);
  }
}

/// The farms on a phone, in memory. Use it for screens, because a widget test does not wait for real files.
/// Give the same one to a second app to close and reopen it.
class MemoryFiles implements FarmFiles {
  final _farms = <String, List<FarmOnPhone>>{};
  final stores = <String, MemoryStore>{};

  @override
  Future<List<FarmOnPhone>> of(String account) async => [...?_farms[account]];

  @override
  Future<void> remember(String account, FarmOnPhone farm) async => (_farms[account] ??= [])
    ..removeWhere((one) => one.farm == farm.farm)
    ..add(farm);

  @override
  Future<void> forget(String account, FarmOnPhone farm) async =>
      _farms[account]?.removeWhere((one) => one.farm == farm.farm);

  /// The code of the language that was chosen, such as af.
  String? chosenLanguage;

  @override
  Future<String?> language() async => chosenLanguage;

  @override
  Future<void> keepLanguage(String code) async => chosenLanguage = code;

  final choices = <String, Map<String, Object?>>{};

  @override
  Future<Map<String, Object?>?> fileChoice(FarmOnPhone farm) async => choices[farm.device];

  @override
  Future<void> keepFileChoice(FarmOnPhone farm, Map<String, Object?> choice) async =>
      choices[farm.device] = choice;

  @override
  Future<RecordStore> open(FarmOnPhone farm) async => stores[farm.device] ??= MemoryStore();
}

/// IDs that are easy to read when a test fails: a-1, a-2 and so on.
NewId easyIds([String start = 'id']) {
  var last = 0;
  return () => '$start-${++last}';
}

/// The morning of 4 January 2027, with a minute between every two looks.
Clock slowClock() {
  var minutes = 0;
  return () => DateTime(2027, 1, 4, 8, minutes++);
}

/// An open farm book on a phone called [device].
///
/// A book that is opened again goes on with other IDs, because a real phone never gives one twice.
Future<FarmBook> openBook(RecordStore store, {String device = 'phone-a', String person = 'anna'}) async {
  final before = (await store.read()).own.length;
  return FarmBook.open(
    store,
    me: Me(farm: 'farm', person: person, device: device),
    clock: slowClock(),
    newId: easyIds(before == 0 ? device : '$device-after-$before'),
  );
}

/// A small farm of Anna: 0017, 17 and 18 in Group 1 on Hill, and 204 in Group 2 in Valley.
Future<FarmBook> smallFarm(RecordStore store) async {
  final book = await openBook(store);
  await book.startFarm(name: 'Sample farm', personName: 'Anna', sample: true);
  final hill = await book.addCamp('Hill'), valley = await book.addCamp('Valley');
  final one = await book.addGroup('1', camp: hill), two = await book.addGroup('2', camp: valley);
  await book.addCattle([
    NewAnimal(tag: '0017', colour: 'yellow', kind: 'cow', group: one),
    NewAnimal(tag: '17', colour: 'yellow', kind: 'heifer', group: one),
    NewAnimal(tag: '18', colour: 'blue', kind: 'cow', group: one),
    NewAnimal(tag: '204', colour: 'green', kind: 'bull', group: two),
  ]);
  return book;
}

/// A phone for a test, with someone signed in. Files that the farmer saves come into [saved]. Without a
/// [service] it has an online service of its own, where nobody shared a farm yet.
Phone testPhone({
  FarmFiles? files,
  Map<String, Uint8List>? saved,
  SendText? sendText,
  SendFile? sendFile,
  PickFile? pickFile,
  TakePhoto? takePhoto,
  Account? account,
  FarmService? service,
  Clock? clock,
}) {
  final at = DateTime.now().microsecondsSinceEpoch;
  final user = account ?? StandInAccount.signedIn();
  return Phone(
    account: user,
    files: files ?? MemoryFiles(),
    service: service ?? Online().as(user.user?.id ?? 'nobody'),
    clock: clock ?? slowClock(),
    newId: easyIds('id-$at'),
    saveFile: (name, bytes) async {
      saved?[name] = bytes;
      return true;
    },
    pickFile: pickFile ?? () async => null,
    takePhoto: takePhoto ?? ({required camera, required longest}) async => null,
    sendText: sendText ?? (_) async => true,
    sendFile: sendFile ?? (_, _) async => true,
  );
}
