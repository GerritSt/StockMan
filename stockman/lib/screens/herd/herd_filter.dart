import 'package:flutter/material.dart';

import '../../farm/cattle.dart';
import '../../farm/farm.dart';
import '../../farm/groups.dart';
import '../../farm/jobs/weigh.dart';
import '../../farm/questions.dart';
import '../../farm/record.dart';
import '../../farm/sessions.dart';
import '../farm_scope.dart';
import '../look/choices.dart';
import '../look/look.dart';
import '../words/count_words.dart';
import '../words/group_words.dart';
import 'herd_list.dart';

/// The name of each kind for more than one, in the order of a herd book.
const _kindNames = {'cow': 'Cows', 'heifer': 'Heifers', 'bull': 'Bulls', 'steer': 'Steers', 'calf': 'Calves'};

/// Which cattle the list shows, and in which order. The page and the filter sheet share it.
class HerdView extends ChangeNotifier {
  HerdView({String? groupId}) : _groups = {?groupId};

  HerdColumn column = HerdColumn.tag;
  bool turned = false;

  final Set<String> _groups;
  final _pickedKinds = <String>{};
  bool attention = false;

  /// The IDs of the picked groups, also of one that was removed since.
  Iterable<String> get groups => _groups;
  bool hasGroup(String id) => _groups.contains(id);
  bool hasKind(String kind) => _pickedKinds.contains(kind);
  bool get filtered => _groups.isNotEmpty || _pickedKinds.isNotEmpty || attention;

  /// The first tap on a heading sorts by it. The next one turns the order around.
  void sortBy(HerdColumn picked) {
    turned = column == picked && !turned;
    column = picked;
    notifyListeners();
  }

  void tapGroup(String id) => _change(() => _groups.remove(id) || _groups.add(id));
  void tapKind(String kind) => _change(() => _pickedKinds.remove(kind) || _pickedKinds.add(kind));
  void tapAttention() => _change(() => attention = !attention);

  void clear() => _change(() {
    _groups.clear();
    _pickedKinds.clear();
    attention = false;
  });

  void _change(void Function() change) {
    change();
    notifyListeners();
  }

  List<Animal> cattleOf(Farm farm) {
    final shown = [
      for (final animal in farm.cattle)
        if ((_groups.isEmpty || _groups.contains(animal.group)) &&
            (_pickedKinds.isEmpty || _pickedKinds.contains(animal.kind)) &&
            (!attention || needsAttention(farm, animal)))
          animal,
    ];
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

  static bool needsAttention(Farm farm, Animal animal) => animal.tag.isEmpty || farm.isInQuestion(animal.id);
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
          if (view.attention) _label('Needs attention', view.tapAttention),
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
    label: 'Remove $words',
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
      final farm = FarmScope.of(context).farm;
      final attention = farm.cattle.where((animal) => HerdView.needsAttention(farm, animal)).length;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          if (farm.groups.isNotEmpty) ...[
            Text('Group', style: Look.heading),
            BoxGrid(
              inRow: 3,
              children: [
                for (final group in farm.groups)
                  _FilterBox(
                    groupTitle(group.name),
                    cattleWords(group.cattle.length),
                    ticked: view.hasGroup(group.id),
                    onTap: () => view.tapGroup(group.id),
                  ),
              ],
            ),
          ],
          Text('Kind', style: Look.heading),
          BoxGrid(
            inRow: 3,
            children: [
              for (final MapEntry(key: kind, value: words) in _kindNames.entries)
                _FilterBox(
                  words,
                  '${farm.cattle.where((animal) => animal.kind == kind).length}',
                  ticked: view.hasKind(kind),
                  onTap: () => view.tapKind(kind),
                ),
            ],
          ),
          if (attention > 0 || view.attention)
            _FilterBox('Needs attention', '$attention', ticked: view.attention, onTap: view.tapAttention),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('Show ${cattleWords(view.cattleOf(farm).length)}'),
          ),
          if (view.filtered) TextButton(onPressed: view.clear, child: const Text('Clear the filters')),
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
