import 'afrikaans/farm.dart';
import 'afrikaans/herd.dart';
import 'afrikaans/list.dart';
import 'afrikaans/medicine.dart';
import 'afrikaans/people.dart';
import 'afrikaans/photos.dart';
import 'afrikaans/start.dart';
import 'afrikaans/words.dart';
import 'afrikaans/work.dart';

/// Every text of the app in Afrikaans, beside the English that stands in the code.
///
/// To say something better, change what stands on the right. Three things stay as they are:
///
/// - The English on the left. The app looks a text up by it.
/// - What stands between { and }, such as {tag}. The app puts the number or name there. It may move to another
///   place in the sentence.
/// - A word between [ and ] comes from `farm_words.dart`, where it changes everywhere at once.
const afrikaans = {
  ...wordsInAfrikaans,
  ...farmInAfrikaans,
  ...herdInAfrikaans,
  ...listInAfrikaans,
  ...workInAfrikaans,
  ...peopleInAfrikaans,
  ...startInAfrikaans,
  ...photosInAfrikaans,
  if (medicineIsChecked) ...medicineInAfrikaans,
};
