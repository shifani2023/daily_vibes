import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/journal_controller.dart';
import '../utils/constants.dart';
import '../utils/dialogs.dart';
import '../widgets/day_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/entry_card.dart';
import '../widgets/image_background.dart';
import '../widgets/label_panel.dart';
import 'day_screen.dart';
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

  Future<void> _pickDate(JournalController c) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: c.filterDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: 'Show entries from this day',
    );
    if (picked != null) c.setDate(picked);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<JournalController>();
    final searching = c.searchQuery.isNotEmpty;
    final items = c.filtered; // used when searching
    final days = c.dayGroups; // used normally
    final chips = ['All', ...AppConstants.categories];
    final nothingToShow = searching ? items.isEmpty : days.isEmpty;
    final pickedDate = c.filterDate;

    return ImageBackground(
      image: AppConstants.imgJournal,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                  16, MediaQuery.of(context).padding.top + 16, 16, 8),
              child: LabelPanel(
                padding: const EdgeInsets.fromLTRB(16, 10, 6, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('My Journal',
                              style:
                                  AppConstants.photoText(size: 26, bold: true)),
                          const SizedBox(height: 2),
                          Text(
                              '${c.totalEntries} entries on ${c.totalDays} days',
                              style: AppConstants.photoText()),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Pick a date',
                      icon: const Icon(Icons.calendar_month_rounded,
                          color: Colors.white, size: 28),
                      onPressed: () => _pickDate(c),
                    ),
                  ],
                ),
              ),
            ),
            if (pickedDate != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Chip(
                    avatar: const Icon(Icons.event, size: 18),
                    label: Text('Day: ${AppConstants.formatDate(pickedDate)}'),
                    backgroundColor: Colors.white,
                    side: BorderSide.none,
                    onDeleted: () => c.setDate(null),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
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
                    backgroundColor: Colors.white,
                    selectedColor: const Color(0xFFD9D0FF),
                    side: BorderSide.none,
                    onSelected: (_) => c.setCategory(label),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: c.isLoading
                  ? const Center(
                      child: CircularProgressIndicator(color: Colors.white))
                  : nothingToShow
                      ? EmptyState(
                          icon: Icons.search_off_rounded,
                          title: c.entries.isEmpty
                              ? 'Your journal is empty'
                              : 'No matching entries',
                          subtitle: c.entries.isEmpty
                              ? 'Tap New entry to write your first one.'
                              : 'Try a different word, category or date.',
                        )
                      : searching
                          ? ListView.builder(
                              padding:
                                  const EdgeInsets.fromLTRB(16, 0, 16, 100),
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
                                      message:
                                          'Delete "${e.title}"? This cannot be undone.',
                                      confirmLabel: 'Delete',
                                    );
                                    if (ok) controller.deleteEntry(e.id);
                                  },
                                );
                              },
                            )
                          : ListView.builder(
                              padding:
                                  const EdgeInsets.fromLTRB(16, 0, 16, 100),
                              itemCount: days.length,
                              itemBuilder: (context, i) {
                                final g = days[i];
                                return DayCard(
                                  group: g,
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (_) =>
                                            DayScreen(day: g.day)),
                                  ),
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
