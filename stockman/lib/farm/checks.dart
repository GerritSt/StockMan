import 'farm.dart';
import 'jobs/job.dart';
import 'record.dart';

/// Something the farmer should look at before saving. It never stops the work.
class Check {
  const Check(this.about, {this.facts = const {}, this.typeAgain = false});

  final Looks about;

  /// What the sentence needs, such as the last weight and its date. The words are in `screens/words/`.
  final Map<String, Object?> facts;

  /// The value must be typed a second time.
  final bool typeAgain;
}

/// What can look wrong.
enum Looks { unusualWeight, doseForAnimal, tooYoung, givenBefore, bottleExpired, similarTag }

/// Looks at a result before it is saved.
List<Check> checkResult(
  Farm farm, {
  required String session,
  required String animal,
  required Job job,
  required Data data,
}) => const [];

/// Looks at a tag before the animal is added.
List<Check> checkTag(Farm farm, String tag) => const [];
