import '../record.dart';
import 'job.dart';

/// How fat an animal is, from 1 for thin to 5 for fat.
class Condition extends Job {
  const Condition();

  static const score = 'score';

  @override
  String get id => 'condition';

  @override
  List<Part> get parts => const [
    Part(score, Asks.choice, choices: [1, 2, 3, 4, 5]),
  ];

  @override
  num result(Data data) => data[score] as int;
}
