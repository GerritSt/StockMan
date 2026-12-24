import 'dart:io';

import '../farm/record.dart';
import '../farm/record_store.dart';
import 'phone_file.dart';

/// What came from the online service, with the numbers it gave.
///
/// When the phone stops halfway, the half line is dropped and that record is fetched again.
class SharedFile {
  SharedFile(File file) : _file = PhoneFile(file);

  final PhoneFile _file;

  /// Whether the last save failed. Then nobody can be sure what is in the file.
  bool _unsure = false;

  Future<List<Received>> read() async => [
    for (final line in await _file.read())
      Received(line['number'] as int, Record.fromLine(line['record'] as Data)),
  ];

  Future<void> add(List<Received> received) async {
    // Look first what a failed save left behind, so that nothing is in the file twice.
    final last = _unsure ? (await read()).lastOrNull?.number ?? 0 : 0;
    _unsure = true;
    await _file.add([
      for (final one in received)
        if (one.number > last) {'number': one.number, 'record': one.record.toLine()},
    ]);
    _unsure = false;
  }
}
