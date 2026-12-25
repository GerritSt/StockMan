import 'package:flutter/material.dart';

import '../../farm/farm.dart';
import '../../farm/groups.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../look/look.dart';
import '../look/popup.dart';
import '../look/save_button.dart';
import '../words/group_words.dart';
import 'pick_camp.dart';

/// Asks the name of a new group, and its camp if it stands in one. Gives its ID, or null when nothing was
/// made.
Future<String?> askNewGroup(BuildContext context) =>
    showSheet(context, title: tr('New group'), builder: (_) => const _NewGroup());

/// Asks another name for a group. Its cattle, camp and history stay.
Future<void> askNewName(BuildContext context, Group group) => showSheet(
  context,
  title: tr('Name for {group}', {'group': groupTitle(group.name)}),
  builder: (_) => _NewName(group.id, groupTitle(group.name)),
);

Future<void> openNewCamp(BuildContext context) =>
    showSheet(context, title: tr('New camp'), builder: (_) => const _NewCamp());

final _withNumber = RegExp(r'^(?:group|groep|trop)\s+(\d+)$', caseSensitive: false);

/// The name to save for what was typed. Group 7 and Trop 7 are kept as 7, the way every group with a number is.
String groupNameOf(String typed) {
  final name = typed.trim();
  return _withNumber.firstMatch(name)?.group(1) ?? name;
}

/// Why this can't be the name of a group, or null when it can.
String? wrongGroupName(Farm farm, String typed, {String? except}) {
  final title = groupTitle(groupNameOf(typed));
  if (title.isEmpty) return tr('Type a name');
  final used = farm.groups.any(
    (group) => group.id != except && groupTitle(group.name).toLowerCase() == title.toLowerCase(),
  );
  return used ? tr('{title} is already a group', {'title': title}) : null;
}

/// Where the name of a group is typed.
class GroupNameField extends StatelessWidget {
  const GroupNameField(this.typed, {super.key});

  final TextEditingController typed;

  @override
  Widget build(BuildContext context) => TextField(
    controller: typed,
    maxLength: longestName,
    textCapitalization: TextCapitalization.sentences,
    decoration: InputDecoration(hintText: tr('Name of the group'), counterText: ''),
  );
}

class _NewGroup extends StatefulWidget {
  const _NewGroup();

  @override
  State<_NewGroup> createState() => _NewGroupState();
}

class _NewGroupState extends State<_NewGroup> {
  final _name = TextEditingController(), _camp = PickedCamp();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_name.text.isEmpty) _name.text = groupTitle(FarmScope.of(context).farm.nextGroupName);
  }

  @override
  void dispose() {
    _name.dispose();
    _camp.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    late String group;
    // A new camp and the group are saved together, or neither of them.
    await FarmScope.of(context).book.saveTogether((draft) async {
      group = await draft.addGroup(groupNameOf(_name.text), camp: await _camp.saveIn(draft));
    });
    if (mounted) Navigator.of(context).pop(group);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      GroupNameField(_name),
      const SizedBox(height: 14),
      Text(tr('Camp'), style: Look.heading),
      const SizedBox(height: 8),
      CampPicker(_camp, orNone: true, fieldFirst: true),
      const SizedBox(height: 14),
      ListenableBuilder(
        listenable: _name,
        builder: (context, _) {
          final wrong = wrongGroupName(FarmScope.of(context).farm, _name.text);
          return SaveButton(
            wrong ?? tr('Make {group}', {'group': groupTitle(groupNameOf(_name.text))}),
            onSave: wrong == null ? _save : null,
          );
        },
      ),
      const _Cancel(),
    ],
  );
}

class _NewName extends StatefulWidget {
  const _NewName(this.group, this.now);

  final String group, now;

  @override
  State<_NewName> createState() => _NewNameState();
}

class _NewNameState extends State<_NewName> {
  late final _name = TextEditingController(text: widget.now);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = groupNameOf(_name.text), messenger = ScaffoldMessenger.of(context);
    await FarmScope.of(context).book.renameGroup(widget.group, name);
    messenger.showSnackBar(
      SnackBar(content: Text(tr('{now} is now {group}', {'now': widget.now, 'group': groupTitle(name)}))),
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      GroupNameField(_name),
      const SizedBox(height: 10),
      ListenableBuilder(
        listenable: _name,
        builder: (context, _) {
          final title = groupTitle(groupNameOf(_name.text));
          final wrong = title == widget.now
              ? tr('Type another name')
              : wrongGroupName(FarmScope.of(context).farm, title, except: widget.group);
          return SaveButton(
            wrong ?? tr('Call it {title}', {'title': title}),
            onSave: wrong == null ? _save : null,
          );
        },
      ),
      const _Cancel(),
    ],
  );
}

class _NewCamp extends StatefulWidget {
  const _NewCamp();

  @override
  State<_NewCamp> createState() => _NewCampState();
}

class _NewCampState extends State<_NewCamp> {
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim(), messenger = ScaffoldMessenger.of(context);
    await FarmScope.of(context).book.addCamp(name);
    messenger.showSnackBar(
      SnackBar(content: Text(tr('{name} is added. Move a group there any time.', {'name': name}))),
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final farm = FarmScope.of(context).farm;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _name,
          autofocus: true,
          maxLength: longestName,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(hintText: tr('Name of the camp'), counterText: ''),
        ),
        const SizedBox(height: 12),
        ListenableBuilder(
          listenable: _name,
          builder: (context, _) {
            final name = _name.text.trim(), known = campCalled(farm, name);
            final wrong = name.isEmpty
                ? tr('Type a name')
                : (known == null ? null : tr('{camp} is already a camp', {'camp': farm.campName(known)}));
            return SaveButton(
              wrong ?? tr('Add {name}', {'name': name}),
              onSave: wrong == null ? _save : null,
            );
          },
        ),
        if (farm.camps.isNotEmpty) ...[
          const SizedBox(height: 14),
          Text(tr('Your camps'), style: Look.heading),
          for (final camp in farm.camps) _CampRow(farm.campName(camp), groupsIn(farm, camp)),
        ],
        const _Cancel(),
      ],
    );
  }
}

/// A camp and the groups that stand in it.
class _CampRow extends StatelessWidget {
  const _CampRow(this.name, this.groups);

  final String name, groups;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 10),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: Look.line)),
    ),
    child: Row(
      children: [
        Expanded(child: Text(name)),
        const SizedBox(width: 12),
        Flexible(
          child: Text(groups, textAlign: TextAlign.end, style: Look.strong),
        ),
      ],
    ),
  );
}

class _Cancel extends StatelessWidget {
  const _Cancel();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 4),
    child: TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(tr('Cancel'))),
  );
}
