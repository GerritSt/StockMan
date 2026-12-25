import 'package:flutter/material.dart';

import '../../farm/farm.dart';
import '../../farm/people.dart';
import '../../farm/sessions.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../look/look.dart';
import '../look/popup.dart';
import '../look/save_button.dart';
import '../words/profile_words.dart';
import '../words/session_words.dart';
import 'change_person.dart';
import 'pick_profile.dart';

/// Changes what someone else does on the farm, or takes them off it.
Future<void> openPerson(BuildContext context, String person) => showSheet(
  context,
  title: FarmScope.of(context).farm.personName(person),
  builder: (_) => _PersonSheet(person),
);

/// Without this person the farm would have no farmer.
bool _isOnlyFarmer(Farm farm, String person) =>
    farm.profileOf(person) == Profile.farmer &&
    farm.people.where((one) => farm.profileOf(one) == Profile.farmer).length == 1;

String get _needsFarmer => tr('A farm needs a farmer. Make someone else farmer first.');

class _PersonSheet extends StatefulWidget {
  const _PersonSheet(this.person);

  final String person;

  @override
  State<_PersonSheet> createState() => _PersonSheetState();
}

class _PersonSheetState extends State<_PersonSheet> {
  Profile? _picked;

  Future<void> _change(FarmScope scope, Profile profile) async {
    await changePerson(scope, widget.person, profile);
    if (mounted) Navigator.of(context).pop();
  }

  void _takeOff() {
    final navigator = Navigator.of(context)..pop();
    _openTakeOff(navigator.context, widget.person);
  }

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context), farm = scope.farm, name = farm.personName(widget.person);
    final now = farm.profileOf(widget.person), picked = _picked ?? now;
    final stays = picked != Profile.farmer && _isOnlyFarmer(farm, widget.person);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PickProfile(picked: picked, onPicked: (profile) => setState(() => _picked = profile)),
        if (stays) Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(_needsFarmer)),
        SaveButton(
          picked == now
              ? tr('Nothing changed')
              : tr('Make {name} {profile}', {'name': name, 'profile': aProfile(picked)}),
          whileBusy: tr('One moment'),
          onSave: picked == now || stays ? null : () => _change(scope, picked),
        ),
        const SizedBox(height: 4),
        TextButton(
          onPressed: _takeOff,
          style: TextButton.styleFrom(foregroundColor: Look.warning),
          child: Text(tr('Take {name} off the farm', {'name': name})),
        ),
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(tr('Close'))),
      ],
    );
  }
}

/// Asks once more, and says what happens to their work.
Future<void> _openTakeOff(BuildContext context, String person) {
  final farm = FarmScope.of(context).farm;
  return showSheet(
    context,
    title: tr('Take {person} off {farmName}?', {
      'person': farm.personName(person),
      'farmName': farm.farmName,
    }),
    builder: (_) => _TakeOffSheet(person),
  );
}

class _TakeOffSheet extends StatelessWidget {
  const _TakeOffSheet(this.person);

  final String person;

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context), farm = scope.farm, name = farm.personName(person);
    final onlyFarmer = _isOnlyFarmer(farm, person);
    final busy = farm.sessions.where((one) => one.open && one.recorder == person);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (onlyFarmer)
          Text(_needsFarmer)
        else ...[
          for (final session in busy)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                tr(
                  '{name} is busy with {session}. It stops with the {done} of {n} that arrived. What is only on that phone won\'t come in.',
                  {
                    'name': name,
                    'session': sessionName(farm, session),
                    'done': cattleDone(session),
                    'n': session.animals.length,
                  },
                ),
                style: Look.strong.copyWith(color: Look.warning),
              ),
            ),
          Text(tr('What {name} recorded stays. The farm goes from that phone.', {'name': name})),
          const SizedBox(height: 12),
          SaveButton(
            busy.isEmpty
                ? tr('Take {name} off', {'name': name})
                : tr('Take {name} off anyway', {'name': name}),
            whileBusy: tr('One moment'),
            onSave: () async {
              await changePerson(scope, person, null);
              if (context.mounted) Navigator.of(context).pop();
            },
          ),
        ],
        const SizedBox(height: 4),
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(tr('Cancel'))),
      ],
    );
  }
}
