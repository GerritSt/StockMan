/// Design experiment. Input is the latest effective state of each observation
/// after corrections, validation and access checks. No storage or sync here.
typedef Job = ({String farmId, String sessionId});

enum Upload { pending, accepted, rejected }

typedef Observation = ({
  Job job,
  String animalId,
  String eventId,
  Upload upload,
  // A null reason denotes a valid weighing. A skip requires a reason.
  String? skipReason,
});

class KraalCheck {
  KraalCheck({required this.job, Iterable<String>? expectedIds})
      : expected = expectedIds == null ? null : Set<String>.unmodifiable(expectedIds) {
    if (job.farmId.trim().isEmpty || job.sessionId.trim().isEmpty ||
        (expected?.any((id) => id.trim().isEmpty) ?? false)) {
      throw const FormatException('Invalid job or animal identity');
    }
  }

  final Job job;

  /// Frozen membership agreed at the start. A count alone cannot supply IDs.
  /// Null means no reliable list. An empty set means a known empty list.
  final Set<String>? expected;

  ({
    Set<String> weighed,
    Set<String> skipped,
    Set<String> conflicts,
    Set<String>? missing,
    Set<String>? unexpected,
    Set<String> pendingEvents,
    Set<String> rejectedEvents,
  }) reconcile(Iterable<Observation> observations) {
    final seen = <String, Observation>{};
    final weighed = <String>{};
    final skipped = <String>{};
    final pending = <String>{};
    final rejected = <String>{};
    for (final row in observations) {
      if (row.job != job ||
          row.animalId.trim().isEmpty ||
          row.eventId.trim().isEmpty ||
          (row.skipReason?.trim().isEmpty ?? false)) {
        throw const FormatException('Invalid observation or wrong job');
      }
      // A retry is harmless. Contradictory snapshots need resolution upstream.
      if (seen.containsKey(row.eventId)) {
        if (seen[row.eventId] != row) {
          throw const FormatException('Conflicting event identity');
        }
        continue;
      }
      seen[row.eventId] = row;
      if (row.upload == Upload.rejected) {
        rejected.add(row.eventId);
        continue;
      }
      if (row.upload == Upload.pending) pending.add(row.eventId);
      (row.skipReason == null ? weighed : skipped).add(row.animalId);
    }

    final roster = expected;
    final observed = weighed.union(skipped);
    final conflicts = weighed.intersection(skipped);
    weighed.removeAll(conflicts);
    skipped.removeAll(conflicts);
    if (roster != null) {
      weighed.retainAll(roster);
      skipped.retainAll(roster);
      conflicts.retainAll(roster);
    }
    return (
      weighed: weighed,
      skipped: skipped,
      conflicts: conflicts,
      missing: roster?.difference(observed),
      unexpected: roster == null ? null : observed.difference(roster),
      pendingEvents: pending,
      rejectedEvents: rejected,
    );
  }
}
