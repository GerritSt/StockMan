import 'package:flutter/material.dart';

import '../../farm/attention.dart';
import '../../farm/cattle.dart';
import '../../farm/farm.dart';
import '../../farm/groups.dart';
import '../../farm/jobs/weigh.dart';
import '../../farm/questions.dart';
import '../../farm/record.dart';
import '../../farm/sessions.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../look/choices.dart';
import '../look/look.dart';
import '../look/popup.dart';
import '../words/count_words.dart';
import '../words/group_words.dart';
import 'herd_list.dart';

/// The name of each kind for more than one, in the order of a herd book.
Map<String, String> get _kindNames => {
  'cow': tr('Cows'),
  'heifer': tr('Heifers'),
  'bull': tr('Bulls'),
  'steer': tr('Steers'),
  'calf': tr('Calves'),
};

String get _soldOrDead => tr('Sold or dead');

/// Which cattle the list shows, and in which order. The page and the filter sheet share it.
class HerdView extends ChangeNotifier {
  HerdView({String? groupId, this.among}) : _groups = {?groupId};

  /// The IDs to choose from, for a page that offers only some of the herd.
  final Set<String>? among;

  HerdColumn column = HerdColumn.tag;
  bool turned = false;

  final Set<String> _groups;
  final _pickedKinds = <String>{};
  bool attention = false;

  /// Shows those that were sold or died, instead of the herd.
  bool gone = false;

  /// The IDs of the picked groups, also of one that was removed since.
  Iterable<String> get groups => _groups;
  bool hasGroup(String id) => _groups.contains(id);
  bool hasKind(String kind) => _pickedKinds.contains(kind);
  bool get filtered => _groups.isNotEmpty || _pickedKinds.isNotEmpty || attention || gone;

  /// The first tap on a heading sorts by it. The next one turns the order around.
  void sortBy(HerdColumn picked) {
    turned = column == picked && !turned;
    column = picked;
    notifyListeners();
  }

  void tapGroup(String id) => _change(() => _groups.remove(id) || _groups.add(id));
  void tapKind(String kind) => _change(() => _pickedKinds.remove(kind) || _pickedKinds.add(kind));
  void tapAttention() => _change(() {
    attention = !attention;
    gone = false;
  });

  /// Nothing about an animal that left needs attention, so the two don't go together.
  void tapGone() => _change(() {
    gone = !gone;
    attention = false;
  });

  void clear() => _change(() {
    _groups.clear();
    _pickedKinds.clear();
    attention = false;
    gone = false;
  });

  void _change(void Function() change) {
    change();
    notifyListeners();
  }

  /// Everything there is to filter.
  List<Animal> allOf(Farm farm) => [
    for (final animal in gone ? farm.gone : farm.cattle)
      if (among?.contains(animal.id) ?? true) animal,
  ];

  List<Animal> cattleOf(Farm farm, Day today) {
    final waiting = attention ? needAttention(farm, today) : const <String>{};
    final shown = [
      for (final animal in allOf(farm))
        if ((_groups.isEmpty || _groups.contains(animal.group)) &&
            (_pickedKinds.isEmpty || _pickedKinds.contains(animal.kind)) &&
            (!attention || waiting.contains(animal.id)))
          animal,
    ]..sort((a, b) => compareTags(a.tag, b.tag));
    if (column == HerdColumn.tag) return turned ? shown.reversed.toList() : shown;

    // Looked up once for each animal, not again at every comparison.
    final places = {for (final animal in shown) animal.id: _place(farm, animal)};
    return shown..sort((a, b) {
      final one = places[a.id], other = places[b.id];
      // An animal without a weight or group stays at the end, whichever way the list is turned.
      if (one == null || other == null) {
        if (one != other) return one == null ? 1 : -1;
      } else if (one != other) {
        return turned ? other.compareTo(one) : one.compareTo(other);
      }
      return compareTags(a.tag, b.tag);
    });
  }

  int? _place(Farm farm, Animal animal) {
    final place = switch (column) {
      HerdColumn.tag => null,
      HerdColumn.kind => animalKinds.indexOf(animal.kind),
      HerdColumn.group => farm.groups.indexWhere((group) => group.id == animal.group),
      HerdColumn.weight => farm.lastWeight(animal.id)?.data[Weigh.grams] as int?,
    };
    return place == -1 ? null : place;
  }

  /// The cattle that wait for someone: a check, a reminder, a missing one, or two phones that disagree.
  static Set<String> needAttention(Farm farm, Day today) => {
    for (final one in farm.attention(today)) one.of,
    for (final animal in farm.cattle)
      if (farm.isInQuestion(animal.id)) animal.id,
  };
}

