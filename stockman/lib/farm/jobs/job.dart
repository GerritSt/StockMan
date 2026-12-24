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

  /// What is different on the farm after this was done on that day.
  List<Change> changes(String animal, Data data, Day on) => const [];

  /// Reads what an older version of this job saved as if it was saved today.
  Data read(int version, Data data) => data;

  /// The result for a table: a number, a text, or null when there is nothing to show but that it was done.
  Object? result(Data data);

  /// The unit behind [result], such as kg.
  String? get unit => null;
}

/// One thing to type or pick.
class Part {
  const Part(this.name, this.asks);

  /// Its name in [Record.data]. Never change it.
  final String name;
  final Asks asks;
}

enum Asks {
  /// A weight in kg with at most one decimal. It is saved in whole grams.
  weight,

  /// The bottle that was picked for the session, with its dose.
  bottle,
}
