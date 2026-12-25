import '../farm.dart';
import '../medicine.dart';
import '../record.dart';
import 'job.dart';

/// A job that gives a dose from a bottle, such as vaccinate and deworm.
abstract class Dose extends Job {
  const Dose();

  /// A copy of the bottle, so the record stays true when the product changes later.
  static const bottle = 'bottle';

  /// What was given, in thousandths of a ml. It is only there when the dose goes by weight.
  static const given = 'given';

  /// What a dose from this bottle saves.
  static Data dataOf(Bottle from, {int? given}) => {bottle: from.toData(), Dose.given: ?given};

  static Bottle bottleOf(Data data) => Bottle.fromData(data[bottle] as Data);

  @override
  List<Part> get parts => const [Part(bottle, Asks.bottle)];

  @override
  bool get confirmed => true;

  @override
  List<Change> changes(Farm farm, String animal, Data data, Day on) =>
      switch (bottleOf(data).label.noSlaughter) {
        0 => const [],
        final days => [Change(animal, What.noSlaughterUntil, on.plus(days).text)],
      };

  @override
  Object? result(Data data) => null;
}
