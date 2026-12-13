import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/journal_controller.dart';
import '../widgets/entry_card.dart';
import 'entry_form_screen.dart';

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
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text(c.errorMessage!,
                            style: const TextStyle(color: Colors.red)),
                      ),
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Text(
                        '${c.totalEntries} entries  •  '
                        '${c.hasPendingWrites ? "Waiting to sync..." : "All synced"}',
                      ),
                    ),
                    Expanded(
                      child: c.entries.isEmpty
                          ? const Center(child: Text('No entries yet. Tap +'))
                          : ListView.builder(
                              itemCount: c.entries.length,
                              itemBuilder: (context, i) {
                                final e = c.entries[i];
                                return EntryCard(
                                  entry: e,
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => EntryFormScreen(entry: e),
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const EntryFormScreen()),
            ),
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }
}