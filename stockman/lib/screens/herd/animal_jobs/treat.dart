import 'package:flutter/material.dart' hide FormField;

import '../../../farm/checks.dart';
import '../../../farm/farm.dart';
import '../../../farm/medicine.dart';
import '../../../farm/record.dart';
import '../../../farm/treatment.dart';
import '../../../words/words.dart';
import '../../farm_scope.dart';
import '../../look/choices.dart';
import '../../look/form_rows.dart';
import '../../look/last_look.dart';
import '../../look/popup.dart';
import '../../look/word_button.dart';
import '../../words/check_words.dart';
import '../../words/day_words.dart';
import '../../words/job_words.dart';
import '../animal_top.dart';
import 'check.dart';
import 'job_form.dart';

/// Records what is wrong with an animal and what it was given.
class TreatForm extends StatefulWidget {
  const TreatForm(this.card, {super.key});

  final OnCard card;

  @override
  State<TreatForm> createState() => _TreatFormState();
}

class _TreatFormState extends State<TreatForm> {
  /// Stand between the problems and the medicines, for one that is not in the list and for no medicine.
  static const _other = 'other', _none = 'none';

  final _ownProblem = TextEditingController(), _ownMedicine = TextEditingController();
  final _dose = TextEditingController(), _doseAgain = TextEditingController();
  final _noSlaughter = TextEditingController();
  late final _fields = [_ownProblem, _ownMedicine, _dose, _doseAgain, _noSlaughter];
  late final _today = FarmScope.of(context).book.today;
  late var _day = _today;

  /// What was picked. Of a medicine it is the ID of the product.
  String? _problem, _medicine;
  int? _checkAgain;

  @override
  void dispose() {
    for (final field in _fields) {
      field.dispose();
    }
    super.dispose();
  }

  String get _problemWords => _problem == _other ? _ownProblem.text.trim() : _problem ?? '';
  int? get _ml => Label.doseFrom(_dose.text);
  int? get _days =>
      RegExp(r'^\d{1,3}$').hasMatch(_noSlaughter.text.trim()) ? int.parse(_noSlaughter.text) : null;

  /// The product in the list. A name that was typed can be in it too.
  Product? _product(Farm farm) {
    if (_medicine != _other) return _medicine == null ? null : farm.product(_medicine!);
    final typed = _ownMedicine.text.trim().toLowerCase();
    return [
      for (final use in Use.all) ...farm.productsTo(use),
    ].where((product) => product.name.toLowerCase() == typed).firstOrNull;
  }

  void _pickMedicine(Farm farm, String medicine) => setState(() {
    _medicine = medicine;
    // The dose of one medicine says nothing about another.
    _dose.clear();
    _doseAgain.clear();
    _noSlaughter.text = '${farm.product(medicine)?.label.noSlaughter ?? ''}';
  });

  Future<void> _save(String? medicine, List<Check> checks) async {
    final book = FarmScope.of(context).book, card = widget.card;
    Future<Record> save() => book.treat(
      card.animal.id,
      problem: _problemWords,
      medicine: medicine,
      given: medicine == null ? null : _ml,
      noSlaughter: medicine == null ? 0 : _days!,
      checkAfter: _checkAgain == 0 ? null : _checkAgain,
      on: _day,
    );

    String day(Day day) => dayWords(day, today: _today);
    final warnings = [
      for (final check in checks)
        if (check.about == Looks.tooYoung || check.about == Looks.givenBefore) checkWords(check),
    ];
    final record = await (medicine == null
        ? save()
        : showSheet<Record>(
            context,
            title: tr('Medicine given to {who}?', {'who': card.who}),
            builder: (_) => LastLook(
              top: AnimalInSheet(card.animal),
              facts: [
                (tr('Problem'), said(_problemWords)),
                (tr('Medicine'), medicine),
                (tr('Dose'), mlWords(_ml!)),
                (
                  tr('No slaughter'),
                  _days == 0
                      ? tr('0 days')
                      : lastDayWords(_day.plus(_days!), today: FarmScope.of(context).book.today),
                ),
                (tr('Check again'), _checkAgain == 0 ? tr('No') : day(_today.plus(_checkAgain!))),
                if (_day != _today) (tr('Given'), day(_day)),
              ],
              warnings: warnings,
              button: warnings.isEmpty ? tr('Yes, medicine given') : tr('Yes, given anyway'),
              onSave: save,
            ),
          ));
    if (record != null && mounted) card.onSaved(record, tr('{who} treated', {'who': card.who}));
  }

