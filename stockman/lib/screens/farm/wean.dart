import 'package:flutter/material.dart';

import '../../farm/cattle.dart';
import '../../farm/farm.dart';
import '../../farm/groups.dart';
import '../../farm/record.dart';
import '../../farm/undo.dart';
import '../../farm/weaning.dart';
import '../farm_scope.dart';
import '../look/choices.dart';
import '../look/form_rows.dart';
import '../look/header.dart';
import '../look/leave_page.dart';
import '../look/look.dart';
import '../look/popup.dart';
import '../look/save_button.dart';
import '../look/undo_bar.dart';
import '../look/word_button.dart';
import '../words/animal_words.dart';
import '../words/count_words.dart';
import '../words/group_words.dart';
import '../words/question_words.dart';
import 'new_group.dart';
import 'wean_parts.dart';
import 'wean_weight.dart';

const weanSign = Icons.call_split;

/// Weans the calves of one group: who goes and who stays, what they weigh, and where they go. [groupId] is
/// picked already when it is given.
Future<void> openWean(BuildContext context, [String? groupId]) {
  // A message from the page before would cover the button.
  ScaffoldMessenger.of(context).clearSnackBars();
  return Navigator.of(context).push(MaterialPageRoute(builder: (_) => _WeanPage(groupId)));
}

class _WeanPage extends StatefulWidget {
  const _WeanPage(this.groupId);

  final String? groupId;

  @override
  State<_WeanPage> createState() => _WeanPageState();
}

class _WeanPageState extends State<_WeanPage> {
  late String? _from = widget.groupId;
  String? _to;
  Day? _earlier;

  /// By the ID of the calf. They are kept while another phone changes something.
  final _stay = <String>{}, _sexes = <String, String>{}, _weights = <String, int>{};

  /// The calf that was moved to the other part last. Its row has a colour, so that it is found again.
  String? _moved;

  Farm get _farm => FarmScope.of(context).farm;
  Day get _day => _earlier ?? FarmScope.of(context).book.today;

  /// The groups that have calves to wean.
  List<Group> get _withCalves => [
    for (final group in _farm.groups)
      if (_farm.calvesIn(group.id).isNotEmpty) group,
  ];

  void _move(String calf) => setState(() {
    _stay.contains(calf) ? _stay.remove(calf) : _stay.add(calf);
    _moved = calf;
  });

  Future<void> _weigh(Animal calf) async {
    final others = {
      // The last one that was weighed comes first.
      for (final one in _weights.entries.toList().reversed) one.key: one.value,
    };
    final weight = await askWeight(context, calf, now: _weights[calf.id], others: others, day: _day);
    if (weight == null || !mounted) return;
    setState(() {
      _weights.remove(calf.id);
      if (weight.grams case final grams?) _weights[calf.id] = grams;
    });
  }

  Future<void> _pickFrom() async {
    final from = await showSheet<String>(
      context,
      title: 'Whose calves?',
      builder: (sheet) => Choices(
        {for (final group in _withCalves) group.id: groupTitle(group.name)},
        small: {for (final group in _withCalves) group.id: calvesWords(_farm.calvesIn(group.id).length)},
        inRow: 2,
        picked: _from,
        onPicked: Navigator.of(sheet).pop,
      ),
    );
    if (from != null && mounted) setState(() => _from = from);
  }

  Future<void> _pickTo(Group from) async {
    final to = await showSheet<String>(
      context,
      title: 'Where do they go?',
      builder: (sheet) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Choices(
            {
              for (final group in _farm.groups)
                group.id: group.id == from.id
                    ? 'They stay in ${groupTitle(group.name)}'
                    : groupTitle(group.name),
            },
            small: {
              for (final group in _farm.groups)
                group.id: group.camp == null ? 'No camp' : campNow(_farm, group),
            },
            inRow: 2,
            picked: _to,
            onPicked: Navigator.of(sheet).pop,
          ),
          OutlinedButton(
            onPressed: () async {
              final made = await askNewGroup(sheet);
              if (made != null && sheet.mounted) Navigator.of(sheet).pop(made);
            },
            child: const Text('New group'),
          ),
        ],
      ),
    );
    if (to != null && mounted) setState(() => _to = to);
  }

  Future<void> _save(Group from, Group to, List<Animal> going) async {
    final book = FarmScope.of(context).book, page = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final record = await book.wean(
      [for (final calf in going) WeanedCalf(calf.id, sex: _sexes[calf.id], grams: _weights[calf.id])],
      from: from.id,
      to: to.id,
      on: _day,
    );
    page.pop();
    final where = from.id == to.id ? '' : ', now in ${groupTitle(to.name)}';
    showUndo(messenger, '${calvesWords(going.length)} weaned$where', () => book.undo(record));
  }

  @override
  Widget build(BuildContext context) {
    final farm = _farm, all = _withCalves;
    // With one group that has calves there is nothing to choose.
    final from = farm.group(_from ?? (all.length == 1 ? all.single.id : ''));
    final to = farm.group(_to ?? '');
    final calves = from == null ? const <Animal>[] : farm.calvesIn(from.id);
    final going = [
      for (final calf in calves)
        if (!_stay.contains(calf.id)) calf,
    ];
    final missing = _missing(all, from, to, going);
    return LeavePage(
      what: 'The weaning',
      unsaved: _stay.isNotEmpty || _weights.isNotEmpty || _sexes.isNotEmpty,
      child: Scaffold(
        appBar: const FarmHeader('Wean calves'),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: WeanParts(
                  above: [
                    _line('From', from, all.length > 1 ? _pickFrom : null),
                    if (from != null) _line('To', to, () => _pickTo(from)),
                    WhenLine(
                      today: FarmScope.of(context).book.today,
                      day: _day,
                      onDay: (day) => setState(() => _earlier = day),
                    ),
                  ],
                  going: going,
                  staying: [
                    for (final calf in calves)
                      if (_stay.contains(calf.id)) calf,
                  ],
                  day: _day,
                  sexes: _sexes,
                  weights: _weights,
                  moved: _moved,
                  onMove: _move,
                  onWeigh: _weigh,
                  onSex: (calf, sex) => setState(() => _sexes[calf] = sex),
                ),
              ),
              const DoubleLine(),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Look.boxSide, vertical: 8),
                child: SaveButton(
                  missing ?? 'Wean ${calvesWords(going.length)}',
                  onSave: missing == null ? () => _save(from!, to!, going) : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// What still has to be chosen, or null when they can be weaned.
  String? _missing(List<Group> all, Group? from, Group? to, List<Animal> going) {
    if (all.isEmpty) return 'No group has calves';
    if (from == null) return 'Choose the group';
    if (going.isEmpty) return 'No calf goes';
    for (final calf in going) {
      if (calf.sex == null && _sexes[calf.id] == null) return 'Is ${tagWords(calf)} a heifer or a bull?';
    }
    return to == null ? 'Choose where they go' : null;
  }

  Widget _line(String title, Group? group, VoidCallback? onPick) => FormLine(
    title,
    child: Row(
      children: [
        Expanded(
          child: Text(
            group == null
                ? 'Not chosen'
                : [groupTitle(group.name), if (group.camp != null) campNow(_farm, group)].join(', '),
            style: group == null ? Look.plain.copyWith(color: Look.quiet) : Look.heading,
          ),
        ),
        if (onPick != null)
          WordButton(
            group == null ? 'Choose' : 'Change',
            label: '${group == null ? 'Choose' : 'Change'} ${title.toLowerCase()} which group',
            onPressed: onPick,
          ),
      ],
    ),
  );
}
