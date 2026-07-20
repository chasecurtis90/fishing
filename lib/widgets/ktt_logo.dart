import 'package:flutter/material.dart';

/// Centered KTT brand logo used across splash, login, home, and drawer.
class KttLogo extends StatelessWidget {
  const KttLogo({
    super.key,
    required this.size,
    this.showGlow = false,
  });

  final double size;
  final bool showGlow;

  static const assetPath = 'assets/images/ktt_logo.png';

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(
      assetPath,
      width: size,
      height: size,
      fit: BoxFit.contain,
    );

    if (!showGlow) {
      return Center(child: image);
    }

    return Center(
      child: Container(
        padding: EdgeInsets.all(size * 0.12),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: size * 0.35,
              spreadRadius: size * 0.04,
            ),
          ],
        ),
        child: image,
      ),
    );
  }
}
