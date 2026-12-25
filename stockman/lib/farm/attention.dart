import 'cattle.dart';
import 'farm.dart';
import 'farm_book.dart';
import 'groups.dart';
import 'people.dart';
import 'problems.dart';
import 'record.dart';
import 'sessions.dart';

/// What can wait for someone, in the order of the list.
enum Waits { check, missing, reminder, noTag, wrongCount }

/// One thing that waits for someone, about one animal or group.
class Attention {
  const Attention(this.waits, this.of, {this.words = '', this.on, this.time, this.quiet = false});

  final Waits waits;

  /// The ID of the animal. For a wrong count, that of the group.
  final String of;

  /// What to look at again, the farmer's own reminder, or the case number of a missing animal.
  final String words;

  /// The day from which it waits.
  final Day? on;

  /// For a reminder at a time of the day, such as 14:30.
  final String? time;

  /// Somebody said not to ask any more. The card of the animal still shows it.
  final bool quiet;
}

/// How many cattle of a group were counted, and how many are on the list.
typedef Count = ({int counted, int expected, Day on});

extension AttentionOnFarm on Farm {
  /// Everything that waits today. A reminder for next week is not in it yet.
  List<Attention> attention(Day today) => worked(('attention', today), () {
    final all = [
      for (final animal in cattle)
        for (final one in attentionOf(animal.id))
          if (!one.quiet && (one.on == null || !one.on!.isAfter(today))) one,
      for (final group in groups)
        if (countOf(group.id) case final count?) Attention(Waits.wrongCount, group.id, on: count.on),
    ];
    // Each kind keeps the order of the tags.
    return [
      for (final waits in Waits.values)
        for (final one in all)
          if (one.waits == waits) one,
    ];
  });

  /// Everything about one animal, also what is still to come and what is quiet.
  List<Attention> attentionOf(String animal) {
    if (!has(animal)) return const [];
    final tag = now(animal, What.tag) as String? ?? '';
    return [
      if (_check(animal) case final Data check)
        Attention(Waits.check, animal, words: check['why'] as String, on: Day(check['on'] as String)),
      if (now(animal, What.missing) case final Data missing)
        Attention(
          Waits.missing,
          animal,
          words: missing['case'] as String? ?? '',
          on: Day(missing['since'] as String),
          quiet: missing['quiet'] == true,
        ),
      if (now(animal, What.reminder) case final Data reminder)
        Attention(
          Waits.reminder,
          animal,
          words: reminder['words'] as String,
          on: Day(reminder['on'] as String),
          time: reminder['time'] as String?,
        ),
      if (tag.isEmpty) Attention(Waits.noTag, animal, quiet: now(animal, What.untagged) == true),
    ];
  }

  /// What a session that was thrown away asked to look at doesn't count.
  Object? _check(String animal) =>
      changes(animal, What.check).where((one) => !wasDiscarded(one.record)).lastOrNull?.to;

  Attention? waiting(String animal, Waits waits) =>
      attentionOf(animal).where((one) => one.waits == waits).firstOrNull;

  /// The last count of a group, as long as it was wrong and nobody solved it.
  Count? countOf(String group) => switch (now(group, What.count)) {
    final Data count => (
      counted: count['counted'] as int,
      expected: count['expected'] as int,
      on: Day(count['on'] as String),
    ),
    _ => null,
  };
}

extension AttentionActions on FarmBook {
  /// Marks animals as missing. They stay in the herd and in their group. Of a [group] that was counted, the
  /// count is solved with it.
  Future<Record> markMissing(List<String> animals, {Day? since, String caseNumber = '', String? group}) =>
      save(Act.recordWork, (farm) {
        if (animals.isEmpty) throw FarmProblem.empty;
        if (!animals.every(farm.has)) throw FarmProblem.gone;
        final day = since ?? today, skips = farm.skipsFor(animals);
        return Entry(
          'missing',
          on: day,
          about: [...animals, ?group, ...skips.about],
          data: skips.data,
          changes: [
            for (final animal in animals)
              Change(animal, What.missing, {
                'since': day.text,
                if (caseNumber.trim().isNotEmpty) 'case': caseNumber.trim(),
              }),
            if (group != null) Change(group, What.count, null),
          ],
          reason: 'Missing',
        );
      });

  Future<Record> markFound(String animal) => save(Act.recordWork, (farm) {
    if (farm.now(animal, What.missing) == null) throw FarmProblem.alreadyDone;
    return Entry('found', about: [animal], changes: [Change(animal, What.missing, null)]);
  });

  /// [words] are the farmer's own. [time] is such as 14:30, and only shown: the phone does not ring.
  Future<Record> remind(String animal, String words, {required Day on, String? time}) =>
      save(Act.recordWork, (farm) {
        if (!farm.has(animal)) throw FarmProblem.gone;
        if (words.trim().isEmpty) throw FarmProblem.empty;
        return Entry(
          'reminder-set',
          about: [animal],
          changes: [
            Change(animal, What.reminder, {'words': words.trim(), 'on': on.text, 'time': ?time}),
          ],
        );
      });

  /// Nobody has to look at this any more: a reminder that is done, an animal that stays missing, or one that
  /// stays without a tag.
  Future<Record> attentionDone(String animal, Waits waits) => save(Act.recordWork, (farm) {
    final now = farm.waiting(animal, waits);
    if (now == null || now.quiet) throw FarmProblem.alreadyDone;
    return Entry(
      'attention-done',
      about: [animal],
      data: {'what': waits.name, if (now.words.isNotEmpty) 'words': now.words},
      changes: [
        switch (waits) {
          Waits.reminder => Change(animal, What.reminder, null),
          Waits.missing => Change(animal, What.missing, {
            ...farm.now(animal, What.missing)! as Data,
            'quiet': true,
          }),
          Waits.noTag => Change(animal, What.untagged, true),
          // A check is answered with how the animal is, and a count by finding out who is missing.
          Waits.check || Waits.wrongCount => throw ArgumentError.value(waits),
        },
      ],
    );
  });
}
