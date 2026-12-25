import 'farm.dart';
import 'farm_book.dart';
import 'problems.dart';
import 'record.dart';

/// The work someone does on one farm. The same person can have another profile on another farm.
enum Profile { farmer, foreman, worker }

/// What a person can do in the app. Every button asks [may] first, and the farm book asks it again.
enum Act {
  recordWork,
  addTagInSession,
  changeHerd,
  changePeople,
  answerQuestions,

  /// Everything on the farm in one file that leaves the phone.
  takeRecordsOut,

  /// Things that everyone may do for themselves, such as changing their own name.
  own,
}

/// The table of profiles in docs/architecture/sharing.md. It stands nowhere else.
bool may(Profile profile, Act act) => switch (profile) {
  Profile.farmer => true,
  Profile.foreman => act != Act.takeRecordsOut,
  Profile.worker => switch (act) {
    Act.recordWork || Act.addTagInSession || Act.own => true,
    Act.changeHerd || Act.changePeople || Act.answerQuestions || Act.takeRecordsOut => false,
  },
};

extension People on Farm {
  String get farmName => all(Type.farm).map((id) => now(id, What.name) as String? ?? '').firstOrNull ?? '';

  /// Whether this farm has only invented cattle.
  bool get isSample => all(Type.farm).any((id) => now(id, What.sample) == true);

  /// The IDs of the people on the farm now.
  /// Someone who left and joined again counts once.
  Iterable<String> get people => all(Type.person).toSet();

  /// Also of someone who left, because their work stays.
  String personName(String person) => now(person, What.name) as String? ?? '';

  /// The name that an older version kept for a photo. Nothing shows it, see `photos.dart`.
  String? photoOf(String person) => now(person, What.photo) as String?;

  /// A profile this app doesn't know yet gets the least.
  Profile profileOf(String person) => Profile.values.asNameMap()[now(person, What.profile)] ?? Profile.worker;

  bool _isLastFarmer(String person) =>
      profileOf(person) == Profile.farmer &&
      people.every((other) => other == person || profileOf(other) != Profile.farmer);
}

extension PeopleActions on FarmBook {
  /// The first record of every farm. Whoever starts it is its farmer.
  Future<void> startFarm({required String name, required String personName, bool sample = false}) =>
      save(Act.changePeople, (farm) {
        if (name.trim().isEmpty || personName.trim().isEmpty) throw FarmProblem.empty;
        return Entry(
          'farm-started',
          about: [me.farm, me.person],
          changes: [
            Change(me.farm, What.type, Type.farm),
            Change(me.farm, What.name, name.trim()),
            if (sample) Change(me.farm, What.sample, true),
            ..._person(personName, Profile.farmer),
          ],
        );
      });

  /// Says on the farm who came in with a code. The online service gave the [profile] with that code.
  /// Someone who was removed before is on the farm again.
  Future<void> joinFarm({required String personName, required Profile profile}) => save(Act.own, (farm) {
    if (personName.trim().isEmpty) throw FarmProblem.empty;
    return Entry(
      'person-joined',
      about: [me.person],
      changes: [
        ..._person(personName, profile),
        if (farm.now(me.person, What.left) != null) Change(me.person, What.left, null),
      ],
    );
  });

  List<Change> _person(String name, Profile profile) => [
    Change(me.person, What.type, Type.person),
    Change(me.person, What.name, name.trim()),
    Change(me.person, What.profile, profile.name),
  ];

  Future<void> renameFarm(String name) => _change(Act.changeHerd, 'farm-renamed', me.farm, What.name, name);
  Future<void> renameMe(String name) => _change(Act.own, 'person-renamed', me.person, What.name, name);

  /// Older farms can have this record. A photo itself is added in `photos.dart`.
  Future<void> changeMyPhoto(String file) => _change(Act.own, 'photo-changed', me.person, What.photo, file);

  Future<void> _change(Act act, String kind, String of, String what, String to) => save(act, (farm) {
    if (to.trim().isEmpty) throw FarmProblem.empty;
    return Entry(kind, about: [of], changes: [Change(of, what, to.trim())]);
  });

  Future<void> changeProfile(String person, Profile profile) => save(Act.changePeople, (farm) {
    if (!farm.has(person)) throw FarmProblem.gone;
    if (profile != Profile.farmer && farm._isLastFarmer(person)) throw FarmProblem.lastFarmer;
    return Entry('profile-changed', about: [person], changes: [Change(person, What.profile, profile.name)]);
  });

  /// Takes someone off the farm. What they recorded stays, with their name.
  Future<void> removePerson(String person) => save(Act.changePeople, (farm) {
    if (!farm.has(person)) throw FarmProblem.gone;
    if (farm._isLastFarmer(person)) throw FarmProblem.lastFarmer;
    return Entry('person-removed', about: [person], changes: [Change(person, What.left, 'removed')]);
  });
}
