import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/event_controller.dart';
import '../models/event_item.dart';
import '../utils/constants.dart';

// Add a new event, or edit an existing one when [event] is given.
class EventFormScreen extends StatefulWidget {
  final EventItem? event;
  const EventFormScreen({super.key, this.event});

  @override
  State<EventFormScreen> createState() => _EventFormScreenState();
}

class _EventFormScreenState extends State<EventFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  String _type = EventItem.types.first;
  DateTime _date = DateTime.now();

  bool get _isEditing => widget.event != null;

  @override
  void initState() {
    super.initState();
    final e = widget.event;
    if (e != null) {
      _titleCtrl.text = e.title;
      _notesCtrl.text = e.notes;
      _type = e.type;
      _date = e.date;
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = picked);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final controller = context.read<EventController>();
    final day = DateTime(_date.year, _date.month, _date.day);
    if (_isEditing) {
      controller.updateEvent(widget.event!.copyWith(
        title: _titleCtrl.text.trim(),
        type: _type,
        notes: _notesCtrl.text.trim(),
        date: day,
      ));
    } else {
      controller.addEvent(
        title: _titleCtrl.text.trim(),
        type: _type,
        date: day,
        notes: _notesCtrl.text.trim(),
      );
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit event' : 'New event'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleCtrl,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Event title',
                hintText: 'e.g. Movie night, Sara\'s birthday party',
                border: OutlineInputBorder(),
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Please enter a title'
                  : null,
            ),
            const SizedBox(height: 16),
            const Text('Type', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: EventItem.types.map((t) {
                final color = EventItem.colorFor(t);
                final selected = _type == t;
                return ChoiceChip(
                  avatar: Icon(EventItem.iconFor(t),
                      size: 18, color: selected ? Colors.white : color),
                  label: Text(t),
                  selected: selected,
                  selectedColor: color,
                  labelStyle:
                      TextStyle(color: selected ? Colors.white : Colors.black),
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _type = t),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            const Text('Date', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.calendar_today_outlined),
              label: Text(AppConstants.formatDate(_date)),
              style: OutlinedButton.styleFrom(
                alignment: Alignment.centerLeft,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notesCtrl,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                hintText: 'Time, place, who is coming...',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 50,
              child: FilledButton.icon(
                onPressed: _save,
                style: FilledButton.styleFrom(
                    backgroundColor: AppConstants.primary),
                icon: const Icon(Icons.check),
                label: Text(_isEditing ? 'Save changes' : 'Add event'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}