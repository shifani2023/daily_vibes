import 'dart:convert';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';

class JournalEntry {
  final String id;
  final String title;
  final String content;
  final int mood; // 1 (awful) to 5 (great)
  final String category;
  final DateTime date;
  final String? imageBase64; // small compressed photo stored as text
  final bool isPending; // true = not yet synced to the server

  JournalEntry({
    required this.id,
    required this.title,
    required this.content,
    required this.mood,
    required this.category,
    required this.date,
    this.imageBase64,
    this.isPending = false,
  });

  // Photo bytes ready to show with Image.memory
  Uint8List? get imageBytes {
    final data = imageBase64;
    if (data == null || data.isEmpty) return null;
    try {
      return base64Decode(data);
    } catch (_) {
      return null;
    }
  }

  factory JournalEntry.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return JournalEntry(
      id: doc.id,
      title: d['title'] ?? '',
      content: d['content'] ?? '',
      mood: d['mood'] ?? 3,
      category: d['category'] ?? 'Other',
      date: (d['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      imageBase64: d['image'] as String?,
      isPending: doc.metadata.hasPendingWrites,
    );
  }

  // Same entry moved to a different day
  JournalEntry withDate(DateTime d) => JournalEntry(
        id: id,
        title: title,
        content: content,
        mood: mood,
        category: category,
        date: d,
        imageBase64: imageBase64,
      );

  Map<String, dynamic> toMap() => {
        'title': title,
        'content': content,
        'mood': mood,
        'category': category,
        'date': Timestamp.fromDate(date),
        'image': imageBase64,
      };
}
