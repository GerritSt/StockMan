import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../farm/people.dart';
import '../farm_scope.dart';
import '../look/header.dart';
import '../look/look.dart';
import '../look/popup.dart';
import '../start/first_minutes.dart';
import '../words/problem_words.dart';
import 'join_farm.dart';
import 'people_page.dart';

/// Your name, your farm and signing out.
Future<void> openProfile(BuildContext context) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const _ProfilePage()));

/// What the farmer reads for a profile.
String profileWords(Profile profile) => switch (profile) {
  Profile.farmer => 'Farmer',
  Profile.foreman => 'Foreman',
  Profile.worker => 'Worker',
};

class _ProfilePage extends StatefulWidget {
  const _ProfilePage();

  @override
  State<_ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<_ProfilePage> {
  bool _changing = false;

  /// Goes to the sample farm from an own farm, and the other way round. Both stay on the phone.
  Future<void> _changeFarm(FarmScope scope) async {
    if (_changing) return;
    _changing = true;
    final app = AppScope.of(context), myName = scope.farm.personName(scope.book.me.person);
    try {
      if (!scope.farm.isSample) return await openSampleFarm(app, personName: myName);
      final own = await farmOnPhone(app.phone, sample: false);
      if (own != null) return await goToFarm(app, own);
      if (mounted) await openNewFarm(context, personName: myName);
    } catch (problem) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(problemWords(problem))));
      }
    } finally {
      _changing = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context), farm = scope.farm, book = scope.book;
    final name = farm.personName(book.me.person), shared = scope.sharing.state.shared;
    return Scaffold(
      appBar: const FarmHeader('Profile'),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 20),
        children: [
          _Me(
            name: name,
            email: AppScope.of(context).phone.account.user?.email ?? '',
            onTap: () => _askName(context, title: 'Your name', now: name, save: book.renameMe),
          ),
          const PartHeading('Farm'),
          _Row('People', value: '${farm.people.length}', onTap: () => openPeople(context)),
          _Row('What I do', value: profileWords(book.profile)),
          _Row(
            'Name of the farm',
            value: farm.farmName,
            onTap: !scope.can(Act.changeHerd)
                ? null
                : () =>
                      _askName(context, title: 'Name of the farm', now: farm.farmName, save: book.renameFarm),
          ),
          _Row(
            farm.isSample ? 'Go to my own farm' : 'Go to the sample farm',
            below: farm.isSample ? 'The sample farm stays here' : 'Your own farm stays here',
            onTap: () => _changeFarm(scope),
          ),
          _Row('Join a farm', below: 'With the code someone gave you', onTap: () => openJoinFarm(context)),
          const PartHeading('StockMan'),
          _Row(
            'Where are my records?',
            below: shared ? 'On this phone and online' : 'Only on this phone',
            onTap: () => _whereRecordsAre(context, shared: shared),
          ),
          _Row('Sign out', arrow: false, onTap: () => _askSignOut(context)),
        ],
      ),
    );
  }
}

/// The person on top: the first letter, the name and the email address. A tap changes the name.
class _Me extends StatelessWidget {
  const _Me({required this.name, required this.email, required this.onTap});

  final String name, email;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.all(Look.side),
      child: Row(
        children: [
          ExcludeSemantics(child: PersonSign(name, size: 60)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: Look.heading.copyWith(fontSize: 22, height: 1.2)),
                Text(email, style: Look.small),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            'Change',
            style: Look.strong.copyWith(color: Look.main, decoration: TextDecoration.underline),
          ),
        ],
      ),
    ),
  );
}

/// One line of the profile: what it is, with a small line [below] or a short [value] at the end.
class _Row extends StatelessWidget {
  const _Row(this.title, {this.below, this.value, this.arrow = true, this.onTap});

  final String title;
  final String? below, value;
  final bool arrow;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Container(
      constraints: const BoxConstraints(minHeight: 60),
      padding: const EdgeInsets.fromLTRB(Look.side, 6, 8, 6),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Look.line)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Look.heading.copyWith(fontSize: 18)),
                if (below != null) Text(below!, style: Look.small),
              ],
            ),
          ),
          if (value != null)
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 130),
              child: Text(
                value!,
                textAlign: TextAlign.right,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Look.plain.copyWith(color: Look.quiet),
              ),
            ),
          const SizedBox(width: 8),
          SizedBox(
            width: 24,
            child: onTap != null && arrow ? const Icon(Icons.chevron_right, color: Look.quiet) : null,
          ),
        ],
      ),
    ),
  );
}

Future<void> _askName(
  BuildContext context, {
  required String title,
  required String now,
  required Future<void> Function(String name) save,
}) => showSheet(
  context,
  title: title,
  builder: (_) => _NameSheet(label: title, now: now, save: save),
);

class _NameSheet extends StatefulWidget {
  const _NameSheet({required this.label, required this.now, required this.save});

  final String label, now;
  final Future<void> Function(String name) save;

  @override
  State<_NameSheet> createState() => _NameSheetState();
}

class _NameSheetState extends State<_NameSheet> {
  late final _typed = TextEditingController(text: widget.now);
  bool _busy = false;
  String? _problem;

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    try {
      // The same name again is not worth a line in the diary.
      if (_typed.text.trim() != widget.now) await widget.save(_typed.text);
      if (mounted) Navigator.of(context).pop();
    } catch (problem) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _problem = problemWords(problem);
      });
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _typed,
    builder: (context, _) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          label: widget.label,
          child: TextField(
            controller: _typed,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            inputFormatters: [LengthLimitingTextInputFormatter(30)],
            style: Look.plain.copyWith(fontSize: 18),
          ),
        ),
        if (_problem != null) ...[
          const SizedBox(height: 10),
          Text(_problem!, style: Look.strong.copyWith(color: Look.warning)),
        ],
        const SizedBox(height: 10),
        FilledButton(
          onPressed: _busy || _typed.text.trim().isEmpty ? null : _save,
          child: const Text('Save'),
        ),
        const SizedBox(height: 4),
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
      ],
    ),
  );
}

Future<void> _whereRecordsAre(BuildContext context, {required bool shared}) => showSheet(
  context,
  title: 'Where are my records?',
  builder: (context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        shared
            ? 'On this phone first, so everything works without signal.'
            : 'On this phone only. They work without signal.',
      ),
      const SizedBox(height: 8),
      Text(
        shared
            ? 'With signal they go online by themselves, and the others on the farm see them.'
            : 'Another phone starts empty, and removing StockMan from this phone deletes them.',
      ),
      const SizedBox(height: 8),
      TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Close')),
    ],
  ),
);

Future<void> _askSignOut(BuildContext context) async {
  final app = AppScope.of(context);
  final sure = await showSheet<bool>(
    context,
    title: 'Sign out?',
    builder: (context) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Your records stay on this phone. You need signal to sign in again.'),
        const SizedBox(height: 12),
        FilledButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Sign out')),
        const SizedBox(height: 4),
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
      ],
    ),
  );
  if (sure != true) return;
  await app.phone.account.signOut();
  app.leaveFarm();
}
