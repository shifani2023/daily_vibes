import 'dart:async';
import 'package:flutter/material.dart';
import '../models/day_group.dart';
import '../models/journal_entry.dart';
import '../services/journal_service.dart';

class JournalController extends ChangeNotifier {
  final JournalService service;
  JournalController({required this.service});

  String? _uid;
  StreamSubscription<dynamic>? _sub;

  List<JournalEntry> entries = [];
  bool isLoading = true;
  bool hasPendingWrites = false;
  bool isFromCache = false;
  String? errorMessage;
  String searchQuery = '';
  String selectedCategory = 'All';
  DateTime? filterDate; // set from the calendar button

  // Start listening to this user's entries
  void start(String uid) {
    if (_uid == uid && _sub != null) return;
    _sub?.cancel();
    _uid = uid;
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    _sub = service.watchEntries(uid).listen((snap) {
      hasPendingWrites = snap.metadata.hasPendingWrites;
      isFromCache = snap.metadata.isFromCache;
      entries = snap.docs.map(JournalEntry.fromDoc).toList();
      isLoading = false;
      notifyListeners();
    }, onError: (Object e) {
      errorMessage = 'Could not load entries: $e';
      isLoading = false;
      notifyListeners();
    });
  }

  // Stop listening (used when logging out)
  void stop() {
    _sub?.cancel();
    _sub = null;
    _uid = null;
    entries = [];
    isLoading = true;
    searchQuery = '';
    selectedCategory = 'All';
    filterDate = null;
    notifyListeners();
  }

  // ---------- Search and filter ----------
  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  List<JournalEntry> get filtered {
    final q = searchQuery.toLowerCase();
    final fd = filterDate;
    return entries.where((e) {
      final matchesText = q.isEmpty ||
          e.title.toLowerCase().contains(q) ||
          e.content.toLowerCase().contains(q) ||
          e.category.toLowerCase().contains(q);
      final matchesCategory =
          selectedCategory == 'All' || e.category == selectedCategory;
      final matchesDate = fd == null || _sameDay(e.date, fd);
      return matchesText && matchesCategory && matchesDate;
    }).toList();
  }

  void setSearch(String q) {
    searchQuery = q;
    notifyListeners();
  }

  void setCategory(String c) {
    selectedCategory = c;
    notifyListeners();
  }

  void setDate(DateTime? d) {
    filterDate = d;
    notifyListeners();
  }

  // ---------- Grouping: one item per day ----------
  List<DayGroup> _group(List<JournalEntry> list) {
    final map = <DateTime, List<JournalEntry>>{};
    for (final e in list) {
      final key = DateTime(e.date.year, e.date.month, e.date.day);
      map.putIfAbsent(key, () => []).add(e);
    }
    final groups = map.entries.map((m) => DayGroup(m.key, m.value)).toList();
    groups.sort((a, b) => b.day.compareTo(a.day));
    return groups;
  }

  // Days that match the current filters
  List<DayGroup> get dayGroups => _group(filtered);

  // Every day that has entries
  List<DayGroup> get allDays => _group(entries);

  List<DayGroup> get recentDays => allDays.take(3).toList();

  int get totalDays => allDays.length;

  List<JournalEntry> entriesForDay(DateTime day) {
    final list = entries.where((e) => _sameDay(e.date, day)).toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  // ---------- Dashboard numbers ----------
  int get totalEntries => entries.length;

  double get averageMood => entries.isEmpty
      ? 0
      : entries.map((e) => e.mood).reduce((a, b) => a + b) / entries.length;

  int get entriesThisWeek => entries
      .where((e) =>
          e.date.isAfter(DateTime.now().subtract(const Duration(days: 7))))
      .length;

  int get streak {
    final days = entries
        .map((e) => DateTime(e.date.year, e.date.month, e.date.day))
        .toSet();
    final now = DateTime.now();
    var day = DateTime(now.year, now.month, now.day);
    if (!days.contains(day)) {
      day = DateTime(day.year, day.month, day.day - 1);
    }
    var count = 0;
    while (days.contains(day)) {
      count++;
      day = DateTime(day.year, day.month, day.day - 1);
    }
    return count;
  }

  Map<String, int> get countByCategory {
    final map = <String, int>{};
    for (final e in entries) {
      map[e.category] = (map[e.category] ?? 0) + 1;
    }
    return map;
  }

  Map<int, int> get countByMood {
    final map = <int, int>{1: 0, 2: 0, 3: 0, 4: 0, 5: 0};
    for (final e in entries) {
      map[e.mood] = (map[e.mood] ?? 0) + 1;
    }
    return map;
  }

  // ---------- CRUD ----------
  String newId() => service.newId(_uid!);

  // CREATE / UPDATE: we do not wait for the server, so it works offline
  void saveEntry(JournalEntry e) {
    final uid = _uid;
    if (uid == null) return;
    unawaited(service.save(uid, e).catchError((Object err) {
      errorMessage = 'Could not sync: $err';
      notifyListeners();
    }));
  }

  // DELETE one entry
  void deleteEntry(String id) {
    final uid = _uid;
    if (uid == null) return;
    unawaited(service.delete(uid, id).catchError((Object err) {
      errorMessage = 'Could not delete: $err';
      notifyListeners();
    }));
  }

  // DELETE every entry of one day
  void deleteDay(DateTime day) {
    for (final e in entriesForDay(day)) {
      deleteEntry(e.id);
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
