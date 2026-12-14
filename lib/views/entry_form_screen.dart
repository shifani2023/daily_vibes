import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../controllers/journal_controller.dart';
import '../models/journal_entry.dart';
import '../utils/constants.dart';
import '../widgets/mood_selector.dart';

class EntryFormScreen extends StatefulWidget {
  final JournalEntry? entry; // null = add new, not null = edit
  final DateTime? initialDate; // used when adding to a chosen day
  const EntryFormScreen({super.key, this.entry, this.initialDate});

  @override
  State<EntryFormScreen> createState() => _EntryFormScreenState();
}

class _EntryFormScreenState extends State<EntryFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _contentCtrl = TextEditingController();
  final _picker = ImagePicker();

  String _category = 'Movie';
  int _mood = 3;
  DateTime _date = DateTime.now();
  Uint8List? _imageBytes;
  String? _imageBase64;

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
      _imageBase64 = e.imageBase64;
      _imageBytes = e.imageBytes;
    } else if (widget.initialDate != null) {
      final d = widget.initialDate!;
      final now = DateTime.now();
      _date = DateTime(d.year, d.month, d.day, now.hour, now.minute, now.second);
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _contentCtrl.dispose();
    super.dispose();
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      // Resize and compress so the photo is small enough to store and sync
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 55,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      final encoded = base64Encode(bytes);
      if (!mounted) return;
      if (encoded.length > 700000) {
        _showMessage('That photo is too large. Please choose a smaller one.');
        return;
      }
      setState(() {
        _imageBytes = bytes;
        _imageBase64 = encoded;
      });
    } catch (_) {
      if (!mounted) return;
      _showMessage('Could not load the photo. Please try again.');
    }
  }

  void _chooseImageSource() {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from gallery'),
              onTap: () {
                Navigator.pop(ctx);
                _pickImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Take a photo'),
              onTap: () {
                Navigator.pop(ctx);
                _pickImage(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _date = DateTime(picked.year, picked.month, picked.day,
          _date.hour, _date.minute, _date.second));
    }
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
      imageBase64: _imageBase64,
    );
    controller.saveEntry(entry);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Entry saved. It syncs automatically.')),
    );
    Navigator.pop(context);
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(text,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
      );

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.entry != null;
    return Scaffold(
      backgroundColor: AppConstants.background,
      appBar: AppBar(
        title: Text(isEdit ? 'Edit entry' : 'New entry',
            style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: AppConstants.background,
        surfaceTintColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ---------- Photo ----------
              if (_imageBytes != null)
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Image.memory(
                        _imageBytes!,
                        height: 200,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        gaplessPlayback: true,
                      ),
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: CircleAvatar(
                        backgroundColor: Colors.black54,
                        child: IconButton(
                          icon: const Icon(Icons.close, color: Colors.white),
                          onPressed: () => setState(() {
                            _imageBytes = null;
                            _imageBase64 = null;
                          }),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 8,
                      right: 8,
                      child: FilledButton.tonalIcon(
                        onPressed: _chooseImageSource,
                        icon: const Icon(Icons.swap_horiz),
                        label: const Text('Change'),
                      ),
                    ),
                  ],
                )
              else
                InkWell(
                  onTap: _chooseImageSource,
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    height: 140,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: AppConstants.primary.withValues(alpha: 0.4),
                          width: 1.5),
                    ),
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_a_photo_outlined,
                            size: 36, color: AppConstants.primary),
                        SizedBox(height: 8),
                        Text('Add a photo (optional)',
                            style: TextStyle(color: AppConstants.primary)),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 20),

              // ---------- Text fields ----------
              TextFormField(
                controller: _titleCtrl,
                textCapitalization: TextCapitalization.sentences,
                decoration: AppConstants.inputDec(
                    'Title', Icons.title,
                    hint: 'e.g. Watched Inception'),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Please enter a title'
                    : null,
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration:
                    AppConstants.inputDec('Category', Icons.category_outlined),
                items: AppConstants.categories
                    .map((c) => DropdownMenuItem(
                          value: c,
                          child: Row(
                            children: [
                              Icon(AppConstants.iconFor(c),
                                  size: 20, color: AppConstants.colorFor(c)),
                              const SizedBox(width: 10),
                              Text(c),
                            ],
                          ),
                        ))
                    .toList(),
                onChanged: (v) => setState(() => _category = v ?? 'Other'),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _contentCtrl,
                maxLines: 5,
                textCapitalization: TextCapitalization.sentences,
                decoration: AppConstants.inputDec('How was it?', null,
                    hint: 'Write about your day...'),
                validator: (v) => (v == null || v.trim().length < 5)
                    ? 'Write at least 5 characters'
                    : null,
              ),
              const SizedBox(height: 22),

              // ---------- Mood ----------
              _label('How did you feel?'),
              MoodSelector(
                value: _mood,
                onChanged: (m) => setState(() => _mood = m),
              ),
              const SizedBox(height: 22),

              // ---------- Date ----------
              OutlinedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.calendar_today_outlined),
                label: Text('Date: ${AppConstants.formatDate(_date)}'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
              ),
              const SizedBox(height: 24),

              SizedBox(
                height: 52,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppConstants.primary,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: _save,
                  child: Text(isEdit ? 'Save changes' : 'Save entry',
                      style: const TextStyle(fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