  String? _missing({required bool typeAgain, required String medicine}) {
    if (_problem == null) return tr('Choose the problem');
    if (_problemWords.isEmpty) return tr('Type the problem');
    if (_medicine == null) return tr('Choose the medicine');
    if (_medicine != _none) {
      if (medicine.isEmpty) return tr('Type the medicine');
      if (_ml == null) return tr('Enter the dose');
      if (typeAgain && Label.doseFrom(_doseAgain.text) != _ml) {
        return tr('Type {ml} again', {'ml': mlWords(_ml!)});
      }
      if (_days == null) return tr('Enter the days no slaughter');
    }
    return _checkAgain == null ? tr('Choose when to check again') : null;
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge(_fields),
    builder: (context, _) => _form(FarmScope.of(context).farm),
  );

  Widget _form(Farm farm) {
    final product = _product(farm), who = widget.card.who;
    final medicine = product?.name ?? _ownMedicine.text.trim();
    final checks = product == null
        ? const <Check>[]
        : checkTreatment(farm, animal: widget.card.animal.id, product: product, given: _ml, today: _today);
    final typeAgain = checks.any((check) => check.typeAgain);
    return JobForm(
      widget.card,
      title: tr('Treat'),
      filledIn: _problem != null || _medicine != null || _checkAgain != null || _day != _today,
      missing: _missing(typeAgain: typeAgain, medicine: medicine),
      button: _medicine == _none
          ? tr('Save {problem} for {who}', {'problem': said(_problemWords).toLowerCase(), 'who': who})
          : tr('{ml} {medicine} for {who}', {'ml': mlWords(_ml ?? 0), 'medicine': medicine, 'who': who}),
      onSave: () => _save(_medicine == _none ? null : medicine, checks),
      children: [
        FormLine(
          tr('Problem'),
          child: Choices<String>(
            {
              'Lame': tr('Lame'),
              'Eye': tr('Eye'),
              'Wound': tr('Wound'),
              'Cough': tr('Cough'),
              _other: tr('Other'),
            },
            inRow: 3,
            picked: _problem,
            onPicked: (problem) => setState(() => _problem = problem),
          ),
        ),
        if (_problem == _other) FormField(tr('What is wrong'), _ownProblem),
        FormLine(
          tr('Medicine'),
          child: Choices<String>(
            {
              for (final product in farm.productsTo(Use.treat)) product.id: product.name,
              _other: tr('Other'),
              _none: tr('None'),
            },
            inRow: 2,
            picked: _medicine,
            onPicked: (medicine) => _pickMedicine(farm, medicine),
          ),
        ),
        if (_medicine == _other) FormField(tr('Name'), _ownMedicine, hint: tr('As on the bottle')),
        if (_medicine != null && _medicine != _none) ...[
          ..._doseLines(product, checks, typeAgain: typeAgain),
          FormField(
            tr('No slaughter'),
            _noSlaughter,
            unit: tr('days'),
            number: true,
            most: 3,
            note: (_days ?? 0) == 0 ? null : capital(lastDayWords(_day.plus(_days!), today: _today)),
            warning: switch (product?.label.noSlaughter) {
              final int label when _days != null && _days! < label => tr('The label says {label} days', {
                'label': label,
              }),
              _ => null,
            },
          ),
        ],
        CheckAgainLine(_checkAgain, onPicked: (days) => setState(() => _checkAgain = days)),
        WhenLine(today: _today, day: _day, onDay: (day) => setState(() => _day = day)),
      ],
    );
  }

  /// What the label says for this animal is offered and never filled in. A dose that is far from it is typed
  /// twice.
  List<Widget> _doseLines(Product? product, List<Check> checks, {required bool typeAgain}) {
    final label = product?.label;
    final worked = checks.where((check) => check.about == Looks.doseForAnimal).firstOrNull;
    final offered = label?.perKg == null ? label?.dose : worked?.facts['dose'] as int?;
    return [
      FormField(
        tr('Dose'),
        _dose,
        unit: 'ml',
        number: true,
        most: 6,
        note: [
          if (label?.dose != null) tr('{dose} on the label', {'dose': doseWords(label!)}),
          if (worked != null) checkWords(worked),
        ].join('\n').orNull,
        warning: [
          for (final check in checks)
            if (check.about != Looks.doseForAnimal) checkWords(check),
        ].join('\n').orNull,
      ),
      if (offered != null && _ml != offered && !typeAgain)
        Padding(
          padding: const EdgeInsets.fromLTRB(88, 0, 6, 0),
          child: Align(
            alignment: Alignment.centerLeft,
            child: WordButton(
              tr('Use {ml}', {'ml': mlWords(offered)}),
              onPressed: () => _dose.text = numberWords(offered / 1000),
            ),
          ),
        ),
      if (typeAgain) FormField(tr('Dose again'), _doseAgain, unit: 'ml', number: true, most: 6),
    ];
  }
}

extension on String {
  String? get orNull => isEmpty ? null : this;
}
