import 'package:flutter/material.dart';

import '../../farm/cattle.dart';
import '../../farm/groups.dart';
import '../farm_scope.dart';
import '../farm/new_group.dart';
import '../look/choices.dart';
import '../look/look.dart';
import '../look/popup.dart';
import '../look/save_button.dart';
import '../words/group_words.dart';
import '../words/question_words.dart';

/// What the button on the card and the heading say.
String groupButton(Animal animal) => animal.group == null ? 'Put in a group' : 'Change group';

/// Puts one animal in another group. It stands inside the animal's card, below its tag.
class ChangeGroup extends StatefulWidget {
  const ChangeGroup(this.animal, {super.key, required this.top, required this.onDone});

  final Animal animal;

  /// The tag and what the animal is, the same as on the card.
  final Widget top;

  /// Goes back to the card, after saving or without it.
  final VoidCallback onDone;

  @override
  State<ChangeGroup> createState() => _ChangeGroupState();
}

class _ChangeGroupState extends State<ChangeGroup> {
  /// Stands between the groups, but opens the sheet for one.
  static const _new = 'new';

  String? _picked;

  String get _who => widget.animal.tag.isEmpty ? 'this animal' : widget.animal.tag;

  Future<void> _newGroup() async {
    final group = await askNewGroup(context);
    if (group != null && mounted) setState(() => _picked = group);
  }

  Future<void> _save(String group) async {
    await FarmScope.of(context).book.sortInto(group, [widget.animal.id]);
    if (mounted) widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    final farm = FarmScope.of(context).farm;
    // Null as well when another phone took the group away in the meantime.
    final picked = _picked == null ? null : farm.group(_picked!);
    return Popup(
      top: widget.top,
      bottom: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        child: SaveButton(
          picked == null ? 'Choose the group' : 'Put $_who in ${groupTitle(picked.name)}',
          onSave: picked == null ? null : () => _save(picked.id),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Back(groupButton(widget.animal), onTap: widget.onDone),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Choices(
                  {
                    for (final group in farm.groups)
                      if (group.id != widget.animal.group) group.id: groupTitle(group.name),
                    _new: 'New group',
                  },
                  inRow: 2,
                  picked: picked?.id,
                  onPicked: (group) => group == _new ? _newGroup() : setState(() => _picked = group),
                ),
                if (picked?.camp != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      '${groupTitle(picked!.name)} is in ${campNow(farm, picked)}',
                      style: Look.small,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Back extends StatelessWidget {
  const _Back(this.words, {required this.onTap});

  final String words;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Container(
    decoration: const BoxDecoration(
      border: Border(
        top: BorderSide(color: Look.line),
        bottom: BorderSide(color: Look.line),
      ),
    ),
    child: Row(
      children: [
        IconButton(
          tooltip: 'Back to the card',
          color: Look.main,
          icon: const Icon(Icons.arrow_back),
          onPressed: onTap,
        ),
        Expanded(child: Text(words, style: Look.heading)),
      ],
    ),
  );
}
