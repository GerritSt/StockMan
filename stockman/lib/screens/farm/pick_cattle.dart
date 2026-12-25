import 'package:flutter/material.dart';

import '../../farm/cattle.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../herd/herd_filter.dart';
import '../herd/herd_list.dart';
import '../look/choices.dart';
import '../look/ear_tag.dart';
import '../look/header.dart';
import '../look/look.dart';
import '../look/word_button.dart';
import '../words/count_words.dart';

/// Lets someone tick animals out of [cattle]. Gives their IDs, or null when they went back.
///
/// [button] gives the words on the button for that many, and it can't be tapped at none unless
/// [noneIsFine]. Without [tickAll] each animal has to be ticked by itself. [confirm] can ask once more
/// before the list closes. What was ticked stays when the answer is no.
Future<List<String>?> pickCattle(
  BuildContext context, {
  required String title,
  required List<Animal> cattle,
  required String Function(int ticked) button,
  bool noneIsFine = false,
  bool tickAll = true,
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
        tickAll: tickAll,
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
    required this.tickAll,
    required this.ticked,
    required this.confirm,
  });

  final String title;
  final List<Animal> cattle;
  final String Function(int ticked) button;
  final bool noneIsFine, tickAll;
  final List<String> ticked;
  final Future<bool> Function(BuildContext context, List<String> ticked)? confirm;

  @override
  State<_PickCattle> createState() => _PickCattleState();
}

class _PickCattleState extends State<_PickCattle> {
  late final _ticked = {...widget.ticked};
  late final _view = HerdView(among: {for (final animal in widget.cattle) animal.id})..addListener(_redraw);
  final _typed = TextEditingController();
  bool _finding = false;

  /// With fewer than this, everything is seen with a little scrolling.
  static const _many = 25;
  bool get _canFilter => widget.tickAll && widget.cattle.length >= _many;

  void _redraw() => setState(() {});

  @override
  void dispose() {
    _view.dispose();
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
    final scope = FarmScope.of(context);
    if (_typed.text.trim().isEmpty) return _view.cattleOf(scope.farm, scope.book.today);
    return [
      for (final animal in scope.farm.find(_typed.text))
        if (_view.among!.contains(animal.id)) animal,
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
                tooltip: tr('Find a tag number'),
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
              if (shown.isNotEmpty && widget.tickAll)
                WordButton(
                  all ? tr('Tick none') : tr('Tick these {n}', {'n': shown.length}),
                  onPressed: () => _tick(shown, !all),
                ),
              if (_canFilter && !_finding) FilterButton(_view),
            ],
          ),
        ),
        const Divider(height: 1, color: Look.line),
        if (_view.filtered && !_finding) FilterLabels(_view),
        HerdHeadings(sortedBy: _view.column, turned: _view.turned, onSort: _view.sortBy, last: _atEnd(null)),
        Expanded(
          child: ListView.builder(
            itemCount: shown.length,
            itemBuilder: (context, index) {
              final animal = shown[index], ticked = _ticked.contains(animal.id);
              return Semantics(
                checked: ticked,
                child: HerdRow(
                  animal,
                  last: _atEnd(TickBox(ticked)),
                  was: FarmScope.of(context).farm.foundBy(animal, _typed.text),
                  onTap: () => _tick([animal], !ticked),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// As wide above the list as in each row, so that the columns stay under their headings.
Widget _atEnd(Widget? box) => SizedBox(width: 44, child: Center(child: box));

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
      if (cattle.length > _atMost)
        Text(tr('and {n} more', {'n': cattle.length - _atMost}), style: Look.small),
    ],
  );
}
