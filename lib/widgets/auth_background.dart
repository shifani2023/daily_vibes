import 'package:flutter/material.dart';
import '../utils/constants.dart';
import 'label_panel.dart';

// Gradient background (with an optional photo) for login and register
class AuthBackground extends StatelessWidget {
  final Widget child;
  final String? image; // optional photo behind everything
  const AuthBackground({super.key, required this.child, this.image});

  @override
  Widget build(BuildContext context) {
    final img = image;
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: AppConstants.mainGradient,
        image: img == null
            ? null
            : DecorationImage(image: AssetImage(img), fit: BoxFit.cover),
      ),
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: child,
          ),
        ),
      ),
    );
  }
}

class AuthHeader extends StatelessWidget {
  final String subtitle;
  const AuthHeader({super.key, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        LabelPanel(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 18),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.auto_stories_rounded,
                    size: 40, color: Colors.white),
              ),
              const SizedBox(height: 10),
              Text('Daily Vibes',
                  style: AppConstants.photoText(size: 32, bold: true)),
              const SizedBox(height: 4),
              Text(subtitle, style: AppConstants.photoText()),
            ],
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
flutter q