import '../../farm/farm.dart';
import '../../farm/groups.dart';
import '../../farm/sessions.dart';
import 'count_words.dart';
import 'group_words.dart';
import 'job_words.dart';

/// A session is called after its groups: Group 1, Groups 1 and 2, or 4 groups. Cattle without a group can
/// have a session too.
String sessionName(Farm farm, Session session) {
  final names = [for (final id in session.groups) farm.group(id)?.name ?? ''];
  if (names.isEmpty) return 'Cattle without a group';
  if (names.length == 1) return groupTitle(names.single);
  if (names.length > 3 || names.any((name) => int.tryParse(name) == null)) return groupWords(names.length);
  return 'Groups ${names.take(names.length - 1).join(', ')} and ${names.last}';
}

/// The jobs of a session in one line, such as "weigh and vaccinate".
String jobsWords(Session session) => session.jobs.map((job) => jobTitle(job.id).toLowerCase()).join(' and ');

/// The same at the start of a line, such as "Weigh and vaccinate".
String jobsTitle(Session session) {
  final words = jobsWords(session);
  return words.isEmpty ? words : words[0].toUpperCase() + words.substring(1);
}

/// How many cattle have every job done or skipped.
int cattleDone(Session session) =>
    session.animals.where((animal) => !session.jobs.any((job) => session.toDo(animal, job))).length;

/// Such as "3 of 5 done".
String progressWords(Session session) => '${cattleDone(session)} of ${session.animals.length} done';
