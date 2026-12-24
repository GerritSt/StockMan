import 'package:flutter/material.dart';

import '../../farm/groups.dart';
import '../farm_scope.dart';
import '../look/header.dart';
import '../people/profile_page.dart';
import '../together/question_cards.dart';
import '../together/what_changed.dart';
import 'group_page.dart';

/// The first page: the groups, with how many cattle they have and where they stand.
class FarmPage extends StatelessWidget {
  const FarmPage({super.key});

  @override
  Widget build(BuildContext context) {
    final farm = FarmScope.of(context).farm;
    return Scaffold(
      appBar: FarmHeader(
        'Farm',
        actions: [
          IconButton(
            tooltip: 'Profile',
            icon: const Icon(Icons.person_outline),
            onPressed: () => openProfile(context),
          ),
        ],
      ),
      body: ListView(
        children: [
          const QuestionCards(),
          const WhatChanged(),
          for (final group in farm.groups)
            ListTile(
              title: Text('Group ${group.name}'),
              subtitle: Text(farm.campName(group.camp)),
              trailing: Text('${group.cattle.length}'),
              onTap: () => openGroup(context, group.id),
            ),
        ],
      ),
    );
  }
}
