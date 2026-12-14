import 'package:flutter/material.dart';
import '../utils/constants.dart';

// CUSTOM COMPONENT: row of tappable mood emojis
class MoodSelector extends StatelessWidget {
  final int value; // 1 to 5
  final ValueChanged<int> onChanged;

  const MoodSelector({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(5, (i) {
        final selected = value == i + 1;
        return GestureDetector(
          onTap: () => onChanged(i + 1),
          child: Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected
                      ? AppConstants.primary.withValues(alpha: 0.15)
                      : Colors.white,
                  border: Border.all(
                    color: selected
                        ? AppConstants.primary
                        : Colors.grey.shade300,
                    width: selected ? 2 : 1,
                  ),
                ),
                child: Text(
                  AppConstants.moodEmojis[i],
                  style: TextStyle(fontSize: selected ? 34 : 28),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                AppConstants.moodLabels[i],
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                  color: selected ? AppConstants.primary : Colors.grey,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
