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
import 'people/removed_page.dart';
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
  FarmSharing? _sharing;

  /// This person was taken off the farm that is open.
  bool _removed = false;

  /// Sharing costs battery, so it stops while the app is not on the screen.
  late final _onScreen = AppLifecycleListener(
    onHide: () => _sharing?.pause(),
    onShow: () => _sharing?.resume(),
  );

  @override
  void initState() {
    super.initState();
    _onScreen;
  }

  @override
  void dispose() {
    _onScreen.dispose();
    _book?.close();
    super.dispose();
  }

  Future<void> _open(FarmOnPhone farm) async {
    final phone = widget.phone, account = phone.account.user?.id;
    final book = await FarmBook.open(
      await phone.files.open(farm),
      me: farm.me,
      clock: phone.clock,
      newId: phone.newId,
    );
    if (!mounted) return book.close();
    final sharing = FarmSharing(book, phone.service);
    sharing.changes.where((state) => state.removed).listen((_) => _takenOff(farm, book, account));
    _change(book, sharing);
  }

  void _leave() => _change(null, null);

  /// Closing the last farm also stops sharing it. Two farms are never open at once.
  void _change(FarmBook? book, FarmSharing? sharing) {
    _book?.close();
    setState(() {
      _book = book;
      _sharing = sharing;
      _removed = false;
    });
  }

  /// The farm goes off the list of this phone too. Otherwise it would open again without signal, and take
  /// work that is never sent.
  Future<void> _takenOff(FarmOnPhone farm, FarmBook book, String? account) async {
    if (_removed || book != _book) return;
    setState(() => _removed = true);
    try {
      if (account != null) await widget.phone.files.forget(account, farm);
    } catch (_) {
      // A full phone. The next contact says it again.
    }
  }

  @override
  Widget build(BuildContext context) {
    final book = _book, sharing = _sharing;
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
        builder: (_, pages) {
          if (book == null || sharing == null) return pages!;
          if (!_removed) return OpenFarm(book: book, sharing: sharing, child: pages!);
          return RemovedPage(farmName: book.farm.farmName, notSent: sharing.state.waiting, onDone: _leave);
        },
        home: book == null ? const StartPage() : const FarmPages(),
      ),
    );
  }
}

enum _Page { farm, work, herd }

/// The pages at the bottom that someone needs, the first one first.
List<_Page> _pagesOf(Profile profile) => switch (profile) {
  Profile.farmer => const [_Page.farm, _Page.work, _Page.herd],
  Profile.foreman => const [_Page.work, _Page.herd, _Page.farm],
  Profile.worker => const [_Page.work, _Page.herd],
};

/// The pages at the bottom.
class FarmPages extends StatefulWidget {
  const FarmPages({super.key});

  @override
  State<FarmPages> createState() => _FarmPagesState();
}

class _FarmPagesState extends State<FarmPages> {
  /// Null until something was tapped.
  _Page? _tapped;

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context), pages = _pagesOf(scope.book.profile);
    // Someone who becomes a worker while the farm is open loses the Farm page.
    final at = pages.contains(_tapped) ? pages.indexOf(_tapped!) : 0;
    // Only someone who may answer a question sees that there is one.
    final questions = scope.can(Act.answerQuestions) ? scope.farm.questions.length : 0;
    return Scaffold(
      body: IndexedStack(
        index: at,
        children: [
          for (final page in pages)
            // Each page keeps its place in a list, also when the order changes.
            KeyedSubtree(
              key: ValueKey(page),
              child: switch (page) {
                _Page.farm => const FarmPage(),
                _Page.work => const WorkPage(),
                _Page.herd => const HerdPage(),
              },
            ),
        ],
      ),
      bottomNavigationBar: _PageBar(
        at: at,
        onTap: (index) => setState(() => _tapped = pages[index]),
        pages: [
          for (final page in pages)
            switch (page) {
              _Page.farm => const _PageButton('Farm', icon: Icon(Icons.home_outlined)),
              _Page.work => _PageButton(
                'Work',
                icon: const Icon(Icons.assignment_turned_in_outlined),
                number: questions,
              ),
              _Page.herd => const _PageButton('Herd', icon: _HerdSign()),
            },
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
