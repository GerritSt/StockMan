import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/record.dart';
import 'package:stockman/farm/undo.dart';
import 'package:stockman/screens/look/ear_tag.dart';
import 'package:stockman/screens/words/count_words.dart';
import 'package:stockman/screens/words/day_words.dart';
import 'package:stockman/screens/words/job_words.dart';
import 'package:stockman/words/afrikaans.dart';
import 'package:stockman/words/afrikaans/medicine.dart';
import 'package:stockman/words/farm_words.dart';
import 'package:stockman/words/words.dart';

/// Every English text between the brackets of tr( ) and fileColumn( ), also when there are two to choose from.
Set<String> textsIn(String code) {
  final texts = <String>{};
  for (final start in RegExp(r'\b(tr|fileColumn)\(').allMatches(code)) {
    var at = start.end, depth = 0;
    while (true) {
      final sign = code[at];
      if (sign == "'") {
        final end = RegExp(r"(?:[^'\\]|\\.)*'").matchAsPrefix(code, at + 1)!.end;
        final text = code.substring(at + 1, end - 1);
        // Another text is put together in here, or it is only compared.
        final compared = code.substring(0, at).trimRight().endsWith('==');
        if (!compared && !text.contains(r'$')) texts.add(text.replaceAll(r"\'", "'"));
        at = end;
        continue;
      }
      if ('([{'.contains(sign)) depth++;
      if (')]}'.contains(sign) && depth-- == 0) break;
      if (sign == ',' && depth == 0 && start[1] == 'tr') break;
      at++;
    }
  }
  return texts;
}

void main() {
  tearDown(() => language = Language.english);

  final inCode = {
    for (final file in Directory('lib').listSync(recursive: true).whereType<File>())
      if (file.path.endsWith('.dart') && !file.path.replaceAll(r'\', '/').contains('lib/words/'))
        ...textsIn(file.readAsStringSync()),
  };

  test('every text of the app has its Afrikaans', () {
    expect(inCode, contains('Your herd, on your phone.'));
    // What stands in a record or comes from a list in the code.
    final others = {
      ...readyAnswers,
      ...reasonsToTakeBack,
      ...animalKinds,
      ...tagColours.keys,
      'heifer calf',
      'bull calf', //
      'and', 'or', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    };
    expect({...inCode, ...others}.difference(afrikaans.keys.toSet()), isEmpty);
  });

  test('a sentence in Afrikaans has the same numbers and names in it', () {
    Set<String> places(String text) => {for (final one in RegExp(r'\{\w+\}').allMatches(text)) one[0]!};
    for (final MapEntry(key: english, value: text) in afrikaans.entries) {
      expect(places(text), places(english), reason: english);
    }
  });

  test('every farm word that a sentence asks for is there, and every one is used', () {
    final asked = <String>{};
    for (final text in afrikaans.values) {
      expect(withFarmWords(text), isNot(contains('[')), reason: text);
      for (final word in RegExp(r'\[(\w)(\w*)\]').allMatches(text)) {
        asked.add('${word[1]!.toLowerCase()}${word[2]}');
      }
    }
    expect(farmWords.keys.toSet().difference(asked), isEmpty);
  });

  test('a sentence puts what changes in its own place, and a farm word gets its capital', () {
    language = Language.afrikaans;
    expect(tr('Move {group} to {camp}', {'group': 'Groep 1', 'camp': 'Rivier'}), 'Skuif Groep 1 na Rivier');
    final group = farmWords['group']!;
    expect(withFarmWords('[Group] een, [group] twee'), '${capital(group)} een, $group twee');
    expect(capital('’n koei'), '’n Koei');
    // A name of a farmer can look like a place in a sentence. It stays as it was typed.
    expect(tr('Call it {name}', {'name': '{camp}'}), 'Noem dit {camp}');
  });

  test('a record keeps the English, and only a ready answer is shown in Afrikaans', () {
    language = Language.afrikaans;
    expect(said('Lame'), 'Kreupel');
    expect(said('Needs review, limps'), 'Kyk weer hierna, limps');
    expect(said('Jumped the fence'), 'Jumped the fence');
    language = Language.english;
    expect(said('Lame'), 'Lame');
  });

  test('a text about medicine says the same numbers, units and days in both languages', () {
    final today = Day('2027-01-04');
    // Each filled in as the app does it, in the language of now.
    String said(String text) {
      final last = lastDayWords(Day('2027-01-07'), today: today);
      final vaccine = jobResult('vaccinate');
      return tr(text, {
        'day': switch (text) {
          'up to and including {day}' => dayWords(Day('2027-01-07'), today: today),
          '. {day} of another dose stays' => dayInside(dayWords(Day('2027-01-09'), today: today)),
          'Already had {medicine} {day}' => tr('on {day}', {
            'day': dayWords(Day('2026-12-14'), today: today),
          }),
          final other when other.contains('weighed') => dayInside(dayWords(today, today: today)),
          _ => last,
        },
        'until': last,
        'stays': '',
        'who': '0017',
        'tag': '0017',
        'buyers': 'Sample Auction',
        'cattle': cattleWords(2),
        'medicine': 'Sample LA',
        'product': small(vaccine),
        'job': vaccine,
        'dose': tr('{ml} each', {'ml': mlWords(2000)}),
        'ml': mlWords(6500),
        'number': 6,
        'number2': 312,
        'kg': 50,
        'label': 21,
        'days': 21,
        'month': monthWords('2026-11'),
        'months': monthsWords(6),
        'age': monthsWords(4),
      });
    }

    const months = {'Mrt': 'Mar', 'Mei': 'May', 'Sept': 'Sep', 'Okt': 'Oct', 'Des': 'Dec'};
    List<String> facts(String text) => [
      for (final one in RegExp(r'[0-9]+(?:\.[0-9]+)?|\bml\b|\bkg\b|\b(?:Jan|Nov|Dec|Des)\b').allMatches(text))
        months[one[0]] ?? one[0]!,
    ]..sort();
    final list = StringBuffer();
    for (final text in medicineInAfrikaans.keys) {
      language = Language.english;
      final english = said(text);
      language = Language.afrikaans;
      final afrikaans = said(text);
      expect(facts(afrikaans), facts(english), reason: '$english / $afrikaans');
      expect('$english$afrikaans', isNot(contains('{')), reason: text);
      list.writeln('$english\t$afrikaans');
    }
    final file = Platform.environment['STOCKMAN_MEDICINE_LIST'];
    if (file != null) File(file).writeAsStringSync('$list');
  });
}
