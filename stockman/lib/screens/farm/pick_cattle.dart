import 'package:flutter/material.dart';

import '../../farm/cattle.dart';
import '../../farm/groups.dart';
import '../farm_scope.dart';
import '../look/choices.dart';
import '../look/ear_tag.dart';
import '../look/header.dart';
import '../look/look.dart';
import '../words/animal_words.dart';
import '../words/count_words.dart';
import '../words/group_words.dart';

/// Lets someone tick animals out of [cattle]. Gives their IDs, or null when they went back.
///
/// [button] gives the words on the button for that many, and it can't be tapped at none unless
/// [noneIsFine]. [confirm] can ask once more before the list closes. What was ticked stays when the
/// answer is no.
Future<List<String>?> pickCattle(
  BuildContext context, {
  required String title,
  required List<Animal> cattle,
  required String Function(int ticked) button,
  bool noneIsFine = false,
  List<String> ticked = const [],
  Future<bool> Function(BuildContext context, List<String> ticked)? confirm,
}) {
  // A message from the page before would cover the button.
  ScaffoldMessenger.of(context).clearSnackBars();
  return Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => _PickCattle(
        title: title,
        cattle: cattle,
        button: button,
        noneIsFine: noneIsFine,
        ticked: ticked,
        confirm: confirm,
      ),
    ),
  );
}

class _PickCattle extends StatefulWidget {
  const _PickCattle({
    required this.title,
    required this.cattle,
    required this.button,
    required this.noneIsFine,
    required this.ticked,
    required this.confirm,
  });

  final String title;
  final List<Animal> cattle;
  final String Function(int ticked) button;
  final bool noneIsFine;
  final List<String> ticked;
  final Future<bool> Function(BuildContext context, List<String> ticked)? confirm;

  @override
  State<_PickCattle> createState() => _PickCattleState();
}

class _PickCattleState extends State<_PickCattle> {
  late final _ticked = {...widget.ticked};
  final _typed = TextEditingController();
  bool _finding = false;

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  void _find(bool finding) => setState(() {
    _finding = finding;
    _typed.clear();
  });

  void _tick(Iterable<Animal> cattle, bool ticked) => setState(() {
    final ids = [for (final animal in cattle) animal.id];
    ticked ? _ticked.addAll(ids) : _ticked.removeAll(ids);
  });

  /// While someone looks for a tag, only what is found, with the exact tag first.
  List<Animal> _shown(BuildContext context) {
    if (_typed.text.trim().isEmpty) return widget.cattle;
    final here = {for (final animal in widget.cattle) animal.id};
    return [
      for (final animal in FarmScope.of(context).farm.find(_typed.text))
        if (here.contains(animal.id)) animal,
    ];
  }

  Future<void> _done() async {
    // In the order of the tags, not in the order of the taps.
    final ticked = [
      for (final animal in widget.cattle)
        if (_ticked.contains(animal.id)) animal.id,
    ];
    final yes = await widget.confirm?.call(context, ticked) ?? true;
    if (yes && mounted) Navigator.of(context).pop(ticked);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: _finding
        ? FindHeader(typed: _typed, onClose: () => _find(false))
        : FarmHeader(
            widget.title,
            actions: [
              IconButton(
                tooltip: 'Find a tag number',
                icon: const Icon(Icons.search),
                onPressed: () => _find(true),
              ),
            ],
          ),
    body: SafeArea(
      child: ListenableBuilder(
        listenable: _typed,
        builder: (context, _) => Column(
          children: [
            Expanded(child: _list(_shown(context))),
            const DoubleLine(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Look.boxSide, vertical: 8),
              child: FilledButton(
                onPressed: _ticked.isEmpty && !widget.noneIsFine ? null : _done,
                child: Text(widget.button(_ticked.length), textAlign: TextAlign.center),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _list(List<Animal> shown) {
    final all = shown.every((animal) => _ticked.contains(animal.id));
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.only(left: Look.side, right: 8),
          child: Row(
            children: [
              Expanded(child: Text(cattleWords(shown.length), style: Look.strong)),
              if (shown.isNotEmpty)
                TextButton(
                  onPressed: () => _tick(shown, !all),
                  child: Text(all ? 'Tick none' : 'Tick these ${shown.length}'),
                ),
            ],
          ),
        ),
        const Divider(height: 1, color: Look.line),
        Expanded(
          child: ListView.builder(
            itemCount: shown.length,
            itemBuilder: (context, index) {
              final animal = shown[index], ticked = _ticked.contains(animal.id);
              return MergeSemantics(
                child: Semantics(
                  checked: ticked,
                  child: CattleRow(animal, end: TickBox(ticked), onTap: () => _tick([animal], !ticked)),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// One animal in a list: its tag, the red line, its kind, and its group with the camp.
class CattleRow extends StatelessWidget {
  const CattleRow(this.animal, {super.key, required this.end, required this.onTap});

  final Animal animal;

  /// What stands at the end, such as a box to tick.
  final Widget end;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final farm = FarmScope.of(context).farm;
    final group = animal.group == null ? null : farm.group(animal.group!);
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 58),
        padding: const EdgeInsets.only(right: 15),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Look.line)),
        ),
        child: IntrinsicHeight(
          child: Row(
            children: [
              Container(
                width: Look.tagColumn,
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(vertical: 5),
                decoration: const BoxDecoration(
                  border: Border(right: BorderSide(color: Look.tagLine)),
                ),
                child: EarTag(tag: animal.tag, colour: animal.colour),
              ),
              Expanded(
                child: Center(child: Text(kindWords(animal.kind), style: Look.strong)),
              ),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      group == null ? 'No group yet' : groupTitle(group.name),
                      style: group == null ? Look.small : Look.strong,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (group != null) CampName(farm.campName(group.camp)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              end,
            ],
          ),
        ),
      ),
    );
  }
}

/// The ear tags of a few animals beside each other, and how many more there are.
class TagsOf extends StatelessWidget {
  const TagsOf(this.cattle, {super.key});

  final List<Animal> cattle;

  static const _atMost = 8;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 4,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      for (final animal in cattle.take(_atMost)) EarTag(tag: animal.tag, colour: animal.colour, width: 44),
      if (cattle.length > _atMost) Text('and ${cattle.length - _atMost} more', style: Look.small),
    ],
  );
}
