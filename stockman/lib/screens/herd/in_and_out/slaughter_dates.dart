import '../../../farm/cattle.dart';
import '../../../farm/farm.dart';
import '../../../farm/in_and_out.dart';
import '../../../farm/record.dart';
import '../../../words/words.dart';
import '../../words/count_words.dart';
import '../../words/day_words.dart';

/// One line for each day until which some of [cattle] may not be slaughtered, seen from the day [on] which
/// they are sold: "0008, 0011: no slaughter until 30 Dec". The nearest day first.
List<String> slaughterLines(Farm farm, List<String> cattle, {required Day on, required Day today}) {
  final byDay = <Day, List<Animal>>{};
  for (final id in farm.notForSlaughter(cattle, on)) {
    final animal = farm.animal(id)!;
    byDay.putIfAbsent(animal.noSlaughterUntil!, () => []).add(animal);
  }
  return [
    for (final day in byDay.keys.toList()..sort((a, b) => a.isAfter(b) ? 1 : -1))
      tr('{who}: no slaughter {until}', {'who': _who(byDay[day]!), 'until': _until(day, today)}),
  ];
}

String _who(List<Animal> cattle) => cattle.length > 6 || cattle.any((animal) => animal.tag.isEmpty)
    ? cattleWords(cattle.length)
    : cattle.map((animal) => animal.tag).join(', ');

String _until(Day day, Day today) => day == today ? tr('today') : lastDayWords(day, today: today);
