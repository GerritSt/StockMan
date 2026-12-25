import 'package:flutter/material.dart';

import '../../../farm/cattle.dart';
import '../../../farm/checks.dart';
import '../../../farm/farm.dart';
import '../../../farm/jobs/all_jobs.dart';
import '../../../farm/list/old_weights.dart';
import '../../../farm/problems.dart';
import '../../../farm/record.dart';
import '../../../farm/undo.dart';
import '../../../words/words.dart';
import '../../farm_scope.dart';
import '../../look/choices.dart';
import '../../look/look.dart';
import '../../look/save_button.dart';
import '../../words/count_words.dart';
import '../../words/day_words.dart';
import '../../words/job_words.dart';
import '../../words/problem_words.dart';
import '../../work/session_page.dart';
import 'find_tag.dart';

/// What stands below something in the history that is wrong. It asks what is wrong, then takes it back. A
/// treatment that was for another animal can be moved there.
class TakeBack extends StatefulWidget {
  const TakeBack(this.animal, this.record, {super.key, required this.inSession, required this.onDone});

  final Animal animal;
  final Record record;

  /// The card stands over the session itself.
  final bool inSession;
  final ValueChanged<String> onDone;

  @override
  State<TakeBack> createState() => _TakeBackState();
}

class _TakeBackState extends State<TakeBack> {
  String? _reason, _to;

  String get _who => widget.animal.tag.isEmpty ? tr('this animal') : widget.animal.tag;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: jobOf(widget.record.kind) != null ? _inItsSession() : _ask(),
  );

  List<Widget> _inItsSession() {
    final session = widget.record.session!, farm = FarmScope.of(context).farm;
    return [
      Text(
        widget.inSession
            ? tr('This is a result of the session. Close this card and tap the result to change it.')
            : tr('This is a result of a session. It is changed there.'),
      ),
      if (!widget.inSession && farm.has(session))
        OutlinedButton(
          onPressed: () {
            final pages = Navigator.of(context)..pop();
            openSession(pages.context, session);
          },
          child: Text(tr('Open the session of {day}', {'day': _day(widget.record.on)})),
        ),
    ];
  }

  List<Widget> _ask() {
    final book = FarmScope.of(context).book, farm = book.farm, record = widget.record;
    if (book.whyNotTakeBack(record) case final problem?) {
      return [
        Text(
          problem == FarmProblem.inUse
              ? tr('Something that was recorded later belongs to it. Take that back first.')
              : problemWords(problem),
        ),
      ];
    }
    // An old weight goes for this animal only, though the others of that day stand in the same record.
    final many = record.kind == oldWeights ? 1 : _cattleIn(farm),
        moves = record.kind == 'treated' && _reason == wrongAnimal;
    return [
      Text(tr('What is wrong?'), style: Look.small),
      Choices<String>(
        {for (final reason in reasonsToTakeBack) reason: said(reason)},
        inRow: 2,
        picked: _reason,
        onPicked: (reason) => setState(() {
          _reason = reason;
          _to = null;
        }),
      ),
      if (many > 1)
        _warning(
          tr('It stands in one record for all {cattle}, so it goes for all of them.', {
            'cattle': cattleWords(many),
          }),
        ),
      if (moves) ...[
        const SizedBox(height: 2),
        Text(tr('Which animal was treated?'), style: Look.strong),
        FindTag(_likely(farm), picked: _to, onPicked: (to) => setState(() => _to = to)),
        if (_to case final to?) ...[
          Text(_goesAlong(farm, to), style: Look.small),
          SaveButton(tr('Move it to {animal}', {'animal': farm.animal(to)!.tag}), onSave: () => _move(to)),
        ],
        SaveButton(tr('I don\'t know, only take it back'), quiet: true, onSave: _takeBack),
      ] else ...[
        if (_dateThatGoes(farm) case final words?) _warning(words),
        SaveButton(
          _reason == null
              ? tr('Choose what is wrong')
              : (many > 1
                    ? tr('Take it back for all {many}', {'many': many})
                    : tr('Take this back for {who}', {'who': _who})),
          onSave: _reason == null ? null : _takeBack,
        ),
      ],
    ];
  }

  Widget _warning(String words) => Text(
    words,
    style: Look.small.copyWith(color: Look.warning, fontWeight: FontWeight.w600),
  );

  Future<void> _takeBack() async {
    final book = FarmScope.of(context).book, record = widget.record;
    record.kind == oldWeights
        ? await book.takeBackOldWeight(record, widget.animal.id, reason: _reason!)
        : await book.takeBackLater(record, reason: _reason!);
    if (mounted) widget.onDone(tr('It is taken back'));
  }

  Future<void> _move(String to) async {
    final book = FarmScope.of(context).book;
    await book.moveTreatment(widget.record, to: to);
    if (mounted) widget.onDone(tr('The treatment is on {animal} now', {'animal': book.farm.animal(to)!.tag}));
  }

  /// A dip, a purchase or a weaning is one record for many. The mothers of weaned calves don't count.
  int _cattleIn(Farm farm) =>
      widget.record.data['cattle'] as int? ??
      widget.record.about.where((id) => farm.now(id, What.type) == Type.animal).length;

  /// Tags that look alike come first, because that is how a treatment gets on the wrong animal. Then its own
  /// group.
  List<Animal> _likely(Farm farm) {
    final alike = {
      for (final check in checkTag(farm, widget.animal.tag)) ...(check.facts['tags'] as List).cast<String>(),
    };
    final others = farm.cattle.where((one) => one.id != widget.animal.id && one.tag.isNotEmpty);
    return {
      ...others.where((one) => alike.contains(one.tag)),
      ...others.where((one) => one.group == widget.animal.group),
      ...others,
    }.toList();
  }

  String? get _until =>
      widget.record.changes
              .where((change) => change.of == widget.animal.id && change.what == What.noSlaughterUntil)
              .firstOrNull
              ?.to
          as String?;

  /// The slaughter date of this record goes with it. When another dose keeps the animal too, that one stays.
  String? _dateThatGoes(Farm farm) {
    final until = _until, today = FarmScope.of(context).book.today;
    if (until == null || today.isAfter(Day(until))) return null;
    final others = [
      for (final one in farm.changes(widget.animal.id, What.noSlaughterUntil))
        if (farm.original(one.record) != farm.original(widget.record)) one.to! as String,
    ]..sort();
    final stays = others.isEmpty || today.isAfter(Day(others.last))
        ? ''
        : tr('. {day} of another dose stays', {'day': _day(Day(others.last))});
    return tr('No slaughter {day} goes too{stays}', {
      'day': lastDayWords(Day(until), today: today),
      'stays': stays,
    });
  }

  String _goesAlong(Farm farm, String to) {
    final name = widget.record.data['name'], until = _until;
    final what = listWords([
      name == null ? tr('The treatment') : '${mlWords(widget.record.data['given']! as int)} $name',
      if (until != null)
        tr('no slaughter {day}', {'day': lastDayWords(Day(until), today: FarmScope.of(context).book.today)}),
    ]);
    return tr(until == null ? '{what} goes from {who} to {animal}.' : '{what} go from {who} to {animal}.', {
      'what': what,
      'who': _who,
      'animal': farm.animal(to)!.tag,
    });
  }

  /// A day in the middle of a sentence.
  String _day(Day day) => dayInside(dayWords(day, today: FarmScope.of(context).book.today));
}
