import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/record.dart';
import 'package:stockman/screens/words/count_words.dart';
import 'package:stockman/screens/words/day_words.dart';
import 'package:stockman/screens/words/group_words.dart';

void main() {
  test('one animal is not one cattle', () {
    expect([cattleWords(0), cattleWords(1), cattleWords(12)], ['0 cattle', '1 animal', '12 cattle']);
    expect(
      [groupWords(1), groupWords(6), campWords(1), campWords(2)],
      ['1 group', '6 groups', '1 camp', '2 camps'],
    );
  });

  test('a group with only a number is called Group', () {
    expect([groupTitle('1'), groupTitle('12'), groupTitle('Weaners')], ['Group 1', 'Group 12', 'Weaners']);
  });

  test('a month on a bottle has its year', () {
    expect([monthWords('2027-06'), monthWords('2026-12')], ['Jun 2027', 'Dec 2026']);
  });

  test('a day says its year only when it is another year', () {
    const today = Day('2027-01-04');
    String words(String day) => dayWords(Day(day), today: today);
    expect([words('2027-01-04'), words('2027-01-03'), words('2027-01-05')], ['Today', 'Yesterday', '5 Jan']);
    expect([words('2027-01-02'), words('2026-12-14')], ['2 Jan', '14 Dec 2026']);
  });
}
