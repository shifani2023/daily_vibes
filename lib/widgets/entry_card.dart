import 'package:flutter/material.dart';
import '../models/journal_entry.dart';
import '../utils/constants.dart';

// CUSTOM COMPONENT: one journal entry in a list
class EntryCard extends StatelessWidget {
  final JournalEntry entry;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final VoidCallback? onEdit; // when set, a menu with Edit/Share/Delete is shown
  final VoidCallback? onDelete;
  final VoidCallback? onShare;

  const EntryCard({
    super.key,
    required this.entry,
    required this.onTap,
    this.onLongPress,
    this.onEdit,
    this.onDelete,
    this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    final color = AppConstants.colorFor(entry.category);
    final icon = AppConstants.iconFor(entry.category);
    final bytes = entry.imageBytes;
    final showMenu = onEdit != null || onDelete != null || onShare != null;

    return Card(
      elevation: 0,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 10),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: bytes != null
                    ? Image.memory(
                        bytes,
                        width: 72,
                        height: 72,
                        fit: BoxFit.cover,
                        cacheWidth: 200,
                        gaplessPlayback: true,
                      )
                    : Container(
                        width: 72,
                        height: 72,
                        color: color.withValues(alpha: 0.15),
                        child: Icon(icon, color: color, size: 32),
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(icon, size: 14, color: color),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            entry.category,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                color: color,
                                fontSize: 12,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            AppConstants.formatDate(entry.date),
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: Colors.grey, fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      entry.content,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Colors.grey.shade700),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(AppConstants.emojiFor(entry.mood),
                      style: const TextStyle(fontSize: 26)),
                  const SizedBox(height: 4),
                  Icon(
                    entry.isPending
                        ? Icons.cloud_upload_outlined
                        : Icons.cloud_done_outlined,
                    size: 16,
                    color: entry.isPending ? Colors.orange : Colors.green,
                  ),
                ],
              ),
              if (showMenu)
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert, color: Colors.grey),
                  onSelected: (v) {
                    if (v == 'edit') onEdit?.call();
                    if (v == 'share') onShare?.call();
                    if (v == 'delete') onDelete?.call();
                  },
                  itemBuilder: (context) => [
                    if (onEdit != null)
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(children: [
                          Icon(Icons.edit_outlined),
                          SizedBox(width: 10),
                          Text('Edit'),
                        ]),
                      ),
                    if (onShare != null)
                      const PopupMenuItem(
                        value: 'share',
                        child: Row(children: [
                          Icon(Icons.share_outlined),
                          SizedBox(width: 10),
                          Text('Share'),
                        ]),
                      ),
                    if (onDelete != null)
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(children: [
                          Icon(Icons.delete_outline, color: Colors.red),
                          SizedBox(width: 10),
                          Text('Delete', style: TextStyle(color: Colors.red)),
                        ]),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}