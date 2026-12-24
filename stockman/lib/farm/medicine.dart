import 'farm.dart';
import 'farm_book.dart';
import 'jobs/job.dart';
import 'people.dart';
import 'problems.dart';
import 'record.dart';

/// Something from a bottle that this farm uses. Its label is typed once and picked afterwards.
class Product {
  Product._(this.id, this.name, this.label, (Bottle, Day)? last) : lastBottle = last?.$1, lastUsed = last?.$2;

  final String id, name;
  final Label label;

  /// The bottle that was picked last, and the day of that session.
  final Bottle? lastBottle;
  final Day? lastUsed;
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

  /// The ID of the job it is for, such as `vaccinate`.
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
  List<Product> productsFor(Job job) {
    final products = [
      for (final id in all(Type.product))
        if (_product(id) case final product when product.label.job == job.id) product,
    ];
    return products..sort((a, b) => (b.lastUsed?.text ?? '').compareTo(a.lastUsed?.text ?? ''));
  }

  Product? product(String id) => has(id) ? _product(id) : null;

  Product _product(String id) => Product._(
    id,
    now(id, What.name) as String,
    Label.fromData(now(id, What.label) as Data),
    history(id).map((record) => _picked(record, id)).nonNulls.lastOrNull,
  );

  (Bottle, Day)? _picked(Record record, String product) {
    for (final bottle in bottlesIn(record).values) {
      if (bottle.product == product) return (bottle, record.on);
    }
    return null;
  }
}

/// The bottles that were picked in this record, by the ID of their job.
Map<String, Bottle> bottlesIn(Record record) => {
  for (final MapEntry(key: job, value: bottle) in (record.data['bottles'] as Data? ?? const {}).entries)
    job: Bottle.fromData(bottle as Data),
};

extension MedicineActions on FarmBook {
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
