import 'package:flutter/material.dart';

import '../farm/farm_book.dart';
import '../farm/people.dart';
import '../farm/questions.dart';
import '../sharing/farm_sharing.dart';
import '../storage/farm_files.dart';
import 'farm/farm_page.dart';
import 'farm_scope.dart';
import 'herd/herd_page.dart';
import 'look/ear_tag.dart';
import 'look/look.dart';
import 'start/start_page.dart';
import 'work/work_page.dart';

/// The whole app: the start page, and once a farm is open, its three pages.
class StockMan extends StatefulWidget {
  const StockMan({super.key, required this.phone});

  final Phone phone;

  @override
  State<StockMan> createState() => _StockManState();
}

class _StockManState extends State<StockMan> {
  FarmBook? _book;

  Future<void> _open(FarmOnPhone farm) async {
    final phone = widget.phone;
    final book = await FarmBook.open(
      await phone.files.open(farm),
      me: farm.me,
      clock: phone.clock,
      newId: phone.newId,
    );
    if (mounted) setState(() => _book = book);
  }

  void _leave() {
    _book?.close();
    setState(() => _book = null);
  }

  @override
  void dispose() {
    _book?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final book = _book;
    return AppScope(
      phone: widget.phone,
      openFarm: _open,
      leaveFarm: _leave,
      child: MaterialApp(
        // Another farm starts with fresh pages, so nothing of the last one stays open.
        key: ValueKey(book),
        title: 'StockMan',
        debugShowCheckedModeBanner: false,
        theme: farmTheme(),
        // The farm stands above every page and popup.
        builder: (_, pages) => book == null
            ? pages!
            : OpenFarm(book: book, sharing: FarmSharing(book, widget.phone.service), child: pages!),
        home: book == null ? const StartPage() : const FarmPages(),
      ),
    );
  }
}

/// The pages at the bottom.
class FarmPages extends StatefulWidget {
  const FarmPages({super.key});

  @override
  State<FarmPages> createState() => _FarmPagesState();
}

class _FarmPagesState extends State<FarmPages> {
  int _at = 0;

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context);
    // Only someone who may answer a question sees that there is one.
    final questions = scope.can(Act.answerQuestions) ? scope.farm.questions.length : 0;
    return Scaffold(
      body: IndexedStack(index: _at, children: const [FarmPage(), WorkPage(), HerdPage()]),
      bottomNavigationBar: _PageBar(
        at: _at,
        onTap: (page) => setState(() => _at = page),
        pages: [
          const _PageButton('Farm', icon: Icon(Icons.home_outlined)),
          _PageButton('Work', icon: const Icon(Icons.assignment_turned_in_outlined), number: questions),
          const _PageButton('Herd', icon: _HerdSign()),
        ],
      ),
    );
  }
}

class _PageBar extends StatelessWidget {
  const _PageBar({required this.at, required this.onTap, required this.pages});

  final int at;
  final ValueChanged<int> onTap;
  final List<_PageButton> pages;

  @override
  Widget build(BuildContext context) => Material(
    color: Look.background,
    shape: const Border(top: BorderSide(color: Look.line)),
    child: SafeArea(
      top: false,
      child: Row(
        children: [
          for (final (index, page) in pages.indexed)
            Expanded(
              child: Semantics(
                button: true,
                selected: index == at,
                child: InkWell(
                  onTap: () => onTap(index),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 62),
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(color: index == at ? Look.main : Colors.transparent, width: 3),
                      ),
                    ),
                    child: IconTheme(
                      data: IconThemeData(size: 25, color: index == at ? Look.text : Look.quiet),
                      child: DefaultTextStyle.merge(
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                          color: index == at ? Look.text : Look.quiet,
                        ),
                        // As high as the page button, not as high as the screen.
                        child: Center(heightFactor: 1, child: page),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

/// The sign and name of a page, with a [number] when something waits there.
class _PageButton extends StatelessWidget {
  const _PageButton(this.name, {required this.icon, this.number = 0});

  final String name;
  final Widget icon;
  final int number;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Badge.count(
        count: number,
        isLabelVisible: number > 0,
        backgroundColor: Look.warning,
        textColor: Colors.white,
        child: icon,
      ),
      Text(name),
    ],
  );
}

/// An ear tag as the sign of the herd.
class _HerdSign extends StatelessWidget {
  const _HerdSign();

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 25,
    child: Center(child: TagOutline(colour: IconTheme.of(context).color!, width: 22, line: 5.5)),
  );
}
