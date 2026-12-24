import 'cattle.dart';
import 'farm.dart';
import 'record.dart';

/// Two phones changed the same thing without knowing of each other. Both records stay until a farmer or
/// foreman answers. See docs/architecture/sharing.md, When two phones disagree.
class Question {
  const Question({
    required this.id,
    required this.what,
    required this.of,
    required this.records,
    this.choices = const [],
  });

  /// The same on every phone, so that the first answer closes it everywhere.
  final String id;

  /// [What.camp], [What.group] or [What.tag].
  final String what;

  /// The group, or the animals it is about. For a tag, the animals that have the same one.
  final List<String> of;

  /// Who said so and when. Each belongs to the choice at the same place.
  final List<Record> records;

  /// What to pick from: the camps, the groups, or for a tag the animal that keeps it.
  final List<String> choices;

  /// What is different after this choice. Save it as one record, with [id] as its `answers`.
  ///
  /// For a tag, the other animals stay in the herd and wait for a new one.
  List<Change> answer(String choice) => [
    if (what == What.tag)
      for (final animal in of.where((animal) => animal != choice)) Change(animal, What.tag, '')
    else
      for (final thing in of) Change(thing, what, choice),
  ];

  /// The other answer for a tag: it is one animal, added twice. Its history becomes one.
  List<Change> get answerOneAnimal => [
    for (final twin in of.skip(1)) ...[Change(twin, What.sameAs, of.first), Change(twin, What.left, 'same')],
  ];
}

extension Questions on Farm {
  /// Questions that nobody answered yet.
  List<Question> get questions => worked(
    'questions',
    () => [
      ..._disagreements(What.camp, all(Type.group)),
      ..._disagreements(What.group, all(Type.animal)),
      ..._sameTags,
    ],
  );

  /// The camps that people disagree on for this group, or none. Until someone answers, all are shown.
  List<String> campsInQuestion(String group) => [
    for (final question in questions)
      if (question.what == What.camp && question.of.contains(group)) ...question.choices,
  ];

  /// Whether this animal should be marked To check.
  bool isInQuestion(String animal) =>
      questions.any((question) => question.what != What.camp && question.of.contains(animal));

  /// Cattle that were sorted together on both phones make one question, not one for each animal.
  Iterable<Question> _disagreements(String what, Iterable<String> things) {
    final questions = <String, Question>{};
    for (final thing in things) {
      final last = _unaware(changes(thing, what));
      final choices = <String, Record>{
        for (final standing in last)
          if (standing.to != null) standing.to! as String: standing.record,
      };
      if (choices.length < 2) continue;
      final records = [for (final standing in last) standing.record.id]..sort();
      final id = [what, ...records, ...choices.keys.toList()..sort()].join(' ');
      questions[id] = Question(
        id: id,
        what: what,
        of: [...?questions[id]?.of, thing],
        records: choices.values.toList(),
        choices: choices.keys.toList(),
      );
    }
    return questions.values;
  }

  /// The changes that no later one knew of. With one phone, or with phones that knew of each other, only the
  /// last one is left.
  List<Standing> _unaware(List<Standing> standing) => standing.length < 2
      ? standing
      : [
          for (final one in standing)
            if (!standing.any((other) => other != one && other.record.knew(one.record))) one,
        ];

  /// Adding a tag that is in the herd is refused, so the same tag twice always came from two phones.
  Iterable<Question> get _sameTags sync* {
    final byTag = <String, List<String>>{};
    for (final animal in cattle) {
      if (animal.tag.isNotEmpty) (byTag[animal.tag] ??= []).add(animal.id);
    }
    for (final animals in byTag.values) {
      if (animals.length < 2) continue;
      animals.sort();
      yield Question(
        id: [What.tag, ...animals].join(' '),
        what: What.tag,
        of: animals,
        records: [for (final animal in animals) changes(animal, What.tag).last.record],
        choices: animals,
      );
    }
  }
}
