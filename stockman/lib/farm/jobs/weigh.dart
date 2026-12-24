import '../record.dart';
import 'job.dart';

class Weigh extends Job {
  const Weigh();

  /// Whole grams, so that nothing is ever lost by rounding.
  static const grams = 'grams';

  @override
  String get id => 'weigh';

  @override
  List<Part> get parts => const [Part(grams, Asks.weight)];

  @override
  num result(Data data) => (data[grams] as int) / 1000;

  @override
  String get unit => 'kg';

  /// Reads what was typed, with a comma or a point. Null when it is not a weight.
  static int? gramsFrom(String typed) {
    final match = RegExp(r'^(\d{1,4})(?:[.,](\d))?$').firstMatch(typed.trim());
    if (match == null) return null;
    final grams = int.parse(match[1]!) * 1000 + int.parse(match[2] ?? '0') * 100;
    return grams == 0 ? null : grams;
  }
}
