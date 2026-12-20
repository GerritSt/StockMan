import '../providers/stock_data.dart';
import '../config/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:stockman/src/Pages/Activities/activities_page.dart';
import 'package:stockman/src/Pages/Changeslog/changeslog_page.dart';
import 'package:stockman/src/Pages/Profile/profile_page.dart';
import 'package:stockman/src/Pages/Statistics/statistics_page.dart';
import 'package:stockman/src/widgets/navigation_bar.dart';
import '../features/activities/activity_book.dart';
import '../herd/herd_repository.dart';
import '../herd/herd_workspace.dart';

class MainPage extends StatefulWidget {
  final String farmerUID;

  final HerdRepository? repository;
  final Future<ActivityBook> Function()? openBook;
  final String? identity;
  final Widget? changes, statistics;

  const MainPage({
    super.key,
    required this.farmerUID,
    this.repository,
    this.openBook,
    this.identity,
    this.changes,
    this.statistics,
  });

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _selectedIndex = 0;
  final PageController _pageController = PageController();
  late final _repository = widget.repository ?? HerdRepository.legacy();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
    _pageController.animateToPage(
      index,
      duration: Durations.medium1,
      curve: Curves.easeInOut,
    );
  }

  void _onPageChanged(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: widget.identity == null
          ? null
          : AppBar(
              backgroundColor: darkGreen,
              foregroundColor: baige,
              toolbarHeight: 44,
              title: Text(
                'Demo · ${widget.identity}',
                style: const TextStyle(fontSize: 15),
              ),
              actions: [
                IconButton(
                  tooltip: 'Switch user',
                  icon: const Icon(Icons.switch_account_outlined),
                  onPressed: StockScope.demo(context)!.switchUser,
                ),
              ],
            ),
      body: PageView(
        controller: _pageController,
        onPageChanged: _onPageChanged,
        children: [
          HerdWorkspace(
            userId: widget.farmerUID,
            repository: _repository,
            openProfile: () => _onItemTapped(4),
          ),
          ActivitiesPage(
            userId: widget.farmerUID,
            active: _selectedIndex == 1,
            openBook: widget.openBook,
            sample: widget.openBook != null,
            camps: () async {
              final locations = await _repository.locations(widget.farmerUID);
              return <CampOption>[
                for (final place in locations)
                  (
                    farmId: place.scope.farmId,
                    campId: place.scope.campId,
                    label: place.label,
                    load: () async =>
                        (await _repository.herd(place.scope)).values.toList(),
                  ),
              ];
            },
          ),
          widget.changes ?? const ChangeslogPage(),
          widget.statistics ?? const StatisticsPage(),
          ProfilePage(farmerId: widget.farmerUID),
        ],
      ),
      bottomNavigationBar: NavigationBarStockman(_selectedIndex, _onItemTapped),
    );
  }
}
