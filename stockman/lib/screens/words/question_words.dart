import '../../farm/answers.dart';
import '../../farm/cattle.dart';
import '../../farm/farm.dart';
import '../../farm/groups.dart';
import '../../farm/people.dart';
import '../../farm/questions.dart';
import '../../farm/record.dart';
import 'animal_words.dart';
import 'count_words.dart';
import 'day_words.dart';
import 'group_words.dart';

/// What two phones disagree on: Where is Group 3?
String questionWords(Farm farm, Question question) => switch (question.what) {
  What.camp => 'Where is ${groupNow(farm, question.of.first)}?',
  What.group when question.of.length > 1 => 'Which group are these ${cattleWords(question.of.length)} in?',
  What.group => 'Which group is ${tagNow(farm, question.of.first)} in?',
  _ => 'Which one is ${tagNow(farm, question.of.first)}?',
};

/// Who said something else: Anna and Ben both recorded this.
String whoAsks(Farm farm, Question question) {
  final names = {for (final record in question.records) farm.personName(record.person)};
  return switch (names.length) {
    // The same person, with two phones or on two accounts with one name.
    1 => '${names.single} recorded this on two phones',
    2 => '${namesWords(names)} both recorded this',
    _ => '${namesWords(names)} all recorded this',
  };
}

/// The answers to pick from, each with who said so and when.
List<({String choice, String title, String line})> answersTo(
  Farm farm,
  Question question, {
  required Day today,
}) => [
  for (final (index, choice) in question.choices.indexed)
    (
      choice: choice,
      title: switch (question.what) {
        What.camp => farm.campName(choice),
        What.group => groupNow(farm, choice),
        _ => _whatItIs(farm, choice),
      },
      line: [
        farm.personName(question.records[index].person),
        momentWords(question.records[index].at, today: today),
      ].join(', '),
    ),
  if (question.what == What.tag) (choice: oneAnimal, title: 'It is one animal', line: 'Added twice'),
];

/// How an answer stands in a history. When two people answered, only the first one counts.
(String, String) answerHistory(Farm farm, Record answer) {
  final counts = farm.answer(answer.answers!)!;
  return counts == answer
      ? (answerWords(farm, answer), 'Two phones disagreed')
      : ('A second answer', '${farm.personName(counts.person)} was first, so it does not count');
}

/// What an answer says: Group 3 is in Dam.
String answerWords(Farm farm, Record answer) {
  final Change(:of, :what, :to) = answer.changes.first;
  final many = answer.changes.length;
  switch (what) {
    case What.camp:
      return '${groupNow(farm, of)} is in ${farm.campName(to as String?)}';
    case What.group:
      final group = groupNow(farm, to! as String);
      return many == 1 ? '${tagNow(farm, of)} is in $group' : '${cattleWords(many)} are in $group';
    case What.sameAs:
      return '${tagNow(farm, to! as String)} is one animal';
    default:
      final keeps = answer.about.firstWhere((one) => answer.changes.every((change) => change.of != one));
      final by = farm.personName(farm.history(keeps).first.person);
      final what = _whatItIs(farm, keeps), hasBreed = farm.animal(keeps)?.breed?.name != null;
      return "${tagNow(farm, keeps)} is $by's ${hasBreed ? what : what.toLowerCase()}";
  }
}

String _whatItIs(Farm farm, String id) {
  final animal = farm.animal(id);
  return animal == null ? 'Animal' : animalWords(animal.kind, animal.breed?.name ?? '');
}

/// The name that a group has now, also when it is not on the farm any more.
String groupNow(Farm farm, String group) => groupTitle(farm.now(group, What.name) as String? ?? '');

String tagNow(Farm farm, String animal) => switch (farm.now(animal, What.tag)) {
  final String tag when tag.isNotEmpty => tag,
  _ => 'an animal without a tag',
};

/// The camp of a group, inside a sentence. While two phones disagree, both of them: Dam or House.
String campNow(Farm farm, Group group) {
  final camps = farm.campsInQuestion(group.id);
  return camps.isEmpty ? farm.campName(group.camp) : namesWords(camps.map(farm.campName), last: 'or');
}

/// Anna, Ben and Cara.
String namesWords(Iterable<String> names, {String last = 'and'}) =>
    names.length < 2 ? names.join() : '${names.take(names.length - 1).join(', ')} $last ${names.last}';
