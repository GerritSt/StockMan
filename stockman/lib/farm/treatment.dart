import 'attention.dart';
import 'farm.dart';
import 'farm_book.dart';
import 'medicine.dart';
import 'people.dart';
import 'problems.dart';
import 'record.dart';

/// Medicine for one animal that has something wrong, and looking at it again after some days.
extension TreatmentActions on FarmBook {
  /// [problem] is what is wrong, in a word or two. Without a [medicine] it was only looked after.
  ///
  /// [given] is the dose in thousandths of a ml. With [checkAfter] the animal shows up again after so many
  /// days. Without it, an older check is over.
  Future<Record> treat(
    String animal, {
    required String problem,
    String? medicine,
    int? given,
    int noSlaughter = 0,
    int? checkAfter,
    Day? on,
  }) => save(Act.recordWork, (farm) {
    if (!farm.has(animal)) throw FarmProblem.gone;
    if (problem.trim().isEmpty || (medicine != null && given == null)) throw FarmProblem.empty;
    final product = medicine == null
        ? null
        : productCalled(farm, medicine, use: Use.treat, noSlaughter: noSlaughter);
    final day = on ?? today;
    return Entry(
      'treated',
      on: day,
      about: [animal, ?product?.id],
      data: {
        'problem': problem.trim(),
        if (product != null) ...{
          usedProduct: product.id,
          'name': medicine!.trim(),
          'given': given,
          'noSlaughter': noSlaughter,
        },
      },
      changes: [
        ...?product?.changes,
        if (product != null && noSlaughter > 0)
          Change(animal, What.noSlaughterUntil, day.plus(noSlaughter).text),
        ..._checkNext(farm, animal, problem.trim(), checkAfter),
      ],
    );
  });

  /// Says how it is [now]: better, same, worse or none, for no check needed.
  Future<Record> answerCheck(String animal, {required String now, int? checkAfter}) =>
      save(Act.recordWork, (farm) {
        final check = farm.waiting(animal, Waits.check);
        if (check == null) throw FarmProblem.alreadyDone;
        return Entry(
          'check-answered',
          about: [animal],
          data: {'why': check.words, 'now': now},
          changes: _checkNext(farm, animal, check.words, checkAfter),
        );
      });

  List<Change> _checkNext(Farm farm, String animal, String why, int? days) => [
    if (days != null)
      Change(animal, What.check, {'why': why, 'on': today.plus(days).text})
    else if (farm.now(animal, What.check) != null)
      Change(animal, What.check, null),
  ];
}
