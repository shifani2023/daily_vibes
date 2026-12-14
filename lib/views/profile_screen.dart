import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/auth_controller.dart';
import '../controllers/journal_controller.dart';
import '../utils/constants.dart';
import '../utils/dialogs.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<JournalController>();
    final user = FirebaseAuth.instance.currentUser;
    final name = (user?.displayName ?? '').trim();
    final email = user?.email ?? '';
    final initial = name.isNotEmpty
        ? name[0].toUpperCase()
        : (email.isNotEmpty ? email[0].toUpperCase() : '?');

    String status;
    String detail;
    IconData statusIcon;
    Color statusColor;
    if (c.hasPendingWrites) {
      status = 'Changes waiting to sync';
      detail = 'Your latest changes are saved on this phone and will upload automatically when you are online.';
      statusIcon = Icons.cloud_upload_outlined;
      statusColor = Colors.orange;
    } else if (c.isFromCache) {
      status = 'Offline mode';
      detail = 'You are seeing data saved on this phone. You can keep adding and editing entries.';
      statusIcon = Icons.cloud_off_outlined;
      statusColor = Colors.blueGrey;
    } else {
      status = 'All changes synced';
      detail = 'Everything on this phone matches the cloud.';
      statusIcon = Icons.cloud_done_outlined;
      statusColor = Colors.green;
    }

    return Scaffold(
      backgroundColor: AppConstants.background,
      appBar: AppBar(
        title: const Text('Profile',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: AppConstants.background,
        surfaceTintColor: Colors.transparent,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: AppConstants.mainGradient,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: Colors.white,
                  child: Text(initial,
                      style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: AppConstants.primary)),
                ),
                const SizedBox(height: 12),
                Text(name.isEmpty ? 'Daily Vibes user' : name,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(email, style: const TextStyle(color: Colors.white70)),
                const SizedBox(height: 12),
                Text('${c.totalEntries} journal entries',
                    style: const TextStyle(color: Colors.white)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            elevation: 0,
            color: Colors.white,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(statusIcon, color: statusColor, size: 32),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Sync status',
                            style: TextStyle(color: Colors.grey)),
                        Text(status,
                            style: const TextStyle(
                                fontSize: 17, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text(detail,
                            style: TextStyle(color: Colors.grey.shade700)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 52,
            child: OutlinedButton.icon(
              onPressed: () async {
                final journal = context.read<JournalController>();
                final auth = context.read<AuthController>();
                final ok = await confirmDialog(
                  context,
                  title: 'Log out?',
                  message: 'Your entries stay safe in your account.',
                  confirmLabel: 'Log out',
                  danger: false,
                );
                if (!ok) return;
                journal.stop();
                await auth.logout();
              },
              icon: const Icon(Icons.logout),
              label: const Text('Log out'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: const BorderSide(color: Colors.red),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
