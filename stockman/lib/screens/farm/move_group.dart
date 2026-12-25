import 'package:flutter/material.dart';

import '../../farm/cattle.dart';
import '../../farm/farm.dart';
import '../../farm/groups.dart';
import '../../farm/record.dart';
import '../../farm/undo.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../look/choices.dart';
import '../look/form_rows.dart';
import '../look/header.dart';
import '../look/leave_page.dart';
import '../look/look.dart';
import '../look/save_button.dart';
import '../look/undo_bar.dart';
import '../words/count_words.dart';
import '../words/day_words.dart';
import '../words/group_words.dart';
import '../words/question_words.dart';
import 'new_group.dart';
import 'pick_camp.dart';
import 'pick_cattle.dart';
import 'pick_groups.dart';

/// Moves a whole group to another camp. A few of its cattle can stay behind in another group. Without a
/// [groupId] the page asks which group.
Future<void> openMoveGroup(BuildContext context, [String? groupId]) {
  // A message from the page before would cover the button.
  ScaffoldMessenger.of(context).clearSnackBars();
  return Navigator.of(context).push(MaterialPageRoute(builder: (_) => _MoveGroup(groupId)));
}

/// How long a group stands in its camp.
String sinceWords(Day since, {required Day today}) => switch (since.daysUntil(today)) {
  <= 0 => tr('since today'),
  1 => tr('1 day'),
  final days => tr('{days} days', {'days': days}),
};

class _MoveGroup extends StatefulWidget {
  const _MoveGroup(this.group);

  final String? group;

  @override
  State<_MoveGroup> createState() => _MoveGroupState();
}

class _MoveGroupState extends State<_MoveGroup> {
  late String? _group = widget.group;
  final _camp = PickedCamp();

  /// The cattle that were ticked to stay behind, and the group they go to. Null stands for a new group.
  var _ticked = <String>[];
  String? _stayIn;
  final _newName = TextEditingController();

  Day? _earlier;

  @override
  void dispose() {
    _camp.dispose();
    _newName.dispose();
    super.dispose();
  }

  void _pickGroup(String group) => setState(() {
    _group = group;
    _ticked = [];
    _stayIn = null;
    if (_camp.knownIn(_farm) == _farm.group(group)?.camp) _camp.tap(null);
  });

  Farm get _farm => FarmScope.of(context).farm;
  Day get _today => FarmScope.of(context).book.today;

  Day get _day => _earlier ?? _today;

  Future<void> _pickStay(Group group) async {
    final stay = await pickCattle(
      context,
      title: tr('Who stays behind?'),
      cattle: group.cattle,
      ticked: _ticked,
      noneIsFine: true,
      button: (n) => n == 0
          ? tr('Nobody stays behind')
          : tr(n == 1 ? '{cattle} stays behind' : '{cattle} stay behind', {'cattle': cattleWords(n)}),
    );
    if (stay == null || !mounted) return;
    setState(() {
      _ticked = stay;
      if (_newName.text.isEmpty) _newName.text = groupTitle(_farm.nextGroupName);
    });
  }

  /// Those that stay behind. Only cattle that are still in this group, because another phone can have moved one.
  List<Animal> _stay(Group group) => [
    for (final animal in group.cattle)
      if (_ticked.contains(animal.id)) animal,
  ];

  /// What still has to be chosen or put right, or null when the group can move.
  String? _missing(Group? group) {
    if (group == null) return tr('Choose the group');
    final camp = _camp.nameIn(_farm);
    if (camp.isEmpty) return tr('Choose the camp');
    if (_camp.knownIn(_farm) case final known? when known == group.camp) {
      return tr('{group} is already in {camp}', {'group': groupTitle(group.name), 'camp': camp});
    }
    final stay = _stay(group);
    if (stay.isNotEmpty) {
      if (stay.length == group.cattle.length) return tr('Everyone stays behind');
      if (_stayIn == null) {
        if (wrongGroupName(_farm, _newName.text) case final wrong?) return wrong;
      }
    }
    if (group.since case final since? when group.camp != null && since.isAfter(_day)) {
      return tr('It came to {camp} {onDay}', {'camp': campNow(_farm, group), 'onDay': _onDay(since)});
    }
    return null;
  }

