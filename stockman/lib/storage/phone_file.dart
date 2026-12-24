import 'dart:convert';
import 'dart:io';

/// One line of a saved file, as it was written.
typedef Line = Map<String, Object?>;

/// A file on the phone that only grows. Each line is saved whole or not at all.
///
/// The end of a line says that it is complete. When the phone stops halfway, the half line is dropped
/// the next time. A complete line that can't be read is never skipped, because it may hold real work.
class PhoneFile {
  PhoneFile(this._file);

  final File _file;

  /// How long the file is, and how much of it is complete lines. Null until it was read.
  int? _length;
  int _complete = 0;

  /// Files being written now, so that two parts of the app never write at once.
  static final _busy = <String>{};

  Future<List<Line>> read() async {
    final bytes = await _file.exists() ? await _file.readAsBytes() : const <int>[];
    final complete = bytes.lastIndexOf(_newLine) + 1;
    final lines = <Line>[];
    for (final text in const LineSplitter().convert(_decode(bytes.sublist(0, complete)))) {
      lines.add(_parse(text, lines.length + 1));
    }
    _length = bytes.length;
    _complete = complete;
    return lines;
  }

  /// Returns when the lines are safely on the phone.
  Future<void> add(List<Line> lines) async {
    if (lines.isEmpty) return;
    if (_length == null) throw StateError('Read the file before writing to it.');
    if (!_busy.add(_file.path)) throw StateError('The file is already being written.');
    final bytes = utf8.encode(lines.map((line) => '${jsonEncode(line)}\n').join());
    try {
      final file = await _file.open(mode: FileMode.append);
      try {
        await file.lock(FileLock.exclusive);
        if (await file.length() != _length) throw StateError('The file changed. Read it again first.');
        await _write(file, bytes);
      } finally {
        await file.close();
      }
    } finally {
      _busy.remove(_file.path);
    }
  }

  Future<void> _write(RandomAccessFile file, List<int> bytes) async {
    try {
      if (_complete != _length) await _cut(file);
      await file.writeFrom(bytes);
      await file.flush();
      _length = _complete += bytes.length;
    } catch (_) {
      // The person hears that it was not saved, so nothing of it may stay. If that can't be done
      // either, the file has to be read again to know what is in it.
      _length = null;
      await _cut(file);
      _length = _complete;
      rethrow;
    }
  }

  /// Cuts off everything after the last complete line.
  Future<void> _cut(RandomAccessFile file) async {
    await file.truncate(_complete);
    await file.setPosition(_complete);
    await file.flush();
  }

  String _decode(List<int> bytes) {
    try {
      return utf8.decode(bytes);
    } on FormatException {
      throw DamagedFile(_file.path);
    }
  }

  Line _parse(String text, int number) {
    try {
      return jsonDecode(text) as Line;
    } catch (_) {
      throw DamagedFile(_file.path, line: number);
    }
  }

  static const _newLine = 10;
}

/// A complete line can't be read. The app stops here and changes nothing.
class DamagedFile implements Exception {
  const DamagedFile(this.path, {this.line});

  final String path;
  final int? line;

  @override
  String toString() => 'DamagedFile($path, line $line)';
}
