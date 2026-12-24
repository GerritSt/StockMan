import 'package:flutter/material.dart';

import '../../farm/cattle.dart';
import '../../farm/farm.dart';
import '../../farm/groups.dart';
import '../../farm/record.dart';
import '../farm_scope.dart';
import '../look/choices.dart';
import '../look/header.dart';
import '../look/look.dart';
import '../look/save_button.dart';
import '../words/count_words.dart';
import '../words/day_words.dart';
import '../words/group_words.dart';
import '../words/question_words.dart';
import 'new_group.dart';
import 'pick_camp.dart';
import 'pick_cattle.dart';

/// Moves a whole group to another camp. A few of its cattle can stay behind in another group.
Future<void> openMoveGroup(BuildContext context, String groupId) {
  // A message from the page before would cover the button.
  ScaffoldMessenger.of(context).clearSnackBars();
  return Navigator.of(context).push(MaterialPageRoute(builder: (_) => _MoveGroup(groupId)));
}

/// How long a group stands in its camp.
String sinceWords(Day since, {required Day today}) => switch (since.daysUntil(today)) {
  <= 0 => 'since today',
  1 => '1 day',
  final days => '$days days',
};

enum _When { today, yesterday, earlier }

class _MoveGroup extends StatefulWidget {
  const _MoveGroup(this.group);

  final String group;

  @override
  State<_MoveGroup> createState() => _MoveGroupState();
}

class _MoveGroupState extends State<_MoveGroup> {
  late String _group = widget.group;
  final _camp = PickedCamp();

  /// The cattle that were ticked to stay behind, and the group they go to. Null stands for a new group.
  var _ticked = <String>[];
  String? _stayIn;
  final _newName = TextEditingController();

  _When _when = _When.today;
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

  Day? get _day => switch (_when) {
    _When.today => _today,
    _When.yesterday => _today.plus(-1),
    _When.earlier => _earlier,
  };

