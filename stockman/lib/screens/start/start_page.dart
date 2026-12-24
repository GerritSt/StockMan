import 'package:flutter/material.dart';

import '../../farm/farm_book.dart';
import '../../farm/people.dart';
import '../../farm/sample_farm.dart';
import '../../storage/farm_files.dart';
import '../farm_scope.dart';

/// Decides what the app opens with: signing in, the first minutes, or the farm.
class StartPage extends StatefulWidget {
  const StartPage({super.key});

  @override
  State<StartPage> createState() => _StartPageState();
}

class _StartPageState extends State<StartPage> {
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _start(AppScope.of(context));
  }

  /// Until signing in and the first minutes are built, everyone starts with a sample farm.
  Future<void> _start(AppScope app) async {
    final phone = app.phone, user = phone.account.user!;
    final farms = await phone.files.of(user.id);
    if (farms.isNotEmpty) return app.openFarm(farms.last);

    final farm = FarmOnPhone(farm: phone.newId(), person: phone.newId(), device: phone.newId());
    final book = await FarmBook.open(
      await phone.files.open(farm),
      me: farm.me,
      clock: phone.clock,
      newId: phone.newId,
    );
    await book.startFarm(name: 'Sample farm', personName: user.name, sample: true);
    await book.addSampleHerd();
    book.close();
    await phone.files.remember(user.id, farm);
    await app.openFarm(farm);
  }

  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('StockMan')));
}
