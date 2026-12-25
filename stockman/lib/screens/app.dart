import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../farm/farm_book.dart';
import '../farm/people.dart';
import '../sharing/farm_sharing.dart';
import '../storage/farm_files.dart';
import '../words/words.dart';
import 'farm/farm_page.dart';
import 'farm_scope.dart';
import 'herd/herd_page.dart';
import 'look/look.dart';
import 'look/page_bar.dart';
import 'people/removed_page.dart';
import 'start/start_page.dart';
import 'work/work_page.dart';

/// The whole app: the start page, and once a farm is open, its pages.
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

  /// Nothing that is open closes. A phone that can't remember it asks again next time.
  void _changeLanguage(Language to) {
    language = to;
    void drawAgain(Element part) {
      part.markNeedsBuild();
      part.visitChildren(drawAgain);
    }

    drawAgain(context as Element);
    widget.phone.files.keepLanguage(to.code).catchError((_) {});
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
      changeLanguage: _changeLanguage,
      child: MaterialApp(
        // Another farm starts with fresh pages, so nothing of the last one stays open.
        key: ValueKey(book),
        title: 'StockMan',
        debugShowCheckedModeBanner: false,
        theme: farmTheme(),
        // The words of Flutter itself, such as those of the calendar.
        locale: language == Language.afrikaans ? const Locale('af') : const Locale('en', 'US'),
        supportedLocales: const [Locale('en', 'US'), Locale('af')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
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

/// The pages that this person needs, one of them open.
class FarmPages extends StatefulWidget {
  const FarmPages({super.key});

  @override
  State<FarmPages> createState() => _FarmPagesState();
}

class _FarmPagesState extends State<FarmPages> {
  final _herd = ScrollController();

  @override
  void dispose() {
    _herd.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context);
    return Scaffold(
      body: IndexedStack(
        index: scope.pages.indexOf(scope.page),
        children: [
          for (final page in scope.pages)
            // Each page keeps its place in a list, also when the order changes.
            KeyedSubtree(
              key: ValueKey(page),
              child: switch (page) {
                MainPage.farm => const FarmPage(),
                MainPage.work => const WorkPage(),
                MainPage.herd => HerdPage(scroll: _herd),
              },
            ),
        ],
      ),
      floatingActionButton: scope.page == MainPage.herd ? AddCattleButton(_herd) : null,
      bottomNavigationBar: const PageBar(),
    );
  }
}
