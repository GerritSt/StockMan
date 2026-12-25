import '../farm.dart';
import '../record.dart';
import '../sessions.dart';
import 'job.dart';

/// Something that is done to an animal once in its life and can't be undone, such as branding. It has a
/// button of its own that names the job and the tag, and an animal that had it is not asked about again.
abstract class OnceJob extends Job {
  const OnceJob();

  @override
  List<Part> get parts => const [];

  @override
  bool isFor(Farm farm, String animal) => farm.results(animal, this).isEmpty;

  /// Without anything in it a record would look like one that was taken back.
  static const Data done = {'done': true};

  @override
  Object? result(Data data) => null;
}
