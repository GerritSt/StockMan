import 'package:flutter/material.dart';

import '../../farm/farm.dart';
import '../../farm/jobs/all_jobs.dart';
import '../../farm/jobs/job.dart';
import '../../farm/medicine.dart';
import '../farm_scope.dart';
import '../look/header.dart';
import '../look/look.dart';
import '../words/job_words.dart';
import '../work/bottle_form.dart';
import 'product_sheet.dart';

/// The products this farm uses. Their labels are typed once and picked in each session.
Future<void> openMedicine(BuildContext context) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const _MedicinePage()));

/// The jobs that need a bottle, with the products for each. A job without a product is left out.
Map<Job, List<Product>> medicineOf(Farm farm) => {
  for (final job in allJobs)
    if (farm.productsFor(job) case final products when products.isNotEmpty) job: products,
};

class _MedicinePage extends StatelessWidget {
  const _MedicinePage();

  @override
  Widget build(BuildContext context) {
    final medicine = medicineOf(FarmScope.of(context).farm);
    return Scaffold(
      appBar: FarmHeader(
        'Medicine',
        actions: [
          IconButton(
            tooltip: 'Add a product',
            icon: const Icon(Icons.add),
            onPressed: () => openProduct(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 20),
        children: [
          if (medicine.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(Look.side, 20, Look.side, 8),
              child: Text(
                'What you use is kept here, so you type it only once.',
                style: Look.plain.copyWith(color: Look.quiet),
              ),
            ),
          for (final MapEntry(key: job, value: products) in medicine.entries) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(Look.side, 14, Look.side, 6),
              child: Text(jobTitle(job.id), style: Look.heading),
            ),
            for (final product in products) ...[
              ProductRow(product, onTap: () => openProduct(context, product)),
              const Divider(height: 1, color: Look.line),
            ],
          ],
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: TextButton.icon(
                onPressed: () => openProduct(context),
                icon: const Icon(Icons.add),
                label: const Text('Add a product'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
