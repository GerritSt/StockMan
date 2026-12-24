import 'dart:io';

import '../farm/record.dart';
import '../farm/record_store.dart';
import 'phone_file.dart';

/// What came from the online service, with the numbers it gave.
class SharedFile {
  SharedFile(File file) : _file = PhoneFile(file);

  final PhoneFile _file;

  Future<List<Received>> read() async => [
    for (final line in await _file.read())
      Received(line['number'] as int, Record.fromLine(line['record'] as Data)),
  ];

  Future<void> add(List<Received> received) => _file.add([
    for (final one in received) {'number': one.number, 'record': one.record.toLine()},
  ]);
}
