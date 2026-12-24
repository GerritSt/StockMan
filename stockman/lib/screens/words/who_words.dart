import '../../farm/farm.dart';
import '../../farm/people.dart';
import '../../farm/record.dart';

/// Who did it. The work of today has the time too, because then it helps to find a mistake. On a farm with
/// one person the name says nothing, so older work has none.
String? whoWords(Farm farm, Record record, {required Day today}) {
  final name = farm.personName(record.person);
  if (record.on != today) return farm.people.length > 1 ? name : null;
  final at = record.at.toLocal();
  return '$name, ${'${at.hour}'.padLeft(2, '0')}:${'${at.minute}'.padLeft(2, '0')}';
}
