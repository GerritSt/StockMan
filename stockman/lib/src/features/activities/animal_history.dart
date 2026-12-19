import 'activity_book.dart';

/// One job's answer, including the revisions that led to the current result.
/// Revisions are newest first, matching FieldSession.history.
class AnimalResult {
  AnimalResult(this.session, this.job, List<Entry> history)
    : revisions = List.unmodifiable(history);

  final FieldSession session;
  final ActivityJob job;
  final List<Entry> revisions;
  Entry get current => revisions.first;
  Entry get original => revisions.last;
}

/// Read only. Scope comes from an already opened user's book and a farm ID.
/// Neither tag changes nor a move within this farm split an animal's records.
class AnimalHistory {
  AnimalHistory(ActivityBook book, String farmId, String animalId) {
    if (farmId.trim().isEmpty || animalId.trim().isEmpty) {
      throw const FormatException('Missing farm or animal identity.');
    }
    final rows = <AnimalResult>[];
    var left = 0;
    for (final session in book.sessions) {
      if (session.farmId != farmId || !session.animals.containsKey(animalId)) {
        continue;
      }
      left += session.left(animalId);
      final byJob = <String, List<Entry>>{};
      for (final entry in session.history) {
        if (entry.animal == animalId) {
          (byJob[entry.job] ??= []).add(entry);
        }
      }
      for (final answers in byJob.entries) {
        rows.add(
          AnimalResult(session, session.jobs[answers.key]!, answers.value),
        );
      }
    }
    rows.sort((a, b) => b.original.sequence.compareTo(a.original.sequence));
    results = List.unmodifiable(rows);
    outstanding = left;
  }

  late final List<AnimalResult> results;
  late final int outstanding;

  AnimalResult? get latestWeight {
    for (final row in results) {
      if (row.job.definition.kind == InputKind.weight && !row.current.skipped) {
        return row;
      }
    }
    return null;
  }
}
