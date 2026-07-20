import 'package:flutter/material.dart';

import '../models/nav_item.dart';

class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const items = [
    NavItem(label: 'Home', icon: Icons.home_outlined, routeIndex: 0),
    NavItem(label: 'Feed', icon: Icons.dynamic_feed_outlined, routeIndex: 1),
    NavItem(label: 'Map', icon: Icons.map_outlined, routeIndex: 2),
    NavItem(label: 'Tournaments', icon: Icons.emoji_events_outlined, routeIndex: 3),
    NavItem(label: 'Profile', icon: Icons.person_outline, routeIndex: 4),
  ];

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: onTap,
      items: [
        for (final item in items)
          BottomNavigationBarItem(
            icon: Icon(item.icon),
            activeIcon: Icon(_activeIcon(item.icon)),
            label: item.label,
          ),
      ],
    );
  }

  IconData _activeIcon(IconData outlined) {
    return switch (outlined) {
      Icons.home_outlined => Icons.home,
      Icons.dynamic_feed_outlined => Icons.dynamic_feed,
      Icons.map_outlined => Icons.map,
      Icons.emoji_events_outlined => Icons.emoji_events,
      Icons.person_outline => Icons.person,
      _ => outlined,
    };
  }
}