  /// "today", "yesterday" or "on 14 Dec", inside a sentence.
  String _onDay(Day day) => switch (day.daysUntil(_today)) {
    0 || 1 => dayWords(day, today: _today).toLowerCase(),
    _ => tr('on {day}', {'day': dayWords(day, today: _today)}),
  };

  Future<void> _save(Group group) async {
    final title = groupTitle(group.name), camp = _camp.nameIn(_farm);
    final stay = [for (final animal in _stay(group)) animal.id];
    final messenger = ScaffoldMessenger.of(context), page = Navigator.of(context);
    final book = FarmScope.of(context).book;
    // A new camp and the move are saved together, or neither of them.
    late Record moved;
    await book.saveTogether((draft) async {
      final to = await _camp.saveIn(draft);
      moved = await draft.moveGroup(
        group.id,
        camp: to!,
        stay: stay,
        stayIn: stay.isEmpty ? null : _stayIn,
        stayInNew: stay.isEmpty || _stayIn != null ? null : groupNameOf(_newName.text),
        on: _day,
      );
    });
    page.pop();
    showUndo(
      messenger,
      tr('{title} moved to {camp}', {'title': title, 'camp': camp}),
      () => book.undo(moved),
    );
  }

  @override
  Widget build(BuildContext context) {
    final farm = _farm, group = _group == null ? null : farm.group(_group!);
    return ListenableBuilder(
      listenable: Listenable.merge([_camp, _newName]),
      builder: (context, _) {
        final missing = _missing(group);
        return LeavePage(
          what: tr('The move'),
          unsaved: _camp.nameIn(farm).isNotEmpty || _ticked.isNotEmpty,
          child: Scaffold(
            appBar: FarmHeader(tr('Move a group')),
            body: SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: ListView(
                      children: [
                        FormLine(
                          tr('Group'),
                          note: group == null ? null : _standing(farm, group),
                          child: PickGroups.one(picked: _group, onPicked: _pickGroup),
                        ),
                        FormLine(tr('To camp'), child: CampPicker(_camp, without: group?.camp)),
                        if (group != null && group.cattle.isNotEmpty) ...[
                          FormLine(tr('Stay behind'), child: _staying(group)),
                          if (_stay(group).isNotEmpty)
                            FormLine(tr('In group'), child: _stayingIn(farm, group)),
                        ],
                        WhenLine(today: _today, day: _day, onDay: (day) => setState(() => _earlier = day)),
                      ],
                    ),
                  ),
                  const DoubleLine(),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Look.boxSide, vertical: 8),
                    child: SaveButton(
                      missing ??
                          tr('Move {group} to {camp}', {
                            'group': groupTitle(group!.name),
                            'camp': _camp.nameIn(farm),
                          }),
                      onSave: missing == null ? () => _save(group!) : null,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// 5 cattle, in Valley for 14 days.
  String _standing(Farm farm, Group group) {
    final cattle = cattleWords(group.cattle.length);
    if (group.camp == null || group.since == null) return tr('{cattle}, no camp yet', {'cattle': cattle});
    final since = sinceWords(group.since!, today: _today);
    final long = since == 'since today' ? since : tr('for {since}', {'since': since});
    return tr('{cattle}, in {camp} {long}', {'cattle': cattle, 'camp': campNow(farm, group), 'long': long});
  }

  Widget _staying(Group group) => PickLine.of(
    _stay(group).isEmpty ? null : TagsOf(_stay(group)),
    none: tr('Nobody'),
    what: tr('who stays behind'),
    onPick: () => _pickStay(group),
  );

  /// Only groups that stand in the camp that the others leave, because these cattle don't walk.
  Widget _stayingIn(Farm farm, Group group) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 6,
    children: [
      Choices<String?>(
        {
          for (final other in farm.groups)
            if (other.id != group.id && other.camp == group.camp) other.id: groupTitle(other.name),
          null: tr('New group'),
        },
        inRow: 2,
        picked: _stayIn,
        onPicked: (other) => setState(() => _stayIn = other),
      ),
      if (_stayIn == null) GroupNameField(_newName),
      if (group.camp != null) Text(tr('Stays in {camp}', {'camp': campNow(farm, group)}), style: Look.small),
    ],
  );
}
