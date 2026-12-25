import 'package:flutter/material.dart';

import '../../farm/attention.dart';
import '../../farm/cattle.dart';
import '../../farm/groups.dart';
import '../../farm/people.dart';
import '../../farm/record.dart';
import '../../farm/undo.dart';
import '../../farm/whole_group.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../look/look.dart';
import '../look/popup.dart';
import '../look/save_button.dart';
import '../look/undo_bar.dart';
import '../words/count_words.dart';
import '../words/group_words.dart';
import '../words/question_words.dart';
import 'pick_cattle.dart';

/// Whether this person can solve a wrong count. Cattle that are too many change the herd, and that is not
/// for a worker.
bool canFindWho(FarmScope scope, Count count) =>
    scope.can(count.counted < count.expected ? Act.recordWork : Act.changeHerd);

/// Solves the wrong count of a group: who is missing, or who is too many. True when it is solved.
Future<bool> findWho(BuildContext context, String groupId) async {
  final book = FarmScope.of(context).book, messenger = ScaffoldMessenger.of(context);
  final count = book.farm.countOf(groupId);
  // Someone else may have solved it already.
  if (count == null) return true;
  final solved = await (count.counted < count.expected
      ? _whoIsMissing(context, groupId)
      : _whoIsTooMany(context, groupId));
  if (solved == null) return false;
  showUndo(messenger, solved.words, () => book.undo(solved.record));
  return true;
}

/// What was saved, and how to say it.
typedef _Solved = ({Record record, String words});

/// The farmer ticks everyone who is there. The others are marked missing, but only after a yes.
Future<_Solved?> _whoIsMissing(BuildContext context, String groupId) async {
  final book = FarmScope.of(context).book, farm = book.farm, cattle = farm.cattleIn([groupId]);
  final name = groupTitle(farm.group(groupId)!.name);
  _Solved? solved;
  var busy = false;

  Future<bool> save(BuildContext list, List<String> there) async {
    final away = [
      for (final animal in cattle)
        if (!there.contains(animal.id)) animal,
    ];
    if (away.isNotEmpty) {
      final record = await showSheet<Record>(
        list,
        title: tr('Mark {who} as missing?', {'who': _who(away)}),
        builder: (_) => _MarkMissing(groupId, away),
      );
      if (record != null) solved = (record: record, words: tr('{who} marked missing', {'who': _who(away)}));
      return record != null;
    }
    // Two quick taps save once.
    if (busy) return false;
    busy = true;
    Record? record;
    try {
      record = await book.allAreThere(groupId);
    } catch (_) {
      if (list.mounted) {
        record = await showSheet<Record>(list, title: tr('Not saved'), builder: (_) => _TryAgain(groupId));
      }
    }
    if (record != null) solved = (record: record, words: tr('All of {name} are there', {'name': name}));
    busy = false;
    return solved != null;
  }

  await pickCattle(
    context,
    title: tr('Tick who is there'),
    cattle: cattle,
    tickAll: false,
    button: (n) => switch (cattle.length - n) {
      0 => tr('All are there'),
      final away when n > 0 => tr('Mark {cattle} as missing', {'cattle': cattleWords(away)}),
      _ => tr('Tick the cattle you see'),
    },
    confirm: save,
  );
  return solved;
}

/// Ticks the ones that don't belong in this group. A missing animal can have come back with them.
Future<_Solved?> _whoIsTooMany(BuildContext context, String groupId) async {
  final farm = FarmScope.of(context).farm, name = groupTitle(farm.group(groupId)!.name);
  _Solved? solved;
  await pickCattle(
    context,
    title: tr('Who does not belong?'),
    cattle: [
      for (final animal in farm.cattle)
        if (animal.group != groupId || animal.isMissing) animal,
    ],
    tickAll: false,
    button: (n) => n == 0 ? tr('Choose the cattle') : tr('Choose {cattle}', {'cattle': cattleWords(n)}),
    confirm: (list, ticked) async {
      final extra = [for (final id in ticked) ?farm.animal(id)];
      final record = await showSheet<Record>(
        list,
        title: tr('Put {who} in {name}?', {'who': _who(extra), 'name': name}),
        builder: (_) => _KeepHere(groupId, extra),
      );
      if (record != null) {
        solved = (record: record, words: tr('{who} put in {name}', {'who': _who(extra), 'name': name}));
      }
      return record != null;
    },
  );
  return solved;
}

/// 0017, or 3 cattle.
String _who(List<Animal> cattle) =>
    cattle.length == 1 && cattle.single.tag.isNotEmpty ? cattle.single.tag : cattleWords(cattle.length);

class _MarkMissing extends StatelessWidget {
  const _MarkMissing(this.groupId, this.cattle);

  final String groupId;
  final List<Animal> cattle;

  @override
  Widget build(BuildContext context) {
    final book = FarmScope.of(context).book;
    return _Sure(
      cattle: cattle,
      line: tr('Not ticked, so not seen today'),
      button: tr('Yes, missing'),
      no: tr('Not yet'),
      onSave: () => book.markMissing([for (final animal in cattle) animal.id], group: groupId),
    );
  }
}

/// For when the phone could not save that everyone is there. The ticks stay below it.
class _TryAgain extends StatelessWidget {
  const _TryAgain(this.groupId);

  final String groupId;

  @override
  Widget build(BuildContext context) => SaveButton(
    tr('Save that all are there'),
    onSave: () async {
      final record = await FarmScope.of(context).book.allAreThere(groupId);
      if (context.mounted) Navigator.of(context).pop(record);
    },
  );
}

class _KeepHere extends StatelessWidget {
  const _KeepHere(this.groupId, this.cattle);

  final String groupId;
  final List<Animal> cattle;

  @override
  Widget build(BuildContext context) {
    final book = FarmScope.of(context).book, group = book.farm.group(groupId);
    if (group == null) return const SizedBox.shrink();
    final name = groupTitle(group.name), found = cattle.where((animal) => animal.isMissing).length;
    return _Sure(
      cattle: cattle,
      line: [
        if (group.camp != null) tr('{name} is in {camp}.', {'name': name, 'camp': campNow(book.farm, group)}),
        if (found > 0)
          tr(
            found == 1
                ? '{cattle} was missing and will be found.'
                : '{cattle} were missing and will be found.',
            {'cattle': cattleWords(found)},
          ),
      ].join(' '),
      button: tr('Put in {name}', {'name': name}),
      no: tr('Cancel'),
      onSave: () => book.keepWhereCounted(groupId, [for (final animal in cattle) animal.id]),
    );
  }
}

/// The last look at the tags before something is saved about them. Gives the record.
class _Sure extends StatelessWidget {
  const _Sure({
    required this.cattle,
    required this.line,
    required this.button,
    required this.no,
    required this.onSave,
  });

  final List<Animal> cattle;
  final String line, button, no;
  final Future<Record> Function() onSave;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      TagsOf(cattle),
      const SizedBox(height: 6),
      if (line.isNotEmpty) Text(line, style: Look.plain.copyWith(color: Look.quiet)),
      const SizedBox(height: 14),
      SaveButton(
        button,
        onSave: () async {
          final record = await onSave();
          if (context.mounted) Navigator.of(context).pop(record);
        },
      ),
      TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(no)),
    ],
  );
}
