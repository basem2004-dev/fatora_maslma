import 'package:flutter/material.dart';

// شريط التنقل السفلي: الرئيسية والعملاء والإعدادات
class AppBottomNavigationBar extends StatelessWidget {
  const AppBottomNavigationBar({
    super.key,
    required this.currentIndex,
    required this.onTabSelected,
  });

  final int currentIndex;
  final ValueChanged<int> onTabSelected;

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: currentIndex,
      onDestinationSelected: onTabSelected,
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          label: 'الرئيسية',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline_rounded),
          label: 'العملاء',
        ),
        NavigationDestination(
          icon: Icon(Icons.settings_outlined),
          label: 'الإعدادات',
        ),
      ],
    );
  }
}
