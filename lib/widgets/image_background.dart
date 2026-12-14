import 'package:flutter/material.dart';
import '../utils/constants.dart';

// Puts a photo behind a whole screen (no colour tint)
class ImageBackground extends StatelessWidget {
  final String image;
  final Widget child;

  const ImageBackground({super.key, required this.image, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(
          child: Image.asset(
            image,
            fit: BoxFit.cover,
            cacheWidth: 1080,
            errorBuilder: (context, error, stack) => Container(
              decoration:
                  const BoxDecoration(gradient: AppConstants.mainGradient),
            ),
          ),
        ),
        child,
      ],
    );
  }
}
