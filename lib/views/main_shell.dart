import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/journal_controller.dart';
import '../utils/constants.dart';
import 'entry_form_screen.dart';
import 'home_screen.dart';
import 'journal_list_screen.dart';
import 'profile_screen.dart';
import 'stats_screen.dart';

// Holds the bottom navigation bar and the four main tabs
class MainShell extends StatefulWidget {
  final String uid;
  const MainShell({super.key, required this.uid});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<JournalController>().start(widget.uid);
    });
  }

  void _openForm() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const EntryFormScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      HomeScreen(onSeeAll: () => setState(() => _index = 1)),
      const JournalListScreen(),
      const StatsScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      floatingActionButton: _index < 2
          ? FloatingActionButton.extended(
              onPressed: _openForm,
              backgroundColor: AppConstants.primary,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: const Text('New entry'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Home'),
          NavigationDestination(
              icon: Icon(Icons.menu_book_outlined),
              selectedIcon: Icon(Icons.menu_book_rounded),
              label: 'Journal'),
          NavigationDestination(
              icon: Icon(Icons.insights_outlined),
              selectedIcon: Icon(Icons.insights_rounded),
              label: 'Insights'),
          NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'Profile'),
        ],
      ),
    );
  }
}
