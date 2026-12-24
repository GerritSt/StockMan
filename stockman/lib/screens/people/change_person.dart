import '../../farm/farm_book.dart';
import '../../farm/people.dart';
import '../farm_scope.dart';

/// Gives someone another profile, or takes them off the farm when [profile] is null.
///
/// The online service has the last word on who is on a farm. So it is asked first, and only then the farm
/// says it too, for the others to see.
Future<void> changePerson(FarmScope scope, String person, Profile? profile) async {
  final sharing = scope.sharing, book = scope.book;
  if (sharing.state.shared) await sharing.service.changePerson(book.me.farm, person, profile);
  await _say(book, person, profile);
}

/// Makes the farm say what the service says. They differ when the app was closed between the two steps
/// above.
Future<void> followService(FarmScope scope) async {
  final sharing = scope.sharing, book = scope.book;
  if (!sharing.state.shared || !scope.can(Act.changePeople)) return;
  try {
    for (final member in await sharing.service.people(book.me.farm)) {
      // Someone who joined a moment ago says so on the farm themselves.
      if (!book.farm.people.contains(member.person)) continue;
      final profile = member.removed ? null : member.profile;
      if (profile != book.farm.profileOf(member.person)) await _say(book, member.person, profile);
    }
  } catch (_) {
    // Without signal the page shows what this phone knows.
  }
}

Future<void> _say(FarmBook book, String person, Profile? profile) =>
    profile == null ? book.removePerson(person) : book.changeProfile(person, profile);
