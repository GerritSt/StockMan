import 'package:flutter/material.dart';

import '../../farm/medicine.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../look/choices.dart';
import '../look/look.dart';
import '../words/day_words.dart';
import '../words/job_words.dart';
import 'signs.dart';

/// The bottle read back in large letters, to lay the real one beside it.
class CompareBottle extends StatelessWidget {
  const CompareBottle(this.bottle, {super.key, required this.matches, required this.onTap});

  final Bottle bottle;
  final bool matches;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = bottle.label;
    final large = Look.heading.copyWith(fontSize: 21, height: 1.25);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: Look.edge),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(bottle.name, style: large),
                Text(tr('Batch {batch}', {'batch': bottle.batch}), style: large),
                Text(monthWords(bottle.expires), style: large),
                Text(doseWords(label), style: large),
                if (label.youngest != null)
                  Text(tr('From {months}', {'months': monthsWords(label.youngest!)}), style: large),
                if (label.noSlaughter > 0) Text(capital(slaughterWords(label.noSlaughter)), style: large),
                if (bottle.expired(FarmScope.of(context).book.today))
                  WarningLine(tr('This bottle has expired. Check with your vet.')),
              ],
            ),
          ),
          const Divider(height: 1, color: Look.line),
          Semantics(
            checked: matches,
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Row(
                  children: [
                    TickBox(matches),
                    const SizedBox(width: 12),
                    Expanded(child: Text(tr('It matches the bottle'), style: Look.strong)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Two fields beside each other.
class FieldPair extends StatelessWidget {
  const FieldPair(this.left, this.right, {super.key});

  final Widget left, right;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.end,
    spacing: 10,
    children: [
      Expanded(child: left),
      Expanded(child: right),
    ],
  );
}

/// Something to copy from the bottle, with its name above it.
class BottleField extends StatelessWidget {
  const BottleField(this.name, this.text, {super.key, required this.most, this.number = false, this.hint});

  final String name;
  final TextEditingController text;
  final int most;
  final bool number;
  final String? hint;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 4,
    children: [
      Text(name, style: Look.strong.copyWith(fontSize: 14.5)),
      Semantics(
        label: name,
        child: TextField(
          controller: text,
          maxLength: most,
          keyboardType: number ? const TextInputType.numberWithOptions(decimal: true) : null,
          autocorrect: false,
          decoration: InputDecoration(
            isDense: true,
            counterText: '',
            // Large letters get smaller here rather than cut off.
            hint: hint == null
                ? null
                : FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(hint!)),
          ),
        ),
      ),
    ],
  );
}

/// The batch, month and year as they stand together on the bottle.
class BatchAndExpiry extends StatelessWidget {
  const BatchAndExpiry({
    super.key,
    required this.batch,
    required this.month,
    required this.year,
    required this.firstYear,
    required this.onMonth,
    required this.onYear,
  });

  final TextEditingController batch;
  final int? month, year;
  final int firstYear;
  final ValueChanged<int?> onMonth, onYear;

  @override
  Widget build(BuildContext context) {
    final field = BottleField(tr('Batch'), batch, most: 20);
    // On a narrow phone or with large text the month needs a line of its own.
    final narrow = MediaQuery.sizeOf(context).width < MediaQuery.textScalerOf(context).scale(350);
    if (narrow) return Column(spacing: 10, children: [field, _expires()]);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: 10,
      children: [
        Expanded(flex: 2, child: field),
        Expanded(flex: 3, child: _expires()),
      ],
    );
  }

  Widget _expires() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 4,
    children: [
      Text(tr('Expires'), style: Look.strong.copyWith(fontSize: 14.5)),
      FieldPair(
        _menu(tr('Month'), month, onMonth, {
          for (var one = 1; one <= 12; one++)
            one: monthWords('2000-${'$one'.padLeft(2, '0')}').substring(0, 3),
        }),
        _menu(tr('Year'), year, onYear, {
          for (var one = firstYear; one < firstYear + 8; one++) one: '$one',
          // An old bottle keeps its year.
          ?year: '$year',
        }),
      ),
    ],
  );

  Widget _menu(String name, int? picked, ValueChanged<int?> onPicked, Map<int, String> choices) =>
      DropdownButtonFormField<int>(
        value: picked,
        isExpanded: true,
        decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.fromLTRB(10, 12, 4, 12)),
        hint: Text(name),
        style: Look.plain,
        items: [
          for (final MapEntry(key: one, value: words) in choices.entries)
            DropdownMenuItem(value: one, child: Text(words)),
        ],
        onChanged: onPicked,
      );
}

/// A product that was used before, with what its label says and the last bottle.
class ProductRow extends StatelessWidget {
  const ProductRow(this.product, {super.key, required this.onTap});

  final Product product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bottle = product.lastBottle;
    final old = bottle != null && bottle.expired(FarmScope.of(context).book.today);
    return ListTile(
      contentPadding: const EdgeInsets.fromLTRB(Look.side, 6, 8, 6),
      title: Text(product.name, style: Look.strong.copyWith(fontSize: 18)),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(capital(labelWords(product.label))),
          if (bottle != null)
            Text.rich(
              TextSpan(
                text: tr('Batch {batch}, ', {'batch': bottle.batch}),
                children: [
                  TextSpan(
                    text: '${old ? tr('expired') : tr('expires')} ${monthWords(bottle.expires)}',
                    style: old ? const TextStyle(color: Look.warning, fontWeight: FontWeight.w500) : null,
                  ),
                ],
              ),
            ),
        ],
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
