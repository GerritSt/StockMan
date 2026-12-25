import 'package:flutter/material.dart';
import '../../farm/cattle.dart';
import '../../farm/checks.dart';
import '../../farm/details.dart';
import '../../farm/in_and_out.dart';
import '../../farm/record.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../look/choices.dart';
import '../look/ear_tag.dart';
import '../look/look.dart';
import '../look/word_button.dart';
import '../words/animal_words.dart';
import '../words/check_words.dart';
import '../words/job_words.dart';
import '../work/signs.dart';

double _weightWide(BuildContext context) => MediaQuery.textScalerOf(context).scale(56);

/// As wide in the heading as in every row, so that a weight stands below its heading.
double weanMoveWide(BuildContext context) => MediaQuery.textScalerOf(context).scale(46) + 20;

/// One calf in the list of a weaning: what it is, its weight when it goes, and the word that moves it.
class WeanRow extends StatelessWidget {
  const WeanRow(
    this.calf, {
    super.key,
    required this.stays,
    required this.day,
    required this.sex,
    required this.grams,
    required this.lit,
    required this.onMove,
    required this.onWeigh,
    required this.onSex,
  });

  final Animal calf;
  final bool stays, lit;
  final Day day;

  /// What was picked here for a calf that is neither yet.
  final String? sex;
  final int? grams;
  final VoidCallback onMove, onWeigh;
  final ValueChanged<String> onSex;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: lit ? Look.picked : null,
      border: const Border(bottom: BorderSide(color: Look.line)),
    ),
    child: IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            width: Look.tagColumn,
            alignment: Alignment.topCenter,
            padding: const EdgeInsets.only(top: 10),
            decoration: const BoxDecoration(
              border: Border(right: BorderSide(color: Look.tagLine)),
            ),
            child: EarTag(tag: calf.tag, colour: calf.colour),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [..._line(context), if (calf.sex == null && !stays) _asksSex()],
            ),
          ),
        ],
      ),
    ),
  );

  /// The words, the weight and the button beside each other. Large letters on a small phone get two lines.
  List<Widget> _line(BuildContext context) {
    final room = MediaQuery.sizeOf(context).width / MediaQuery.textScalerOf(context).scale(1);
    final small = room < 270, words = _words(context);
    final last = [
      if (!stays) _weight(context),
      SizedBox(
        width: weanMoveWide(context),
        child: WordButton(
          stays ? tr('Goes') : tr('Stays'),
          label: '${tagWords(calf)} ${stays ? tr('goes') : tr('stays')}',
          onPressed: onMove,
        ),
      ),
      const SizedBox(width: 6),
    ];
    return small
        ? [words, Row(mainAxisAlignment: MainAxisAlignment.end, children: last)]
        : [
            Row(
              children: [
                Expanded(child: words),
                ...last,
              ],
            ),
          ];
  }

  /// A tap on the words moves the calf too, because they are the largest part of the row.
  Widget _words(BuildContext context) {
    final farm = FarmScope.of(context).farm, mother = calf.mother == null ? null : farm.animal(calf.mother!);
    final kind = farm.detail(calf.id, Detail.kind) as String? ?? calf.kind;
    return InkWell(
      onTap: onMove,
      excludeFromSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 66),
        padding: const EdgeInsets.fromLTRB(12, 8, 0, 8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(kindWords(kind), style: Look.strong),
            if (mother != null)
              Text(
                mother.left == null
                    ? tr('Mother {tag}', {'tag': tagWords(mother)})
                    : tr('Mother {tag}, {left}', {'tag': tagWords(mother), 'left': _left(mother)}),
                style: Look.small,
              ),
            if (calf.born case final born?) Text(monthsWords(wholeMonths(born, day)), style: Look.small),
            for (final check in checkTag(farm, calf.tag)) WarningLine(checkWords(check)),
          ],
        ),
      ),
    );
  }

  static String _left(Animal mother) => mother.left == 'sold' ? tr('was sold') : tr('is gone');

  Widget _weight(BuildContext context) => Semantics(
    container: true,
    button: true,
    label: grams == null
        ? tr('Weigh {tag}', {'tag': tagWords(calf)})
        : tr('{tag} weighs {number} kg, change', {
            'tag': tagWords(calf),
            'number': numberWords(grams! / 1000),
          }),
    excludeSemantics: true,
    onTap: onWeigh,
    child: InkWell(
      onTap: onWeigh,
      child: Container(
        width: _weightWide(context),
        constraints: const BoxConstraints(minHeight: 48),
        alignment: Alignment.center,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            grams == null ? '0.0' : numberWords(grams! / 1000),
            style: grams == null ? Look.plain.copyWith(color: const Color(0xFF8A927F)) : Look.heading,
          ),
        ),
      ),
    ),
  );

  Widget _asksSex() => Padding(
    padding: const EdgeInsets.fromLTRB(12, 0, Look.boxSide, 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        Text(tr('Is {tag} a heifer or a bull?', {'tag': tagWords(calf)})),
        Choices({NewCalf.female: tr('Heifer'), NewCalf.male: tr('Bull')}, picked: sex, onPicked: onSex),
      ],
    ),
  );
}
