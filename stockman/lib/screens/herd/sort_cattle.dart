import 'package:flutter/material.dart';

import '../../farm/cattle.dart';
import '../../farm/groups.dart';
import '../farm/new_group.dart';
import '../farm/pick_cattle.dart';
import '../farm_scope.dart';
import '../look/choices.dart';
import '../look/popup.dart';
import '../look/save_button.dart';
import '../words/count_words.dart';
import '../words/group_words.dart';
import '../words/problem_words.dart';
import 'add_cattle.dart';

/// Puts cattle without a group into one: by typing the tags, or by ticking them in a list.
Future<void> openSortCattle(BuildContext context) async {
  final farm = FarmScope.of(context).farm;
  if (farm.groups.isEmpty) return _newGroup(context);

  final alone = farm.withoutGroup.length;
  final way = await _askWay(context, '${cattleWords(alone)} without a group', [
    ('Type the tags, group by group', _type),
    ('Tick them in the list', _tick),
    ('New group', _newGroup),
  ]);
  if (context.mounted) await way?.call(context);
}

typedef _Way = Future<void> Function(BuildContext context);

/// A sheet with a few ways to go on. The first is the one that is used most.
Future<_Way?> _askWay(
  BuildContext context,
  String title,
  List<(String words, _Way way)> ways, {
  String close = 'Close',
}) => showSheet<_Way>(
  context,
  title: title,
  builder: (sheet) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: [
      for (final (index, (words, way)) in ways.indexed)
        index == 0
            ? FilledButton(onPressed: () => Navigator.of(sheet).pop(way), child: Text(words))
            : OutlinedButton(onPressed: () => Navigator.of(sheet).pop(way), child: Text(words)),
      TextButton(onPressed: () => Navigator.of(sheet).pop(), child: Text(close)),
    ],
  ),
);

/// Starts with the last group, because that is the one that was made for this.
Future<void> _type(BuildContext context) =>
    openAddCattle(context, groupId: FarmScope.of(context).farm.groups.last.id);

Future<void> _newGroup(BuildContext context) async {
  final group = await askNewGroup(context);
  if (group == null || !context.mounted) return;
  final name = groupTitle(FarmScope.of(context).farm.group(group)?.name ?? '');
  final way = await _askWay(context, 'Which cattle are in $name?', [
    ('Type the tags', (context) => openAddCattle(context, groupId: group)),
    ('Tick them in the list', (context) => _tick(context, group: group)),
  ], close: 'Later');
  if (context.mounted) await way?.call(context);
}

/// Ticks cattle in the list, and then asks for the [group] when it is not known yet.
Future<void> _tick(BuildContext context, {String? group}) async {
  final say = ScaffoldMessenger.of(context), book = FarmScope.of(context).book;
  String? chosen;
  final ids = await pickCattle(
    context,
    title: 'No group yet',
    cattle: book.farm.withoutGroup,
    button: (ticked) => ticked == 0 ? 'Tick the cattle' : 'Choose the group for ${cattleWords(ticked)}',
    confirm: (context, ids) async {
      chosen = await showSheet<String>(
        context,
        title: 'Put ${cattleWords(ids.length)} in',
        builder: (_) => _PutInGroup(ids, group: group),
      );
      return chosen != null;
    },
  );
  final into = chosen;
  if (ids == null || into == null) return;
  say.showSnackBar(
    SnackBar(
      content: Text('${cattleWords(ids.length)} put in ${groupTitle(book.farm.group(into)?.name ?? '')}'),
      action: SnackBarAction(
        label: 'Undo',
        onPressed: () async {
          try {
            await book.sortInto(null, ids);
          } catch (problem) {
            say.showSnackBar(SnackBar(content: Text(problemWords(problem))));
          }
        },
      ),
    ),
  );
}

/// The last look before ticked cattle go into a group. Gives the ID of the group once it is saved.
class _PutInGroup extends StatefulWidget {
  const _PutInGroup(this.ids, {this.group});

  final List<String> ids;
  final String? group;

  @override
  State<_PutInGroup> createState() => _PutInGroupState();
}

class _PutInGroupState extends State<_PutInGroup> {
  late String? _group = widget.group;

  Future<void> _new() async {
    final group = await askNewGroup(context);
    if (group != null && mounted) setState(() => _group = group);
  }

  Future<void> _save() async {
    final sheet = Navigator.of(context), group = _group!;
    await FarmScope.of(context).book.sortInto(group, widget.ids);
    sheet.pop(group);
  }

  @override
  Widget build(BuildContext context) {
    final farm = FarmScope.of(context).farm;
    final name = _group == null ? null : groupTitle(farm.group(_group!)?.name ?? '');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TagsOf([for (final id in widget.ids) ?farm.animal(id)]),
        const SizedBox(height: 12),
        Choices(
          {for (final group in farm.groups) group.id: groupTitle(group.name)},
          inRow: 3,
          picked: _group,
          onPicked: (group) => setState(() => _group = group),
        ),
        const SizedBox(height: 4),
        TextButton.icon(onPressed: _new, icon: const Icon(Icons.add), label: const Text('New group')),
        const SizedBox(height: 10),
        SaveButton(
          name == null ? 'Choose the group' : 'Put ${cattleWords(widget.ids.length)} in $name',
          onSave: name == null ? null : _save,
        ),
        const SizedBox(height: 4),
        Center(
          child: TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        ),
      ],
    );
  }
}
