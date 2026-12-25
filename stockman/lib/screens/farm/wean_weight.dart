import 'package:flutter/material.dart';

import '../../farm/cattle.dart';
import '../../farm/checks.dart';
import '../../farm/details.dart';
import '../../farm/jobs/weigh.dart';
import '../../farm/record.dart';
import '../../farm/sessions.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../look/number_pad.dart';
import '../look/popup.dart';
import '../words/animal_words.dart';
import '../words/check_words.dart';
import '../words/day_words.dart';
import '../words/job_words.dart';
import '../work/signs.dart';
import '../work/typed_twice.dart';
import '../work/weight_line.dart';

/// Asks what a calf weighs, on the same number pad as in a session. Gives null when nothing changes, and
/// no grams when the weight was removed. [others] are the calves that were weighed so far, the last one first.
Future<({int? grams})?> askWeight(
  BuildContext context,
  Animal calf, {
  required int? now,
  required Map<String, int> others,
  required Day day,
}) => showPopupWithPad(context, builder: (_) => _Weight(calf, now, others, day));

class _Weight extends StatefulWidget {
  const _Weight(this.calf, this.now, this.others, this.day);

  final Animal calf;
  final int? now;
  final Map<String, int> others;
  final Day day;

  @override
  State<_Weight> createState() => _WeightState();
}

class _WeightState extends State<_Weight> {
  final _typed = ValueNotifier(''), _twice = TypedTwice();

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  void _keep(int grams) {
    final check = checkWeight(
      FarmScope.of(context).farm,
      animal: widget.calf.id,
      grams: grams,
      others: widget.others,
      day: widget.day,
    );
    if (_twice.asksAgain([?check], grams)) {
      setState(() => _typed.value = '');
    } else {
      Navigator.of(context).pop((grams: grams));
    }
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: _typed,
    builder: (context, typed, _) {
      final farm = FarmScope.of(context).farm, calf = widget.calf, grams = Weigh.gramsFrom(typed);
      return Popup(
        top: AnimalTop(
          tag: calf.tag,
          colour: calf.colour,
          title: kindWords(farm.detail(calf.id, Detail.kind) as String? ?? calf.kind),
          lines: [for (final check in checkTag(farm, calf.tag)) WarningLine(checkWords(check))],
        ),
        pad: NumberPad.number(
          typed: _typed,
          button: FilledButton(
            onPressed: grams == null ? null : () => _keep(grams),
            child: Text(
              grams == null
                  ? tr('Type the weight')
                  : tr('{tag} weighs {number} kg', {
                      'tag': tagWords(calf),
                      'number': numberWords(grams / 1000),
                    }),
              textAlign: TextAlign.center,
            ),
          ),
        ),
        child: WeightLine(
          jobResult(const Weigh().id),
          typed: typed,
          unit: const Weigh().unit,
          warning: typed.isEmpty ? _twice.words : null,
          below: _below(context),
          action: widget.now == null ? null : tr('Remove'),
          onAction: () => Navigator.of(context).pop((grams: null)),
        ),
      );
    },
  );

  /// What was typed here, or the last weight.
  String _below(BuildContext context) {
    if (widget.now case final now?) return tr('Was {number} kg', {'number': numberWords(now / 1000)});
    final scope = FarmScope.of(context), last = scope.farm.lastWeight(widget.calf.id);
    if (last == null) return tr('First weight');
    final day = dayWords(last.latest.on, today: scope.book.today);
    return '${resultWords(last.job, last.data)}, ${dayInside(day)}';
  }
}
