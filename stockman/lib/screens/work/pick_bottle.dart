import 'package:flutter/material.dart';

import '../../farm/jobs/job.dart';
import '../../farm/medicine.dart';
import '../../farm/problems.dart';
import '../farm_scope.dart';
import '../look/look.dart';
import '../look/popup.dart';
import '../words/job_words.dart';
import '../words/problem_words.dart';
import 'bottle_form.dart';
import 'signs.dart';

/// Picks a product that was used before or adds one, and compares the bottle with the real one. Gives
/// the copy that goes into each dose, or null.
Future<Bottle?> pickBottle(BuildContext context, Job job) =>
    showPopupWithPad(context, builder: (_) => _BottlePopup(job));

/// What the popup asks for.
enum _Asks {
  /// Which product that was used before.
  product,

  /// Nothing more than to compare the bottle of last time.
  sameBottle,

  /// The batch and expiry of another bottle of the same product.
  batch,

  /// What the label says, for a product that is known.
  label,

  /// All of it, for a product that was never used here.
  everything,
}

class _BottlePopup extends StatefulWidget {
  const _BottlePopup(this.job);

  final Job job;

  @override
  State<_BottlePopup> createState() => _BottlePopupState();
}

class _BottlePopupState extends State<_BottlePopup> {
  final _name = TextEditingController(), _batch = TextEditingController();
  final _dose = TextEditingController(), _perKg = TextEditingController();
  final _youngest = TextEditingController(), _noSlaughter = TextEditingController();
  int? _month, _year;

  /// The product that was picked. Null for a new one.
  Product? _product;

  /// Null until something is chosen. It starts with the list, when there is one.
  _Asks? _step;
  bool _matches = false, _busy = false;
  String? _problem;

  List<TextEditingController> get _fields => [_name, _batch, _dose, _perKg, _youngest, _noSlaughter];

  @override
  void initState() {
    super.initState();
    for (final field in _fields) {
      field.addListener(_changed);
    }
  }

  @override
  void dispose() {
    for (final field in _fields) {
      field.dispose();
    }
    super.dispose();
  }

  /// After any change the bottle must be compared again.
  void _changed() => setState(() {
    _matches = false;
    _problem = null;
  });

  void _fill(Product? product) {
    final label = product?.label, bottle = product?.lastBottle;
    _product = product;
    _name.text = product?.name ?? '';
    _dose.text = label?.dose == null ? '' : numberWords(label!.dose! / 1000);
    _perKg.text = '${label?.perKg ?? ''}';
    _youngest.text = '${label?.youngest ?? ''}';
    _noSlaughter.text = '${label?.noSlaughter ?? ''}';
    _fillBatch(bottle);
  }

  void _fillBatch(Bottle? bottle) {
    _batch.text = bottle?.batch ?? '';
    _year = bottle == null ? null : int.parse(bottle.expires.substring(0, 4));
    _month = bottle == null ? null : int.parse(bottle.expires.substring(5, 7));
  }

  void _go(_Asks step) => setState(() {
    _step = step;
    _matches = false;
  });

  /// What is on the label, or null while something is missing or can't be read.
  Label? _label() {
    final dose = Label.doseFrom(_dose.text), noSlaughter = _whole(_noSlaughter);
    final unreadable = [
      _perKg,
      _youngest,
    ].any((field) => field.text.trim().isNotEmpty && _whole(field) == null);
    if (dose == null || noSlaughter == null || unreadable || _whole(_perKg) == 0) return null;
    return Label(
      job: widget.job.id,
      dose: dose,
      perKg: _whole(_perKg),
      youngest: _whole(_youngest),
      noSlaughter: noSlaughter,
    );
  }

  static int? _whole(TextEditingController field) => int.tryParse(field.text.trim());

  /// What was filled in, or null while something is missing.
  Bottle? _bottle() {
    final label = _label();
    if (label == null || _month == null || _year == null) return null;
    if (_name.text.trim().isEmpty || _batch.text.trim().isEmpty) return null;
    return Bottle(
      product: _product?.id ?? '',
      name: _name.text.trim(),
      batch: _batch.text.trim(),
      expires: '$_year-${'$_month'.padLeft(2, '0')}',
      label: label,
    );
  }

