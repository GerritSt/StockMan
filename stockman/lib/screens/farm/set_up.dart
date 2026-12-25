import 'package:flutter/material.dart';

import '../../farm/cattle.dart';
import '../../farm/groups.dart';
import '../../farm/people.dart';
import '../../farm/set_up.dart';
import '../farm_scope.dart';
import '../herd/from_list/how_to_add.dart';
import '../herd/sort_cattle.dart';
import '../look/look.dart';
import '../look/word_button.dart';
import 'group_page.dart';

/// What is left to set up on a farm of one's own: adding cattle, and putting them in groups.
class SetUp extends StatelessWidget {
  const SetUp({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context), farm = scope.farm;
    if (!scope.can(Act.changeHerd) || !farm.toSetUp) return const SizedBox.shrink();
    final empty = farm.cattle.isEmpty, noGroups = farm.groups.isEmpty;
    return Column(
      children: [
        const PartHeading('Set up the farm'),
        _Step(
          empty ? 'Add your cattle' : 'Add more cattle',
          empty ? 'Type the tags, or load a list' : '${farm.cattle.length} in the herd',
          onTap: () => openHowToAdd(context),
        ),
        if (!empty) ...[
          _Step(
            'Put them in groups',
            noGroups ? 'If you work with groups' : '${farm.withoutGroup.length} without a group',
            onTap: () => noGroups ? openNewGroup(context) : openSortCattle(context),
          ),
          WordButton('Hide this list', onPressed: scope.book.hideSetUp),
        ],
      ],
    );
  }
}

class _Step extends StatelessWidget {
  const _Step(this.title, this.line, {required this.onTap});

  final String title, line;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    // An open circle: this step is still to do.
    leading: const Icon(Icons.circle_outlined, color: Look.quiet, size: 27),
    title: Text(title),
    subtitle: Text(line),
    trailing: const Icon(Icons.chevron_right),
    onTap: onTap,
  );
}
