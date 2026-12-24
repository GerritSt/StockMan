import 'farm.dart';
import 'record.dart';

/// Two phones changed the same thing without knowing of each other. Both records stay until a farmer or
/// foreman answers. See docs/architecture/sharing.md, When two phones disagree.
class Question {
  const Question({required this.id, required this.what, required this.of, required this.records});

  /// The same on every phone, so that the first answer closes it everywhere.
  final String id;

  /// [What.camp], [What.group] or [What.tag].
  final String what;

  /// The group or animal it is about. For a tag, the two animals.
  final List<String> of;
  final List<Record> records;
}

extension Questions on Farm {
  /// Questions that nobody answered yet.
  List<Question> get questions => const [];
}
