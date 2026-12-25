import 'package:flutter/foundation.dart' show setEquals;
import 'package:flutter/material.dart' hide FormField;

import '../../../farm/cattle.dart';
import '../../../farm/farm.dart';
import '../../../farm/in_and_out.dart';
import '../../../farm/people.dart';
import '../../../farm/record.dart';
import '../../../farm/undo.dart';
import '../../../words/words.dart';
import '../../farm/pick_cattle.dart';
import '../../farm_scope.dart';
import '../../look/choices.dart';
import '../../look/form_rows.dart';
import '../../look/last_look.dart';
import '../../look/look.dart';
import '../../look/popup.dart';
import '../../look/undo_bar.dart';
import '../../words/count_words.dart';
import '../../words/day_words.dart';
import '../../words/event_words.dart';
import 'form_page.dart';
import 'price.dart';
import 'slaughter_dates.dart';
import 'tags_in_sheet.dart';

/// Sells cattle, all to one buyer. Without [animalIds] it first asks which ones.
Future<void> openSell(BuildContext context, [List<String> animalIds = const []]) async {
  final cattle = animalIds.isEmpty ? await _pickToSell(context) : animalIds;
  if (cattle == null || !context.mounted) return;
  // A message from the page before would cover the button.
  ScaffoldMessenger.of(context).clearSnackBars();
  await Navigator.of(context).push(MaterialPageRoute(builder: (_) => _SellPage(cattle)));
}

/// One that is missing can't be sold. First it has to be found.
Future<List<String>?> _pickToSell(BuildContext context, {List<String> ticked = const []}) => pickCattle(
  context,
  title: tr('Cattle to sell'),
  cattle: [
    for (final animal in FarmScope.of(context).farm.cattle)
      if (!animal.isMissing) animal,
  ],
  ticked: ticked,
  button: (n) => n == 0 ? tr('Choose the cattle') : tr('Use {cattle}', {'cattle': cattleWords(n)}),
);

const _abattoir = 'abattoir';

class _SellPage extends StatefulWidget {
  const _SellPage(this.cattle);

  final List<String> cattle;

  @override
  State<_SellPage> createState() => _SellPageState();
}

class _SellPageState extends State<_SellPage> {
  late var _picked = widget.cattle;

  /// Farmer, auction or abattoir.
  String? _to;
  late final _buyer = _field(), _price = _field();
  Day? _when;

  /// The cattle that someone ticked to sell before their slaughter date. It counts only for exactly these.
  Set<String> _early = const {};

  TextEditingController _field() => TextEditingController()..addListener(() => setState(() {}));

  @override
  void dispose() {
    _buyer.dispose();
    _price.dispose();
    super.dispose();
  }

  Day get _day => _when ?? FarmScope.of(context).book.today;

  /// Without one that left the herd on another phone while this page was open.
  List<Animal> _cattle(Farm farm) => [
    for (final id in _picked)
      if (farm.has(id)) farm.animal(id)!,
  ];

  List<String> _ids(Farm farm) => [for (final animal in _cattle(farm)) animal.id];

  /// Those that may not be slaughtered yet, when that is what will happen to them.
  Set<String> _tooEarly(Farm farm) =>
      _to == _abattoir ? farm.notForSlaughter(_ids(farm), _day).toSet() : const {};

  bool _earlyIsFine(Farm farm) => setEquals(_early, _tooEarly(farm));

  String? _missing(FarmScope scope) {
    if (!scope.can(Act.changeHerd)) return notOnThisFarm;
    if (_ids(scope.farm).isEmpty) return tr('Choose the cattle');
    if (_to == null) return tr('Choose who it is sold to');
    if (_buyer.text.trim().isEmpty) return tr('Enter the name of the buyer');
    if (_price.text.trim().isNotEmpty && centsOf(_price.text) == null) return tr('Check the price');
    if (!_earlyIsFine(scope.farm)) return tr('Check the slaughter date');
    return null;
  }

  Future<void> _pick(Farm farm) async {
    final picked = await _pickToSell(context, ticked: _ids(farm));
    if (picked != null && mounted) setState(() => _picked = picked);
  }

  /// 0008, or 2 cattle.
  String _who(List<Animal> cattle) =>
      cattle.length == 1 && cattle.single.tag.isNotEmpty ? cattle.single.tag : cattleWords(cattle.length);