  Future<void> _pickWhen(_When when) async {
    if (when != _When.earlier) return setState(() => _when = when);
    final picked = await showDatePicker(
      context: context,
      initialDate: _date(_earlier ?? _today),
      firstDate: _date(_today.plus(-5 * 365)),
      lastDate: _date(_today),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _when = when;
      _earlier = Day.of(picked);
    });
  }

  static DateTime _date(Day day) => DateTime.parse(day.text);

  Future<void> _pickStay(Group group) async {
    final stay = await pickCattle(
      context,
      title: 'Who stays behind?',
      cattle: group.cattle,
      ticked: _ticked,
      noneIsFine: true,
      button: (n) => n == 0 ? 'Nobody stays behind' : '${cattleWords(n)} ${n == 1 ? 'stays' : 'stay'} behind',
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
    if (group == null) return 'Choose the group';
    final camp = _camp.nameIn(_farm);
    if (camp.isEmpty) return 'Choose the camp';
    if (_camp.knownIn(_farm) case final known? when known == group.camp) {
      return '${groupTitle(group.name)} is already in $camp';
    }
    final stay = _stay(group);
    if (stay.isNotEmpty) {
      if (stay.length == group.cattle.length) return 'Everyone stays behind';
      if (_stayIn == null) {
        if (wrongGroupName(_farm, _newName.text) case final wrong?) return wrong;
      }
    }
    if (group.since case final since? when group.camp != null && since.isAfter(_day!)) {
      return 'It came to ${campNow(_farm, group)} ${_onDay(since)}';
    }
    return null;
  }

  /// "today", "yesterday" or "on 14 Dec", inside a sentence.
  String _onDay(Day day) => switch (day.daysUntil(_today)) {
    0 || 1 => dayWords(day, today: _today).toLowerCase(),
    _ => 'on ${dayWords(day, today: _today)}',
  };

  Future<void> _save(Group group) async {
    final title = groupTitle(group.name), camp = _camp.nameIn(_farm);
    final stay = [for (final animal in _stay(group)) animal.id];
    final messenger = ScaffoldMessenger.of(context);
    // A new camp and the move are saved together, or neither of them.
    await FarmScope.of(context).book.saveTogether((draft) async {
      final to = await _camp.saveIn(draft);
      await draft.moveGroup(
        group.id,
        camp: to!,
        stay: stay,
        stayIn: stay.isEmpty ? null : _stayIn,
        stayInNew: stay.isEmpty || _stayIn != null ? null : groupNameOf(_newName.text),
        on: _day,
      );
    });
    messenger.showSnackBar(SnackBar(content: Text('$title moved to $camp')));
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final farm = _farm, group = farm.group(_group);
    return Scaffold(
      appBar: const FarmHeader('Move a group'),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                children: [
                  _Part('Group', _groups(farm, group)),
                  _Part('To camp', CampPicker(_camp, without: group?.camp)),
                  if (group != null && group.cattle.isNotEmpty) ...[
                    _Part('Stay behind', _staying(group)),
                    if (_stay(group).isNotEmpty) _Part('In group', _stayingIn(farm, group)),
                  ],
                  _Part('When', _whenChoices()),
                ],
              ),
            ),
            const DoubleLine(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Look.boxSide, vertical: 8),
              child: ListenableBuilder(
                listenable: Listenable.merge([_camp, _newName]),
                builder: (context, _) {
                  final missing = _missing(group);
                  return SaveButton(
                    missing ?? 'Move ${groupTitle(group!.name)} to ${_camp.nameIn(farm)}',
                    onSave: missing == null ? () => _save(group!) : null,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _groups(Farm farm, Group? group) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 6,
    children: [
      Choices(
        {for (final one in farm.groups) one.id: groupTitle(one.name)},
        small: {for (final one in farm.groups) one.id: campOrNone(farm, one)},
        inRow: 3,
        picked: _group,
        onPicked: _pickGroup,
      ),
      if (group != null) Text(_standing(farm, group), style: Look.small),
    ],
  );

  /// 5 cattle, in Valley for 14 days.
  String _standing(Farm farm, Group group) {
    final cattle = cattleWords(group.cattle.length);
    if (group.camp == null || group.since == null) return '$cattle, no camp yet';
    final since = sinceWords(group.since!, today: _today);
    final long = since == 'since today' ? since : 'for $since';
    return '$cattle, in ${campNow(farm, group)} $long';
  }

  Widget _staying(Group group) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 6,
    children: [
      if (_stay(group).isNotEmpty) TagsOf(_stay(group)),
      OutlinedButton(
        style: OutlinedButton.styleFrom(
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(horizontal: 12),
        ),
        onPressed: () => _pickStay(group),
        child: Text(_stay(group).isEmpty ? 'Nobody' : 'Change'),
      ),
    ],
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
          null: 'New group',
        },
        inRow: 2,
        picked: _stayIn,
        onPicked: (other) => setState(() => _stayIn = other),
      ),
      if (_stayIn == null) GroupNameField(_newName),
      if (group.camp != null) Text('Stays in ${campNow(farm, group)}', style: Look.small),
    ],
  );

  Widget _whenChoices() => Choices(
    const {_When.today: 'Today', _When.yesterday: 'Yesterday', _When.earlier: 'Earlier'},
    small: {if (_earlier != null) _When.earlier: dayWords(_earlier!, today: _today)},
    picked: _when,
    onPicked: _pickWhen,
  );
}

/// The camp of a group, or No camp.
String campOrNone(Farm farm, Group group) => group.camp == null ? 'No camp' : campNow(farm, group);

/// One part of the page: what it is about at the left, and the choice at the right.
class _Part extends StatelessWidget {
  const _Part(this.title, this.child);

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(16, 7, Look.boxSide, 7),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: Look.line)),
    ),
    child: Row(
      children: [
        SizedBox(width: 78, child: Text(title, style: Look.heading)),
        Expanded(child: child),
      ],
    ),
  );
}
