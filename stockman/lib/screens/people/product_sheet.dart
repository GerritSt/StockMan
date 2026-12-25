import 'package:flutter/material.dart';

import '../../farm/farm.dart';
import '../../farm/medicine.dart';
import '../../farm/people.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../look/choices.dart';
import '../look/look.dart';
import '../look/popup.dart';
import '../look/save_button.dart';
import '../words/job_words.dart';
import '../words/problem_words.dart';
import '../work/bottle_form.dart';

/// Adds a product, or changes what was copied from the label of [product]. Doses that were given keep the
/// label of that day.
Future<void> openProduct(BuildContext context, [Product? product]) => showSheet(
  context,
  title: product == null ? tr('Add a product') : tr('Change {name}', {'name': product.name}),
  builder: (_) => _ProductSheet(product),
);

class _ProductSheet extends StatefulWidget {
  const _ProductSheet(this.product);

  /// Null for a new one.
  final Product? product;

  @override
  State<_ProductSheet> createState() => _ProductSheetState();
}

class _ProductSheetState extends State<_ProductSheet> {
  late final _label = widget.product?.label;
  late final _name = TextEditingController(text: widget.product?.name);
  late final _dose = TextEditingController(
    text: _label?.dose == null ? '' : numberWords(_label!.dose! / 1000),
  );
  late final _perKg = TextEditingController(text: '${_label?.perKg ?? ''}');
  late final _youngest = TextEditingController(text: '${_label?.youngest ?? ''}');
  late final _noSlaughter = TextEditingController(text: '${_label?.noSlaughter ?? ''}');
  late String _job = _label?.job ?? 'vaccinate';

  /// Why it could not be taken off the list.
  String? _problem;

  late final _fields = [_name, _dose, _perKg, _youngest, _noSlaughter];

  @override
  void dispose() {
    for (final field in _fields) {
      field.dispose();
    }
    super.dispose();
  }

  static bool _empty(TextEditingController field) => field.text.trim().isEmpty;
  static int? _whole(TextEditingController field) => int.tryParse(field.text.trim());

  /// What is still missing or can't be read, as the words on the button. Null when it can be saved.
  String? _wrong(Farm farm) {
    if (_empty(_name)) return tr('Enter the name');
    final name = _name.text.trim().toLowerCase();
    for (final use in Use.all) {
      final others = farm.productsTo(use).where((one) => one.id != widget.product?.id);
      if (others.any((one) => one.name.toLowerCase() == name)) return tr('This is already in the list');
    }
    // The label may be out of reach now. Then the dose is asked at the crush.
    final hasWeight = !_empty(_perKg);
    if ((hasWeight || !_empty(_dose)) && Label.doseFrom(_dose.text) == null) return tr('Check the dose');
    if (hasWeight && (_whole(_perKg) ?? 0) == 0) return tr('Check the weight');
    if (!_empty(_youngest) && _whole(_youngest) == null) return tr('Check the age');
    if (_whole(_noSlaughter) == null) return tr('Enter the days no slaughter');
    return null;
  }

  Future<void> _save() async {
    final name = _name.text.trim(), messenger = ScaffoldMessenger.of(context);
    await FarmScope.of(context).book.saveProduct(
      id: widget.product?.id,
      name: name,
      label: Label(
        job: _job,
        dose: Label.doseFrom(_dose.text),
        perKg: _whole(_perKg),
        youngest: _whole(_youngest),
        noSlaughter: _whole(_noSlaughter)!,
      ),
    );
    _close(messenger, tr('{name} is saved', {'name': name}));
  }

  Future<void> _takeOff(Product product) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await FarmScope.of(context).book.removeProduct(product.id);
    } catch (problem) {
      if (mounted) setState(() => _problem = problemWords(problem));
      return;
    }
    _close(messenger, tr('{name} is off the list. Records stay.', {'name': product.name}));
  }

  void _close(ScaffoldMessengerState messenger, String words) {
    messenger
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(words)));
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context), product = widget.product;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        Text(tr('Used to'), style: Look.heading),
        Choices<String>(
          {for (final use in Use.all) use: jobTitle(use)},
          inRow: 2,
          picked: _job,
          onPicked: (use) => setState(() => _job = use),
        ),
        BottleField(tr('Name'), _name, most: 40),
        FieldPair(
          BottleField(tr('Dose, ml'), _dose, number: true, most: 6, hint: tr('On the label')),
          BottleField(tr('For every, kg'), _perKg, number: true, most: 3, hint: tr('Each animal')),
        ),
        FieldPair(
          BottleField(tr('Youngest, months'), _youngest, number: true, most: 2, hint: tr('Any age')),
          BottleField(tr('Days no slaughter'), _noSlaughter, number: true, most: 3, hint: tr('0 if none')),
        ),
        ListenableBuilder(
          listenable: Listenable.merge(_fields),
          builder: (context, _) {
            final wrong = _wrong(scope.farm);
            return SaveButton(wrong ?? tr('Save'), onSave: wrong == null ? _save : null);
          },
        ),
        if (_problem case final problem?) Text(problem, style: Look.strong.copyWith(color: Look.warning)),
        if (product != null && scope.can(Act.changeHerd))
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Look.warning),
            onPressed: () => _takeOff(product),
            child: Text(tr('Take it off the list')),
          ),
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(tr('Cancel'))),
      ],
    );
  }
}
