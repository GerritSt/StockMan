import '../farm.dart';
import '../record.dart';
import 'job.dart';

/// A look over the animal. What must be looked at again says where.
class Inspect extends Job {
  const Inspect();

  static const state = 'state', part = 'part', note = 'note';
  static const ok = 'ok', checkAgain = 'check-again';

  @override
  String get id => 'inspect';

  @override
  List<Part> get parts => const [
    Part(state, Asks.choice, choices: [ok, checkAgain]),
    Part(part, Asks.choice, choices: ['hoof', 'eye', 'udder', 'other'], after: checkAgain),
    Part(note, Asks.note, after: checkAgain, optional: true),
  ];

  /// What must be looked at again shows up tomorrow. OK changes nothing, so what a treatment asked to look at
  /// stays.
  @override
  List<Change> changes(Farm farm, String animal, Data data, Day on) => [
    if (data[state] == checkAgain)
      Change(animal, What.check, {
        'why': switch (data[part]) {
          'hoof' => 'Hoof',
          'eye' => 'Eye',
          'udder' => 'Udder',
          _ => data[note] ?? 'Inspected',
        },
        'on': on.plus(1).text,
      }),
  ];

  @override
  Object? result(Data data) => data;
}
