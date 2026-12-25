import '../../farm/record.dart';
import '../../words/words.dart';

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

/// Jan to Dec, as short as they stand in the app. [month] is 1 to 12.
String shortMonth(int month) => tr(_months[month - 1]);

/// A day as the farmer reads it: Today, Yesterday, Tomorrow or 14 Dec. The year comes with it only when it is
/// another year and more than half a year away, so that on 4 January last week is still 28 Dec.
String dayWords(Day day, {required Day today}) => switch (day.daysUntil(today)) {
  -1 => tr('Tomorrow'),
  0 => tr('Today'),
  1 => tr('Yesterday'),
  _ => _date(day, today),
};

/// A day in the middle of a sentence: today, yesterday, tomorrow, or 14 Dec. The first letter of a month stays.
String dayInside(String day) =>
    {tr('Today'), tr('Yesterday'), tr('Tomorrow')}.contains(day) ? day.toLowerCase() : day;

/// A month as it stands on a bottle: 2027-06 becomes Jun 2027.
String monthWords(String month) => '${shortMonth(int.parse(month.substring(5, 7)))} ${month.substring(0, 4)}';

String _date(Day day, Day today) {
  final [year, month, date] = [for (final part in day.text.split('-')) int.parse(part)];
  final words = '$date ${shortMonth(month)}';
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
  return day == today
      ? timeWords(at)
      : tr('{day} at {time}', {'day': dayWords(day, today: today), 'time': timeWords(at)});
}

/// The last day that an animal may not be slaughtered. "Until 7 Jan" can be read as fine on the 7th, and it is
/// not. So every page and file says it with these words.
String lastDayWords(Day day, {required Day today}) {
  return tr('up to and including {day}', {'day': dayInside(dayWords(day, today: today))});
}
