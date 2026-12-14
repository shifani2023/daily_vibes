import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/journal_controller.dart';
import '../utils/constants.dart';
import '../utils/dialogs.dart';
import '../widgets/empty_state.dart';
import '../widgets/entry_card.dart';
import 'entry_detail_screen.dart';

class JournalListScreen extends StatefulWidget {
  const JournalListScreen({super.key});

  @override
  State<JournalListScreen> createState() => _JournalListScreenState();
}

class _JournalListScreenState extends State<JournalListScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<JournalController>();
    final items = c.filtered;
    final chips = ['All', ...AppConstants.categories];

    return Scaffold(
      backgroundColor: AppConstants.background,
      appBar: AppBar(
        title: const Text('My Journal',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: AppConstants.background,
        surfaceTintColor: Colors.transparent,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) {
                c.setSearch(v);
                setState(() {});
              },
              decoration: AppConstants.inputDec(
                'Search entries',
                Icons.search,
                suffix: _searchCtrl.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _searchCtrl.clear();
                          c.setSearch('');
                          setState(() {});
                        },
                      ),
              ),
            ),
          ),
          SizedBox(
            height: 46,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: chips.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final label = chips[i];
                return ChoiceChip(
                  label: Text(label),
                  selected: c.selectedCategory == label,
                  selectedColor: AppConstants.primary.withValues(alpha: 0.2),
                  onSelected: (_) => c.setCategory(label),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: c.isLoading
                ? const Center(child: CircularProgressIndicator())
                : items.isEmpty
                    ? EmptyState(
                        icon: Icons.search_off_rounded,
                        title: c.entries.isEmpty
                            ? 'Your journal is empty'
                            : 'No matching entries',
                        subtitle: c.entries.isEmpty
                            ? 'Tap New entry to write your first one.'
                            : 'Try a different word or category.',
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                        itemCount: items.length,
                        itemBuilder: (context, i) {
                          final e = items[i];
                          return EntryCard(
                            entry: e,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) =>
                                      EntryDetailScreen(entryId: e.id)),
                            ),
                            onLongPress: () async {
                              final controller =
                                  context.read<JournalController>();
                              final ok = await confirmDialog(
                                context,
                                title: 'Delete entry?',
                                message: 'Delete "${e.title}"? This cannot be undone.',
                                confirmLabel: 'Delete',
                              );
                              if (ok) controller.deleteEntry(e.id);
                            },
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
