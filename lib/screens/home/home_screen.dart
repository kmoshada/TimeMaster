import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../tasks/task_list_screen.dart';
import '../timer/timer_screen.dart';
import '../forest/forest_screen.dart';
import '../forest/leaderboard_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 1; // Default to Tasks for now

  final List<Widget> _tabs = [
    const TimerScreen(), // Focus Timer
    const TaskListScreen(), // Tasks
    const ForestScreen(), // Forest Visuals
    const LeaderboardScreen(), // Ranked List
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage(
            'assets/images/background.jpg',
          ), // Global Background
          fit: BoxFit.cover,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent, // Allow container image to show
        body: _tabs[_currentIndex],
        bottomNavigationBar: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: (i) => setState(() => _currentIndex = i),
          backgroundColor: AppColors.surface.withOpacity(
            0.9,
          ), // Slight transparency for flair
          indicatorColor: AppColors.secondaryContainer,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard),
              label: 'Dashboard',
            ),
            NavigationDestination(
              icon: Icon(Icons.list_alt_outlined),
              selectedIcon: Icon(Icons.list_alt),
              label: 'Tasks',
            ),
            NavigationDestination(
              icon: Icon(Icons.park_outlined),
              selectedIcon: Icon(Icons.park),
              label: 'Forest',
            ),
            NavigationDestination(
              icon: Icon(Icons.leaderboard_outlined),
              selectedIcon: Icon(Icons.leaderboard),
              label: 'Rankings',
            ),
          ],
        ),
      ),
    );
  }
}
