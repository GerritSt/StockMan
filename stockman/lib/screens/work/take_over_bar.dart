import 'package:flutter/widgets.dart';

/// On a session that someone else records in: who that is, and asking to take over. Empty otherwise.
class TakeOverBar extends StatelessWidget {
  const TakeOverBar(this.sessionId, {super.key});

  final String sessionId;

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
