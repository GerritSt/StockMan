import '../../farm/farm.dart';
import '../../farm/people.dart';
import '../../farm/photos.dart';
import '../../farm/record.dart';
import 'day_words.dart';

/// The words around photos of cattle, the farm and people.

/// 0017, or "this animal" while it has no tag.
String _whose(String tag) => tag.isEmpty ? 'this animal' : tag;

String photoOfAnimalWords(String tag) => 'Photo of ${_whose(tag)}';
const photoOfFarmWords = 'Photo of the farm', photoOfMeWords = 'Photo of you';

/// Such as "Added today by Anna".
String photoAddedWords(Farm farm, FarmPhoto photo, {required Day today}) {
  final day = dayWords(photo.record.on, today: today);
  final when = const {'Today', 'Yesterday'}.contains(day) ? day.toLowerCase() : 'on $day';
  return 'Added $when by ${farm.personName(photo.record.person)}';
}
