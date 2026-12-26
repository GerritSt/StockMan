import 'package:flutter/material.dart';

import '../../farm/people.dart';
import '../../farm/photos.dart';
import '../../sharing/farm_service.dart';
import '../../sharing/farm_sharing.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../look/choices.dart';
import '../look/header.dart';
import '../look/land_photo.dart';
import '../look/look.dart';
import '../look/popup.dart';
import '../look/word_button.dart';
import '../people/feedback.dart';
import '../people/my_account.dart';
import '../people/records/records_page.dart';
import '../start/pick_language.dart';
import 'another_farm.dart';
import 'farm_settings.dart';
import 'settings_block.dart';

/// The gear in the header of a page.
class SettingsButton extends StatelessWidget {
  const SettingsButton({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tr('Settings'),
    icon: const Icon(Icons.settings_outlined),
    onPressed: () => openSettings(context),
  );
}

/// You, the farm and the app, all on one screen. Each block says how it stands now.
Future<void> openSettings(BuildContext context) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const _SettingsPage()));

class _SettingsPage extends StatelessWidget {
  const _SettingsPage();

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context), farm = scope.farm;
    return Scaffold(
      appBar: FarmHeader(tr('Settings')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 20),
        children: [
          const MyAccount(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Look.boxSide),
            child: Column(
              children: [
                ClipRRect(
                  borderRadius: settingsCorners,
                  child: LandPhoto(
                    title: farm.farmName,
                    line: scope.can(Act.changeHerd)
                        ? tr('Photo, people and medicine')
                        : tr('People and medicine'),
                    height: 132,
                    photo: farm.farmPhoto?.bytes,
                    opens: true,
                    onTap: () => openFarmSettings(context),
                  ),
                ),
                const SizedBox(height: 10),
                StreamBuilder(
                  stream: scope.sharing.changes,
                  builder: (context, _) => BoxGrid(
                    inRow: 2,
                    gap: 10,
                    children: [
                      SettingsBlock(
                        Icons.language,
                        tr('Language'),
                        line: language.title,
                        onTap: () => _pickLanguage(context),
                      ),
                      SettingsBlock(
                        Icons.book_outlined,
                        tr('My records'),
                        line: _whereInShort(scope.sharing.state),
                        attention: _notSent(scope.sharing.state),
                        onTap: () => _openMyRecords(context, scope),
                      ),
                      SettingsBlock(
                        Icons.fence,
                        tr('Another farm'),
                        line: farm.isSample
                            ? tr('Your own, or join one')
                            : tr('The sample farm, or join one'),
                        onTap: () => openAnotherFarm(context),
                      ),
                      SettingsBlock(
                        Icons.chat_bubble_outline,
                        tr('Talk to us'),
                        line: tr('Something wrong or missing?'),
                        onTap: () => openFeedback(context),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: WordButton(
              'StockMan $_version',
              label: tr('About StockMan'),
              colour: Look.quiet,
              onPressed: () => _openAbout(context),
            ),
          ),
        ],
      ),
    );
  }
}

String get _version => appVersion.split('+').first;

Future<void> _pickLanguage(BuildContext context) => showSheet(
  context,
  title: tr('Language (Taal)'),
  builder: (context) => _Lines([
    const PickLanguage(),
    Text(tr('Only this phone changes. The others on the farm keep their own.'), style: Look.small),
  ]),
);

/// The farm itself goes on without signing in, so nothing else tells them.
bool _notSent(SharingState sharing) => sharing.shared && sharing.problem == ServiceProblem.notSignedIn;

String _whereInShort(SharingState sharing) => !sharing.shared
    ? tr('Only on this phone')
    : _notSent(sharing)
    ? tr('Not sent any more. Sign out and in again.')
    : tr('On this phone and online');

Future<void> _openMyRecords(BuildContext page, FarmScope scope) {
  final sharing = scope.sharing.state;
  return showSheet(
    page,
    title: tr('My records'),
    builder: (context) => _Lines([
      if (_notSent(sharing))
        Text(_whereInShort(sharing), style: Look.strong.copyWith(color: Look.warning))
      else ...[
        Text(
          sharing.shared
              ? tr('On this phone first, so everything works without signal.')
              : tr('On this phone only. They work without signal.'),
        ),
        Text(
          sharing.shared
              ? tr('With signal they go online by themselves, and the others on the farm see them.')
              : tr('Another phone starts empty, and removing StockMan from this phone deletes them.'),
        ),
      ],
      if (scope.can(Act.takeRecordsOut))
        FilledButton(
          onPressed: () => closeThen(context, () => openRecordsOut(page)),
          child: Text(tr('Get my records in Excel')),
        ),
    ]),
  );
}

Future<void> _openAbout(BuildContext context) => showSheet(
  context,
  title: tr('About StockMan'),
  builder: (context) => _Lines([
    Text(tr('Version {version}', {'version': _version})),
    Text('${tr('StockMan’s own farm photo')}: U.S. Department of Agriculture, CC BY 2.0'),
  ]),
);

/// What stands in a sheet, with Close below it.
class _Lines extends StatelessWidget {
  const _Lines(this.lines);

  final List<Widget> lines;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final line in lines) Padding(padding: const EdgeInsets.only(bottom: 10), child: line),
      TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(tr('Close'))),
    ],
  );
}
