import 'farm.dart';
import 'farm_book.dart';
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

  /// Things that everyone may do for themselves, such as changing their own name.
  own,
}

/// The table of profiles in docs/architecture/sharing.md. It stands nowhere else.
bool may(Profile profile, Act act) => switch (profile) {
  Profile.farmer || Profile.foreman => true,
  Profile.worker => switch (act) {
    Act.recordWork || Act.addTagInSession || Act.own => true,
    Act.changeHerd || Act.changePeople || Act.answerQuestions => false,
  },
};

extension People on Farm {
  Iterable<String> get people => all(Type.person);

  String personName(String person) => now(person, What.name) as String? ?? '';

  /// A profile this app doesn't know yet gets the least.
  Profile profileOf(String person) => Profile.values.asNameMap()[now(person, What.profile)] ?? Profile.worker;
}

extension PeopleActions on FarmBook {
  /// The first record of every farm. Whoever starts it is its farmer.
  Future<void> startFarm({required String name, required String personName, bool sample = false}) => save(
    Act.changePeople,
    (farm) => Entry(
      'farm-started',
      changes: [
        Change(me.farm, What.type, Type.farm),
        Change(me.farm, What.name, name.trim()),
        if (sample) Change(me.farm, What.sample, true),
        Change(me.person, What.type, Type.person),
        Change(me.person, What.name, personName.trim()),
        Change(me.person, What.profile, Profile.farmer.name),
      ],
    ),
  );
}
