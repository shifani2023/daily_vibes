import 'package:cloud_firestore/cloud_firestore.dart';

class JournalEntry {
  final String id;
  final String title;
  final String content;
  final int mood; // 1 (bad) to 5 (great)
  final String category; // Movie, Music, Food, Outing, Workout, Other
  final DateTime date;
  final bool isPending; // true = not yet synced to the server

  JournalEntry({
    required this.id,
    required this.title,
    required this.content,
    required this.mood,
    required this.category,
    required this.date,
    this.isPending = false,
  });

  factory JournalEntry.fromDoc(
      DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return JournalEntry(
      id: doc.id,
      title: d['title'] ?? '',
      content: d['content'] ?? '',
      mood: d['mood'] ?? 3,
      category: d['category'] ?? 'Other',
      date: (d['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isPending: doc.metadata.hasPendingWrites,
    );
  }

  Map<String, dynamic> toMap() => {
        'title': title,
        'content': content,
        'mood': mood,
        'category': category,
        'date': Timestamp.fromDate(date),
      };
}