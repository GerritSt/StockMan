import 'package:flutter/material.dart';

import '../../farm/cattle.dart';
import '../../farm/groups.dart';
import '../../farm/record.dart';
import '../../farm/undo.dart';
import '../farm/new_group.dart';
import '../farm/pick_cattle.dart';
import '../farm/pick_groups.dart';
import '../farm_scope.dart';
import '../look/choices.dart';
import '../look/popup.dart';
import '../look/save_button.dart';
import '../look/undo_bar.dart';
import '../look/ways.dart';
import '../look/word_button.dart';
import '../words/count_words.dart';
import '../words/group_words.dart';
import 'add_cattle.dart';

/// Puts cattle without a group into one: by typing the tags, or by ticking them in a list.
Future<void> openSortCattle(BuildContext context) async {
  final farm = FarmScope.of(context).farm;
  if (farm.groups.isEmpty) return _newGroup(context);

  final alone = farm.withoutGroup.length;
  await openWays(context, '${cattleWords(alone)} without a group', [
    ('Type the tags, group by group', Icons.keyboard_outlined, _type),
    ('Tick them in the list', Icons.check_box_outlined, _tick),
    ('New group', Icons.grid_view, _newGroup),
  ]);
}

/// Starts with the last group, because that is the one that was made for this.
Future<void> _type(BuildContext context) =>
    openAddCattle(context, groupId: FarmScope.of(context).farm.groups.last.id);

Future<void> _newGroup(BuildContext context) async {
  final group = await askNewGroup(context);
  if (group == null || !context.mounted) return;
  final name = groupTitle(FarmScope.of(context).farm.group(group)?.name ?? '');
  await openWays(context, 'Which cattle are in $name?', [
    ('Type the tags', Icons.keyboard_outlined, (context) => openAddCattle(context, groupId: group)),
    ('Tick them in the list', Icons.check_box_outlined, (context) => _tick(context, group: group)),
  ], close: 'Later');
}

/// Ticks cattle in the list, and then asks for the [group] when it is not known yet.
Future<void> _tick(BuildContext context, {String? group}) async {
  final say = ScaffoldMessenger.of(context), book = FarmScope.of(context).book;
  _Sorted? into;
  final ids = await pickCattle(
    context,
    title: 'No group yet',
    cattle: book.farm.withoutGroup,
    button: (ticked) => ticked == 0 ? 'Tick the cattle' : 'Choose the group for ${cattleWords(ticked)}',
    confirm: (context, ids) async {
      into = await showSheet<_Sorted>(
        context,
        title: 'Put ${cattleWords(ids.length)} in',
        builder: (_) => _PutInGroup(ids, group: group),
      );
      return into != null;
    },
  );
  final chosen = into;
  if (ids == null || chosen == null) return;
  final name = groupTitle(book.farm.group(chosen.group)?.name ?? '');
  showUndo(say, '${cattleWords(ids.length)} put in $name', () => book.undo(chosen.sorted));
}

/// The group that cattle were put in, and the record of it, to undo.
typedef _Sorted = ({String group, Record sorted});

/// The last look before ticked cattle go into a group. Gives the group once it is saved.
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
    final sorted = await FarmScope.of(context).book.sortInto(group, widget.ids);
    sheet.pop((group: group, sorted: sorted));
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
          small: campsUnder(farm),
          inRow: 3,
          picked: _group,
          onPicked: (group) => setState(() => _group = group),
        ),
        const SizedBox(height: 4),
        WordButton('New group', sign: Icons.add, onPressed: _new),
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
