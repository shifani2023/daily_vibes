import '../utils/constants.dart';
import 'journal_entry.dart';

// All the entries written on one calendar day, shown as a single item
class DayGroup {
  final DateTime day; // date only (midnight)
  final List<JournalEntry> entries; // newest first

  DayGroup(this.day, List<JournalEntry> items)
      : entries = (List<JournalEntry>.from(items)
          ..sort((a, b) => b.date.compareTo(a.date)));

  int get count => entries.length;

  double get averageMood => entries.isEmpty
      ? 0
      : entries.map((e) => e.mood).reduce((a, b) => a + b) / entries.length;

  bool get hasPending => entries.any((e) => e.isPending);

  List<String> get categories {
    final list = <String>[];
    for (final e in entries) {
      if (!list.contains(e.category)) list.add(e.category);
    }
    return list;
  }

  int get _daysAgo {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return today.difference(day).inDays;
  }

  bool get isToday => _daysAgo == 0;

  String get label {
    if (_daysAgo == 0) return 'Today';
    if (_daysAgo == 1) return 'Yesterday';
    return AppConstants.formatDate(day);
  }
}
