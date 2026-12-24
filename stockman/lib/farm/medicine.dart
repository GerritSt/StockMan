import 'farm.dart';
import 'farm_book.dart';
import 'jobs/all_jobs.dart';
import 'jobs/dose.dart';
import 'jobs/job.dart';
import 'people.dart';
import 'problems.dart';
import 'record.dart';

/// Something from a bottle that this farm uses. Its label is typed once and picked afterwards.
class Product {
  const Product._(this.id, this.name, this.label, {this.lastBottle, this.lastUsed});

  final String id, name;
  final Label label;

  /// The bottle that was picked last, if it was one for a session, and the last day it was used.
  final Bottle? lastBottle;
  final Day? lastUsed;
}

/// What a product is for when that is not a [Job] of a session. It stands in [Label.job] too.
abstract final class Use {
  static const treat = 'treat', dip = 'dip';

  /// Everything a product can be for.
  static final all = [
    for (final job in allJobs)
      if (job is Dose) job.id,
    treat,
    dip,
  ];
}

/// What the farmer copied from a label. The app never makes up a part of it.
class Label {
  const Label({required this.job, this.dose, this.perKg, this.youngest, this.noSlaughter = 0});

  Label.fromData(Data data)
    : job = data['job'] as String,
      dose = data['dose'] as int?,
      perKg = data['perKg'] as int?,
      youngest = data['youngest'] as int?,
      noSlaughter = data['noSlaughter'] as int;

  /// What it is for: the ID of a job, such as `vaccinate`, or one of [Use].
  final String job;

  /// In thousandths of a ml, for each animal or for every [perKg] kg. Null when it is not filled in.
  final int? dose;
  final int? perKg;

  /// The youngest age in months.
  final int? youngest;

  /// Days after a dose without slaughter. 0 when the label has none.
  final int noSlaughter;

  Data toData() => {
    'job': job,
    if (dose != null) 'dose': dose,
    if (perKg != null) 'perKg': perKg,
    if (youngest != null) 'youngest': youngest,
    'noSlaughter': noSlaughter,
  };

  /// Reads ml as they were typed, with a comma or a point, such as 2 or 0,5. Null when it is not a dose.
  static int? doseFrom(String typed) {
    final match = RegExp(r'^(\d{1,3})(?:[.,](\d{1,3}))?$').firstMatch(typed.trim());
    if (match == null) return null;
    final dose = int.parse(match[1]!) * 1000 + int.parse((match[2] ?? '').padRight(3, '0'));
    return dose == 0 ? null : dose;
  }
}

/// One bottle in the hand. It carries a copy of the label, so a dose stays true when that changes later.
class Bottle {
  const Bottle({
    required this.product,
    required this.name,
    required this.batch,
    required this.expires,
    required this.label,
  });

  Bottle.fromData(Data data)
    : product = data['product'] as String,
      name = data['name'] as String,
      batch = data['batch'] as String,
      expires = data['expires'] as String,
      label = Label.fromData(data['label'] as Data);

  /// The ID of the product.
  final String product;
  final String name;

  /// Exactly as it stands on the bottle, so 007 stays 007.
  final String batch;

  /// Year and month, as on the bottle: 2027-06. It may be used until the end of that month.
  final String expires;
  final Label label;

  bool expired(Day today) => today.text.substring(0, 7).compareTo(expires) > 0;

  Data toData() => {
    'product': product,
    'name': name,
    'batch': batch,
    'expires': expires,
    'label': label.toData(),
  };
}

extension Medicine on Farm {
  /// The products for a job. The one that was used last comes first.
  List<Product> productsFor(Job job) => productsTo(job.id);

  /// The same for what a product is used to do: the ID of a job, or one of [Use].
  List<Product> productsTo(String use) {
    final products = [
      for (final id in all(Type.product))
        if (_product(id) case final product when product.label.job == use) product,
    ];
    return products..sort((a, b) => (b.lastUsed?.text ?? '').compareTo(a.lastUsed?.text ?? ''));
  }

  Product? product(String id) => has(id) ? _product(id) : null;

  Product _product(String id) {
    final counts = history(id).where((record) => !wasTakenBack(record)).toList();
    final picked = counts.map((record) => _picked(record, id)).nonNulls.lastOrNull;
    final given = counts.where((record) => record.data[usedProduct] == id).lastOrNull?.on;
    return Product._(
      id,
      now(id, What.name) as String,
      Label.fromData(now(id, What.label) as Data),
      lastBottle: picked?.$1,
      lastUsed: given ?? picked?.$2,
    );
  }

  (Bottle, Day)? _picked(Record record, String product) {
    for (final bottle in bottlesIn(record).values) {
      if (bottle.product == product) return (bottle, record.on);
    }
    return null;
  }
}

/// Where a treatment and a dip say which product they used, by its ID.
const usedProduct = 'product';

/// The bottles that were picked in this record, by the ID of their job.
Map<String, Bottle> bottlesIn(Record record) => {
  for (final MapEntry(key: job, value: bottle) in (record.data['bottles'] as Data? ?? const {}).entries)
    job: Bottle.fromData(bottle as Data),
};

extension MedicineActions on FarmBook {
  /// The product with this name, to use it in a record. One that was never used here is added with [changes]
  /// in that same record, so that it is in the list next time.
  ({String id, List<Change> changes}) productCalled(
    Farm farm,
    String name, {
    required String use,
    required int noSlaughter,
  }) {
    final typed = name.trim();
    if (typed.isEmpty) throw FarmProblem.empty;
    for (final id in farm.all(Type.product)) {
      if ((farm.now(id, What.name) as String).toLowerCase() == typed.toLowerCase()) {
        return (id: id, changes: const []);
      }
    }
    final id = newId();
    return (
      id: id,
      changes: [
        Change(id, What.type, Type.product),
        Change(id, What.name, typed),
        Change(id, What.label, Label(job: use, noSlaughter: noSlaughter).toData()),
      ],
    );
  }

  /// Saves a new product, or a new label for the product with this [id]. Gives its ID.
  ///
  /// Everyone who records work may do this, because a new bottle turns up at the crush.
  Future<String> saveProduct({String? id, required String name, required Label label}) async {
    final record = await save(Act.recordWork, (farm) {
      if (name.trim().isEmpty) throw FarmProblem.empty;
      if (id != null && !farm.has(id)) throw FarmProblem.gone;
      final same = farm
          .all(Type.product)
          .any(
            (other) =>
                other != id &&
                (farm.now(other, What.name) as String).toLowerCase() == name.trim().toLowerCase(),
          );
      if (same) throw FarmProblem.nameInUse;
      final product = id ?? newId();
      return Entry(
        id == null ? 'product-added' : 'product-changed',
        about: [product],
        changes: [
          if (id == null) Change(product, What.type, Type.product),
          Change(product, What.name, name.trim()),
          Change(product, What.label, label.toData()),
        ],
      );
    });
    return record.about.single;
  }

  /// Takes a product off the list. Doses that were given stay as they are.
  Future<void> removeProduct(String product) => save(Act.changeHerd, (farm) {
    if (!farm.has(product)) throw FarmProblem.gone;
    return Entry('product-removed', about: [product], changes: [Change(product, What.left, 'removed')]);
  });
}
