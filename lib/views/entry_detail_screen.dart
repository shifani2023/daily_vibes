import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/journal_controller.dart';
import '../models/journal_entry.dart';
import '../utils/constants.dart';
import '../utils/dialogs.dart';
import '../widgets/empty_state.dart';
import 'entry_form_screen.dart';

class EntryDetailScreen extends StatelessWidget {
  final String entryId;
  const EntryDetailScreen({super.key, required this.entryId});

  Widget _circleButton(IconData icon, VoidCallback onPressed) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: CircleAvatar(
        backgroundColor: Colors.black38,
        child: IconButton(
          icon: Icon(icon, color: Colors.white),
          onPressed: onPressed,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<JournalController>();
    JournalEntry? found;
    for (final item in c.entries) {
      if (item.id == entryId) {
        found = item;
        break;
      }
    }

    if (found == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Entry')),
        body: const EmptyState(
          icon: Icons.search_off_rounded,
          title: 'Entry not found',
          subtitle: 'It may have been deleted.',
        ),
      );
    }

    final entry = found;
    final color = AppConstants.colorFor(entry.category);
    final icon = AppConstants.iconFor(entry.category);
    final bytes = entry.imageBytes;

    return Scaffold(
      backgroundColor: AppConstants.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 260,
            pinned: true,
            backgroundColor: color,
            automaticallyImplyLeading: false,
            leading: Padding(
              padding: const EdgeInsets.all(6),
              child: CircleAvatar(
                backgroundColor: Colors.black38,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
            actions: [
              _circleButton(Icons.edit_outlined, () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => EntryFormScreen(entry: entry)),
                );
              }),
              _circleButton(Icons.delete_outline, () async {
                final controller = context.read<JournalController>();
                final messenger = ScaffoldMessenger.of(context);
                final navigator = Navigator.of(context);
                final ok = await confirmDialog(
                  context,
                  title: 'Delete entry?',
                  message: 'This cannot be undone.',
                  confirmLabel: 'Delete',
                );
                if (!ok) return;
                controller.deleteEntry(entry.id);
                navigator.pop();
                messenger.showSnackBar(
                  const SnackBar(content: Text('Entry deleted')),
                );
              }),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: bytes != null
                  ? Image.memory(bytes,
                      fit: BoxFit.cover, gaplessPlayback: true)
                  : Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [color, color.withValues(alpha: 0.6)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: Center(
                        child: Icon(icon, size: 90, color: Colors.white70),
                      ),
                    ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(entry.title,
                      style: const TextStyle(
                          fontSize: 26, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      Chip(
                        avatar: Icon(icon, size: 18, color: color),
                        label: Text(entry.category),
                        backgroundColor: color.withValues(alpha: 0.12),
                        side: BorderSide.none,
                      ),
                      ActionChip(
                        avatar: const Icon(Icons.edit_calendar_outlined,
                            size: 18),
                        label: Text(AppConstants.formatDate(entry.date)),
                        backgroundColor: Colors.white,
                        side: BorderSide.none,
                        onPressed: () async {
                          final controller = context.read<JournalController>();
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: entry.date,
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2100),
                          );
                          if (picked == null) return;
                          controller.saveEntry(entry.withDate(DateTime(
                              picked.year,
                              picked.month,
                              picked.day,
                              entry.date.hour,
                              entry.date.minute,
                              entry.date.second)));
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text('Tap the date to move this entry to another day.',
                      style: TextStyle(color: Colors.grey, fontSize: 12)),
                  const SizedBox(height: 14),
                  Card(
                    elevation: 0,
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20)),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Text(AppConstants.emojiFor(entry.mood),
                              style: const TextStyle(fontSize: 40)),
                          const SizedBox(width: 14),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('You felt',
                                  style: TextStyle(color: Colors.grey)),
                              Text(AppConstants.labelFor(entry.mood),
                                  style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text('Notes',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(entry.content,
                      style: const TextStyle(fontSize: 16, height: 1.6)),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Icon(
                        entry.isPending
                            ? Icons.cloud_upload_outlined
                            : Icons.cloud_done_outlined,
                        size: 18,
                        color: entry.isPending ? Colors.orange : Colors.green,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        entry.isPending
                            ? 'Waiting to sync'
                            : 'Saved and synced',
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
