import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<User?> get userChanges => _auth.userChanges();

  User? get currentUser => _auth.currentUser;

  Future<void> register(String name, String email, String password) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await cred.user?.updateDisplayName(name);
    await cred.user?.reload();
    _saveProfile(_auth.currentUser, name: name, isNew: true);
  }

  Future<void> login(String email, String password) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
    _saveProfile(_auth.currentUser);
  }

  Future<void> logout() => _auth.signOut();

  // Saves name and email in users/{uid}, so each user is easy to identify
  // in the Firebase console. Failure here never blocks login.
  void _saveProfile(User? user, {String? name, bool isNew = false}) {
    if (user == null) return;
    final data = <String, dynamic>{
      'name': (name ?? user.displayName ?? '').trim(),
      'email': user.email ?? '',
      'lastLogin': FieldValue.serverTimestamp(),
      if (isNew) 'createdAt': FieldValue.serverTimestamp(),
    };
    unawaited(_db
        .collection('users')
        .doc(user.uid)
        .set(data, SetOptions(merge: true))
        .catchError((Object _) {}));
  }
}
