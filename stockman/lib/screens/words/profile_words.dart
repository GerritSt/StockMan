import '../../farm/people.dart';
import '../../words/words.dart';

/// What the farmer reads for a profile.
String profileWords(Profile profile) => switch (profile) {
  Profile.farmer => tr('Farmer'),
  Profile.foreman => tr('Foreman'),
  Profile.worker => tr('Worker'),
};

/// The profile inside a sentence, such as "Make Ben a worker".
String aProfile(Profile profile) => tr('a {profile}', {'profile': profileWords(profile).toLowerCase()});

/// What someone reads about themselves in the settings.
String youAre(Profile profile) => switch (profile) {
  Profile.farmer => tr('You are the farmer'),
  Profile.foreman => tr('You are the foreman'),
  Profile.worker => tr('You are a worker'),
};

/// What someone with this profile sees and may do.
String profileLine(Profile profile) => switch (profile) {
  Profile.farmer => tr('Sees the farm first. May do everything.'),
  Profile.foreman => tr('Sees the work first. May do everything.'),
  Profile.worker => tr('Starts sessions and works with the cattle'),
};
