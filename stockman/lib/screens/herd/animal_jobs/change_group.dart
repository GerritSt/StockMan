import 'package:flutter/material.dart';

import '../../../farm/cattle.dart';
import '../../../farm/groups.dart';
import '../../../words/words.dart';
import '../../farm/new_group.dart';
import '../../farm/pick_groups.dart';
import '../../farm_scope.dart';
import '../../look/choices.dart';
import '../../look/form_rows.dart';
import '../../words/group_words.dart';
import '../../words/question_words.dart';
import 'job_buttons.dart';
import 'job_form.dart';

/// Puts one animal in another group.
class ChangeGroupForm extends StatefulWidget {
  const ChangeGroupForm(this.card, {super.key});

  final OnCard card;

  @override
  State<ChangeGroupForm> createState() => _ChangeGroupFormState();
}

class _ChangeGroupFormState extends State<ChangeGroupForm> {
  /// Stands between the groups, but opens the sheet for one.
  static const _new = 'new';

  String? _picked;

  Future<void> _newGroup() async {
    final group = await askNewGroup(context);
    if (group != null && mounted) setState(() => _picked = group);
  }

  Future<void> _save(Group group) async {
    final card = widget.card, scope = FarmScope.of(context);
    final record = await scope.book.sortInto(group.id, [card.animal.id]);
    if (!mounted) return;
    final camp = campNow(scope.farm, group);
    card.onSaved(
      record,
      tr('{who} is in {group}{camp}', {
        'who': card.who,
        'group': groupTitle(group.name),
        'camp': camp.isEmpty ? '' : ', $camp',
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final farm = FarmScope.of(context).farm, animal = widget.card.animal;
    // Null as well when another phone took the group away in the meantime.
    final picked = _picked == null ? null : farm.group(_picked!);
    return JobForm(
      widget.card,
      title: jobButtonWords(AnimalJob.changeGroup, animal),
      filledIn: picked != null,
      missing: picked == null ? tr('Choose the group') : null,
      button: picked == null
          ? ''
          : tr('Put {who} in {group}', {'who': widget.card.who, 'group': groupTitle(picked.name)}),
      onSave: () => _save(picked!),
      children: [
        FormLine(
          tr('Put in'),
          child: Choices<String>(
            {
              for (final group in farm.groups)
                if (group.id != animal.group) group.id: groupTitle(group.name),
              _new: tr('New group'),
            },
            small: campsUnder(farm),
            inRow: 2,
            picked: picked?.id,
            onPicked: (group) => group == _new ? _newGroup() : setState(() => _picked = group),
          ),
        ),
      ],
    );
  }
}
