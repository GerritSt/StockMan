import 'afrikaans.dart';
import 'farm_words.dart';

/// The languages of the app, each by its own name.
enum Language {
  english('English', 'en'),
  afrikaans('Afrikaans', 'af');

  const Language(this.title, this.code);

  final String title;

  /// How a phone calls it.
  final String code;

  static Language? of(String? code) => values.where((one) => one.code == code).firstOrNull;
}

/// The language that every text is read in now. Only the app changes it, and then draws every page again.
Language language = Language.english;

/// One text of the app in the language of this person. The code always has the English, and `afrikaans/`
/// has the Afrikaans beside it. A text that is missing there stays English, and a test fails.
///
/// What changes in a sentence stands between { and }, so each language can put it in its own place:
/// `tr('Move {group} to {camp}', {'group': 'Group 1', 'camp': 'River'})`. When one English text needs two
/// Afrikaans ones, a word after | says which: `tr('Found|dead')`. Nobody sees that word.
String tr(String english, [Map<String, Object?> inside = const {}]) {
  final text = _find(english) ?? english.split('|').first;
  if (inside.isEmpty) return text;
  return text.replaceAllMapped(_place, (place) {
    return inside.containsKey(place[1]) ? '${inside[place[1]]}' : place[0]!;
  });
}

/// A ready answer that is saved in a record, such as Lame or Wrong animal. The record always keeps the English,
/// so two phones in two languages mean the same. What someone typed stays as it was typed.
String said(String saved) {
  if (language == Language.english) return saved;
  // A ready answer can have a note behind it.
  final comma = saved.indexOf(', ');
  final first = comma < 0 ? saved : saved.substring(0, comma);
  if (!readyAnswers.contains(first)) return saved;
  return '${tr(first)}${comma < 0 ? '' : saved.substring(comma)}';
}

/// Everything that [said] knows. These words are in records for good, so never change one.
const readyAnswers = {
  'Lame', 'Eye', 'Wound', 'Cough', //
  'Lost', 'Damaged', 'Wrong',
  'Needs review', 'Animal absent', 'No horns', 'Later',
  'Entered wrong', 'Checked again', 'Wrong animal', 'Tapped by mistake',
  'Filled in wrong', 'Did not happen', 'Entered twice',
  'Started by mistake', 'Only trying it out',
  'Missing', 'Sold', 'Died',
  'Hoof', 'Udder', 'Inspected', 'Photo removed',
};

/// With a capital in front. The one of ’n koei goes on the word behind it: ’n Koei.
String capital(String words) {
  final at = words.startsWith('’n ') && words.length > 3 ? 3 : 0;
  if (words.isEmpty) return words;
  return words.substring(0, at) + words[at].toUpperCase() + words.substring(at + 1);
}

/// Without its capital, for inside a sentence.
String small(String words) => words.isEmpty ? words : words[0].toLowerCase() + words.substring(1);

/// A, B and C. With [last] as or: A, B or C.
String listWords(Iterable<String> names, {String last = 'and'}) =>
    names.length < 2 ? names.join() : '${names.take(names.length - 1).join(', ')} ${tr(last)} ${names.last}';

final _place = RegExp(r'\{(\w+)\}');

String? _find(String english) => language == Language.afrikaans ? _afrikaans[english] : null;

/// The Afrikaans with the farm words filled in, once for as long as the app runs.
final _afrikaans = {
  for (final MapEntry(key: english, value: text) in afrikaans.entries) english: withFarmWords(text),
};

/// Puts the farm words in a text: [group] becomes groep, and [Group] becomes Groep.
String withFarmWords(String text) => text.replaceAllMapped(RegExp(r'\[(\w)(\w*)\]'), (found) {
  final word = farmWords['${found[1]!.toLowerCase()}${found[2]}'];
  if (word == null) return found[0]!;
  return found[1] == found[1]!.toUpperCase() ? capital(word) : word;
});
