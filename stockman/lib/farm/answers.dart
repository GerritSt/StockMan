import 'farm_book.dart';
import 'people.dart';
import 'problems.dart';
import 'questions.dart';

/// Pick this for a tag when it is one animal that both phones added.
const oneAnimal = 'one-animal';

extension Answers on FarmBook {
  /// Answers a question with one of its choices, or with [oneAnimal].
  ///
  /// When someone else was first, nothing is saved. Two people can still answer at the same moment. Then the
  /// one that reaches the online service first counts.
  Future<void> answerQuestion(String id, String choice) => save(Act.answerQuestions, (farm) {
    final question = farm.questions.where((one) => one.id == id).firstOrNull;
    if (question == null) throw FarmProblem.alreadyDone;
    return Entry(
      'question-answered',
      about: question.of,
      changes: choice == oneAnimal ? question.answerOneAnimal : question.answer(choice),
      answers: id,
    );
  });
}
