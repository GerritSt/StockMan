import 'package:flutter/material.dart';

import '../../farm/attention.dart';
import '../../farm/cattle.dart';
import '../../farm/groups.dart';
import '../../farm/people.dart';
import '../../farm/questions.dart';
import '../../farm/sessions.dart';
import '../../farm/weaning.dart';
import '../farm_scope.dart';
import '../herd/add_cattle.dart';
import '../herd/herd_page.dart';
import '../look/header.dart';
import '../look/look.dart';
import '../look/page_bar.dart';
import '../look/popup.dart';
import '../look/save_button.dart';
import '../look/sign_button.dart';
import '../together/camp_of.dart';
import '../together/question_cards.dart';
import '../words/count_words.dart';
import '../words/event_words.dart';
import '../words/group_words.dart';
import '../work/new_session.dart';
import 'count.dart';
import 'dip.dart';
import 'find_who.dart';
import 'group_history.dart';
import 'move_group.dart';
import 'new_group.dart';
import 'pick_cattle.dart';
import 'wean.dart';

export 'change_camp.dart' show openChangeCamp;
export 'new_group.dart' show openNewCamp;

/// One group: its cattle, its name and its camp.
Future<void> openGroup(BuildContext context, String groupId) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => _GroupPage(groupId)));

/// Makes a group and opens its page. While there are cattle without a group, it asks right away which ones
/// belong in it.
Future<void> openNewGroup(BuildContext context) async {
  final group = await askNewGroup(context);
  if (group == null || !context.mounted) return;
  final farm = FarmScope.of(context).farm, page = openGroup(context, group);
  if (farm.withoutGroup.isNotEmpty) {
    await _openAddTo(context, group);
  } else {
    final name = groupTitle(farm.group(group)!.name);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$name made')));
  }
  await page;
}

/// Asks how to say which cattle belong in a group: by typing the tags, or by ticking them.
Future<void> _openAddTo(BuildContext context, String groupId) {
  final name = groupTitle(FarmScope.of(context).farm.group(groupId)?.name ?? '');
  return showSheet(
    context,
    title: 'Which cattle are in $name?',
    builder: (sheet) {
      void close() => Navigator.of(sheet).pop();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          FilledButton(
            onPressed: () {
              close();
              openAddCattle(context, groupId: groupId);
            },
            child: const Text('Type the tags'),
          ),
          OutlinedButton(
            onPressed: () {
              close();
              _tickInto(context, groupId);
            },
            child: const Text('Tick them in the list'),
          ),
          TextButton(onPressed: close, child: const Text('Later')),
        ],
      );
    },
  );
}

/// Ticks cattle from the rest of the herd and puts them in this group.
Future<void> _tickInto(BuildContext context, String groupId) async {
  final farm = FarmScope.of(context).farm, name = groupTitle(farm.group(groupId)?.name ?? '');
  await pickCattle(
    context,
    title: 'Add cattle',
    cattle: [
      for (final animal in farm.cattle)
        if (animal.group != groupId) animal,
    ],
    button: (n) => n == 0 ? 'Tick the cattle' : 'Put ${cattleWords(n)} in $name',
    confirm: (list, ticked) async =>
        await showSheet<bool>(
          list,
          title: 'Put ${cattleWords(ticked.length)} in $name?',
          builder: (_) => _PutIn(groupId, ticked),
        ) ??
        false,
  );
}

/// The last look before cattle go to a group.
class _PutIn extends StatelessWidget {
  const _PutIn(this.groupId, this.animals);

  final String groupId;
  final List<String> animals;

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context), farm = scope.farm, group = farm.group(groupId);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TagsOf([for (final id in animals) ?farm.animal(id)]),
        const SizedBox(height: 14),
        SaveButton(
          'Put in ${groupTitle(group?.name ?? '')}',
          onSave: () async {
            await scope.book.sortInto(groupId, animals);
            if (context.mounted) Navigator.of(context).pop(true);
          },
        ),
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
      ],
    );
  }
}

class _GroupPage extends StatelessWidget {
  const _GroupPage(this.groupId);

