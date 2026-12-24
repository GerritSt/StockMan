import 'package:flutter/material.dart';

import '../farm/farm_book.dart';
import '../sharing/farm_sharing.dart';
import '../storage/farm_files.dart';
import 'farm/farm_page.dart';
import 'farm_scope.dart';
import 'herd/herd_page.dart';
import 'look/look.dart';
import 'look/page_bar.dart';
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

/// The three pages. Each keeps its place in its list while another one is open.
class FarmPages extends StatelessWidget {
  const FarmPages({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: IndexedStack(
      index: FarmScope.of(context).page.index,
      children: const [FarmPage(), WorkPage(), HerdPage()],
    ),
    bottomNavigationBar: const PageBar(),
  );
}
