import 'package:flutter/material.dart';

import '../../../words/words.dart';
import '../../look/header.dart';
import '../../look/leave_page.dart';
import '../../look/look.dart';
import '../../look/save_button.dart';

/// A page with a form, and one button below it that never scrolls away.
class FormPage extends StatelessWidget {
  const FormPage(
    this.title, {
    super.key,
    required this.what,
    required this.unsaved,
    required this.lines,
    required this.missing,
    required this.button,
    required this.onSave,
  });

  final String title;

  /// Such as "The birth", for the question when someone leaves while it is [unsaved].
  final String what;
  final bool unsaved;
  final List<Widget> lines;

  /// What still has to be filled in or put right. Null when it can be saved.
  final String? missing;

  /// The words on the button when nothing is missing.
  final String Function() button;
  final Future<void> Function() onSave;

  @override
  Widget build(BuildContext context) => LeavePage(
    what: what,
    unsaved: unsaved,
    child: Scaffold(
      appBar: FarmHeader(title),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.only(bottom: 16),
                children: lines,
              ),
            ),
            const DoubleLine(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Look.boxSide, vertical: 8),
              child: SaveButton(missing ?? button(), onSave: missing == null ? onSave : null),
            ),
          ],
        ),
      ),
    ),
  );
}

/// What the button says to someone who may not do this.
String get notOnThisFarm => tr('You can\'t do this on this farm');
