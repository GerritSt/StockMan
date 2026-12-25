import 'package:flutter/material.dart';

import '../../words/words.dart';
import '../farm_scope.dart';
import '../look/header.dart';
import '../look/look.dart';
import '../look/word_button.dart';
import '../people/join_farm.dart';
import '../words/problem_words.dart';
import 'form_page.dart';
import 'start_farm.dart';

/// Try the sample farm, start a farm, or join one. The start page shows it when this account has no farm
/// on this phone.
class FirstMinutes extends StatefulWidget {
  const FirstMinutes({super.key});

  @override
  State<FirstMinutes> createState() => _FirstMinutesState();
}

class _FirstMinutesState extends State<FirstMinutes> {
  bool _busy = false;
  String? _problem;

  Future<void> _trySample() async {
    if (_busy) return;
    final app = AppScope.of(context);
    setState(() => _busy = true);
    try {
      await openSampleFarm(app, personName: app.phone.account.user!.name);
    } catch (problem) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _problem = problemWords(problem);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final account = AppScope.of(context).phone.account, name = account.user?.name ?? '';
    return Scaffold(
      appBar: FarmHeader(tr('Welcome, {name}', {'name': name})),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(Look.side, 18, Look.side, 16),
        children: [
          Text(tr('How do you want to start?'), style: Look.heading.copyWith(fontSize: 19)),
          const SizedBox(height: 14),
          _Way(
            tr('Try a sample farm'),
            _busy ? tr('One moment') : tr('100 made-up cattle to play with. Nothing you do there counts.'),
            photo: true,
            onTap: _trySample,
          ),
          if (_problem != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(_problem!, style: Look.strong.copyWith(color: Look.warning)),
            ),
          _Way(
            tr('Start with my own cattle'),
            tr('Type the tags. They stay on this phone only, for now.'),
            onTap: () => openNewFarm(context, personName: name),
          ),
          _Way(tr('Join a farm'), tr('With the code someone gave you'), onTap: () => openJoinFarm(context)),
          Text(tr('You can change between farms in your profile.'), style: Look.small),
          Align(
            alignment: Alignment.centerRight,
            child: WordButton(tr('Sign out'), onPressed: account.signOut),
          ),
        ],
      ),
    );
  }
}

/// One way to start: a box with a title, a line below it, and sometimes the photo above it.
class _Way extends StatelessWidget {
  const _Way(this.title, this.words, {this.photo = false, required this.onTap});

  final String title, words;
  final bool photo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Material(
      color: Look.background,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Look.edge),
      ),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (photo)
              Ink.image(
                image: const AssetImage('assets/images/sample_farm.jpg'),
                height: 120,
                fit: BoxFit.cover,
                alignment: const Alignment(0, 0.2),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 13, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Look.heading.copyWith(fontSize: 20)),
                  const SizedBox(height: 2),
                  Text(words, style: Look.small.copyWith(fontSize: 15.5)),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Asks for the name of a new farm, makes it and opens it.
Future<void> openNewFarm(BuildContext context, {required String personName}) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => _NewFarm(personName: personName)));

class _NewFarm extends StatefulWidget {
  const _NewFarm({required this.personName});

  final String personName;

  @override
  State<_NewFarm> createState() => _NewFarmState();
}

class _NewFarmState extends State<_NewFarm> {
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _name,
    builder: (context, _) => FormPage(
      title: tr('Start a farm'),
      button: tr('Start'),
      missing: _name.text.trim().isEmpty ? tr('Name your farm') : null,
      onDone: () => startFarm(AppScope.of(context), name: _name.text, personName: widget.personName),
      fields: [
        TypeField(tr('Name of your farm'), typed: _name, longest: 30, capitals: TextCapitalization.words),
      ],
    ),
  );
}
