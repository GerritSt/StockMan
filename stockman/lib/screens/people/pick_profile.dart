import 'package:flutter/widgets.dart';

import '../../farm/people.dart';
import '../look/choices.dart';
import '../words/profile_words.dart';

/// Picks what someone does on the farm: farmer, foreman or worker.
class PickProfile extends StatelessWidget {
  const PickProfile({super.key, required this.picked, required this.onPicked});

  final Profile? picked;
  final ValueChanged<Profile> onPicked;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final profile in Profile.values)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: PickBox(
            profileWords(profile),
            line: profileLine(profile),
            picked: profile == picked,
            onTap: () => onPicked(profile),
          ),
        ),
    ],
  );
}
