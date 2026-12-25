import 'package:flutter/material.dart';

import '../../farm/people.dart';
import '../../farm/photos.dart';
import '../../sharing/farm_service.dart';
import '../../sharing/farm_sharing.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../look/header.dart';
import '../look/look.dart';
import '../look/popup.dart';
import '../photos/farm_photo.dart';
import '../start/first_minutes.dart';
import '../start/pick_language.dart';
import '../start/start_farm.dart';
import '../words/photo_words.dart';
import '../words/problem_words.dart';
import '../words/profile_words.dart';
import 'ask_name.dart';
import 'feedback.dart';
import 'join_farm.dart';
import 'medicine_page.dart';
import 'my_account.dart';
import 'people_page.dart';
import 'records/records_page.dart';

/// The person in the header of a page, which opens their profile.
class ProfileButton extends StatelessWidget {
  const ProfileButton({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context), me = scope.book.me.person;
    return IconButton(
      tooltip: tr('Your profile'),
      icon: PersonSign(scope.farm.personName(me), photo: scope.farm.facePhoto(me)?.bytes),
      onPressed: () => openProfile(context),
    );
  }
}

/// Your account, your farm and the app.
Future<void> openProfile(BuildContext context) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const _ProfilePage()));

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
    final shared = scope.sharing.state.shared;
    return Scaffold(
      appBar: FarmHeader(tr('Profile')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 20),
        children: [
          const MyAccount(),
          PartHeading(tr('Farm')),
          _Row(tr('People'), value: '${farm.people.length}', onTap: () => openPeople(context)),
          _Row(tr('What I do'), value: profileWords(book.profile)),
          _Row(
            tr('Name of the farm'),
            value: farm.farmName,
            onTap: !scope.can(Act.changeHerd)
                ? null
                : () => askName(
                    context,
                    title: tr('Name of the farm'),
                    now: farm.farmName,
                    save: book.renameFarm,
                  ),
          ),
          _Row(
            photoOfFarmWords,
            below: farm.farmPhoto == null ? tr('Add your own') : tr('Your own photo'),
            onTap: scope.can(Act.changeHerd) ? () => openFarmPhoto(context) : null,
          ),
          _Row(
            tr('Medicine'),
            below: switch (medicineOf(farm).values.fold(0, (sum, products) => sum + products.length)) {
              0 => tr('None yet'),
              1 => tr('1 product you used before'),
              final products => tr('{products} products you used before', {'products': products}),
            },
            onTap: () => openMedicine(context),
          ),
          _Row(
            farm.isSample ? tr('Go to my own farm') : tr('Go to the sample farm'),
            below: farm.isSample ? tr('The sample farm stays here') : tr('Your own farm stays here'),
            onTap: () => _changeFarm(scope),
          ),
          _Row(
            tr('Join a farm'),
            below: tr('With the code someone gave you'),
            onTap: () => openJoinFarm(context),
          ),
          const PartHeading('StockMan'),
          _Row(tr('Language (Taal)'), value: language.title, onTap: () => _pickLanguage(context)),
          _Row(
            tr('Send feedback'),
            below: tr('Tell us what is wrong or missing'),
            onTap: () => openFeedback(context),
          ),
          StreamBuilder(
            stream: scope.sharing.changes,
            builder: (context, _) => _Row(
              tr('Where are my records?'),
              below: _whereInShort(scope.sharing.state),
              onTap: () => _whereRecordsAre(context, shared: shared),
            ),
          ),
          if (scope.can(Act.takeRecordsOut))
            _Row(
              tr('Take my records out'),
              below: tr('All of them in one Excel file'),
              onTap: () => openRecordsOut(context),
            ),
        ],
      ),
    );
  }
}

/// One line of the profile: what it is, with a small line [below] or a short [value] at the end.
class _Row extends StatelessWidget {
  const _Row(this.title, {this.below, this.value, this.onTap});

  final String title;
  final String? below, value;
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
            child: onTap != null ? const Icon(Icons.chevron_right, color: Look.quiet) : null,
          ),
        ],
      ),
    ),
  );
}

Future<void> _pickLanguage(BuildContext context) => showSheet(
  context,
  title: tr('Language (Taal)'),
  builder: (context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const PickLanguage(),
      const SizedBox(height: 10),
      Text(tr('Only this phone changes. The others on the farm keep their own.'), style: Look.small),
      const SizedBox(height: 8),
      TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(tr('Close'))),
    ],
  ),
);

String _whereInShort(SharingState sharing) {
  if (!sharing.shared) return tr('Only on this phone');
  // The farm itself goes on without signing in, so nothing else tells them.
  if (sharing.problem == ServiceProblem.notSignedIn) return tr('Not sent any more. Sign out and in again.');
  return tr('On this phone and online');
}

Future<void> _whereRecordsAre(BuildContext context, {required bool shared}) => showSheet(
  context,
  title: tr('Where are my records?'),
  builder: (context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        shared
            ? tr('On this phone first, so everything works without signal.')
            : tr('On this phone only. They work without signal.'),
      ),
      const SizedBox(height: 8),
      Text(
        shared
            ? tr('With signal they go online by themselves, and the others on the farm see them.')
            : tr('Another phone starts empty, and removing StockMan from this phone deletes them.'),
      ),
      const SizedBox(height: 8),
      TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(tr('Close'))),
    ],
  ),
);
