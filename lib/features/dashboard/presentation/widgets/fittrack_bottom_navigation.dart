import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

class FitTrackBottomNavigation extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const FitTrackBottomNavigation({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  static const List<NavigationDestination> _destinations = [
    NavigationDestination(
      icon: Icon(Icons.home_rounded),
      selectedIcon: Icon(Icons.home_rounded),
      label: 'Home',
    ),
    NavigationDestination(
      icon: Icon(Icons.directions_walk_rounded),
      selectedIcon: Icon(Icons.directions_walk_rounded),
      label: 'Activity',
    ),
    NavigationDestination(
      icon: Icon(Icons.fitness_center_rounded),
      selectedIcon: Icon(Icons.fitness_center_rounded),
      label: 'Workouts',
    ),
    NavigationDestination(
      icon: Icon(Icons.flag_rounded),
      selectedIcon: Icon(Icons.flag_rounded),
      label: 'Goals',
    ),
    NavigationDestination(
      icon: Icon(Icons.person_outline_rounded),
      selectedIcon: Icon(Icons.person_rounded),
      label: 'Profile',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: currentIndex,
      onDestinationSelected: onTap,
      backgroundColor: AppColors.surface,
      indicatorColor: AppColors.primary.withValues(alpha: 0.10),
      elevation: 8,
      height: 70,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      destinations: _destinations,
    );
  }
}
