import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/journal_controller.dart';
import '../utils/constants.dart';
import '../widgets/empty_state.dart';
import '../widgets/entry_card.dart';
import 'entry_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback onSeeAll;
  const HomeScreen({super.key, required this.onSeeAll});

  Widget _miniStat(IconData icon, String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.white, size: 22),
          const SizedBox(height: 6),
          Text(value,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold)),
          Text(label,
              style: const TextStyle(color: Colors.white70, fontSize: 12)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<JournalController>();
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

    return Scaffold(
      backgroundColor: AppConstants.background,
      body: ListView(
        padding: const EdgeInsets.only(bottom: 100),
        children: [
          // ---------- Gradient header ----------
          Container(
            padding: EdgeInsets.fromLTRB(
                20, MediaQuery.of(context).padding.top + 20, 20, 24),
            decoration: const BoxDecoration(
              gradient: AppConstants.mainGradient,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$greeting 👋',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(AppConstants.formatDate(DateTime.now()),
                    style: const TextStyle(color: Colors.white70)),
                const SizedBox(height: 20),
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
                const SizedBox(height: 14),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(syncIcon, color: Colors.white, size: 16),
                      const SizedBox(width: 6),
                      Text(syncText,
                          style: const TextStyle(
                              color: Colors.white, fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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
                                  style:
                                      TextStyle(fontWeight: FontWeight.bold)),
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
                const SizedBox(height: 20),

                // ---------- Recent entries ----------
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Recent entries',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    TextButton(
                        onPressed: onSeeAll, child: const Text('See all')),
                  ],
                ),
                const SizedBox(height: 6),
                if (c.isLoading)
                  const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (c.recent.isEmpty)
                  const EmptyState(
                    icon: Icons.edit_note_rounded,
                    title: 'No entries yet',
                    subtitle:
                        'Tap New entry to log a movie, song, meal or outing.',
                  )
                else
                  ...c.recent.map((e) => EntryCard(
                        entry: e,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                                  EntryDetailScreen(entryId: e.id)),
                        ),
                      )),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
