import '../farm.dart';
import '../record.dart';

/// Something that is done to an animal at the crush. Each job is one file in this folder.
///
/// The session table, the popup, the correction and the files for Excel, Word and print only know what
/// is here. So a new job is a new file, a line in `all_jobs.dart` and its words in `screens/words/`.
abstract class Job {
  const Job();

  /// Its name in saved records. Never change it.
  String get id;

  /// Grows when the shape of what is saved changes. Then [read] must still understand the older ones.
  int get v => 1;

  /// What the farmer types or picks for each animal.
  List<Part> get parts;

  /// Needs its own confirming step after the others, because it can't be undone.
  bool get confirmed => false;

  /// Whether it can be done to this animal as it is now. A bull has no pregnancy check, and an animal is
  /// branded once. For the others it is never to do.
  bool isFor(Farm farm, String animal) => true;

  /// The parts that are asked after what was picked so far. A due month only belongs to a pregnant cow.
  Iterable<Part> asked(Data data) =>
      parts.where((part) => part.after == null || part.after == data[parts.first.name]);

  /// Whether nothing that is needed is missing.
  bool isComplete(Data data) => asked(data).every((part) => part.optional || data[part.name] != null);

  /// What is different on the farm after this was done on that day.
  List<Change> changes(Farm farm, String animal, Data data, Day on) => const [];

  /// Reads what an older version of this job saved as if it was saved today.
  Data read(int version, Data data) => data;

  /// The result for a table: a number, all that was picked, or null when there is nothing to show but that
  /// it was done. The words for what was picked are in `screens/words/job_words.dart`.
  Object? result(Data data);

  /// The unit behind [result], such as kg.
  String? get unit => null;
}

/// One thing to type or pick.
class Part {
  const Part(this.name, this.asks, {this.choices = const [], this.after, this.optional = false});

  /// Its name in [Record.data]. Never change it.
  final String name;
  final Asks asks;

  /// What to pick from. Never change one, because it stands in saved records.
  final List<Object> choices;

  /// Only asked after this choice of the first part.
  final Object? after;

  /// It can stay empty.
  final bool optional;
}

enum Asks {
  /// A weight in kg with at most one decimal. It is saved in whole grams.
  weight,

  /// One of a few choices.
  choice,

  /// A month, such as 2027-06.
  month,

  /// A few words of the farmer.
  note,

  /// The bottle that was picked for the session, with its dose.
  bottle,

  /// The mark of the farm that was typed for the session.
  mark,
}
