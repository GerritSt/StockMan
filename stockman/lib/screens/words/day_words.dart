import '../../farm/record.dart';

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

/// A day as the farmer reads it: Today, Yesterday, 14 Dec, or 14 Dec 2025 when it is another year.
String dayWords(Day day, {required Day today}) => switch (day.daysUntil(today)) {
  0 => 'Today',
  1 => 'Yesterday',
  _ => _date(day, today),
};

String _date(Day day, Day today) {
  final [year, month, date] = [for (final part in day.text.split('-')) int.parse(part)];
  final words = '$date ${_months[month - 1]}';
  return today.text.startsWith('${day.text.substring(0, 4)}-') ? words : '$words $year';
}
