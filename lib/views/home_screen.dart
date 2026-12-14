import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/event_controller.dart';
import '../controllers/journal_controller.dart';
import '../utils/constants.dart';
import '../widgets/day_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/event_card.dart';
import '../widgets/image_background.dart';
import '../widgets/label_panel.dart';
import 'day_screen.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback onSeeAll;
  final VoidCallback onSeeEvents;
  const HomeScreen({
    super.key,
    required this.onSeeAll,
    required this.onSeeEvents,
  });

  Widget _miniStat(IconData icon, String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.grey.shade800.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.white, size: 22),
          const SizedBox(height: 6),
          Text(value, style: AppConstants.photoText(size: 22, bold: true)),
          Text(label, style: AppConstants.photoText(size: 12)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<JournalController>();
    final ev = context.watch<EventController>();
    final upcomingEvents = ev.upcoming.take(3).toList();
    final name = FirebaseAuth.instance.currentUser?.displayName ?? '';
    final firstName = name.trim().isEmpty ? '' : name.trim().split(' ').first;
    final greeting = firstName.isEmpty ? 'Hello there' : 'Hello, $firstName';

    String syncText;
    IconData syncIcon;
    if (c.hasPendingWrites) {
      syncText = 'Changes waiting to sync';
      syncIcon = Icons.cloud_upload_outlined;
    } else if (c.isFromCache) {
      syncText = 'Offline: showing saved data';
      syncIcon = Icons.cloud_off_outlined;
    } else {
      syncText = 'All changes synced';
      syncIcon = Icons.cloud_done_outlined;
    }

    final hasEntries = c.totalEntries > 0;
    final avg = c.averageMood;
    final recent = c.recentDays;

    return ImageBackground(
      image: AppConstants.imgHome,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: ListView(
          padding: EdgeInsets.fromLTRB(
              16, MediaQuery.of(context).padding.top + 16, 16, 100),
          children: [
            LabelPanel(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('$greeting 👋',
                      style: AppConstants.photoText(size: 26, bold: true)),
                  const SizedBox(height: 4),
                  Text(AppConstants.formatDate(DateTime.now()),
                      style: AppConstants.photoText()),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                    child: _miniStat(Icons.menu_book_rounded,
                        '${c.totalEntries}', 'Entries')),
                const SizedBox(width: 10),
                Expanded(
                    child: _miniStat(Icons.date_range_rounded,
                        '${c.entriesThisWeek}', 'This week')),
                const SizedBox(width: 10),
                Expanded(
                    child: _miniStat(Icons.local_fire_department_rounded,
                        '${c.streak}', 'Day streak')),
              ],
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.grey.shade800.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(syncIcon, color: Colors.white, size: 16),
                    const SizedBox(width: 6),
                    Text(syncText, style: AppConstants.photoText(size: 12)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (c.errorMessage != null)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(c.errorMessage!,
                    style: TextStyle(color: Colors.red.shade700)),
              ),

            // ---------- Upcoming events ----------
            LabelPanel(
              padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Upcoming',
                      style: AppConstants.photoText(size: 18, bold: true)),
                  TextButton(
                    onPressed: onSeeEvents,
                    child: Text('See all',
                        style: AppConstants.photoText(bold: true)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            if (upcomingEvents.isEmpty)
              Card(
                elevation: 0,
                color: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18)),
                child: ListTile(
                  leading: const Icon(Icons.event_available_rounded,
                      color: AppConstants.primary),
                  title: const Text('No upcoming events'),
                  subtitle: const Text('Add a show, party or outing'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: onSeeEvents,
                ),
              )
            else
              ...upcomingEvents.map((e) => EventCard(
                    event: e,
                    onTap: onSeeEvents,
                  )),
            const SizedBox(height: 6),

            // ---------- Average mood ----------
            Card(
              elevation: 0,
              color: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Text(hasEntries ? AppConstants.emojiFor(avg.round()) : '🙂',
                        style: const TextStyle(fontSize: 44)),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Your average mood',
                              style: TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 2),
                          Text(
                            hasEntries
                                ? '${AppConstants.labelFor(avg.round())} (${avg.toStringAsFixed(1)} out of 5)'
                                : 'Add your first entry to see your mood',
                            style: const TextStyle(color: Colors.grey),
                          ),
                          const SizedBox(height: 8),
                          LinearProgressIndicator(
                            value: hasEntries ? avg / 5 : 0,
                            minHeight: 8,
                            borderRadius: BorderRadius.circular(8),
                            color: AppConstants.primary,
                            backgroundColor: const Color(0xFFEDE9FF),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // ---------- Recent days ----------
            LabelPanel(
              padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Recent days',
                      style: AppConstants.photoText(size: 18, bold: true)),
                  TextButton(
                    onPressed: onSeeAll,
                    child: Text('See all',
                        style: AppConstants.photoText(bold: true)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            if (c.isLoading)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(
                    child: CircularProgressIndicator(color: Colors.white)),
              )
            else if (recent.isEmpty)
              const EmptyState(
                icon: Icons.edit_note_rounded,
                title: 'No entries yet',
                subtitle: 'Tap New entry to log a movie, song, meal or outing.',
              )
            else
              ...recent.map((g) => DayCard(
                    group: g,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => DayScreen(day: g.day)),
                    ),
                  )),
          ],
        ),
      ),
    );
  }
}