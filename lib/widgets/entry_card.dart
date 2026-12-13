import 'package:flutter/material.dart';
import '../models/journal_entry.dart';
import 'mood_selector.dart';

class EntryCard extends StatelessWidget {
  final JournalEntry entry;
  final VoidCallback onTap;

  const EntryCard({super.key, required this.entry, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final d = entry.date;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        onTap: onTap,
        leading: Text(
          MoodSelector.emojiFor(entry.mood),
          style: const TextStyle(fontSize: 32),
        ),
        title: Text(entry.title,
            maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text('${entry.category}  •  ${d.day}/${d.month}/${d.year}'),
        trailing: Icon(
          entry.isPending ? Icons.cloud_upload : Icons.cloud_done,
          color: entry.isPending ? Colors.orange : Colors.green,
        ),
      ),
    );
  }
}