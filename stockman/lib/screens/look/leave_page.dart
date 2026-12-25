import 'package:flutter/material.dart';

import '../../words/words.dart';
import 'look.dart';
import 'popup.dart';

/// Around a page with a form. Going back asks first when something was filled in and not saved.
class LeavePage extends StatelessWidget {
  const LeavePage({super.key, required this.what, required this.unsaved, required this.child});

  /// Such as "The birth".
  final String what;
  final bool unsaved;
  final Widget child;

  Future<void> _ask(BuildContext context) async {
    final leave = await showSheet<bool>(
      context,
      title: tr('{what} is not saved', {'what': what}),
      builder: (sheet) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 4,
        children: [
          const SizedBox(height: 4),
          FilledButton(onPressed: () => Navigator.of(sheet).pop(false), child: Text(tr('Keep recording'))),
          TextButton(
            onPressed: () => Navigator.of(sheet).pop(true),
            style: TextButton.styleFrom(foregroundColor: Look.warning),
            child: Text(tr('Close without saving')),
          ),
        ],
      ),
    );
    if (leave == true && context.mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !unsaved,
    onPopInvokedWithResult: (popped, _) => popped ? null : _ask(context),
    child: child,
  );
}
