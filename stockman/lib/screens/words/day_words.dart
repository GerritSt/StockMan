import '../../farm/record.dart';

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

/// A day as the farmer reads it: Today, Yesterday, Tomorrow or 14 Dec. The year comes with it only when it is
/// another year and more than half a year away, so that on 4 January last week is still 28 Dec.
String dayWords(Day day, {required Day today}) => switch (day.daysUntil(today)) {
  -1 => 'Tomorrow',
  0 => 'Today',
  1 => 'Yesterday',
  _ => _date(day, today),
};

/// A month as it stands on a bottle: 2027-06 becomes Jun 2027.
String monthWords(String month) =>
    '${_months[int.parse(month.substring(5, 7)) - 1]} ${month.substring(0, 4)}';

String _date(Day day, Day today) {
  final [year, month, date] = [for (final part in day.text.split('-')) int.parse(part)];
  final words = '$date ${_months[month - 1]}';
  final sameYear = today.text.startsWith('${day.text.substring(0, 4)}-');
  return sameYear || day.daysUntil(today).abs() <= 180 ? words : '$words $year';
}

/// The time on the clock of this phone, such as 14:05.
String timeWords(DateTime at) {
  final here = at.toLocal();
  return '${'${here.hour}'.padLeft(2, '0')}:${'${here.minute}'.padLeft(2, '0')}';
}

/// When something was saved: 14:05 today, or 14 Dec at 14:05.
String momentWords(DateTime at, {required Day today}) {
  final day = Day.of(at.toLocal());
  return day == today ? timeWords(at) : '${dayWords(day, today: today)} at ${timeWords(at)}';
}

/// The last day that an animal may not be slaughtered. "Until 7 Jan" can be read as fine on the 7th, and it is
/// not. So every page and file says it with these words.
String lastDayWords(Day day, {required Day today}) {
  final words = dayWords(day, today: today);
  final inside = const {'Today', 'Yesterday', 'Tomorrow'}.contains(words) ? words.toLowerCase() : words;
  return 'up to and including $inside';
}
