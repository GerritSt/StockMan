import 'package:flutter/material.dart';

import '../../farm/cattle.dart';
import '../../farm/farm.dart';
import '../../farm/groups.dart';
import '../../farm/jobs/weigh.dart';
import '../../farm/record.dart';
import '../../farm/sessions.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../look/ear_tag.dart';
import '../look/look.dart';
import '../together/camp_of.dart';
import '../words/animal_words.dart';
import '../words/day_words.dart';
import '../words/group_words.dart';
import '../words/job_words.dart';
import 'animal_card.dart';

/// The columns of the list, in their order.
enum HerdColumn {
  tag('Tag'),
  kind('Kind'),
  group('Group'),
  weight('Weight');

  const HerdColumn(this._title);

  final String _title;
  String get title => tr(_title);
}

/// The headings of the list. With [onSort] a tap on one asks for that order.
class HerdHeadings extends StatelessWidget {
  const HerdHeadings({super.key, this.sortedBy, this.turned = false, this.onSort, this.last});

  final HerdColumn? sortedBy;

  /// From high to low.
  final bool turned;
  final ValueChanged<HerdColumn>? onSort;

  /// Stands above what [HerdRow.last] puts in every row.
  final Widget? last;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Look.background,
    child: _Line(height: 48, cells: [for (final column in HerdColumn.values) _heading(column)], last: last),
  );

  Widget _heading(HerdColumn column) {
    final on = sortedBy == column, sort = onSort == null ? null : () => onSort!(column);
    return Semantics(
      button: sort != null,
      selected: on,
      label:
          '${column.title}${on ? (turned ? tr(', high to low') : tr(', low to high')) : ''}'
          '${sort == null ? '' : tr(', tap to sort')}',
      excludeSemantics: true,
      onTap: sort,
      child: InkWell(
        onTap: sort,
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: on ? Look.main : Colors.transparent, width: 3)),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              children: [
                Text(
                  column.title,
                  style: Look.strong.copyWith(fontSize: 15, color: on ? Look.text : Look.quiet),
                ),
                if (on) Icon(turned ? Icons.expand_more : Icons.expand_less, size: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One animal in the list. A tap opens its card, unless the page does something else [onTap].
class HerdRow extends StatelessWidget {
  const HerdRow(this.animal, {super.key, this.onTap, this.last, this.was});

  final Animal animal;
  final VoidCallback? onTap;

  /// Something at the end of the row, such as a box to tick.
  final Widget? last;

  /// The older tag that a search found it by.
  final String? was;

  /// Sold 24 Dec, or Died yesterday.
  String _leftWords(Farm farm, Day today) {
    final day = dayWords(farm.changes(animal.id, What.left).last.record.on, today: today);
    return '${animal.left == 'sold' ? tr('Sold') : tr('Died')} ${dayInside(day)}';
  }

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context), farm = scope.farm, today = scope.book.today;
    // The group of an animal that left can stand in another camp by now.
    final group = animal.group == null || animal.left != null ? null : farm.group(animal.group!);
    final weight = farm.lastWeight(animal.id);
    return MergeSemantics(
      child: InkWell(
        onTap: onTap ?? () => openAnimal(context, animal.id),
        child: _Line(
          height: 58,
          cells: [
            EarTag(tag: animal.tag, colour: animal.colour),
            _Cell(kindWords(animal.kind), small: animal.breed == null ? null : breedName(animal.breed!.name)),
            _Cell(group == null ? '–' : groupTitle(group.name), below: group == null ? null : CampOf(group)),
            _Cell(
              // The heading says Weight, so the number needs no unit.
              weight == null ? '–' : resultWords(const Weigh(), weight.data)!.replaceFirst(' kg', ''),
              small: weight == null ? null : dayWords(weight.latest.on, today: today),
            ),
          ],
          notices: [
            if (was != null) tr('Was {was}', {'was': was}),
            if (animal.left == null) ...animalNotices(farm, animal, today) else _leftWords(farm, today),
          ],
          last: last,
        ),
      ),
    );
  }
}

/// One column of a row: what it is, and something smaller below it. Long words get smaller, so that every
/// row keeps its columns.
class _Cell extends StatelessWidget {
  const _Cell(this.words, {this.small, this.below});

  final String words;
  final String? small;
  final Widget? below;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 3),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(words, style: Look.strong),
        ),
        if (small != null)
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              // A cross gets a line for each breed.
              small!.replaceFirst(' × ', ' ×\n'),
              style: Look.small.copyWith(fontSize: 13.5, height: 1.2),
              textAlign: TextAlign.center,
            ),
          ),
        ?below,
      ],
    ),
  );
}

/// One line of the herd book: the tag, the red line, the other columns, and below them what to look at.
class _Line extends StatelessWidget {
  const _Line({required this.height, required this.cells, this.notices = const [], this.last});

  final double height;

  /// One for each [HerdColumn].
  final List<Widget> cells;
  final List<String> notices;
  final Widget? last;

  @override
  Widget build(BuildContext context) => Container(
    constraints: BoxConstraints(minHeight: height),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: Look.line)),
    ),
    child: IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            width: Look.tagColumn,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              border: Border(right: BorderSide(color: Look.tagLine)),
            ),
            child: cells.first,
          ),
          Expanded(
            child: Column(
              children: [
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(flex: 23, child: cells[1]),
                      Expanded(flex: 22, child: cells[2]),
                      SizedBox(width: 78, child: cells[3]),
                      last ?? const SizedBox(width: 4),
                    ],
                  ),
                ),
                for (final notice in notices)
                  Text(
                    notice,
                    textAlign: TextAlign.center,
                    style: Look.small.copyWith(color: Look.warning, fontWeight: FontWeight.w500),
                  ),
                if (notices.isNotEmpty) const SizedBox(height: 5),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
