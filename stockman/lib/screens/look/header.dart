import 'package:flutter/material.dart';

import '../together/signal_sign.dart';

/// The simple bar at the top of a page.
class FarmHeader extends StatelessWidget implements PreferredSizeWidget {
  const FarmHeader(this.title, {super.key, this.actions = const []});

  final String title;
  final List<Widget> actions;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) => AppBar(title: Text(title), actions: [const SignalSign(), ...actions]);
}
