import 'package:flutter/material.dart';

class MoodSelector extends StatelessWidget {
  final int value; // 1 to 5
  final ValueChanged<int> onChanged;

  const MoodSelector({
    super.key,
    required this.value,
    required this.onChanged,
  });

  static const List<String> emojis = ['😞', '🙁', '😐', '🙂', '😄'];

  static String emojiFor(int mood) =>
      emojis[(mood.clamp(1, 5)) - 1];

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(5, (i) {
        final selected = value == i + 1;
        return GestureDetector(
          onTap: () => onChanged(i + 1),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: selected ? color.primaryContainer : Colors.transparent,
              border: Border.all(
                color: selected ? color.primary : Colors.grey.shade300,
                width: selected ? 2 : 1,
              ),
            ),
            child: Text(
              emojis[i],
              style: TextStyle(fontSize: selected ? 34 : 28),
            ),
          ),
        );
      }),
    );
  }
}