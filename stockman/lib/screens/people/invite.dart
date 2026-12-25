import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../farm/farm_book.dart';
import '../../farm/people.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../look/look.dart';
import '../look/popup.dart';
import '../look/save_button.dart';
import '../words/profile_words.dart';
import 'pick_profile.dart';

/// Invites someone, or shows the code that nobody used yet. There is one open code at a time.
Future<void> openInvite(BuildContext context) async {
  final book = FarmScope.of(context).book;
  if (openCode(book) == null) {
    await showSheet(context, title: tr('What will this person do?'), builder: (_) => const _NewCode());
  }
  final code = openCode(book);
  if (code == null || !context.mounted) return;
  await showSheet(
    context,
    title: tr('Code for {profile}', {'profile': aProfile(code.profile)}),
    builder: (_) => _ShowCode(code),
  );
}

/// The code that was made on this phone for this farm and still works, or null.
///
/// The service doesn't say which codes are open. So the phone remembers it until the app is closed, and
/// takes it as used when someone joins with that profile.
OpenCode? openCode(FarmBook book) {
  final code = _codes[book.me.farm];
  if (code == null || !book.clock().isBefore(code.until)) return null;
  return _joined(book, code.profile) > code.joinedBefore ? null : code;
}

/// How many times someone came in with a code for this profile. Also those who left again.
int _joined(FarmBook book, Profile profile) => book.farm.records
    .where((one) => one.kind == 'person-joined' && one.changes.any((change) => change.to == profile.name))
    .length;

/// By farm.
final _codes = <String, OpenCode>{};

class OpenCode {
  OpenCode(this.digits, this.profile, {required this.until, required this.joinedBefore});

  final String digits;
  final Profile profile;
  final DateTime until;

  /// How many had joined with this profile when the code was made.
  final int joinedBefore;

  /// Easier to read out loud: 4829 1357.
  String get inWords => '${digits.substring(0, 4)} ${digits.substring(4)}';
}

class _NewCode extends StatefulWidget {
  const _NewCode();

  @override
  State<_NewCode> createState() => _NewCodeState();
}

class _NewCodeState extends State<_NewCode> {
  Profile? _picked;

  Future<void> _make(FarmScope scope, Profile profile) async {
    final book = scope.book;
    // What happened before comes first on the farm too. Otherwise someone who was taken off and is invited
    // again could come in before the farm heard that they were gone.
    while (scope.sharing.state.waiting > 0) {
      await scope.sharing.contact();
    }
    final before = _joined(book, profile);
    _codes[book.me.farm] = OpenCode(
      await scope.sharing.invite(profile),
      profile,
      until: book.clock().add(const Duration(days: 1)),
      joinedBefore: before,
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context), picked = _picked;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PickProfile(picked: picked, onPicked: (profile) => setState(() => _picked = profile)),
        SaveButton(
          picked == null ? tr('Choose one') : tr('Make a code'),
          whileBusy: tr('One moment'),
          onSave: picked == null ? null : () => _make(scope, picked),
        ),
        const SizedBox(height: 4),
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(tr('Cancel'))),
      ],
    );
  }
}

class _ShowCode extends StatefulWidget {
  const _ShowCode(this.code);

  final OpenCode code;

  @override
  State<_ShowCode> createState() => _ShowCodeState();
}

class _ShowCodeState extends State<_ShowCode> {
  bool _copied = false;

  String _message(String farm) => tr(
    'Join {farm} in StockMan. Create an account, choose Join a farm and type {inWords}. The code works once, until tomorrow.',
    {'farm': farm, 'inWords': widget.code.inWords},
  );

  Future<void> _copy(String farm) async {
    await Clipboard.setData(ClipboardData(text: _message(farm)));
    if (mounted) setState(() => _copied = true);
  }

  Future<void> _takeBack(FarmScope scope) async {
    final farm = scope.book.me.farm;
    await scope.sharing.service.cancelInvite(farm, widget.code.digits);
    _codes.remove(farm);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context), phone = AppScope.of(context).phone;
    final close = TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(tr('Close')));
    if (openCode(scope.book) != widget.code) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [Text(tr('This code was used.')), const SizedBox(height: 8), close],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: Look.tint, borderRadius: BorderRadius.circular(14)),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              widget.code.inWords,
              style: Look.heading.copyWith(fontSize: 44, letterSpacing: 3.5, color: Look.main),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text.rich(
          TextSpan(
            text: tr('The other person installs StockMan, creates an account and chooses '),
            children: [
              TextSpan(
                text: tr('Join a farm'),
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(text: tr('. The code works once, until tomorrow.')),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SaveButton(
          tr('Send the code'),
          whileBusy: tr('One moment'),
          onSave: () => phone.sendText(_message(scope.farm.farmName)),
        ),
        const SizedBox(height: 4),
        TextButton(
          onPressed: () => _copy(scope.farm.farmName),
          child: Text(_copied ? tr('Copied. Paste it in a message') : tr('Copy the code')),
        ),
        const SizedBox(height: 4),
        SaveButton(
          tr('Take the code back'),
          warns: true,
          whileBusy: tr('One moment'),
          onSave: () => _takeBack(scope),
        ),
        close,
      ],
    );
  }
}
