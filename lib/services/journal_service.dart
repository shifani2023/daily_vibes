import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/journal_entry.dart';

class JournalService {
  final _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _col(String uid) =>
      _db.collection('users').doc(uid).collection('entries');

  // READ: live stream, also works offline from the cache
  Stream<QuerySnapshot<Map<String, dynamic>>> watchEntries(String uid) =>
      _col(uid)
          .orderBy('date', descending: true)
          .snapshots(includeMetadataChanges: true);

  // Create an ID on the phone, so adding works with no internet
  String newId(String uid) => _col(uid).doc().id;

  // CREATE and UPDATE
  Future<void> save(String uid, JournalEntry e) => _col(uid).doc(e.id).set(
        {...e.toMap(), 'updatedAt': FieldValue.serverTimestamp()},
        SetOptions(merge: true),
      );

  // DELETE
  Future<void> delete(String uid, String id) =>
      _col(uid).doc(id).delete();
}