import '../farm/people.dart';
import '../farm/record.dart';
import '../farm/record_store.dart';

/// The online service, as the app sees it. Its functions stand in `supabase/`.
///
/// It keeps records in order and says who is on a farm. It never looks at what a record means. Every
/// call can fail with a [ServiceProblem].
abstract interface class FarmService {
  /// The most records in one parcel, to the service and back.
  static const parcel = 500;

  /// Puts a farm online, just before the first person is invited.
  Future<void> shareFarm({
    required String farm,
    required String name,
    required bool sample,
    required String person,
  });

  /// Gives a code of 8 digits. It works once, for one day.
  Future<String> invite(String farm, Profile profile);
  Future<void> cancelInvite(String farm, String code);

  /// [person] is a new ID. Someone who was on the farm before gets their old one back.
  Future<Membership> joinFarm(String code, {required String person});
  Future<List<Membership>> myFarms();
  Future<List<Member>> people(String farm);

  /// Changes someone's profile, or removes them when [profile] is null.
  Future<void> changePerson(String farm, String person, Profile? profile);

  /// Sends one parcel: all of it or nothing. Sending it again does no harm.
  Future<void> send(String farm, List<Record> records);

  /// Gives the next parcel after this number, in order. Ask again until nothing comes. With weak signal, ask for
  /// [most] records at once, because photos make a full parcel heavy.
  Future<List<Received>> fetch(String farm, {required int after, int most = parcel});
}

/// A farm that this account is on.
class Membership {
  const Membership({
    required this.farm,
    required this.name,
    required this.sample,
    required this.person,
    required this.profile,
  });

  final String farm, name, person;
  final bool sample;
  final Profile profile;
}

/// Someone on a farm, or who was on it.
class Member {
  const Member({required this.person, required this.profile, this.removed = false});

  final String person;
  final Profile profile;
  final bool removed;
}

enum ServiceProblem implements Exception {
  /// No answer: no signal, too slow, or the service is down or paused.
  noSignal,

  /// The sign-in ran out or is gone. This says nothing about being on a farm.
  notSignedIn,

  /// This person is not on the farm, or not any more.
  notOnFarm,
  wrongCode,
  tooManyCodes,
  lastFarmer,

  /// The service doesn't accept this. Trying the same again won't help.
  refused,
}

/// An app without the address of the online service. Everything else works.
class NoService implements FarmService {
  const NoService();

  /// Answers every function above in the same way.
  @override
  dynamic noSuchMethod(Invocation invocation) => Future<Never>.error(ServiceProblem.noSignal);
}
