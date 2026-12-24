import 'cattle.dart';
import 'farm.dart';
import 'farm_book.dart';
import 'people.dart';

const _hidden = 'set-up-hidden';

extension SetUpFarm on Farm {
  /// Whether something is left on the list "Set up the farm": no cattle yet, or cattle without a group.
  /// Groups are optional, so someone who doesn't use them can put the list away. The sample farm is ready.
  bool get toSetUp {
    if (isSample) return false;
    return cattle.isEmpty || withoutGroup.isNotEmpty && !records.any((record) => record.kind == _hidden);
  }
}

extension SetUpActions on FarmBook {
  /// Puts the list away for everyone on this farm.
  Future<void> hideSetUp() => save(Act.changeHerd, (_) => const Entry(_hidden));
}
