import 'package:flutter/material.dart';

class AppConstants {
  // ---- Colours ----
  static const Color primary = Color(0xFF5B3FD9);
  static const Color background = Color(0xFFF7F5FF);
  static const LinearGradient mainGradient = LinearGradient(
    colors: [Color(0xFF5B3FD9), Color(0xFFB04DF6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ---- Categories ----
  static const List<String> categories = [
    'Movie', 'Music', 'Food', 'Outing', 'Workout', 'Game', 'Other'
  ];

  static const Map<String, IconData> categoryIcons = {
    'Movie': Icons.movie_rounded,
    'Music': Icons.music_note_rounded,
    'Food': Icons.restaurant_rounded,
    'Outing': Icons.park_rounded,
    'Workout': Icons.fitness_center_rounded,
    'Game': Icons.sports_esports_rounded,
    'Other': Icons.auto_awesome_rounded,
  };

  static const Map<String, Color> categoryColors = {
    'Movie': Color(0xFFE91E63),
    'Music': Color(0xFF7C4DFF),
    'Food': Color(0xFFFF9800),
    'Outing': Color(0xFF26A69A),
    'Workout': Color(0xFF42A5F5),
    'Game': Color(0xFF5C6BC0),
    'Other': Color(0xFF8D6E63),
  };

  static IconData iconFor(String c) =>
      categoryIcons[c] ?? Icons.auto_awesome_rounded;
  static Color colorFor(String c) =>
      categoryColors[c] ?? const Color(0xFF8D6E63);

  // ---- Moods ----
  static const List<String> moodEmojis = ['😞', '🙁', '😐', '🙂', '😄'];
  static const List<String> moodLabels = ['Awful', 'Bad', 'Okay', 'Good', 'Great'];

  static String emojiFor(int m) => moodEmojis[m.clamp(1, 5) - 1];
  static String labelFor(int m) => moodLabels[m.clamp(1, 5) - 1];

  // ---- Dates ----
  static String formatDate(DateTime d) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }

  // ---- Text field style ----
  static InputDecoration inputDec(String label, IconData? icon,
      {String? hint, Widget? suffix}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: icon == null ? null : Icon(icon),
      suffixIcon: suffix,
      filled: true,
      fillColor: const Color(0xFFF1EEFF),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: primary, width: 1.5),
      ),
    );
  }
}
