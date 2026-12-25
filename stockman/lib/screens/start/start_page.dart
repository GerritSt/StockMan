import 'dart:async';

import 'package:flutter/material.dart';

import '../../account/account.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../look/look.dart';
import '../words/problem_words.dart';
import 'account_pages.dart';
import 'bring_farm.dart';
import 'first_minutes.dart';

/// Decides what the app opens with: signing in, the first minutes, or the farm that was open last.
///
/// A farm on this phone opens without asking the internet. Only after signing in, or when this account has
/// no farm here, it asks the online service whether there are farms to bring to this phone.
class StartPage extends StatefulWidget {
  const StartPage({super.key});

  @override
  State<StartPage> createState() => _StartPageState();
}

enum _Shows { photo, account, looking, noAnswer, firstMinutes, problem }

class _StartPageState extends State<StartPage> {
  StreamSubscription<User?>? _listening;
  _Shows _shows = _Shows.photo;

  /// Why the online service did not answer.
  Object? _problem;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_listening != null) return;
    _listening = AppScope.of(context).phone.account.changes.listen((_) => _look(signedIn: true));
    _look();
  }

  @override
  void dispose() {
    _listening?.cancel();
    super.dispose();
  }

  Future<void> _look({bool signedIn = false}) async {
    final phone = AppScope.of(context).phone, user = phone.account.user;
    if (user == null) return _show(_Shows.account);
    try {
      final here = await phone.files.of(user.id);
      if (!_still(user)) return;
      if (signedIn || here.isEmpty) {
        _show(_Shows.looking);
        try {
          await bringMissingFarms(phone);
        } catch (problem) {
          if (!_still(user)) return;
          _problem = problem;
          // A farm that is here already opens. It is never held up by one that is not.
          if (here.isEmpty) return _show(_Shows.noAnswer);
        }
        // What came now does not take the place of the farm that was open last.
        if (here.isNotEmpty) await phone.files.remember(user.id, here.last);
      }
      if (_still(user)) await _openLast();
    } catch (_) {
      _show(_Shows.problem);
    }
  }

  /// Someone else can have signed in meanwhile. Then that person's farms count.
  bool _still(User user) => mounted && AppScope.of(context).phone.account.user?.id == user.id;

  Future<void> _openLast() async {
    final app = AppScope.of(context);
    try {
      final farms = await app.phone.files.of(app.phone.account.user!.id);
      if (farms.isEmpty) return _show(_Shows.firstMinutes);
      await app.openFarm(farms.last);
    } catch (_) {
      _show(_Shows.problem);
    }
  }

  void _show(_Shows page) {
    if (mounted) setState(() => _shows = page);
  }

  @override
  Widget build(BuildContext context) => switch (_shows) {
    _Shows.photo => const WelcomePhoto(),
    _Shows.account => const AccountPages(),
    _Shows.looking => WelcomePhoto(
      children: [Text(tr('Looking for your farms'), style: Look.strong.copyWith(color: Colors.white))],
    ),
    _Shows.noAnswer => _Message(
      title: tr('Are you on a farm already?'),
      lines: [tr('StockMan could not look for your farms.'), problemWords(_problem!)],
      onAgain: () => _look(signedIn: true),
      goOn: TextButton(onPressed: _openLast, child: Text(tr('Go on without'))),
    ),
    _Shows.firstMinutes => const FirstMinutes(),
    _Shows.problem => _Message(
      title: tr('Your farm did not open'),
      lines: [tr('Nothing was changed or removed. Your records are still on this phone.')],
      onAgain: _look,
    ),
  };
}

/// Something did not work, and can be tried again. Nothing is changed or thrown away.
class _Message extends StatelessWidget {
  const _Message({required this.title, required this.lines, required this.onAgain, this.goOn});

  final String title;
  final List<String> lines;
  final VoidCallback onAgain;

  /// Another way than trying again.
  final Widget? goOn;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(Look.side),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: Look.sheetTitle),
            for (final line in lines) Padding(padding: const EdgeInsets.only(top: 8), child: Text(line)),
            const SizedBox(height: 20),
            FilledButton(onPressed: onAgain, child: Text(tr('Try again'))),
            ?goOn,
          ],
        ),
      ),
    ),
  );
}
