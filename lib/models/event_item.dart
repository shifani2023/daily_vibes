import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

// MODEL: one upcoming event (show, party, outing, special day...)
class EventItem {
  final String id;
  final String title;
  final String type;
  final String notes;
  final DateTime date;
  final bool isPending; // true while waiting to sync (offline)

  const EventItem({
    required this.id,
    required this.title,
    required this.type,
    required this.notes,
    required this.date,
    this.isPending = false,
  });

  static const List<String> types = [
    'Show',
    'Party',
    'Outing',
    'Special day',
    'Other',
  ];

  static Color colorFor(String type) {
    switch (type) {
      case 'Show':
        return const Color(0xFFE91E63);
      case 'Party':
        return const Color(0xFFFF9800);
      case 'Outing':
        return const Color(0xFF009688);
      case 'Special day':
        return const Color(0xFF7E57C2);
      default:
        return const Color(0xFF607D8B);
    }
  }

  static IconData iconFor(String type) {
    switch (type) {
      case 'Show':
        return Icons.live_tv_rounded;
      case 'Party':
        return Icons.celebration_rounded;
      case 'Outing':
        return Icons.directions_walk_rounded;
      case 'Special day':
        return Icons.cake_rounded;
      default:
        return Icons.event_rounded;
    }
  }

  // Whole days from today until the event (0 = today, 1 = tomorrow,
  // negative = already passed).
  int get daysLeft {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final eventDay = DateTime(date.year, date.month, date.day);
    return eventDay.difference(today).inDays;
  }

  String get whenText {
    final d = daysLeft;
    if (d == 0) return 'Today';
    if (d == 1) return 'Tomorrow';
    if (d > 1) return 'In $d days';
    if (d == -1) return 'Yesterday';
    return '${-d} days ago';
  }

  factory EventItem.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final ts = data['date'];
    return EventItem(
      id: doc.id,
      title: (data['title'] ?? '') as String,
      type: (data['type'] ?? 'Other') as String,
      notes: (data['notes'] ?? '') as String,
      date: ts is Timestamp ? ts.toDate() : DateTime.now(),
      isPending: doc.metadata.hasPendingWrites,
    );
  }

  Map<String, dynamic> toMap() => {
        'title': title,
        'type': type,
        'notes': notes,
        'date': Timestamp.fromDate(date),
      };

  EventItem copyWith({
    String? title,
    String? type,
    String? notes,
    DateTime? date,
  }) =>
      EventItem(
        id: id,
        title: title ?? this.title,
        type: type ?? this.type,
        notes: notes ?? this.notes,
        date: date ?? this.date,
        isPending: isPending,
      );
}