  /// A new product or a changed label is saved first, so that it is in the list next time.
  Future<void> _use(Bottle bottle) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      var product = bottle.product;
      if (_product == null || _step == _Asks.label) {
        product = await FarmScope.of(
          context,
        ).book.saveProduct(id: _product?.id, name: bottle.name, label: bottle.label);
      }
      if (!mounted) return;
      Navigator.of(context).pop(
        Bottle(
          product: product,
          name: bottle.name,
          batch: bottle.batch,
          expires: bottle.expires,
          label: bottle.label,
        ),
      );
    } on FarmProblem catch (problem) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _problem = problemWords(problem);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final products = FarmScope.of(context).farm.productsFor(widget.job);
    final step = _step ?? (products.isEmpty ? _Asks.everything : _Asks.product);
    final kind = jobResult(widget.job.id).toLowerCase();
    return Popup(
      top: _Top(switch (step) {
        _Asks.product => 'Which $kind?',
        _Asks.everything => 'New $kind',
        _ => _product!.name,
      }, onBack: step == _Asks.product || products.isEmpty ? null : () => _go(_Asks.product)),
      bottom: Container(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Look.line)),
        ),
        child: step == _Asks.product
            ? OutlinedButton(
                onPressed: () {
                  _fill(null);
                  _go(_Asks.everything);
                },
                child: Text('A new $kind'),
              )
            : _useButton(kind),
      ),
      child: step == _Asks.product ? _list(products) : _form(step),
    );
  }

  Widget _useButton(String kind) {
    final bottle = _bottle();
    return FilledButton(
      onPressed: bottle == null || !_matches || _busy ? null : () => _use(bottle),
      child: Text(
        bottle == null
            ? 'Fill in the $kind bottle'
            : _matches
            ? 'Use this bottle'
            : 'Compare the bottle',
      ),
    );
  }

  Widget _list(List<Product> products) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(Look.side, 12, Look.side, 6),
        child: Text('Used before', style: Look.heading),
      ),
      for (final product in products)
        ProductRow(
          product,
          onTap: () {
            _fill(product);
            _go(product.lastBottle == null ? _Asks.batch : _Asks.sameBottle);
          },
        ),
    ],
  );

  Widget _form(_Asks step) {
    final bottle = _bottle();
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          if (step == _Asks.sameBottle || step == _Asks.batch) _knownDose(),
          if (step == _Asks.batch) Text('Copy these two from the new bottle.', style: Look.small),
          if (step == _Asks.label) Text('Copy this from the label.', style: Look.small),
          if (step == _Asks.everything) BottleField('Product', _name, most: 40),
          if (step == _Asks.everything || step == _Asks.batch) ...[
            BatchAndExpiry(
              batch: _batch,
              month: _month,
              year: _year,
              firstYear: int.parse(FarmScope.of(context).book.today.text.substring(0, 4)) - 1,
              onMonth: (month) {
                _month = month;
                _changed();
              },
              onYear: (year) {
                _year = year;
                _changed();
              },
            ),
          ],
          if (step == _Asks.everything || step == _Asks.label) ...[
            Text('Dose on the label', style: Look.heading),
            FieldPair(
              BottleField('Give, ml', _dose, number: true, most: 6),
              BottleField('For every, kg', _perKg, number: true, most: 3, hint: 'Each animal'),
            ),
            FieldPair(
              BottleField('Youngest, months', _youngest, number: true, most: 2, hint: 'Any age'),
              BottleField('Days no slaughter', _noSlaughter, number: true, most: 3, hint: '0 if none'),
            ),
          ],
          if (bottle != null)
            CompareBottle(bottle, matches: _matches, onTap: () => setState(() => _matches = !_matches)),
          if (_problem != null) WarningLine(_problem!),
          if (step == _Asks.sameBottle)
            TextButton(
              onPressed: () {
                _fillBatch(null);
                _go(_Asks.batch);
              },
              child: const Text('It is another bottle'),
            ),
        ],
      ),
    );
  }

  /// The dose that was copied before, with a way to change it.
  Widget _knownDose() => Row(
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Dose on the label', style: Look.small),
            Text(_product!.label.dose == null ? 'Not known' : doseWords(_product!.label), style: Look.strong),
          ],
        ),
      ),
      TextButton(onPressed: () => _go(_Asks.label), child: const Text('Change')),
    ],
  );
}

class _Top extends StatelessWidget {
  const _Top(this.title, {this.onBack});

  final String title;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 58),
    padding: EdgeInsets.only(left: onBack == null ? 16 : 4, right: 4),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: Look.line)),
    ),
    child: Row(
      children: [
        if (onBack != null)
          IconButton(
            tooltip: 'Back',
            color: Look.main,
            icon: const Icon(Icons.arrow_back),
            onPressed: onBack,
          ),
        Expanded(child: Text(title, style: Look.heading.copyWith(fontSize: 19))),
        IconButton(
          tooltip: 'Close',
          color: Look.main,
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    ),
  );
}
