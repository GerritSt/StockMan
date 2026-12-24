import '../../farm/people.dart';

/// What the farmer reads for a profile.
String profileWords(Profile profile) => switch (profile) {
  Profile.farmer => 'Farmer',
  Profile.foreman => 'Foreman',
  Profile.worker => 'Worker',
};
