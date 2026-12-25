import 'package:flutter/material.dart';

import '../../words/words.dart';
import '../farm_scope.dart';
import '../work/count_waiting.dart';
import 'ear_tag.dart';
import 'look.dart';

/// The buttons at the bottom that open the Farm, Work and Herd pages. A worker has no Farm page.
///
/// A page that lies on top of one of these shows them too, such as the page of a group. A tap then
/// closes what lies on top. [at] is the button that stands out, when it is not the page underneath.
class PageBar extends StatelessWidget {
  const PageBar({super.key, this.at});

  final MainPage? at;

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context), current = at ?? scope.page;
    return Material(
      color: Look.background,
      shape: const Border(top: BorderSide(color: Look.line)),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            for (final page in scope.pages)
              Expanded(
                child: CountWaiting(
                  builder: (waiting) => _PageButton(
                    page,
                    selected: page == current,
                    number: page == MainPage.work ? waiting : 0,
                    onTap: () {
                      // A message about the page before would lie over the button of the next one.
                      ScaffoldMessenger.of(context).clearSnackBars();
                      Navigator.of(context).popUntil((route) => route.isFirst);
                      scope.showPage(page);
                    },
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The sign and name of a page, with a [number] when something waits there.
class _PageButton extends StatelessWidget {
  const _PageButton(this.page, {required this.selected, required this.number, required this.onTap});

  final MainPage page;
  final bool selected;
  final int number;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colour = selected ? Look.text : Look.quiet;
    final (name, sign) = switch (page) {
      MainPage.farm => (tr('Farm'), Icon(Icons.home_outlined, size: 25, color: colour)),
      MainPage.work => (tr('Work'), Icon(Icons.assignment_turned_in_outlined, size: 25, color: colour)),
      MainPage.herd => (tr('Herd'), _HerdSign(colour)),
    };
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 62),
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: selected ? Look.main : Colors.transparent, width: 3)),
          ),
          // As high as the button, not as high as the screen.
          child: Center(
            heightFactor: 1,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Badge.count(
                  count: number,
                  isLabelVisible: number > 0,
                  backgroundColor: Look.warning,
                  textColor: Colors.white,
                  child: sign,
                ),
                Text(
                  name,
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500, color: colour),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// An ear tag as the sign of the herd.
class _HerdSign extends StatelessWidget {
  const _HerdSign(this.colour);

  final Color colour;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 25,
    child: Center(child: TagOutline(colour: colour, width: 22, line: 5.5)),
  );
}
