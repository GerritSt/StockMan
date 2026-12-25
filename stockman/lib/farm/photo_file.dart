import 'dart:typed_data';

import 'problems.dart';

/// The same picture without what the phone wrote beside it: the place, the time, and the phone itself.
///
/// A photo with its place shows where the herd stands, and a record can never be wiped. Only which side is up
/// stays, because the picture lies on its side without it.
Uint8List withoutPlace(Uint8List photo) {
  try {
    if (_starts(photo, const [0xFF, 0xD8])) return _jpeg(photo);
    if (_starts(photo, _pngStart)) return _png(photo);
  } on RangeError {
    // It ends halfway.
  }
  throw FarmProblem.photoNotRead;
}

bool _starts(Uint8List bytes, List<int> with_) {
  if (bytes.length < with_.length) return false;
  for (final (index, byte) in with_.indexed) {
    if (bytes[index] != byte) return false;
  }
  return true;
}

/// A JPEG is a row of parts, each with its length. The picture itself has no length and goes on until a next
/// part starts.
Uint8List _jpeg(Uint8List photo) {
  final parts = BytesBuilder(copy: false);
  var up = 1, at = 2;
  while (true) {
    if (photo[at] != 0xFF) throw RangeError.index(at, photo);
    while (photo[at] == 0xFF) {
      at++;
    }
    final kind = photo[at++];
    if (kind == _end) break;
    final length = photo[at] << 8 | photo[at + 1];
    final part = Uint8List.sublistView(photo, at, at + length);
    at += length;
    if (_isBeside(kind)) {
      if (kind == _exif) up = _sideUp(part) ?? up;
      continue;
    }
    parts
      ..add([0xFF, kind])
      ..add(part);
    if (kind != _picture) continue;
    final from = at;
    while (photo[at] != 0xFF || photo[at + 1] == 0 || (photo[at + 1] >= 0xD0 && photo[at + 1] <= 0xD7)) {
      at++;
    }
    parts.add(Uint8List.sublistView(photo, from, at));
  }
  return (BytesBuilder(copy: false)
        ..add(const [0xFF, 0xD8])
        ..add(up == 1 ? const [] : _onlySideUp(up))
        ..add(parts.takeBytes())
        ..add(const [0xFF, _end]))
      .takeBytes();
}

const _end = 0xD9, _picture = 0xDA, _exif = 0xE1;

/// What programs and phones write beside the picture, and comments. The colours of the picture need 0xE0, 0xE2
/// and 0xEE.
bool _isBeside(int kind) => kind == 0xFE || kind >= 0xE1 && kind <= 0xEF && kind != 0xE2 && kind != 0xEE;

/// Which side is up, from 1 to 8. Null when the part doesn't say.
int? _sideUp(Uint8List part) {
  // Its length, "Exif" and two zeros come first.
  const start = 8;
  if (part.length < start + 8 || String.fromCharCodes(part, 2, 6) != 'Exif') return null;
  final facts = ByteData.sublistView(part, start);
  final order = facts.getUint8(0) == 0x49 ? Endian.little : Endian.big;
  final list = facts.getUint32(4, order);
  if (list + 2 > facts.lengthInBytes) return null;
  final many = facts.getUint16(list, order);
  for (var one = list + 2; one < list + 2 + many * 12 && one + 12 <= facts.lengthInBytes; one += 12) {
    if (facts.getUint16(one, order) != 0x0112) continue;
    final side = facts.getUint16(one + 8, order);
    return side >= 1 && side <= 8 ? side : null;
  }
  return null;
}

List<int> _onlySideUp(int side) => [
  0xFF, _exif, 0, 34, ...'Exif'.codeUnits, 0, 0, //
  ...'MM'.codeUnits, 0, 42, 0, 0, 0, 8, 0, 1,
  0x01, 0x12, 0, 3, 0, 0, 0, 1, 0, side, 0, 0,
  0, 0, 0, 0,
];

const _pngStart = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A];

/// A PNG, such as a picture of a screen, is a row of parts with a length, a name and a check.
Uint8List _png(Uint8List photo) {
  final parts = BytesBuilder(copy: false)..add(_pngStart);
  final lengths = ByteData.sublistView(photo);
  for (var at = _pngStart.length; ;) {
    final name = String.fromCharCodes(photo, at + 4, at + 8), next = at + 12 + lengths.getUint32(at);
    if (!const {'eXIf', 'tEXt', 'zTXt', 'iTXt', 'tIME'}.contains(name)) {
      parts.add(Uint8List.sublistView(photo, at, next));
    }
    if (name == 'IEND') return parts.takeBytes();
    at = next;
  }
}
