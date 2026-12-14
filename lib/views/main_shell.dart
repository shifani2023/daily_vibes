import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/event_controller.dart';
import '../controllers/journal_controller.dart';
import '../models/event_item.dart';
import '../utils/constants.dart';
import 'entry_form_screen.dart';
import 'event_form_screen.dart';
import 'events_screen.dart';
import 'home_screen.dart';
import 'journal_list_screen.dart';
import 'profile_screen.dart';
import 'stats_screen.dart';

// Holds the bottom navigation bar and the five main tabs
class MainShell extends StatefulWidget {
  final String uid;
  const MainShell({super.key, required this.uid});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;
  late final EventController _events;

  @override
  void initState() {
    super.initState();
    _events = context.read<EventController>();
    _events.addListener(_checkPopup);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<JournalController>().start(widget.uid);
      _checkPopup();
    });
  }

  @override
  void dispose() {
    _events.removeListener(_checkPopup);
    super.dispose();
  }

  // Shows the "Coming up" popup once per login, after events have loaded
  void _checkPopup() {
    if (!mounted) return;
    if (!_events.loaded || _events.popupShown) return;
    _events.markPopupShown();
    final soon = _events.soon;
    if (soon.isEmpty) return;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.notifications_active_rounded,
                color: AppConstants.primary),
            SizedBox(width: 10),
            Text('Coming up'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: soon.take(5).map((e) {
              final color = EventItem.colorFor(e.type);
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: color.withValues(alpha: 0.15),
                  child: Icon(EventItem.iconFor(e.type), color: color),
                ),
                title: Text(e.title,
                    maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: Text('${e.whenText}  •  ${e.type}'),
              );
            }).toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: AppConstants.primary),
            onPressed: () {
              Navigator.pop(ctx);
              setState(() => _index = 2);
            },
            child: const Text('View events'),
          ),
        ],
      ),
    );
  }

  void _openForm() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const EntryFormScreen()),
    );
  }

  void _openEventForm() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const EventFormScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      HomeScreen(
        onSeeAll: () => setState(() => _index = 1),
        onSeeEvents: () => setState(() => _index = 2),
      ),
      const JournalListScreen(),
      const EventsScreen(),
      const StatsScreen(),
      const ProfileScreen(),
    ];

    Widget? fab;
    if (_index < 2) {
      fab = FloatingActionButton.extended(
        onPressed: _openForm,
        backgroundColor: AppConstants.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('New entry'),
      );
    } else if (_index == 2) {
      fab = FloatingActionButton.extended(
        onPressed: _openEventForm,
        backgroundColor: AppConstants.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('New event'),
      );
    }

    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      floatingActionButton: fab,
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
              icon: Icon(Icons.event_outlined),
              selectedIcon: Icon(Icons.event_rounded),
              label: 'Events'),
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