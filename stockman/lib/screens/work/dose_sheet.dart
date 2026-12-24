import 'package:flutter/material.dart';

import '../../farm/cattle.dart';
import '../../farm/checks.dart';
import '../../farm/jobs/job.dart';
import '../../farm/jobs/vaccinate.dart';
import '../../farm/medicine.dart';
import '../../farm/problems.dart';
import '../../farm/sessions.dart';
import '../farm_scope.dart';
import '../look/ear_tag.dart';
import '../look/look.dart';
import '../look/popup.dart';
import '../words/animal_words.dart';
import '../words/check_words.dart';
import '../words/day_words.dart';
import '../words/job_words.dart';
import '../words/problem_words.dart';
import 'signs.dart';

/// Asks whether the dose was given, with the tag, the product and the batch in view. Only its own button
/// saves the dose.
Future<void> openDose(
  BuildContext context, {
  required String sessionId,
  required Animal animal,
  required Job job,
}) => showSheet(
  context,
  title: '${jobResult(job.id)} given to ${tagWords(animal)}?',
  builder: (_) => _DoseSheet(sessionId, animal, job),
);

/// Nothing can be tapped for this long after a save, and right after this sheet opens. So a second quick
/// tap never lands on another button.
const quickTapRest = Duration(milliseconds: 400);

class _DoseSheet extends StatefulWidget {
  const _DoseSheet(this.sessionId, this.animal, this.job);

  final String sessionId;
  final Animal animal;
  final Job job;

  @override
  State<_DoseSheet> createState() => _DoseSheetState();
}

class _DoseSheetState extends State<_DoseSheet> {
  /// What was given, for a dose that goes by weight.
  final _ml = TextEditingController();
  bool _resting = true, _saved = false;
  String? _problem;

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(quickTapRest, () {
      if (mounted) setState(() => _resting = false);
    });
  }

  @override
  void dispose() {
    _ml.dispose();
    super.dispose();
  }

  Future<void> _save(Bottle bottle, int? given) async {
    if (_resting) return;
    setState(() => _resting = true);
    try {
      await FarmScope.of(
        context,
      ).book.record(widget.sessionId, widget.animal.id, widget.job, Vaccinate.dataOf(bottle, given: given));
    } on FarmProblem catch (problem) {
      if (!mounted) return;
      setState(() {
        _resting = false;
        _problem = problemWords(problem);
      });
      return;
    }
    if (!mounted) return;
    setState(() => _saved = true);
    await Future<void>.delayed(quickTapRest);
    if (mounted && ModalRoute.of(context)!.isCurrent) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context), farm = scope.farm;
    final bottle = farm.session(widget.sessionId)!.bottle(widget.job)!;
    final byWeight = bottle.label.perKg != null, dose = bottle.label.dose;
    final given = byWeight ? Label.doseFrom(_ml.text) : null;
    final checks = checkResult(
      farm,
      session: widget.sessionId,
      animal: widget.animal.id,
      job: widget.job,
      data: Vaccinate.dataOf(bottle),
    );
    final product = jobResult(widget.job.id);
    return PopScope(
      canPop: !_resting,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              EarTag(tag: widget.animal.tag, colour: widget.animal.colour, width: 72),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(kindOf(widget.animal), style: Look.heading.copyWith(fontSize: 18)),
                    for (final check in checkTag(farm, widget.animal.tag)) WarningLine(checkWords(check)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _Row(
            product,
            byWeight || dose == null ? bottle.name : '${bottle.name}, ${_together(mlWords(dose))}',
          ),
          if (byWeight) _Row('Dose', doseWords(bottle.label)),
          _Row('Batch', bottle.batch),
          _Row('Expires', monthWords(bottle.expires)),
          if (bottle.label.noSlaughter > 0)
            _Row(
              'No slaughter',
              'until ${dayWords(scope.book.today.plus(bottle.label.noSlaughter), today: scope.book.today)}',
            ),
          const SizedBox(height: 10),
          if (byWeight) ..._dose(checks.where((check) => check.about == Looks.doseForAnimal).firstOrNull),
          for (final check in checks)
            if (check.about != Looks.doseForAnimal) WarningLine(checkWords(check)),
          if (_problem != null) WarningLine(_problem!),
          const SizedBox(height: 6),
          FilledButton(
            onPressed: _resting || byWeight && given == null ? null : () => _save(bottle, given),
            child: Text(
              _saved
                  ? 'Saved'
                  : byWeight && given == null
                  ? 'Fill in the dose'
                  : 'Yes, ${product.toLowerCase()} given',
            ),
          ),
          const SizedBox(height: 4),
          TextButton(
            onPressed: _resting ? null : () => Navigator.of(context).pop(),
            child: const Text('Not yet'),
          ),
        ],
      ),
    );
  }

  /// The number stays on one line with its unit.
  static String _together(String words) => words.replaceAll(' ', '\u00A0');

  /// For a label with so many ml for every so many kg. The app offers a dose, and never fills it in.
  List<Widget> _dose(Check? worked) => [
    TextField(
      controller: _ml,
      // The worked out dose and the buttons below it stay above the keyboard.
      scrollPadding: const EdgeInsets.fromLTRB(20, 20, 20, 190),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: const InputDecoration(labelText: 'Dose given', suffixText: 'ml'),
      onChanged: (_) => setState(() => _problem = null),
    ),
    if (worked != null)
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(checkWords(worked), style: Look.small),
      ),
    if (worked?.facts['dose'] case final int dose when Label.doseFrom(_ml.text) != dose)
      OutlinedButton(
        onPressed: () => setState(() => _ml.text = numberWords(dose / 1000)),
        child: Text('Use ${mlWords(dose)}'),
      ),
    const SizedBox(height: 6),
  ];
}

class _Row extends StatelessWidget {
  const _Row(this.name, this.value);

  final String name, value;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 9),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: Look.line)),
    ),
    child: Row(
      children: [
        Text(name, style: Look.plain),
        const SizedBox(width: 12),
        Expanded(
          child: Text(value, style: Look.strong, textAlign: TextAlign.right),
        ),
      ],
    ),
  );
}

/// The tag in a sentence. An animal can be in the herd before it has one.
String tagWords(Animal animal) => animal.tag.isEmpty ? 'this animal' : animal.tag;

/// What it is, such as Bonsmara cow.
String kindOf(Animal animal) => animalWords(animal.kind, switch (animal.breed) {
  final breed? when !breed.isNotSure => breed.name,
  _ => '',
});
