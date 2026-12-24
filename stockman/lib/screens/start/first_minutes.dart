import 'package:flutter/widgets.dart';

import '../look/plain_page.dart';

/// Try the sample farm, start a farm, or join one. The start page shows it when this account has no farm
/// on this phone.
class FirstMinutes extends StatelessWidget {
  const FirstMinutes({super.key});

  @override
  Widget build(BuildContext context) => const PlainPage('First minutes');
}
