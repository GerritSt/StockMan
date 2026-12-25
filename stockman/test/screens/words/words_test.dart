import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/breed.dart';
import 'package:stockman/farm/list/farmer_words.dart';
import 'package:stockman/farm/record.dart';
import 'package:stockman/screens/words/animal_words.dart';
import 'package:stockman/screens/words/count_words.dart';
import 'package:stockman/screens/words/day_words.dart';
import 'package:stockman/screens/words/group_words.dart';
import 'package:stockman/screens/words/question_words.dart';
import 'package:stockman/words/words.dart';

void main() {
  test('one animal is not one cattle', () {
    expect([cattleWords(0), cattleWords(1), cattleWords(12)], ['0 cattle', '1 animal', '12 cattle']);
    expect(
      [groupWords(1), groupWords(6), campWords(1), campWords(2)],
      ['1 group', '6 groups', '1 camp', '2 camps'],
    );
  });

  test('the last day without slaughter counts too, in every place it is said', () {
    const today = Day('2027-01-04');
    expect(lastDayWords(const Day('2027-01-07'), today: today), 'up to and including 7 Jan');
    expect(lastDayWords(const Day('2027-01-05'), today: today), 'up to and including tomorrow');
    // A list that came out of StockMan is known again, also one from before these words.
    expect(isOwnHeading('No slaughter until') && isOwnHeading('No slaughter up to and including'), isTrue);
  });

  test('an animal is called after its breed and kind', () {
    expect(
      [animalWords('cow'), animalWords('cow', 'Bonsmara × Angus'), animalWords(''), animalWords('', 'Nguni')],
      ['Cow', 'Bonsmara × Angus cow', 'Animal', 'Nguni animal'],
    );
  });

  test('a breed says the share of each part', () {
    final mixed = Breed.eighths({'Angus': 3, 'Bonsmara': 5});
    expect([Breed.pure('Nguni'), Breed.notSure, mixed, Breed.ofCalf(mixed, null)!].map(breedWords), [
      'Nguni',
      'Mixed, not sure',
      '⅝ Bonsmara, ⅜ Angus',
      '½ not known, 5/16 Bonsmara, 3/16 Angus',
    ]);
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
    expect(
      [words('2027-01-04'), words('2027-01-03'), words('2027-01-05')],
      ['Today', 'Yesterday', 'Tomorrow'],
    );
    expect([words('2027-01-02'), words('2026-12-14')], ['2 Jan', '14 Dec']);
    expect([words('2026-06-18'), words('2025-12-28')], ['18 Jun 2026', '28 Dec 2025']);
  });

  test('a moment of today has only its time', () {
    final at = DateTime(2026, 12, 24, 8, 5);
    expect(momentWords(at, today: const Day('2026-12-24')), '08:05');
    expect(momentWords(at, today: const Day('2026-12-26')), '24 Dec at 08:05');
  });

  test('names are put together as people say them', () {
    expect(
      [
        namesWords(['Ben']),
        namesWords(['Ben', 'Cara']),
        listWords(['Dam', 'Hill', 'House'], last: 'or'),
      ],
      ['Ben', 'Ben and Cara', 'Dam, Hill or House'],
    );
  });
}
