import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/journal_controller.dart';
import '../models/journal_entry.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<JournalController>().start();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<JournalController>(
      builder: (context, c, child) {
        return Scaffold(
          appBar: AppBar(title: const Text('Daily Vibes')),
          body: c.isLoading
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  children: [
                    if (c.errorMessage != null)
                      Text(c.errorMessage!,
                          style: const TextStyle(color: Colors.red)),
                    Text('Entries: ${c.totalEntries}'),
                    Text(c.hasPendingWrites
                        ? 'Waiting to sync...'
                        : 'All synced'),
                    Expanded(
                      child: ListView(
                        children: c.entries
                            .map((e) => ListTile(
                                  title: Text(e.title),
                                  subtitle: Text(e.category),
                                  trailing: Icon(e.isPending
                                      ? Icons.cloud_upload
                                      : Icons.cloud_done),
                                ))
                            .toList(),
                      ),
                    ),
                  ],
                ),
          floatingActionButton: FloatingActionButton(
            onPressed: () {
              c.saveEntry(JournalEntry(
                id: c.newId(),
                title: 'Test entry',
                content: 'Hello Firebase',
                mood: 4,
                category: 'Movie',
                date: DateTime.now(),
              ));
            },
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }
}