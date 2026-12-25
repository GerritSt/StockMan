import '../../farm/checks.dart';
import '../../words/words.dart';
import '../words/check_words.dart';
import '../words/job_words.dart';

/// A weight that looks unusual counts only when the same one is typed again.
class TypedTwice {
  /// What was typed and looked unusual, in grams.
  final _unusual = <int>[];
  Check? _check;

  /// Whether [grams] must be typed again, because of what the [checks] say.
  bool asksAgain(List<Check> checks, int grams) {
    final check = checks.where((check) => check.typeAgain).firstOrNull;
    if (check == null || _unusual.lastOrNull == grams) return false;
    _unusual.add(grams);
    _check = check;
    return true;
  }

  void forget() {
    _unusual.clear();
    _check = null;
  }

  /// Why it must be typed again, or null.
  String? get words {
    if (_check == null) return null;
    if (_unusual.length == 1) return checkWords(_check!);
    final [first, last] = _unusual.sublist(_unusual.length - 2);
    return tr('First {number}, then {number2} kg. Read the scale once more.', {
      'number': numberWords(first / 1000),
      'number2': numberWords(last / 1000),
    });
  }
}
