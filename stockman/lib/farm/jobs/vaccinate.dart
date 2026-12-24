import '../record.dart';
import 'job.dart';

class Vaccinate extends Job {
  const Vaccinate();

  /// A copy of the bottle, so the record stays true when the product changes later.
  static const bottle = 'bottle';

  /// The last day of no slaughter, worked out from the label on the day of the dose.
  static const until = 'until';

  @override
  String get id => 'vaccinate';

  @override
  List<Part> get parts => const [Part(bottle, Asks.bottle)];

  @override
  bool get confirmed => true;

  @override
  List<Change> changes(String animal, Data data) => [
    if (data[until] != null) Change(animal, What.noSlaughterUntil, data[until]),
  ];

  @override
  Object? result(Data data) => null;
}
