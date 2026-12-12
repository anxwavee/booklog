import 'package:flutter/material.dart';

import '../../features/books/ui/book_search_screen.dart';
import '../../features/diary/ui/diary_badge_icon.dart';
import '../../features/diary/ui/diary_screen.dart';
import '../../features/settings/ui/settings_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  static void showBooks(BuildContext context) {
    context.findAncestorStateOfType<_HomeShellState>()?.select(0);
  }

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  void select(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const [BookSearchScreen(), DiaryScreen(), SettingsScreen()],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: select,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.search), label: 'Books'),
          NavigationDestination(icon: DiaryBadgeIcon(), label: 'Diary'),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
