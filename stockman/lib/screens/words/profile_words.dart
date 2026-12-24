import '../../farm/people.dart';

/// What the farmer reads for a profile.
String profileWords(Profile profile) => switch (profile) {
  Profile.farmer => 'Farmer',
  Profile.foreman => 'Foreman',
  Profile.worker => 'Worker',
};

/// The profile inside a sentence, such as "Make Ben a worker".
String aProfile(Profile profile) => 'a ${profileWords(profile).toLowerCase()}';

/// What someone with this profile sees and may do.
String profileLine(Profile profile) => switch (profile) {
  Profile.farmer => 'Sees the farm first. May do everything.',
  Profile.foreman => 'Sees the work first. May do everything.',
  Profile.worker => 'Starts sessions and works with the cattle',
};
