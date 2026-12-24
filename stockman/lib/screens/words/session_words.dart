import '../../farm/farm.dart';
import '../../farm/groups.dart';
import '../../farm/sessions.dart';
import 'count_words.dart';
import 'group_words.dart';

/// A session is called after its groups: Group 1, Groups 1 and 2, or 4 groups. Cattle without a group can
/// have a session too.
String sessionName(Farm farm, Session session) {
  final names = [for (final id in session.groups) farm.group(id)?.name ?? ''];
  if (names.isEmpty) return 'Cattle without a group';
  if (names.length == 1) return groupTitle(names.single);
  if (names.length > 3 || names.any((name) => int.tryParse(name) == null)) return groupWords(names.length);
  return 'Groups ${names.take(names.length - 1).join(', ')} and ${names.last}';
}
