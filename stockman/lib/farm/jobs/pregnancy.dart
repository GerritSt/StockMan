import '../farm.dart';
import '../record.dart';
import 'job.dart';

class Pregnancy extends Job {
  const Pregnancy();

  static const state = 'state';
  static const pregnant = 'pregnant', notPregnant = 'not-pregnant', unsure = 'unsure';

  /// The month in which the calf is due, such as 2027-06.
  static const due = 'due';

  @override
  String get id => 'pregnancy';

  @override
  List<Part> get parts => const [
    Part(state, Asks.choice, choices: [pregnant, notPregnant, unsure]),
    Part(due, Asks.month, after: pregnant, optional: true),
  ];

  @override
  bool isFor(Farm farm, String animal) => const {'cow', 'heifer'}.contains(farm.now(animal, What.kind));

  @override
  Object? result(Data data) => data;
}
