import 'dart:io';
import 'dart:typed_data';

import 'package:stockman/account/account.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/record.dart';
import 'package:stockman/farm/record_store.dart';
import 'package:stockman/screens/farm_scope.dart';
import 'package:stockman/sharing/farm_service.dart';
import 'package:stockman/storage/farm_files.dart';

/// Stand-ins for the phone and the internet, for every test that needs them.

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
Future<FarmBook> openBook(RecordStore store, {String device = 'phone-a', String person = 'anna'}) =>
    FarmBook.open(
      store,
      me: Me(farm: 'farm', person: person, device: device),
      clock: slowClock(),
      newId: easyIds(device),
    );

/// A phone for a test. Files that the farmer saves come into [saved].
Phone testPhone({
  FarmFiles? files,
  Map<String, Uint8List>? saved,
  Account account = const OnePerson(),
  FarmService service = const NoService(),
}) {
  final at = DateTime.now().microsecondsSinceEpoch;
  return Phone(
    account: account,
    files: files ?? MemoryFiles(),
    service: service,
    clock: slowClock(),
    newId: easyIds('id-$at'),
    saveFile: (name, bytes) async {
      saved?[name] = bytes;
      return true;
    },
  );
}
