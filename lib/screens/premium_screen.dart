import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class PremiumScreen extends StatelessWidget {
  const PremiumScreen({
    super.key,
    required this.isPremium,
  });

  final bool isPremium;

  static const _monthlyPrice = r'$4.99/month';

  static const _features = [
    _PremiumFeature(
      icon: Icons.article_outlined,
      title: 'Premium Fishing Reports',
      description:
          'Unlock detailed outlooks, solunar timing, and species-specific guidance.',
    ),
    _PremiumFeature(
      icon: Icons.wb_cloudy_outlined,
      title: 'Extended Weather Forecast',
      description: 'See a full 7-day marine forecast tailored to your Home Waters.',
    ),
    _PremiumFeature(
      icon: Icons.waves_outlined,
      title: 'Advanced Tide Outlook',
      description:
          'Access extended tide charts, windows, and movement predictions.',
    ),
    _PremiumFeature(
      icon: Icons.notifications_active_outlined,
      title: 'Smart Condition Alerts',
      description:
          'Get notified when bite scores, tides, and weather align for your area.',
    ),
    _PremiumFeature(
      icon: Icons.widgets_outlined,
      title: 'Home Screen Widgets',
      description: 'Quick-glance tides, score, and conditions from your home screen.',
    ),
    _PremiumFeature(
      icon: Icons.bookmark_border_outlined,
      title: 'Saved Areas',
      description: 'Save and switch between multiple Home Waters locations.',
    ),
    _PremiumFeature(
      icon: Icons.block_outlined,
      title: 'Ad-Free Experience',
      description: 'Enjoy KTT Fishing without promotional interruptions.',
    ),
    _PremiumFeature(
      icon: Icons.rocket_launch_outlined,
      title: 'Early Access Features',
      description: 'Try new KTT tools and reports before public release.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('KTT Premium'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF0A2F45), AppColors.oceanMid, Color(0xFF16627F)],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.sand.withValues(alpha: 0.35)),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.workspace_premium_rounded,
                  color: AppColors.sand.withValues(alpha: 0.95),
                  size: 48,
                ),
                const SizedBox(height: 14),
                const Text(
                  'Fish smarter with KTT Premium',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  isPremium
                      ? 'You have premium access enabled.'
                      : 'Unlock deeper reports, forecasts, and alerts.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.foam, height: 1.45),
                ),
                const SizedBox(height: 18),
                Text(
                  _monthlyPrice,
                  style: const TextStyle(
                    color: AppColors.sand,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.sand.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Text(
                    'Billing — Coming Soon',
                    style: TextStyle(
                      color: AppColors.sand,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          for (final feature in _features) ...[
            _FeatureTile(feature: feature, unlocked: isPremium),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: null,
            child: const Text('Subscribe — Coming Soon'),
          ),
          const SizedBox(height: 8),
          const Text(
            'App Store, Google Play, and Stripe billing are not connected yet.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _PremiumFeature {
  const _PremiumFeature({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;
}

class _FeatureTile extends StatelessWidget {
  const _FeatureTile({
    required this.feature,
    required this.unlocked,
  });

  final _PremiumFeature feature;
  final bool unlocked;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.oceanSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: unlocked
              ? AppColors.success.withValues(alpha: 0.35)
              : AppColors.oceanLight.withValues(alpha: 0.4),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.aqua.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(feature.icon, color: AppColors.aquaBright, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        feature.title,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Icon(
                      unlocked ? Icons.check_circle : Icons.lock_outline,
                      color: unlocked ? AppColors.success : AppColors.sand,
                      size: 18,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  feature.description,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
