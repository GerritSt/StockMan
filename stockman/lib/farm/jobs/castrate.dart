import '../farm.dart';
import '../in_and_out.dart';
import '../record.dart';
import 'once.dart';

/// Only for bulls and bull calves. A bull becomes a steer. A calf stays a calf, and becomes a steer when it is
/// weaned.
class Castrate extends OnceJob {
  const Castrate();

  @override
  String get id => 'castrate';

  @override
  bool isFor(Farm farm, String animal) => switch (farm.now(animal, What.kind)) {
    'bull' => super.isFor(farm, animal),
    // Of a calf from a list nobody may know yet what it is.
    'calf' => const {NewCalf.male, null}.contains(farm.now(animal, What.sex)) && super.isFor(farm, animal),
    _ => false,
  };

  @override
  List<Change> changes(Farm farm, String animal, Data data, Day on) => [
    if (farm.now(animal, What.kind) == 'bull') Change(animal, What.kind, 'steer'),
    Change(animal, What.sex, NewCalf.steer),
  ];
}
