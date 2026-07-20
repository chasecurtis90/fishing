import 'package:flutter/material.dart';

import '../models/feed_media_attachment.dart';
import '../theme/app_colors.dart';

/// Renders a feed post image from a network URL or local placeholder URI.
class FeedPostImage extends StatelessWidget {
  const FeedPostImage({
    super.key,
    required this.imageUrl,
    this.height,
    this.width,
    this.borderRadius = 12,
    this.fit = BoxFit.cover,
    this.onTap,
  });

  final String imageUrl;
  final double? height;
  final double? width;
  final double borderRadius;
  final BoxFit fit;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final child = ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: SizedBox(
        height: height,
        width: width,
        child: _FeedPostImageBody(imageUrl: imageUrl, fit: fit),
      ),
    );

    if (onTap == null) return child;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(borderRadius),
        child: child,
      ),
    );
  }
}

class _FeedPostImageBody extends StatelessWidget {
  const _FeedPostImageBody({
    required this.imageUrl,
    required this.fit,
  });

  final String imageUrl;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    if (FeedMediaUri.isLocalPlaceholder(imageUrl)) {
      return _LocalPlaceholderImage(
        placeholderKey: FeedMediaUri.placeholderKey(imageUrl) ?? 'catch-1',
      );
    }

    return Image.network(
      imageUrl,
      fit: fit,
      gaplessPlayback: true,
      filterQuality: FilterQuality.medium,
      semanticLabel: 'Fishing catch photo',
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Container(
          color: AppColors.oceanMid,
          alignment: Alignment.center,
          child: const SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        return Container(
          color: AppColors.oceanMid,
          alignment: Alignment.center,
          child: const Icon(
            Icons.broken_image_outlined,
            color: AppColors.textSecondary,
          ),
        );
      },
    );
  }
}

class _LocalPlaceholderImage extends StatelessWidget {
  const _LocalPlaceholderImage({required this.placeholderKey});

  final String placeholderKey;

  static const _palette = [
    (Color(0xFF0E3A52), Color(0xFF1A5F7A), Icons.set_meal_outlined),
    (Color(0xFF103F4A), Color(0xFF16627F), Icons.phishing_outlined),
    (Color(0xFF123648), Color(0xFF1B7088), Icons.waves_outlined),
    (Color(0xFF0F3348), Color(0xFF155A72), Icons.sailing_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    final index = placeholderKey.hashCode.abs() % _palette.length;
    final (top, bottom, icon) = _palette[index];

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [top, bottom],
        ),
      ),
      alignment: Alignment.center,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: AppColors.sand.withValues(alpha: 0.9), size: 36),
          const SizedBox(height: 8),
          Text(
            'Catch Photo',
            style: TextStyle(
              color: AppColors.foam.withValues(alpha: 0.85),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
