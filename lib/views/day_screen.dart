import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../controllers/journal_controller.dart';
import '../models/day_group.dart';
import '../models/journal_entry.dart';
import '../utils/constants.dart';
import '../utils/dialogs.dart';
import '../widgets/empty_state.dart';
import '../widgets/entry_card.dart';
import '../widgets/image_background.dart';
import '../widgets/label_panel.dart';
import 'entry_detail_screen.dart';
import 'entry_form_screen.dart';

// Shows every entry written on one day. Each entry can be opened,
// edited, shared or deleted from here.
class DayScreen extends StatelessWidget {
  final DateTime day;
  const DayScreen({super.key, required this.day});

  // Opens the phone's share sheet (Instagram, Facebook, WhatsApp, etc.)
  Future<void> _shareEntry(JournalEntry e) async {
    final text = '${AppConstants.emojiFor(e.mood)} ${e.title}\n'
        '${e.category} • ${AppConstants.formatDate(e.date)}\n\n'
        '${e.content}\n\n'
        'Shared from Daily Vibes';
    final bytes = e.imageBytes;
    await SharePlus.instance.share(
      ShareParams(
        text: text,
        files: bytes != null
            ? [XFile.fromData(bytes, mimeType: 'image/jpeg')]
            : null,
        fileNameOverrides: bytes != null ? ['daily_vibes.jpg'] : null,
      ),
    );
  }

  Future<void> _deleteEntry(BuildContext context, JournalEntry e) async {
    final controller = context.read<JournalController>();
    final ok = await confirmDialog(
      context,
      title: 'Delete entry?',
      message: 'Delete "${e.title}"? This cannot be undone.',
      confirmLabel: 'Delete',
    );
    if (ok) controller.deleteEntry(e.id);
  }

  Future<void> _deleteDay(BuildContext context, int count) async {
    final controller = context.read<JournalController>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final ok = await confirmDialog(
      context,
      title: 'Delete whole day?',
      message: 'This deletes all $count entries from '
          '${AppConstants.formatDate(day)}. This cannot be undone.',
      confirmLabel: 'Delete all',
    );
    if (!ok) return;
    controller.deleteDay(day);
    navigator.pop();
    messenger.showSnackBar(const SnackBar(content: Text('Day deleted')));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<JournalController>();
    final entries = c.entriesForDay(day);
    final group = DayGroup(day, entries);

    return ImageBackground(
      image: AppConstants.imgJournal,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: AppConstants.primary,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.add),
          label: const Text('Add entry'),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => EntryFormScreen(initialDate: day)),
          ),
        ),
        body: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                  16, MediaQuery.of(context).padding.top + 16, 16, 12),
              child: LabelPanel(
                padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(group.label,
                              style:
                                  AppConstants.photoText(size: 22, bold: true)),
                          const SizedBox(height: 2),
                          Text(
                            entries.isEmpty
                                ? AppConstants.formatDate(day)
                                : '${AppConstants.formatDate(day)}  •  '
                                    '${entries.length} '
                                    '${entries.length == 1 ? "entry" : "entries"}  •  '
                                    '${AppConstants.emojiFor(group.averageMood.round())}',
                            style: AppConstants.photoText(),
                          ),
                        ],
                      ),
                    ),
                    if (entries.isNotEmpty)
                      PopupMenuButton<String>(
                        icon: const Icon(Icons.more_vert, color: Colors.white),
                        onSelected: (v) {
                          if (v == 'delete_day') {
                            _deleteDay(context, entries.length);
                          }
                        },
                        itemBuilder: (context) => const [
                          PopupMenuItem(
                            value: 'delete_day',
                            child: Row(children: [
                              Icon(Icons.delete_sweep_outlined,
                                  color: Colors.red),
                              SizedBox(width: 10),
                              Text('Delete whole day',
                                  style: TextStyle(color: Colors.red)),
                            ]),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: entries.isEmpty
                  ? const EmptyState(
                      icon: Icons.event_busy_rounded,
                      title: 'No entries on this day',
                      subtitle: 'Tap Add entry to write one for this day.',
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                      itemCount: entries.length,
                      itemBuilder: (context, i) {
                        final e = entries[i];
                        return EntryCard(
                          entry: e,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) =>
                                    EntryDetailScreen(entryId: e.id)),
                          ),
                          onEdit: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => EntryFormScreen(entry: e)),
                          ),
                          onShare: () => _shareEntry(e),
                          onDelete: () => _deleteEntry(context, e),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}