  final String groupId;

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context), farm = scope.farm;
    final group = farm.group(groupId), mayChange = scope.can(Act.changeHerd);
    if (group == null) {
      return const Scaffold(
        appBar: FarmHeader('Group'),
        body: Center(child: Text('This group is not on the farm any more')),
      );
    }
    return Scaffold(
      appBar: FarmHeader(groupTitle(group.name)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 16),
        children: [
          _Standing(group),
          QuestionCards(about: groupId),
          if (farm.countOf(groupId) case final count?) _WrongCount(groupId, count),
          const Divider(height: 1, color: Look.line),
          SignButtons(_actions(context, group)),
          const Divider(height: 1, color: Look.line),
          if (group.cattle.isNotEmpty)
            ListTile(
              title: const Text('See the cattle', style: TextStyle(color: Look.main)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => openHerdOfGroup(context, groupId),
            )
          else if (mayChange)
            ListTile(
              title: const Text('Remove this group', style: TextStyle(color: Look.warning)),
              onTap: () => _remove(context, group),
            ),
          const PartHeading('Done'),
          GroupHistory(group),
        ],
      ),
      bottomNavigationBar: const PageBar(),
    );
  }

  List<Widget> _actions(BuildContext context, Group group) {
    final scope = FarmScope.of(context), mayChange = scope.can(Act.changeHerd);
    // The same rule as on the Work page: first go on with the session that is open.
    final busy = scope.farm.sessions.any((one) => one.open && one.recorder == scope.book.me.person);
    return [
      if (mayChange) SignButton('Move', Icons.arrow_forward, () => openMoveGroup(context, group.id)),
      if (scope.can(Act.recordWork)) ...[
        if (group.cattle.isNotEmpty) SignButton('Dip', dipSign, () => openDip(context, group.id)),
        SignButton('Count', countSign, () => openCount(context, group.id)),
      ],
      if (scope.can(Act.recordWork) && !busy && group.cattle.isNotEmpty)
        SignButton(
          'Session',
          Icons.assignment_turned_in_outlined,
          () => openNewSession(context, groupId: group.id),
        ),
      if (mayChange && scope.farm.calvesIn(group.id).isNotEmpty)
        SignButton('Wean', weanSign, () => openWean(context, group.id)),
      if (mayChange) ...[
        SignButton('Add cattle', Icons.add, () => _openAddTo(context, group.id)),
        SignButton('Rename', Icons.edit_outlined, () => askNewName(context, group)),
      ],
    ];
  }

  /// Asked once more, because it can't be undone.
  Future<void> _remove(BuildContext context, Group group) {
    final book = FarmScope.of(context).book, name = groupTitle(group.name);
    final page = Navigator.of(context), messenger = ScaffoldMessenger.of(context);
    return showSheet(
      context,
      title: 'Remove $name?',
      builder: (sheet) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('It has no cattle. What was done with it stays in the history of the cattle.'),
          const SizedBox(height: 14),
          SaveButton(
            'Yes, remove it',
            onSave: () async {
              await book.removeGroup(group.id);
              messenger.showSnackBar(SnackBar(content: Text('$name is removed')));
              page
                ..pop()
                ..pop();
            },
          ),
          TextButton(onPressed: () => Navigator.of(sheet).pop(), child: const Text('Not yet')),
        ],
      ),
    );
  }
}

/// 5 cattle, the camp, and how long they are there.
class _Standing extends StatelessWidget {
  const _Standing(this.group);

  final Group group;

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context), camp = scope.farm.campName(group.camp);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Look.side, vertical: 14),
      child: Wrap(
        spacing: 14,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(cattleWords(group.cattle.length), style: Look.heading),
          camp.isEmpty ? Text('No camp', style: Look.small) : CampOf(group),
          if (camp.isNotEmpty && group.since != null && scope.farm.campsInQuestion(group.id).isEmpty)
            Text(sinceWords(group.since!, today: scope.book.today), style: Look.small),
        ],
      ),
    );
  }
}

/// Says that the last count was wrong, until someone found out who.
class _WrongCount extends StatelessWidget {
  const _WrongCount(this.groupId, this.count);

  final String groupId;
  final Count count;

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context);
    return Container(
      color: Look.warningTint,
      padding: const EdgeInsets.fromLTRB(Look.side, 5, Look.boxSide, 5),
      constraints: const BoxConstraints(minHeight: 50),
      child: Row(
        spacing: 8,
        children: [
          Expanded(
            child: Text(
              wrongCountWords(count, today: scope.book.today),
              style: Look.strong.copyWith(color: Look.warning),
            ),
          ),
          if (canFindWho(scope, count))
            OutlinedButton(onPressed: () => findWho(context, groupId), child: const Text('Find who')),
        ],
      ),
    );
  }
}
