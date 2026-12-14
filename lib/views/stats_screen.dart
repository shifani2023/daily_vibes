import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/journal_controller.dart';
import '../utils/constants.dart';
import '../widgets/empty_state.dart';
import '../widgets/image_background.dart';
import '../widgets/label_panel.dart';
import '../widgets/stat_tile.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<JournalController>();
    final total = c.totalEntries;

    return ImageBackground(
      image: AppConstants.imgInsights,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                  16, MediaQuery.of(context).padding.top + 16, 16, 12),
              child: LabelPanel(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Insights',
                        style: AppConstants.photoText(size: 26, bold: true)),
                    const SizedBox(height: 2),
                    Text('Your mood and habits at a glance',
                        style: AppConstants.photoText()),
                  ],
                ),
              ),
            ),
            Expanded(
              child: total == 0
                  ? const EmptyState(
                      icon: Icons.insights_rounded,
                      title: 'No insights yet',
                      subtitle:
                          'Add a few entries and your mood and habits show up here.',
                    )
                  : _buildStats(c, total),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStats(JournalController c, int total) {
    final cats = c.countByCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final moods = c.countByMood;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Row(
          children: [
            Expanded(
              child: StatTile(
                icon: Icons.menu_book_rounded,
                value: '$total',
                label: 'Total entries',
                color: AppConstants.primary,
              ),
            ),
            Expanded(
              child: StatTile(
                icon: Icons.local_fire_department_rounded,
                value: '${c.streak}',
                label: 'Day streak',
                color: Colors.deepOrange,
              ),
            ),
          ],
        ),
        Row(
          children: [
            Expanded(
              child: StatTile(
                icon: Icons.date_range_rounded,
                value: '${c.entriesThisWeek}',
                label: 'This week',
                color: Colors.teal,
              ),
            ),
            Expanded(
              child: StatTile(
                icon: Icons.mood_rounded,
                value: c.averageMood.toStringAsFixed(1),
                label: 'Average mood',
                color: Colors.pink,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // ---------- Mood breakdown ----------
        Card(
          elevation: 0,
          color: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Mood breakdown',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                for (var m = 5; m >= 1; m--)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(
                      children: [
                        Text(AppConstants.emojiFor(m),
                            style: const TextStyle(fontSize: 22)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: LinearProgressIndicator(
                            value: (moods[m] ?? 0) / total,
                            minHeight: 10,
                            borderRadius: BorderRadius.circular(8),
                            color: AppConstants.primary,
                            backgroundColor: const Color(0xFFEDE9FF),
                          ),
                        ),
                        const SizedBox(width: 10),
                        SizedBox(
                          width: 24,
                          child: Text('${moods[m] ?? 0}',
                              textAlign: TextAlign.right),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // ---------- Category breakdown ----------
        Card(
          elevation: 0,
          color: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('What you log most',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                for (final e in cats)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        Icon(AppConstants.iconFor(e.key),
                            color: AppConstants.colorFor(e.key), size: 22),
                        const SizedBox(width: 10),
                        SizedBox(
                          width: 64,
                          child: Text(e.key,
                              overflow: TextOverflow.ellipsis),
                        ),
                        Expanded(
                          child: LinearProgressIndicator(
                            value: e.value / total,
                            minHeight: 10,
                            borderRadius: BorderRadius.circular(8),
                            color: AppConstants.colorFor(e.key),
                            backgroundColor: Colors.grey.shade200,
                          ),
                        ),
                        const SizedBox(width: 10),
                        SizedBox(
                          width: 24,
                          child:
                              Text('${e.value}', textAlign: TextAlign.right),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
