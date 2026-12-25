import 'package:flutter/material.dart';

import '../../farm/farm.dart';
import '../../farm/groups.dart';
import '../../farm/people.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../look/choices.dart';
import '../look/look.dart';
import '../words/group_words.dart';
import '../words/question_words.dart';
import 'new_group.dart';

/// The camp of every group, for the small line under its name. It stands there wherever a group is picked.
Map<String, String> campsUnder(Farm farm) => {
  for (final group in farm.groups) group.id: group.camp == null ? tr('No camp') : campNow(farm, group),
};

/// All groups of the farm with their camps, to pick one or several from.
class PickGroups extends StatelessWidget {
  /// Only one can be picked.
  PickGroups.one({super.key, required String? picked, required this.onPicked})
    : picked = {?picked},
      many = false;

  /// A tap picks a group too, or lets it go.
  const PickGroups.many({super.key, required this.picked, required this.onPicked}) : many = true;

  final Set<String> picked;
  final bool many;
  final ValueChanged<String> onPicked;

  @override
  Widget build(BuildContext context) {
    final farm = FarmScope.of(context).farm;
    if (farm.groups.isEmpty) return _NoGroups(onMade: onPicked);
    final names = {for (final group in farm.groups) group.id: groupTitle(group.name)};
    final camps = campsUnder(farm);
    return many
        ? ManyChoices(names, small: camps, inRow: 3, picked: picked, onTap: onPicked)
        : Choices(names, small: camps, inRow: 3, picked: picked.firstOrNull, onPicked: onPicked);
  }
}

/// A new farm can start with cattle that are in no group.
class _NoGroups extends StatelessWidget {
  const _NoGroups({required this.onMade});

  final ValueChanged<String> onMade;

  Future<void> _make(BuildContext context) async {
    final group = await askNewGroup(context);
    if (group != null && context.mounted) onMade(group);
  }

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 12,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      Text(tr('No groups yet'), style: Look.plain.copyWith(color: Look.quiet)),
      if (FarmScope.of(context).can(Act.changeHerd))
        OutlinedButton(onPressed: () => _make(context), child: Text(tr('New group'))),
    ],
  );
}
