import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../farm/attention.dart';
import '../../farm/groups.dart';
import '../../farm/record.dart';
import '../../farm/undo.dart';
import '../../farm/whole_group.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../look/form_rows.dart';
import '../look/header.dart';
import '../look/leave_page.dart';
import '../look/look.dart';
import '../look/save_button.dart';
import '../look/undo_bar.dart';
import '../words/count_words.dart';
import '../words/event_words.dart';
import '../words/group_words.dart';
import 'find_who.dart';
import 'pick_groups.dart';

const countSign = Icons.tag;

/// Counts the cattle of one group. [groupId] is picked already when it is given.
///
/// How many should be there shows only after saving, so that nobody counts towards it.
Future<void> openCount(BuildContext context, [String? groupId]) {
  // A message from the page before would cover the button.
  ScaffoldMessenger.of(context).clearSnackBars();
  return Navigator.of(context).push(MaterialPageRoute(builder: (_) => _CountPage(groupId)));
}

class _CountPage extends StatefulWidget {
  const _CountPage(this.groupId);

  final String? groupId;

  @override
  State<_CountPage> createState() => _CountPageState();
}

class _CountPageState extends State<_CountPage> {
  late String? _groupId = widget.groupId;
  final _typed = TextEditingController();

  /// The count that was saved last. The page then shows how it compares with the list.
  Record? _saved;

  @override
  void initState() {
    super.initState();
    _typed.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  /// Null while nothing is filled in. A group can also have 0.
  int? get _counted => int.tryParse(_typed.text);

  void _add(int animals) {
    final now = ((_counted ?? 0) + animals).clamp(0, 9999);
    _typed.text = now == 0 ? '' : '$now';
  }

  Future<void> _save(Group group) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final saved = await FarmScope.of(context).book.countGroup(group.id, _counted!);
    if (mounted) setState(() => _saved = saved);
  }

  void _again() => setState(() {
    _saved = null;
    _typed.clear();
  });

  void _close(Group group) {
    final book = FarmScope.of(context).book, saved = _saved!, messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    showUndo(
      messenger,
      tr('Count saved for {group}', {'group': groupTitle(group.name)}),
      () => book.undo(saved),
    );
  }

  Future<void> _findWho(Group group) async {
    final solved = await findWho(context, group.id);
    if (solved && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    // Another phone can have removed the group.
    final group = _groupId == null ? null : FarmScope.of(context).farm.group(_groupId!);
    final result = _saved != null && group != null;
    return LeavePage(
      what: tr('The count'),
      unsaved: !result && _typed.text.isNotEmpty,
      child: Scaffold(
        appBar: FarmHeader(tr('Count a group')),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(child: ListView(children: result ? _result(group) : _form())),
              const DoubleLine(),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Look.boxSide, vertical: 8),
                child: result ? _closeButton(group) : _saveButton(group),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _saveButton(Group? group) {
    final missing = group == null
        ? tr('Choose the group')
        : _counted == null
        ? tr('Count the cattle')
        : null;
    return SaveButton(
      missing ?? tr('Save {counted} for {group}', {'counted': _counted, 'group': groupTitle(group!.name)}),
      onSave: missing == null ? () => _save(group!) : null,
    );
  }

  Widget _closeButton(Group group) => _isRight
      ? FilledButton(onPressed: () => _close(group), child: Text(tr('Done')))
      : OutlinedButton(
          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(54)),
          onPressed: () => _close(group),
          child: Text(tr('Leave it for now')),
        );

  List<Widget> _form() => [
    FormLine(
      tr('Group'),
      child: PickGroups.one(picked: _groupId, onPicked: (group) => setState(() => _groupId = group)),
    ),
    Padding(
      padding: const EdgeInsets.all(Look.boxSide),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Text(tr('Cattle counted'), style: Look.heading),
          Semantics(
            label: tr('Cattle counted'),
            child: TextField(
              controller: _typed,
              maxLength: 4,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              textAlign: TextAlign.center,
              style: Look.heading.copyWith(fontSize: 38, height: 1.2),
              decoration: const InputDecoration(hintText: '0', counterText: ''),
            ),
          ),
          _TapToCount(onTap: () => _add(1)),
          OutlinedButton(onPressed: () => _add(-1), child: Text(tr('Take one off'))),
        ],
      ),
    ),
  ];

  int get _wasCounted => _saved!.data['counted']! as int;
  int get _expected => _saved!.data['expected']! as int;
  bool get _isRight => _wasCounted == _expected;

  List<Widget> _result(Group group) {
    final scope = FarmScope.of(context), name = groupTitle(group.name);
    final gone = group.cattle.where((animal) => animal.isMissing).length;
    final waiting = scope.farm.countOf(group.id), short = _wasCounted < _expected;
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(Look.side, 40, Look.side, 16),
        child: Column(
          spacing: 8,
          children: [
            _BigSign(right: _isRight),
            Text(
              _isRight ? countWords(_wasCounted, _expected) : offWords(_wasCounted, _expected),
              textAlign: TextAlign.center,
              style: Look.heading.copyWith(fontSize: 30, height: 1.2),
            ),
            Text(
              _isRight
                  ? name
                  : tr('{wasCounted} counted, {expected} on the list for {name}', {
                      'wasCounted': _wasCounted,
                      'expected': _expected,
                      'name': name,
                    }),
              textAlign: TextAlign.center,
            ),
            if (gone > 0)
              Text(tr('{cattle} already marked missing', {'cattle': cattleWords(gone)}), style: Look.small),
            if (!_isRight) ...[
              const SizedBox(height: 6),
              if (waiting != null && canFindWho(scope, waiting))
                FilledButton(
                  onPressed: () => _findWho(group),
                  child: Text(short ? tr('Find who is missing') : tr('Find who does not belong')),
                ),
              OutlinedButton(
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                onPressed: _again,
                child: Text(tr('Count again')),
              ),
            ],
          ],
        ),
      ),
    ];
  }
}

/// A large place to tap with the thumb while the eyes stay on the cattle.
class _TapToCount extends StatelessWidget {
  const _TapToCount({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: Material(
      color: Look.picked,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Look.main, width: 2),
      ),
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 120),
          alignment: Alignment.center,
          padding: const EdgeInsets.all(8),
          child: Text(
            tr('Tap once for each animal'),
            textAlign: TextAlign.center,
            style: Look.strong.copyWith(fontSize: 18),
          ),
        ),
      ),
    ),
  );
}

/// A tick when everyone is there, and an exclamation mark when not.
class _BigSign extends StatelessWidget {
  const _BigSign({required this.right});

  final bool right;

  @override
  Widget build(BuildContext context) => Container(
    width: 64,
    height: 64,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: right ? Look.done : null,
      border: right ? null : Border.all(color: Look.warning, width: 2),
    ),
    child: Icon(
      right ? Icons.check : Icons.priority_high,
      size: 36,
      color: right ? Colors.white : Look.warning,
    ),
  );
}
