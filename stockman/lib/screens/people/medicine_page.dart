import 'package:flutter/material.dart';

import '../../farm/farm.dart';
import '../../farm/medicine.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../look/header.dart';
import '../look/look.dart';
import '../words/job_words.dart';
import '../work/bottle_form.dart';
import 'product_sheet.dart';

/// The products this farm uses. Their labels are typed once and picked in each session.
Future<void> openMedicine(BuildContext context) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const _MedicinePage()));

/// What medicine is used for, with the products for each. One without a product is left out.
Map<String, List<Product>> medicineOf(Farm farm) => {
  for (final use in Use.all)
    if (farm.productsTo(use) case final products when products.isNotEmpty) use: products,
};

class _MedicinePage extends StatelessWidget {
  const _MedicinePage();

  @override
  Widget build(BuildContext context) {
    final medicine = medicineOf(FarmScope.of(context).farm);
    return Scaffold(
      appBar: FarmHeader(tr('Medicine we use')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 20),
        children: [
          if (medicine.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(Look.side, 20, Look.side, 8),
              child: Text(
                tr('What you use is kept here, so you type it only once.'),
                style: Look.plain.copyWith(color: Look.quiet),
              ),
            ),
          for (final MapEntry(key: use, value: products) in medicine.entries) ...[
            PartHeading(jobTitle(use)),
            for (final product in products) ...[
              ProductRow(product, onTap: () => openProduct(context, product)),
              const Divider(height: 1, color: Look.line),
            ],
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const DoubleLine(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Look.boxSide, vertical: 9),
              child: FilledButton(onPressed: () => openProduct(context), child: Text(tr('Add a product'))),
            ),
          ],
        ),
      ),
    );
  }
}
