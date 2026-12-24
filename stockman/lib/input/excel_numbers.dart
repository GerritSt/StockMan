/// Shows a number the way the cell in Excel shows it: 17 as 0017, or 45356 as a date.
///
/// Excel keeps only the number and, apart from it, a pattern such as `0000` or `dd/mm/yyyy`.
String shownNumber(String value, String pattern, {bool from1904 = false}) {
  final number = num.tryParse(value);
  if (number == null) return value;
  // A pattern can have other parts for negative numbers and zero. The first one is for all the rest.
  final shape = pattern.split(';').first;
  final bare = shape.replaceAll(_quoted, '').replaceAll(_brackets, '').toLowerCase();
  if (_date.hasMatch(bare)) return _shownDate(number, bare, from1904: from1904);

  final plain = _plain(number);
  if (number < 0 || !_digits.hasMatch(bare) || bare.contains('%') || bare.contains('e+')) return plain;
  // What stands before and after the digits, such as the C- of C-01.
  final first = shape.indexOf(_digits), last = shape.lastIndexOf(_digits);
  final before = _literal(shape.substring(0, first)), after = _literal(shape.substring(last + 1));
  final whole = bare.split('.').first, zeros = '0'.allMatches(whole).length;
  return '$before${number is int || number == number.truncate() ? plain.padLeft(zeros, '0') : plain}$after'
      .trim();
}

/// The patterns that Excel knows by number and doesn't write down in the file.
String builtInPattern(int id) => switch (id) {
  >= 14 && <= 17 || 22 || >= 27 && <= 36 || >= 50 && <= 58 => id == 17 ? 'mmm-yy' : 'dd/mm/yyyy',
  >= 18 && <= 21 || >= 45 && <= 47 => 'h:mm',
  _ => 'General',
};

final _quoted = RegExp(r'"[^"]*"|\\.|_.|\*.');
final _brackets = RegExp(r'\[[^\]]*\]');
final _date = RegExp(r'[yd]|^(?=[^0#]*m)[^0#]*$');
final _digits = RegExp('[0#?]');

/// 348.5 stays as it is. A long number such as 982000123456789 is written in full.
String _plain(num number) {
  if (number is int) return '$number';
  if (number == number.truncate() && number.abs() < 1e15) return '${number.toInt()}';
  // Excel keeps 15 digits. The rest is noise, such as 0.30000000000000004.
  final short = double.parse(number.toStringAsPrecision(15));
  return short == short.truncate() && short.abs() < 1e15 ? '${short.toInt()}' : '$short';
}

String _literal(String part) => part
    .replaceAll(_brackets, '')
    .replaceAllMapped(RegExp(r'"([^"]*)"|\\(.)|_.|\*.|[#,]'), (match) => match[1] ?? match[2] ?? '')
    .replaceAll('General', '');

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

/// A pattern without a day shows only the month or the year. Then only that is known.
String _shownDate(num number, String pattern, {required bool from1904}) {
  if (number < 1 || number > 100000) return _plain(number);
  final day = DateTime.utc(
    from1904 ? 1904 : 1899,
    from1904 ? 1 : 12,
    from1904 ? 1 : 30,
  ).add(Duration(days: number.floor()));
  if (pattern.contains('d')) return day.toIso8601String().substring(0, 10);
  return pattern.contains('m') ? '${_months[day.month - 1]} ${day.year}' : '${day.year}';
}
