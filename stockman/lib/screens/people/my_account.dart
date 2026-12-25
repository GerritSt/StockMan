import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../account/account.dart';
import '../../farm/people.dart';
import '../../words/words.dart';
import '../../farm/photos.dart';
import '../farm_scope.dart';
import '../look/fix_line.dart';
import '../look/header.dart';
import '../look/look.dart';
import '../look/popup.dart';
import '../look/word_button.dart';
import '../photos/ask_photo.dart';
import '../photos/one_photo.dart';
import '../words/photo_words.dart';
import 'edit_account.dart';
import 'feedback.dart';

/// The person on top of the profile. A tap folds their account open below it, and each line of it opens where
/// it stands, as on the card of an animal.
class MyAccount extends StatefulWidget {
  const MyAccount({super.key});

  @override
  State<MyAccount> createState() => _MyAccountState();
}

enum _Line { name, password }

class _MyAccountState extends State<MyAccount> {
  bool _folded = true;
  _Line? _open;

  void _done(String said) {
    if (!mounted) return;
    setState(() => _open = null);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(said)));
  }

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context), account = AppScope.of(context).phone.account;
    final name = scope.farm.personName(scope.book.me.person), user = account.user;
    final ways = user?.signsInWith ?? const {}, me = scope.book.me.person;
    final photo = scope.farm.facePhoto(me);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Me(
          name: name,
          photo: photo?.bytes,
          email: user?.email ?? '',
          folded: _folded,
          onTap: () => setState(() {
            _folded = !_folded;
            _open = null;
          }),
        ),
        if (!_folded) ...[
          FixLine(
            side: Look.side,
            child: Row(
              children: [
                SizedBox(
                  width: 104,
                  child: Text(tr('Photo'), style: Look.plain.copyWith(color: Look.quiet)),
                ),
                Expanded(child: Text(photo == null ? tr('Not yet') : tr('On this farm'), style: Look.strong)),
                WordButton(
                  photo == null ? tr('Add') : tr('Change'),
                  label: photo == null ? tr('Add photo') : tr('Change photo'),
                  onPressed: () => openFacePhoto(context, me, title: photoOfMeWords, size: PhotoSize.person),
                ),
              ],
            ),
          ),
          _line(
            tr('Name'),
            name,
            line: _Line.name,
            edit: () => EditMyName(
              now: name,
              onSave: (to) async {
                await scope.book.renameMe(to);
                _done(tr('Your name is {to}', {'to': to}));
              },
            ),
          ),
          _line(tr('Email'), user?.email ?? ''),
          _line(
            tr('Sign in with'),
            [
              if (ways.contains(SignInWay.password)) tr('Email and password'),
              if (ways.contains(SignInWay.google)) 'Google',
            ].join(tr(', or ')),
          ),
          if (ways.contains(SignInWay.password))
            _line(
              tr('Password'),
              '•••••••••',
              said: tr('Hidden'),
              line: _Line.password,
              edit: () => EditPassword(
                onSave: (old, fresh) async {
                  await account.changePassword(old: old, fresh: fresh);
                  _done(tr('Your password is changed'));
                },
              ),
            ),
          _line(tr('Version'), appVersion.split('+').first),
          _line(tr('Farm photo'), 'U.S. Department of Agriculture, CC BY 2.0'),
          Container(
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: Look.line)),
            ),
            padding: const EdgeInsets.fromLTRB(Look.side - 8, 4, Look.side - 8, 0),
            alignment: Alignment.centerLeft,
            child: WordButton(tr('Sign out'), onPressed: () => _askSignOut(context)),
          ),
        ],
      ],
    );
  }

  /// Only what has an [edit] can be changed here. [said] is for a screen reader, when it can't read the value.
  Widget _line(String title, String value, {String? said, _Line? line, Widget Function()? edit}) {
    final open = line != null && _open == line, button = open ? tr('Close') : tr('Change');
    void toggle() => setState(() => _open = open ? null : line);
    return FixLine(
      side: Look.side,
      onHold: line == null || open ? null : toggle,
      open: open ? edit!() : null,
      child: Row(
        children: [
          SizedBox(
            width: 104,
            child: Text(title, style: Look.plain.copyWith(color: Look.quiet)),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(value, semanticsLabel: said, style: Look.strong),
            ),
          ),
          if (line != null) WordButton(button, label: '$button ${title.toLowerCase()}', onPressed: toggle),
        ],
      ),
    );
  }
}

/// The first letter, the name and the email address.
class _Me extends StatelessWidget {
  const _Me({
    required this.name,
    required this.photo,
    required this.email,
    required this.folded,
    required this.onTap,
  });

  final String name, email;
  final Uint8List? photo;
  final bool folded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    expanded: !folded,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(Look.side),
        child: Row(
          children: [
            ExcludeSemantics(child: PersonSign(name, photo: photo, size: 60)),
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
              folded ? tr('Your account') : tr('Close'),
              style: Look.strong.copyWith(color: Look.main, decoration: TextDecoration.underline),
            ),
          ],
        ),
      ),
    ),
  );
}

Future<void> _askSignOut(BuildContext context) async {
  final app = AppScope.of(context);
  final sure = await showSheet<bool>(
    context,
    title: tr('Sign out?'),
    builder: (context) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(tr('Your records stay on this phone. You need signal to sign in again.')),
        const SizedBox(height: 12),
        FilledButton(onPressed: () => Navigator.of(context).pop(true), child: Text(tr('Sign out'))),
        const SizedBox(height: 4),
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(tr('Cancel'))),
      ],
    ),
  );
  if (sure != true) return;
  await app.phone.account.signOut();
  app.leaveFarm();
}
