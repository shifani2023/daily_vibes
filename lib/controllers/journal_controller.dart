import 'dart:async';
import 'package:flutter/material.dart';
import '../models/journal_entry.dart';
import '../services/auth_service.dart';
import '../services/journal_service.dart';

class JournalController extends ChangeNotifier {
  final AuthService auth;
  final JournalService service;
  JournalController({required this.auth, required this.service});

  String? _uid;
  List<JournalEntry> entries = [];
  bool isLoading = true;
  bool hasPendingWrites = false;
  bool isFromCache = false;
  String? errorMessage;
  String searchQuery = '';
  StreamSubscription? _sub;

  Future<void> start() async {
    if (_sub != null) return; // already started
    try {
      _uid = await auth.getUserId();
      _sub = service.watchEntries(_uid!).listen((snap) {
        hasPendingWrites = snap.metadata.hasPendingWrites;
        isFromCache = snap.metadata.isFromCache;
        entries = snap.docs.map(JournalEntry.fromDoc).toList();
        isLoading = false;
        notifyListeners();
      }, onError: (e) {
        errorMessage = e.toString();
        isLoading = false;
        notifyListeners();
      });
    } catch (e) {
      errorMessage = 'Could not sign in. Connect to the internet once.';
      isLoading = false;
      notifyListeners();
    }
  }

  // Search by title or category
  List<JournalEntry> get filtered => entries
      .where((e) =>
          e.title.toLowerCase().contains(searchQuery.toLowerCase()) ||
          e.category.toLowerCase().contains(searchQuery.toLowerCase()))
      .toList();

  void setSearch(String q) {
    searchQuery = q;
    notifyListeners();
  }

  // Dashboard numbers
  int get totalEntries => entries.length;

  double get averageMood => entries.isEmpty
      ? 0
      : entries.map((e) => e.mood).reduce((a, b) => a + b) /
          entries.length;

  int get entriesThisWeek => entries
      .where((e) => e.date
          .isAfter(DateTime.now().subtract(const Duration(days: 7))))
      .length;

  // CREATE / UPDATE: we do not wait, so it works offline
  void saveEntry(JournalEntry e) {
    if (_uid == null) return;
    unawaited(service.save(_uid!, e).catchError((err) {
      errorMessage = err.toString();
      notifyListeners();
    }));
  }

  String newId() => service.newId(_uid!);

  // DELETE
  void deleteEntry(String id) {
    if (_uid == null) return;
    unawaited(service.delete(_uid!, id));
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}