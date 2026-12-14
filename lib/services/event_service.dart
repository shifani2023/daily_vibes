import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/event_item.dart';

// SERVICE: talks to Firestore. Path: users/{uid}/events/{eventId}
// Writes are NOT awaited, so they also work offline.
class EventService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _col(String uid) =>
      _db.collection('users').doc(uid).collection('events');

  Stream<List<EventItem>> watch(String uid) {
    return _col(uid)
        .orderBy('date')
        .snapshots(includeMetadataChanges: true)
        .map((snap) => snap.docs.map(EventItem.fromDoc).toList());
  }

  void add(String uid, EventItem e) {
    _col(uid).doc(e.id).set(e.toMap());
  }

  void update(String uid, EventItem e) {
    _col(uid).doc(e.id).set(e.toMap());
  }

  void delete(String uid, String id) {
    _col(uid).doc(id).delete();
  }

  String newId(String uid) => _col(uid).doc().id;
}