import 'dart:async';

import 'package:flutter/material.dart';

import '../../account/account.dart';
import '../../storage/farm_files.dart';
import '../farm_scope.dart';
import '../look/look.dart';
import 'account_pages.dart';
import 'first_minutes.dart';

/// Decides what the app opens with: signing in, the first minutes, or the farm that was open last.
///
/// It asks only the phone, never the internet.
class StartPage extends StatefulWidget {
  const StartPage({super.key});

  @override
  State<StartPage> createState() => _StartPageState();
}

enum _Shows { photo, account, firstMinutes, problem }

class _StartPageState extends State<StartPage> {
  StreamSubscription<User?>? _listening;
  _Shows _shows = _Shows.photo;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_listening != null) return;
    _listening = AppScope.of(context).phone.account.changes.listen((_) => _look());
    _look();
  }

  @override
  void dispose() {
    _listening?.cancel();
    super.dispose();
  }

  Future<void> _look() async {
    final app = AppScope.of(context), user = app.phone.account.user;
    if (user == null) return _show(_Shows.account);
    final List<FarmOnPhone> farms;
    try {
      farms = await app.phone.files.of(user.id);
      // Someone else can have signed in meanwhile. Then that person's farms count.
      if (!mounted || app.phone.account.user?.id != user.id) return;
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
    _Shows.firstMinutes => const FirstMinutes(),
    _Shows.problem => _CantOpen(onAgain: _look),
  };
}

/// The records on the phone can't be read. Nothing is changed or thrown away.
class _CantOpen extends StatelessWidget {
  const _CantOpen({required this.onAgain});

  final VoidCallback onAgain;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(Look.side),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Your farm did not open', style: Look.sheetTitle),
            const SizedBox(height: 8),
            const Text('Nothing was changed or removed. Your records are still on this phone.'),
            const SizedBox(height: 20),
            FilledButton(onPressed: onAgain, child: const Text('Try again')),
          ],
        ),
      ),
    ),
  );
}
