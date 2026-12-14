import 'package:flutter/material.dart';

// A soft grey panel with a small shadow that sits behind white text,
// so the text is easy to read on top of a photo
class LabelPanel extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const LabelPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.grey.shade800.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}
