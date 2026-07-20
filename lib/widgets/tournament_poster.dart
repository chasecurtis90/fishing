import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class TournamentPoster extends StatelessWidget {
  const TournamentPoster({
    super.key,
    required this.posterUrl,
    this.height = 220,
    this.onTap,
    this.borderRadius = const BorderRadius.vertical(top: Radius.circular(16)),
  });

  final String posterUrl;
  final double height;
  final VoidCallback? onTap;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    final content = posterUrl.isEmpty
        ? Container(
            height: height,
            decoration: BoxDecoration(
              borderRadius: borderRadius,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.oceanMid,
                  AppColors.aqua.withValues(alpha: 0.35),
                ],
              ),
            ),
            child: const Center(
              child: Icon(
                Icons.emoji_events_rounded,
                color: AppColors.sand,
                size: 56,
              ),
            ),
          )
        : ClipRRect(
            borderRadius: borderRadius,
            child: Image.network(
              posterUrl,
              height: height,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                height: height,
                color: AppColors.oceanMid,
                child: const Center(
                  child: Icon(
                    Icons.image_not_supported_outlined,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          );

    if (onTap == null) return content;
    return GestureDetector(onTap: onTap, child: content);
  }
}
