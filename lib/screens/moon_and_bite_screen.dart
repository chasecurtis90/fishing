import 'package:flutter/material.dart';

import '../models/fishing_score.dart';
import '../models/moon_and_bite_snapshot.dart';
import '../models/moon_data.dart';
import '../models/user_profile.dart';
import '../services/fishing_score_service.dart';
import '../theme/app_colors.dart';
import '../utils/error_messages.dart';
import '../widgets/app_state_views.dart';

class MoonAndBiteScreen extends StatelessWidget {
  const MoonAndBiteScreen({
    super.key,
    required this.profile,
    required this.fishingScoreService,
  });

  final UserProfile profile;
  final FishingScoreService fishingScoreService;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Moon & Bite'),
      ),
      body: StreamBuilder<MoonAndBiteSnapshot?>(
        stream: fishingScoreService.watchMoonAndBite(profile),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const AppLoadingView(message: 'Loading moon and bite data…');
          }

          if (snapshot.hasError) {
            return AppErrorState(
              message: ErrorMessages.network(snapshot.error),
            );
          }

          final data = snapshot.data;
          if (data == null) {
            return _EmptyState(areaName: profile.homeAreaFull);
          }

          final moon = data.moon;
          final score = data.fishingScore;

          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Text(
                profile.homeAreaFull,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 6),
              const Text(
                'Moon phase and bite outlook',
                style: TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 24),
              _MoonCard(moon: moon),
              const SizedBox(height: 16),
              _ScoreCard(score: score),
              const SizedBox(height: 12),
              _InfoCard(
                title: 'Why this rating',
                icon: Icons.info_outline,
                child: Text(
                  score.explanation,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    height: 1.45,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _InfoCard(
                title: 'Best Bite Window',
                icon: Icons.schedule_outlined,
                child: Text(
                  score.bestBiteWindow,
                  style: const TextStyle(
                    color: AppColors.sand,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _InfoCard(
                title: 'Recommended Species',
                icon: Icons.set_meal_outlined,
                child: Text(
                  score.recommendedSpecies.join(', '),
                  style: const TextStyle(
                    color: AppColors.aquaBright,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Updated · ${_formatUpdatedAt(score.updatedAt)}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  static String _formatUpdatedAt(DateTime time) {
    return '${MoonData.formatTime(time)} · ${time.month}/${time.day}/${time.year}';
  }
}

class _MoonCard extends StatelessWidget {
  const _MoonCard({required this.moon});

  final MoonData moon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.oceanMid, AppColors.oceanSurface],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.sand.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.sand.withValues(alpha: 0.95),
                  AppColors.sand.withValues(alpha: 0.2),
                  Colors.transparent,
                ],
                stops: const [0.35, 0.7, 1.0],
              ),
              border: Border.all(color: AppColors.sand.withValues(alpha: 0.45)),
            ),
            child: Icon(
              _moonIcon(moon.iconKey),
              color: AppColors.sand,
              size: 34,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  moon.phaseName,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  moon.illuminationLabel,
                  style: const TextStyle(color: AppColors.foam, fontSize: 14),
                ),
                const SizedBox(height: 10),
                Text(
                  'Moonrise ${MoonData.formatTime(moon.moonrise)}',
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                ),
                Text(
                  'Moonset ${MoonData.formatTime(moon.moonset)}',
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _moonIcon(String iconKey) {
    return switch (iconKey) {
      'new_moon' => Icons.brightness_2,
      'waxing_crescent' => Icons.brightness_3,
      'first_quarter' => Icons.brightness_4,
      'waxing_gibbous' => Icons.brightness_5,
      'full_moon' => Icons.brightness_6,
      'waning_gibbous' => Icons.brightness_5,
      'last_quarter' => Icons.brightness_4,
      'waning_crescent' => Icons.brightness_3,
      _ => Icons.nightlight_round,
    };
  }
}

class _ScoreCard extends StatelessWidget {
  const _ScoreCard({required this.score});

  final FishingScore score;

  @override
  Widget build(BuildContext context) {
    final ratingColor = _ratingColor(score.ratingText);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            ratingColor.withValues(alpha: 0.18),
            AppColors.oceanSurface,
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ratingColor.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 88,
            height: 88,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 88,
                  height: 88,
                  child: CircularProgressIndicator(
                    value: score.score / 10,
                    strokeWidth: 8,
                    backgroundColor: AppColors.oceanMid,
                    color: ratingColor,
                    strokeCap: StrokeCap.round,
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      score.scoreLabel,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text(
                      '/ 10',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Today's Fishing Score",
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  score.ratingText,
                  style: TextStyle(
                    color: ratingColor,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _ratingColor(String rating) {
    return switch (rating) {
      'Excellent' => AppColors.success,
      'Good' => AppColors.aquaBright,
      'Fair' => AppColors.sand,
      _ => AppColors.textSecondary,
    };
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.oceanSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.oceanLight.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.aqua, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.areaName});

  final String areaName;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.nightlight_outlined,
              size: 56,
              color: AppColors.sand.withValues(alpha: 0.8),
            ),
            const SizedBox(height: 20),
            const Text(
              'No bite data available',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'We could not build a moon and bite outlook for $areaName yet.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary, height: 1.45),
            ),
          ],
        ),
      ),
    );
  }
}

