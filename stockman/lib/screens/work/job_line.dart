import 'package:flutter/material.dart';

import '../../words/words.dart';
import '../look/look.dart';
import '../look/word_button.dart';

/// One job in the popup of an animal: its name on the left, and what is done or to do beside it.
class JobLine extends StatelessWidget {
  const JobLine(this.name, {super.key, required this.child, this.lit = false, this.action, this.onAction});

  final String name;
  final Widget child;

  /// The line that the number pad types in.
  final bool lit;

  /// What a tap on the name does, such as Skip.
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Container(
    constraints: BoxConstraints(minHeight: lit ? 66 : 56),
    padding: const EdgeInsets.only(right: 10),
    decoration: BoxDecoration(
      color: lit ? Look.picked : null,
      border: const Border(top: BorderSide(color: Look.line)),
    ),
    child: Row(
      children: [
        SizedBox(width: 12 + MediaQuery.textScalerOf(context).scale(76), child: _name()),
        const SizedBox(width: 6),
        Expanded(
          child: Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: child),
        ),
      ],
    ),
  );

  Widget _name() {
    final title = Text(name, style: Look.heading.copyWith(fontSize: 15.5, height: 1.2));
    if (action == null) return Padding(padding: const EdgeInsets.only(left: 12), child: title);
    return Semantics(
      button: true,
      label: '$action ${name.toLowerCase()}',
      excludeSemantics: true,
      child: InkWell(
        onTap: onAction,
        child: Container(
          constraints: const BoxConstraints(minHeight: 54),
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.only(left: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              title,
              Text(
                action!,
                style: Look.small.copyWith(color: Look.main, decoration: TextDecoration.underline),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// What was recorded or skipped, with a sign before it, small lines below it and a way to change it.
class Outcome extends StatelessWidget {
  const Outcome({
    super.key,
    required this.sign,
    required this.title,
    this.lines = const [],
    this.warns = false,
    this.onChange,
  });

  final Widget sign;
  final String title;
  final List<String> lines;
  final bool warns;

  /// Null for someone who only looks, and in a finished session.
  final VoidCallback? onChange;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, space) {
      // On a narrow phone or with large text the button goes below. Beside it words would be cut in two.
      final narrow = space.maxWidth < MediaQuery.textScalerOf(context).scale(200);
      final change = onChange == null
          ? null
          : Transform.translate(
              // Below the result its first letter stands under the words, not the edge of the button.
              offset: Offset(narrow ? -8 : 0, 0),
              child: WordButton(tr('Change'), onPressed: onChange),
            );
      return Row(
        children: [
          sign,
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Look.heading.copyWith(fontSize: 17, color: warns ? Look.warning : null)),
                for (final line in lines) Text(line, style: Look.small.copyWith(fontSize: 14, height: 1.25)),
                if (narrow) ?change,
              ],
            ),
          ),
          if (!narrow) ?change,
        ],
      );
    },
  );
}
