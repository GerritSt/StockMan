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

  const MainPage({
    super.key,
    required this.farmerUID,
  });

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _selectedIndex = 0;
  final PageController _pageController = PageController();
  final _repository = HerdRepository.legacy();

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
            camps: () async {
              final locations = await _repository.locations(widget.farmerUID);
              return <CampOption>[
                for (final place in locations)
                  (
                    farmId: place.scope.farmId,
                    campId: place.scope.campId,
                    label: place.label,
                    load: () async => (await _repository.herd(place.scope)).values.toList(),
                  ),
              ];
            },
          ),
          const ChangeslogPage(),
          const StatisticsPage(),
          ProfilePage(farmerId: widget.farmerUID),
        ],
      ),
      bottomNavigationBar: NavigationBarStockman(
        _selectedIndex,
        _onItemTapped,
      ),
    );
  }
}
