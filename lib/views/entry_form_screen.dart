import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/journal_controller.dart';
import '../models/journal_entry.dart';
import '../widgets/mood_selector.dart';

class EntryFormScreen extends StatefulWidget {
  final JournalEntry? entry; // null = add, not null = edit
  const EntryFormScreen({super.key, this.entry});

  @override
  State<EntryFormScreen> createState() => _EntryFormScreenState();
}

class _EntryFormScreenState extends State<EntryFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _contentCtrl = TextEditingController();
  final List<String> _categories = [
    'Movie', 'Music', 'Food', 'Outing', 'Workout', 'Game', 'Other'
  ];
  String _category = 'Movie';
  int _mood = 3;
  DateTime _date = DateTime.now();

  @override
  void initState() {
    super.initState();
    final e = widget.entry;
    if (e != null) {
      _titleCtrl.text = e.title;
      _contentCtrl.text = e.content;
      _category = e.category;
      _mood = e.mood;
      _date = e.date;
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _contentCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _date = picked);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final controller = context.read<JournalController>();
    final entry = JournalEntry(
      id: widget.entry?.id ?? controller.newId(),
      title: _titleCtrl.text.trim(),
      content: _contentCtrl.text.trim(),
      mood: _mood,
      category: _category,
      date: _date,
    );
    controller.saveEntry(entry);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Entry saved. It will sync automatically.')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.entry != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Entry' : 'New Entry')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Title (e.g. Watched Inception)',
                  prefixIcon: Icon(Icons.title),
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Please enter a title'
                    : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  prefixIcon: Icon(Icons.category),
                  border: OutlineInputBorder(),
                ),
                items: _categories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setState(() => _category = v ?? 'Other'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _contentCtrl,
                maxLines: 5,
                decoration: const InputDecoration(
                  labelText: 'How was it?',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().length < 5)
                    ? 'Write at least 5 characters'
                    : null,
              ),
              const SizedBox(height: 20),
              const Text('How did you feel?',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              MoodSelector(
                value: _mood,
                onChanged: (m) => setState(() => _mood = m),
              ),
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.calendar_today),
                label: Text('Date: ${_date.day}/${_date.month}/${_date.year}'),
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: _save,
                  child: Text(isEdit ? 'UPDATE ENTRY' : 'SAVE ENTRY'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}