  Future<void> _lastLook() async {
    final messenger = ScaffoldMessenger.of(context), book = FarmScope.of(context).book;
    final cattle = _cattle(book.farm), who = _who(cattle);
    final record = await showSheet<Record>(
      context,
      title: tr('{who} sold?', {'who': who}),
      builder: (sheet) {
        final scope = FarmScope.of(sheet);
        return LastLook(
          top: TagsInSheet([for (final animal in cattle) (animal.tag, animal.colour)]),
          warnings: _slaughterLines(scope),
          facts: _facts(scope, cattle.length),
          note: cattle.length == 1 ? tr('Its history stays.') : tr('Their history stays.'),
          button: tr('Yes, sold'),
          onSave: () => book.sellCattle(
            [for (final animal in cattle) animal.id],
            to: _to!,
            buyer: _buyer.text,
            cents: centsOf(_price.text),
            on: _day,
          ),
        );
      },
    );
    if (record == null || !mounted) return;
    showUndo(messenger, tr('{who} sold', {'who': who}), () => book.undo(record));
    Navigator.of(context).pop();
  }

  List<(String, String)> _facts(FarmScope scope, int sold) {
    final now = scope.farm.cattle.length;
    return [
      (tr('Sold to'), _buyer.text.trim()),
      if (centsOf(_price.text) case final cents?) (tr('Total price'), priceWords(cents)),
      (tr('When'), dayWords(_day, today: scope.book.today)),
      (tr('Cattle in the herd'), tr('{now} to {sold}', {'now': now, 'sold': now - sold})),
    ];
  }

  List<String> _slaughterLines(FarmScope scope) =>
      slaughterLines(scope.farm, _ids(scope.farm), on: _day, today: scope.book.today);

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context), farm = scope.farm;
    final cattle = _cattle(farm), dates = _slaughterLines(scope);
    return FormPage(
      tr('Sell cattle'),
      what: tr('The sale'),
      unsaved:
          _picked != widget.cattle ||
          _to != null ||
          [_buyer, _price].any((field) => field.text.trim().isNotEmpty),
      missing: _missing(scope),
      button: () => tr('Sell {who}', {'who': _who(cattle)}),
      onSave: _lastLook,
      lines: [
        FormLine(
          tr('Cattle'),
          child: PickLine.of(
            cattle.isEmpty ? null : TagsOf(cattle),
            what: tr('the cattle'),
            onPick: () => _pick(farm),
          ),
        ),
        if (dates.isNotEmpty) _SlaughterDates(dates),
        FormLine(tr('Sold to'), child: _soldTo(farm)),
        FormField(tr('Name'), _buyer, hint: tr('Name of the buyer')),
        FormField(tr('Total price'), _price, before: 'R', number: true, most: 11, hint: tr('If known')),
        WhenLine(today: scope.book.today, day: _day, onDay: (day) => setState(() => _when = day)),
      ],
    );
  }

  Widget _soldTo(Farm farm) {
    final tooEarly = _tooEarly(farm);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        Choices(
          {'farmer': tr('Farmer'), 'auction': tr('Auction'), _abattoir: tr('Abattoir')},
          picked: _to,
          onPicked: (to) => setState(() {
            _to = to;
            _early = const {};
          }),
        ),
        if (tooEarly.isNotEmpty)
          BoxButton(
            tr('Sell before that date anyway'),
            ticked: _earlyIsFine(farm),
            onTap: () => setState(() => _early = _earlyIsFine(farm) ? const {} : tooEarly),
          ),
      ],
    );
  }
}

/// Until when some of the cattle may not be slaughtered. It stands there for every buyer, because a farmer
/// or an auction has to be told as well.
class _SlaughterDates extends StatelessWidget {
  const _SlaughterDates(this.lines);

  final List<String> lines;

  @override
  Widget build(BuildContext context) => Container(
    decoration: const BoxDecoration(
      color: Look.warningTint,
      border: Border(bottom: BorderSide(color: Look.line)),
    ),
    padding: const EdgeInsets.symmetric(horizontal: Look.boxSide, vertical: 12),
    child: Text(lines.join('\n'), style: Look.strong.copyWith(color: Look.warning)),
  );
}
