import 'package:flutter/widgets.dart';

import '../look/plain_page.dart';

/// Creating an account and signing in. The start page shows it when nobody is signed in.
class AccountPages extends StatelessWidget {
  const AccountPages({super.key});

  @override
  Widget build(BuildContext context) => const PlainPage('Account');
}
