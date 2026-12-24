import 'package:flutter/material.dart';

import '../../farm/farm.dart';
import '../../farm/people.dart';
import '../../farm/sessions.dart';
import '../farm_scope.dart';
import '../look/look.dart';
import '../look/popup.dart';
import '../look/save_button.dart';
import '../words/profile_words.dart';
import '../work/work_page.dart';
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

const _needsFarmer = 'A farm needs a farmer. Make someone else farmer first.';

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
        if (stays) const Padding(padding: EdgeInsets.only(bottom: 10), child: Text(_needsFarmer)),
        SaveButton(
          picked == now ? 'Nothing changed' : 'Make $name ${aProfile(picked)}',
          whileBusy: 'One moment',
          onSave: picked == now || stays ? null : () => _change(scope, picked),
        ),
        const SizedBox(height: 4),
        TextButton(onPressed: _takeOff, child: Text('Take $name off the farm')),
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Close')),
      ],
    );
  }
}

/// Asks once more, and says what happens to their work.
Future<void> _openTakeOff(BuildContext context, String person) {
  final farm = FarmScope.of(context).farm;
  return showSheet(
    context,
    title: 'Take ${farm.personName(person)} off ${farm.farmName}?',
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
          const Text(_needsFarmer)
        else ...[
          for (final session in busy)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                '$name is busy with ${sessionName(farm, session)}. It stops with the ${_done(session)} of '
                '${session.animals.length} that arrived. What is only on that phone won\'t come in.',
                style: Look.strong.copyWith(color: Look.warning),
              ),
            ),
          Text('What $name recorded stays. The farm goes from that phone.'),
          const SizedBox(height: 12),
          SaveButton(
            busy.isEmpty ? 'Take $name off' : 'Take $name off anyway',
            whileBusy: 'One moment',
            onSave: () async {
              await changePerson(scope, person, null);
              if (context.mounted) Navigator.of(context).pop();
            },
          ),
        ],
        const SizedBox(height: 4),
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
      ],
    );
  }

  int _done(Session session) =>
      session.animals.where((animal) => !session.jobs.any((job) => session.toDo(animal, job))).length;
}
