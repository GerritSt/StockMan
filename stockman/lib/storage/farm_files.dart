import 'dart:io';

import '../farm/farm_book.dart';
import '../farm/record.dart';
import '../farm/record_store.dart';
import 'phone_file.dart';
import 'shared_file.dart';

/// The farms on this phone. Each account has its own list, and each farm its own folder.
class FarmFiles {
  FarmFiles(this._folder);

  final Directory _folder;

  /// The farms that this account opened on this phone, the last one opened at the end.
  Future<List<FarmOnPhone>> of(String account) async {
    final farms = <String, FarmOnPhone>{};
    for (final line in await _list(account).read()) {
      final farm = line['farm'] as String;
      farms.remove(farm);
      if (line['left'] == true) continue;
      farms[farm] = FarmOnPhone(
        farm: farm,
        person: line['person'] as String,
        device: line['device'] as String,
      );
    }
    return farms.values.toList();
  }

  /// Puts a farm on this account's list, or at the end of it when it was there already.
  Future<void> remember(String account, FarmOnPhone farm) =>
      _write(account, {'farm': farm.farm, 'person': farm.person, 'device': farm.device});

  /// Takes a farm off this account's list, because this person is not on it any more. Its records stay on
  /// the phone. Someone who joins again gets the farm from the service, in a new folder.
  Future<void> forget(String account, FarmOnPhone farm) => _write(account, {'farm': farm.farm, 'left': true});

  Future<void> _write(String account, Line line) async {
    await _folder.create(recursive: true);
    final list = _list(account);
    await list.read();
    await list.add([line]);
  }

  /// The records of a farm. Two accounts on one phone have the same farm twice, each with its own files.
  Future<RecordStore> open(FarmOnPhone farm) async {
    final folder = _folderOf(farm);
    await folder.create(recursive: true);
    return FarmFile(folder);
  }

  /// What someone chose for the file with all records of this farm. Null when they never changed it.
  Future<Line?> fileChoice(FarmOnPhone farm) async => (await _choices(farm).read()).lastOrNull;

  /// It stays on this phone. It says how someone likes a file, and nothing about the farm.
  Future<void> keepFileChoice(FarmOnPhone farm, Line choice) async {
    final file = _choices(farm);
    await file.read();
    await file.add([choice]);
  }

  /// The language that was chosen on this phone, such as af. Null when nobody chose one yet.
  Future<String?> language() async => (await _language.read()).lastOrNull?['language'] as String?;

  Future<void> keepLanguage(String code) async {
    await _folder.create(recursive: true);
    final file = _language;
    await file.read();
    await file.add([
      {'language': code},
    ]);
  }

  PhoneFile get _language => PhoneFile(File('${_folder.path}/language.jsonl'));
  PhoneFile _choices(FarmOnPhone farm) => PhoneFile(File('${_folderOf(farm).path}/file-choice.jsonl'));
  Directory _folderOf(FarmOnPhone farm) => Directory('${_folder.path}/farms/${farm.farm}-${farm.device}');

  PhoneFile _list(String account) => PhoneFile(File('${_folder.path}/farms-of-$account.jsonl'));
}

/// A farm on this phone, with who this account is on that farm and what the phone is called in its records.
///
/// The person and the device are made anew for each farm on each account. Two people who share one phone
/// would otherwise count as one.
class FarmOnPhone {
  const FarmOnPhone({required this.farm, required this.person, required this.device});

  final String farm, person, device;

  Me get me => Me(farm: farm, person: person, device: device);
}

/// The two files of one farm: what this phone recorded, and what came from the online service.
class FarmFile implements RecordStore {
  FarmFile(Directory folder)
    : _own = PhoneFile(File('${folder.path}/records.jsonl')),
      _shared = SharedFile(File('${folder.path}/shared.jsonl'));

  final PhoneFile _own;
  final SharedFile _shared;

  @override
  Future<SavedRecords> read() async => SavedRecords(
    own: [for (final line in await _own.read()) Record.fromLine(line)],
    received: await _shared.read(),
  );

  @override
  Future<void> add(List<Record> records) => _own.add([for (final record in records) record.toLine()]);

  @override
  Future<void> addReceived(List<Received> received) => _shared.add(received);
}
