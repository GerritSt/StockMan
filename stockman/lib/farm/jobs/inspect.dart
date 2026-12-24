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

  @override
  Object? result(Data data) => data;
}
