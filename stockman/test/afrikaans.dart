import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/screens/words/count_words.dart';
import 'package:stockman/words/afrikaans.dart';
import 'package:stockman/words/words.dart';

/// What the tests write in English, as it stands on the screen in the language of now: "Group 2" becomes
/// "Groep 2", and "Dip 5 cattle" becomes "Dip 5 beeste".
String inThisLanguage(String english) {
  if (language == Language.english) return english;
  if (RegExp(r'^Group (\w+)$').firstMatch(english) case final group?) {
    return tr('Group {name}', {'name': group[1]});
  }
  if (RegExp(r'^(\w+) (\d+) (cattle|animal)$').firstMatch(english) case final work?) {
    return tr('${work[1]} {cattle}', {'cattle': cattleWords(int.parse(work[2]!))});
  }
  if (RegExp(r'^Make Group (\w+)$').firstMatch(english) case final group?) {
    return tr('Make {group}', {
      'group': tr('Group {name}', {'name': group[1]}),
    });
  }
  if (RegExp(r'^Mark (\w+) as missing$').firstMatch(english) case final animal?) {
    return tr('Mark {who} as missing', {'who': animal[1]});
  }
  if (RegExp(r'^Record the death of (\w+)$').firstMatch(english) case final animal?) {
    return tr('Record the death of {who}', {'who': animal[1]});
  }
  if (RegExp(r'^Yes, (\w+) died$').firstMatch(english) case final animal?) {
    return tr('Yes, {who} died', {'who': animal[1]});
  }
  return tr(english);
}

/// The texts on the screen that the app has in Afrikaans, but shows in English. Empty in English.
List<String> leftInEnglish(WidgetTester tester) => language == Language.english
    ? const []
    : [
        for (final text in tester.widgetList<Text>(find.byType(Text)))
          if (text.data case final words? when afrikaans.containsKey(words) && tr(words) != words)
            if (!_alsoAfrikaans.contains(words)) words,
      ];

/// Words that are both, such as Of on a button of the breeds.
const _alsoAfrikaans = <String>{};
