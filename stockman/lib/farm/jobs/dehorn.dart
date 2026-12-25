import '../farm.dart';
import '../record.dart';
import 'once.dart';

/// For calves and young cattle. A session with cows and their calves doesn't ask about the cows.
class Dehorn extends OnceJob {
  const Dehorn();

  @override
  String get id => 'dehorn';

  @override
  bool isFor(Farm farm, String animal) => farm.now(animal, What.kind) != 'cow' && super.isFor(farm, animal);
}