/// Opens the filter. It is dark while something is filtered.
class FilterButton extends StatelessWidget {
  const FilterButton(this.view, {super.key});

  final HerdView view;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tr('Filter'),
    isSelected: view.filtered,
    color: Look.main,
    style: view.filtered
        ? IconButton.styleFrom(
            backgroundColor: Look.main,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          )
        : null,
    icon: const Icon(Icons.filter_list),
    onPressed: () => showSheet<void>(context, title: tr('Filter'), builder: (_) => FilterSheet(view)),
  );
}

/// A small label for each filter in use. A tap takes it off.
class FilterLabels extends StatelessWidget {
  const FilterLabels(this.view, {super.key});

  final HerdView view;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: Look.line)),
    ),
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: Look.boxSide, vertical: 6),
      child: Row(
        spacing: 8,
        children: [
          if (view.attention) _label(tr('Needs attention'), view.tapAttention),
          if (view.gone) _label(_soldOrDead, view.tapGone),
          for (final group in view.groups)
            _label(
              groupTitle(FarmScope.of(context).farm.now(group, What.name) as String? ?? ''),
              () => view.tapGroup(group),
            ),
          for (final MapEntry(key: kind, value: words) in _kindNames.entries)
            if (view.hasKind(kind)) _label(words, () => view.tapKind(kind)),
        ],
      ),
    ),
  );

  Widget _label(String words, VoidCallback onTap) => Semantics(
    label: tr('Remove {words}', {'words': words}),
    button: true,
    excludeSemantics: true,
    onTap: onTap,
    child: TextButton.icon(
      style: TextButton.styleFrom(backgroundColor: Look.tint, shape: const StadiumBorder()),
      onPressed: onTap,
      iconAlignment: IconAlignment.end,
      icon: const Icon(Icons.close, size: 17),
      label: Text(words),
    ),
  );
}

/// Picks groups and kinds. The list behind it follows every tap.
class FilterSheet extends StatelessWidget {
  const FilterSheet(this.view, {super.key});

  final HerdView view;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: view,
    builder: (context, _) {
      final scope = FarmScope.of(context), farm = scope.farm, today = scope.book.today;
      final all = view.allOf(farm), waiting = HerdView.needAttention(farm, today);
      final attention = farm.cattle.where((animal) => waiting.contains(animal.id)).length;
      final gone = view.among == null ? farm.gone.length : 0;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          if (farm.groups.isNotEmpty) ...[
            Text(tr('Group'), style: Look.heading),
            BoxGrid(
              inRow: 3,
              children: [
                for (final group in farm.groups)
                  _FilterBox(
                    groupTitle(group.name),
                    cattleWords(all.where((animal) => animal.group == group.id).length),
                    ticked: view.hasGroup(group.id),
                    onTap: () => view.tapGroup(group.id),
                  ),
              ],
            ),
          ],
          Text(tr('Kind'), style: Look.heading),
          BoxGrid(
            inRow: 3,
            children: [
              for (final MapEntry(key: kind, value: words) in _kindNames.entries)
                _FilterBox(
                  words,
                  '${all.where((animal) => animal.kind == kind).length}',
                  ticked: view.hasKind(kind),
                  onTap: () => view.tapKind(kind),
                ),
            ],
          ),
          if (attention > 0 || view.attention || gone > 0)
            BoxGrid(
              inRow: gone > 0 ? 2 : 1,
              children: [
                _FilterBox(
                  tr('Needs attention'),
                  '$attention',
                  ticked: view.attention,
                  onTap: view.tapAttention,
                ),
                if (gone > 0) _FilterBox(_soldOrDead, '$gone', ticked: view.gone, onTap: view.tapGone),
              ],
            ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(tr('Show {cattle}', {'cattle': cattleWords(view.cattleOf(farm, today).length)})),
          ),
          if (view.filtered) TextButton(onPressed: view.clear, child: Text(tr('Clear the filters'))),
        ],
      );
    },
  );
}

class _FilterBox extends StatelessWidget {
  const _FilterBox(this.title, this.count, {required this.ticked, required this.onTap});

  final String title, count;
  final bool ticked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    checked: ticked,
    child: OutlinedButton(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 60),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        foregroundColor: ticked ? Colors.white : Look.text,
        backgroundColor: ticked ? Look.main : Look.background,
      ),
      onPressed: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w700),
            textAlign: TextAlign.center,
          ),
          Text(count, style: TextStyle(fontSize: 14, color: ticked ? Colors.white : Look.quiet)),
        ],
      ),
    ),
  );
}
