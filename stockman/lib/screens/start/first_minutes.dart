import 'package:flutter/material.dart';

import '../../farm/farm_book.dart';
import '../../farm/people.dart';
import '../../farm/sample_farm.dart';
import '../../storage/farm_files.dart';
import '../farm_scope.dart';
import '../look/header.dart';
import '../look/look.dart';
import '../people/join_farm.dart';
import '../words/problem_words.dart';
import 'account_pages.dart';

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
      appBar: FarmHeader('Welcome, $name'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(Look.side, 18, Look.side, 16),
        children: [
          Text('How do you want to start?', style: Look.heading.copyWith(fontSize: 19)),
          const SizedBox(height: 14),
          _Way(
            'Try a sample farm',
            _busy ? 'One moment' : '100 made-up cattle to play with. Nothing you do there counts.',
            photo: true,
            onTap: _trySample,
          ),
          if (_problem != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(_problem!, style: Look.strong.copyWith(color: Look.warning)),
            ),
          _Way(
            'Start with my own cattle',
            'Type the tags. They stay on this phone only, for now.',
            onTap: () => openNewFarm(context, personName: name),
          ),
          _Way('Join a farm', 'With the code someone gave you', onTap: () => openJoinFarm(context)),
          Text('You can change between farms in your profile.', style: Look.small),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(onPressed: account.signOut, child: const Text('Sign out')),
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
      title: 'Start a farm',
      button: 'Start',
      missing: _name.text.trim().isEmpty ? 'Name your farm' : null,
      onDone: () => _startFarm(AppScope.of(context), name: _name.text, personName: widget.personName),
      fields: [
        TypeField('Name of your farm', typed: _name, longest: 30, capitals: TextCapitalization.words),
      ],
    ),
  );
}

/// Opens this person's sample farm, and makes it the first time.
Future<void> openSampleFarm(AppScope app, {required String personName}) async {
  final farm = await farmOnPhone(app.phone, sample: true);
  if (farm != null) return goToFarm(app, farm);
  await _startFarm(app, name: 'Sample Farm', personName: personName, sample: true);
}

/// The farm that this person opened last on this phone, either a [sample] farm or one of their own.
Future<FarmOnPhone?> farmOnPhone(Phone phone, {required bool sample}) async {
  final farms = await phone.files.of(phone.account.user!.id);
  for (final farm in farms.reversed) {
    final book = await _read(phone, farm);
    book.close();
    if (book.farm.isSample == sample) return farm;
  }
  return null;
}

/// Opens a farm, and remembers it as the one to open next time.
Future<void> goToFarm(AppScope app, FarmOnPhone farm) async {
  await app.phone.files.remember(app.phone.account.user!.id, farm);
  await app.openFarm(farm);
}

/// Makes a farm with this person as its farmer. It comes on the list of farms only when all of it is saved.
Future<void> _startFarm(
  AppScope app, {
  required String name,
  required String personName,
  bool sample = false,
}) async {
  final phone = app.phone;
  final farm = FarmOnPhone(farm: phone.newId(), person: phone.newId(), device: phone.newId());
  final book = await _read(phone, farm);
  await book.startFarm(name: name, personName: personName, sample: sample);
  if (sample) await book.addSampleHerd();
  book.close();
  await goToFarm(app, farm);
}

Future<FarmBook> _read(Phone phone, FarmOnPhone farm) async =>
    FarmBook.open(await phone.files.open(farm), me: farm.me, clock: phone.clock, newId: phone.newId);
