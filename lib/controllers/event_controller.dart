import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../models/event_item.dart';
import '../services/event_service.dart';

// CONTROLLER: holds the events list and the add / edit / delete logic.
class EventController extends ChangeNotifier {
  final EventService _service = EventService();
  StreamSubscription<List<EventItem>>? _eventsSub;
  StreamSubscription<User?>? _authSub;

  String? _uid;
  List<EventItem> _events = [];
  bool _popupShown = false;
  bool _loaded = false;

  EventController() {
    // Follows login / logout automatically
    _authSub = FirebaseAuth.instance.authStateChanges().listen(_onAuth);
  }

  void _onAuth(User? user) {
    _eventsSub?.cancel();
    _events = [];
    _popupShown = false;
    _loaded = false;
    _uid = user?.uid;
    if (user != null) {
      _eventsSub = _service.watch(user.uid).listen((list) {
        _events = list;
        _loaded = true;
        notifyListeners();
      }, onError: (_) {});
    }
    notifyListeners();
  }

  List<EventItem> get all => _events;
  bool get loaded => _loaded;

  // Today and future events, soonest first
  List<EventItem> get upcoming =>
      _events.where((e) => e.daysLeft >= 0).toList()
        ..sort((a, b) => a.date.compareTo(b.date));

  // Past events, most recent first
  List<EventItem> get past =>
      _events.where((e) => e.daysLeft < 0).toList()
        ..sort((a, b) => b.date.compareTo(a.date));

  // Events happening today or within the next 3 days (used by the popup)
  List<EventItem> get soon => upcoming.where((e) => e.daysLeft <= 3).toList();

  bool get popupShown => _popupShown;
  void markPopupShown() => _popupShown = true;

  void addEvent({
    required String title,
    required String type,
    required DateTime date,
    required String notes,
  }) {
    final uid = _uid;
    if (uid == null) return;
    final e = EventItem(
      id: _service.newId(uid),
      title: title,
      type: type,
      notes: notes,
      date: DateTime(date.year, date.month, date.day),
    );
    _service.add(uid, e);
  }

  void updateEvent(EventItem e) {
    final uid = _uid;
    if (uid == null) return;
    _service.update(uid, e);
  }

  void deleteEvent(String id) {
    final uid = _uid;
    if (uid == null) return;
    _service.delete(uid, id);
  }

  @override
  void dispose() {
    _eventsSub?.cancel();
    _authSub?.cancel();
    super.dispose();
  }
}