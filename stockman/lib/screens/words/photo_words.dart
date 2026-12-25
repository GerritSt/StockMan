import '../../farm/farm.dart';
import '../../farm/people.dart';
import '../../farm/photos.dart';
import '../../farm/record.dart';
import '../../words/words.dart';
import 'day_words.dart';

/// The words around photos of cattle, the farm and people.

String photoOfAnimalWords(String tag) =>
    tag.isEmpty ? tr('Photo of this animal') : tr('Photo of {tag}', {'tag': tag});
String get photoOfFarmWords => tr('Photo of the farm');
String get photoOfMeWords => tr('Photo of you');

/// Such as "Added today by Anna".
String photoAddedWords(Farm farm, FarmPhoto photo, {required Day today}) {
  final day = dayWords(photo.record.on, today: today), who = farm.personName(photo.record.person);
  return {tr('Today'), tr('Yesterday')}.contains(day)
      ? tr('Added {day} by {who}', {'day': small(day), 'who': who})
      : tr('Added on {day} by {who}', {'day': day, 'who': who});
}
