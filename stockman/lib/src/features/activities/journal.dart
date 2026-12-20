import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

abstract interface class ActivityJournal {
  Future<List<Map<String, dynamic>>> read();
  Future<void> append(Map<String, dynamic> action);
}

/// Private, append-only local records. One writer per account, no network queue.
/// A newline terminates a committed frame. Never bypass a damaged full frame.
class PhoneJournal implements ActivityJournal {
  PhoneJournal(this._file);
  final File _file;
  int? _size;
  int _valid = 0;
  static final _writers = <String>{};

  static Future<PhoneJournal> forUser(String userId) async {
    final dir = await getApplicationSupportDirectory();
    return PhoneJournal(fileFor(dir, userId));
  }

  static File fileFor(Directory dir, String userId) {
    final key = base64Url.encode(utf8.encode(userId));
    return File('${dir.path}/stockman-activities-$key.jsonl');
  }

  @override
  Future<List<Map<String, dynamic>>> read() async {
    final bytes = await _file.exists() ? await _file.readAsBytes() : <int>[];
    final end = bytes.lastIndexOf(10) + 1;
    final lines = const LineSplitter().convert(
      utf8.decode(bytes.sublist(0, end)),
    );
    final result = lines
        .map((s) => jsonDecode(s) as Map<String, dynamic>)
        .toList();
    _valid = end;
    _size = bytes.length;
    return result;
  }

  @override
  Future<void> append(Map<String, dynamic> action) async {
    final frame = utf8.encode('${jsonEncode(action)}\n');
    if (_size == null || !_writers.add(_file.path)) {
      throw StateError('Reopen the activity list before writing.');
    }
    try {
      final file = await _file.open(mode: FileMode.append);
      try {
        await file.lock(FileLock.exclusive);
        if (await file.length() != _size) {
          throw StateError('Reload the changed journal.');
        }
        if (_valid != _size) {
          await file.truncate(_valid);
          await file.setPosition(_valid);
        }
        await file.writeFrom(frame);
        await file.flush();
        _valid += frame.length;
        _size = _valid;
      } finally {
        await file.close();
      }
    } catch (_) {
      // If a flush failed the outcome is uncertain. Replay before retrying.
      _size = null;
      rethrow;
    } finally {
      _writers.remove(_file.path);
    }
  }
}
