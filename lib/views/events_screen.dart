import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/event_controller.dart';
import '../models/event_item.dart';
import '../utils/constants.dart';
import '../utils/dialogs.dart';
import '../widgets/empty_state.dart';
import '../widgets/event_card.dart';
import '../widgets/image_background.dart';
import '../widgets/label_panel.dart';
import 'event_form_screen.dart';

// The Events tab: upcoming and past events with add / edit / delete.
class EventsScreen extends StatelessWidget {
  const EventsScreen({super.key});

  void _edit(BuildContext context, EventItem e) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => EventFormScreen(event: e)),
    );
  }

  Future<void> _delete(BuildContext context, EventItem e) async {
    final controller = context.read<EventController>();
    final ok = await confirmDialog(
      context,
      title: 'Delete event?',
      message: 'Delete "${e.title}"? This cannot be undone.',
      confirmLabel: 'Delete',
    );
    if (ok) controller.deleteEvent(e.id);
  }

  Widget _section(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 10),
      child: Align(
        alignment: Alignment.centerLeft,
        child: LabelPanel(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(text, style: AppConstants.photoText(size: 16, bold: true)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<EventController>();
    final upcoming = c.upcoming;
    final past = c.past;

    return ImageBackground(
      image: AppConstants.imgJournal,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                  16, MediaQuery.of(context).padding.top + 16, 16, 12),
              child: LabelPanel(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(Icons.event_rounded, color: Colors.white),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Events',
                              style:
                                  AppConstants.photoText(size: 22, bold: true)),
                          const SizedBox(height: 2),
                          Text('${upcoming.length} upcoming',
                              style: AppConstants.photoText()),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: c.all.isEmpty
                  ? const EmptyState(
                      icon: Icons.event_available_rounded,
                      title: 'No events yet',
                      subtitle:
                          'Tap New event to add a show, party, outing or special day.',
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                      children: [
                        if (upcoming.isNotEmpty) _section('Upcoming'),
                        ...upcoming.map((e) => EventCard(
                              event: e,
                              onTap: () => _edit(context, e),
                              onEdit: () => _edit(context, e),
                              onDelete: () => _delete(context, e),
                            )),
                        if (past.isNotEmpty) _section('Past'),
                        ...past.map((e) => EventCard(
                              event: e,
                              onTap: () => _edit(context, e),
                              onEdit: () => _edit(context, e),
                              onDelete: () => _delete(context, e),
                            )),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}