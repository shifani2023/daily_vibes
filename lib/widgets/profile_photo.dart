import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../utils/constants.dart';

// CUSTOM COMPONENT: round profile picture. Tap it to choose a photo
// from the phone gallery or camera. Saved in users/{uid} as base64 text.
class ProfilePhoto extends StatelessWidget {
  final double radius;
  const ProfilePhoto({super.key, this.radius = 50});

  DocumentReference<Map<String, dynamic>>? get _doc {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return null;
    return FirebaseFirestore.instance.collection('users').doc(uid);
  }

  Future<void> _pick(BuildContext context, ImageSource source) async {
    final messenger = ScaffoldMessenger.of(context);
    final doc = _doc;
    if (doc == null) return;
    try {
      final picked = await ImagePicker().pickImage(
        source: source,
        maxWidth: 400,
        maxHeight: 400,
        imageQuality: 60,
      );
      if (picked == null) return; // user cancelled
      final bytes = await picked.readAsBytes();
      // Not awaited, so it also works offline
      doc.set({'photoBase64': base64Encode(bytes)}, SetOptions(merge: true));
      messenger.showSnackBar(
          const SnackBar(content: Text('Profile picture updated')));
    } catch (_) {
      messenger.showSnackBar(
          const SnackBar(content: Text('Could not pick the photo')));
    }
  }

  void _remove() {
    _doc?.set({'photoBase64': FieldValue.delete()}, SetOptions(merge: true));
  }

  void _showOptions(BuildContext context, bool hasPhoto) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from gallery'),
              onTap: () {
                Navigator.pop(ctx);
                _pick(context, ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Take a photo'),
              onTap: () {
                Navigator.pop(ctx);
                _pick(context, ImageSource.camera);
              },
            ),
            if (hasPhoto)
              ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.red),
                title: const Text('Remove photo',
                    style: TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pop(ctx);
                  _remove();
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final doc = _doc;
    final name = FirebaseAuth.instance.currentUser?.displayName ?? '';
    final initial = name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: doc?.snapshots(),
      builder: (context, snap) {
        final data = snap.data?.data();
        final b64 = data?['photoBase64'] as String?;
        final hasPhoto = b64 != null && b64.isNotEmpty;

        return GestureDetector(
          onTap: () => _showOptions(context, hasPhoto),
          child: Stack(
            children: [
              CircleAvatar(
                radius: radius,
                backgroundColor: AppConstants.primary,
                backgroundImage:
                    hasPhoto ? MemoryImage(base64Decode(b64)) : null,
                child: hasPhoto
                    ? null
                    : Text(initial,
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: radius * 0.8,
                            fontWeight: FontWeight.bold)),
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: CircleAvatar(
                  radius: radius * 0.3,
                  backgroundColor: Colors.white,
                  child: Icon(Icons.camera_alt_rounded,
                      size: radius * 0.35, color: AppConstants.primary),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}