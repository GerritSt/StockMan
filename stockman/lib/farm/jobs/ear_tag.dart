import '../record.dart';
import 'job.dart';

/// Looks whether the ear tag can still be read. Giving a new one is something else.
class CheckEarTag extends Job {
  const CheckEarTag();

  static const state = 'state';
  static const readable = 'readable', damaged = 'damaged', missing = 'missing';

  @override
  String get id => 'ear-tag';

  @override
  List<Part> get parts => const [
    Part(state, Asks.choice, choices: [readable, damaged, missing]),
  ];

  @override
  Object? result(Data data) => data;
}
