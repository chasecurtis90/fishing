import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'dashboard_card.dart';

/// Gates premium content behind [isPremium] with a polished locked card fallback.
class PremiumGate extends StatelessWidget {
  const PremiumGate({
    super.key,
    required this.isPremium,
    required this.title,
    required this.lockedMessage,
    required this.child,
    this.previewText,
    this.onViewPremium,
    this.onPreview,
  });

  final bool isPremium;
  final String title;
  final String lockedMessage;
  final String? previewText;
  final Widget child;
  final VoidCallback? onViewPremium;
  final VoidCallback? onPreview;

  @override
  Widget build(BuildContext context) {
    if (isPremium) {
      return child;
    }

    return _PremiumLockedCard(
      title: title,
      message: lockedMessage,
      previewText: previewText,
      onViewPremium: onViewPremium,
      onPreview: onPreview,
    );
  }
}

class _PremiumLockedCard extends StatelessWidget {
  const _PremiumLockedCard({
    required this.title,
    required this.message,
    this.previewText,
    this.onViewPremium,
    this.onPreview,
  });

  final String title;
  final String message;
  final String? previewText;
  final VoidCallback? onViewPremium;
  final VoidCallback? onPreview;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.deepOcean.withValues(alpha: 0.55),
            AppColors.oceanSurface,
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.sand.withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.lock_outline,
                color: AppColors.sand.withValues(alpha: 0.95),
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.sand,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.sand.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'PREMIUM',
                  style: TextStyle(
                    color: AppColors.sand,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            message,
            style: TextStyle(
              color: AppColors.textSecondary.withValues(alpha: 0.95),
              height: 1.45,
            ),
          ),
          if (previewText != null && previewText!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              previewText!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.textSecondary.withValues(alpha: 0.55),
                height: 1.45,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
          if (onViewPremium != null) ...[
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: onViewPremium,
              icon: const Icon(Icons.workspace_premium_outlined, size: 18),
              label: const Text('View Premium'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.sand,
                side: BorderSide(color: AppColors.sand.withValues(alpha: 0.5)),
              ),
            ),
          ],
          if (onPreview != null) ...[
            const SizedBox(height: 8),
            TextButton(
              onPressed: onPreview,
              child: const Text('Preview Feature'),
            ),
          ],
        ],
      ),
    );
  }
}

/// Compact locked card for dashboard-style placements.
class PremiumLockedDashboardCard extends StatelessWidget {
  const PremiumLockedDashboardCard({
    super.key,
    required this.title,
    required this.subtitle,
    this.onViewPremium,
  });

  final String title;
  final String subtitle;
  final VoidCallback? onViewPremium;

  @override
  Widget build(BuildContext context) {
    return DashboardCard(
      onTap: onViewPremium,
      padding: const EdgeInsets.all(16),
      borderColor: AppColors.sand.withValues(alpha: 0.3),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          AppColors.sand.withValues(alpha: 0.08),
          AppColors.oceanSurface,
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.lock_outline,
                color: AppColors.sand.withValues(alpha: 0.9),
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              height: 1.4,
            ),
          ),
          if (onViewPremium != null) ...[
            const SizedBox(height: 10),
            Text(
              'View Premium →',
              style: TextStyle(
                color: AppColors.sand.withValues(alpha: 0.95),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
