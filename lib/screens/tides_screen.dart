import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/tide_data.dart';
import '../models/user_profile.dart';
import '../services/tide_service.dart';
import '../theme/app_colors.dart';
import '../utils/error_messages.dart';
import '../widgets/app_state_views.dart';
import '../widgets/premium_gate.dart';

class TidesScreen extends StatelessWidget {
  const TidesScreen({
    super.key,
    required this.profile,
    required this.tideService,
    required this.isPremium,
    this.onViewPremium,
  });

  final UserProfile profile;
  final TideService tideService;
  final bool isPremium;
  final VoidCallback? onViewPremium;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tides'),
      ),
      body: StreamBuilder<TideData?>(
        stream: tideService.watchTideData(profile.homeWaters),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const AppLoadingView(message: 'Loading tide data…');
          }

          if (snapshot.hasError) {
            return AppErrorState(
              message: ErrorMessages.network(snapshot.error),
            );
          }

          final tide = snapshot.data;
          if (tide == null) {
            return _TideEmptyState(areaName: profile.homeAreaFull);
          }

          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Text(
                profile.homeAreaFull,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 6),
              Text(
                tide.stationName,
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 24),
              _StatusCard(tide: tide),
              const SizedBox(height: 16),
              _TideEventCard(
                title: 'Next High Tide',
                icon: Icons.arrow_upward_rounded,
                time: tide.nextHighTime,
                height: tide.nextHighHeight,
                accent: AppColors.aquaBright,
              ),
              const SizedBox(height: 12),
              _TideEventCard(
                title: 'Next Low Tide',
                icon: Icons.arrow_downward_rounded,
                time: tide.nextLowTime,
                height: tide.nextLowHeight,
                accent: AppColors.sand,
              ),
              const SizedBox(height: 16),
              const _TideChartPlaceholder(),
              const SizedBox(height: 16),
              PremiumGate(
                isPremium: isPremium,
                title: 'Advanced Tide Forecast',
                lockedMessage:
                    'Unlock 7-day tide charts, solunar overlays, and movement windows '
                    'for ${profile.homeArea}.',
                onViewPremium: onViewPremium,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.oceanSurface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.aqua.withValues(alpha: 0.35),
                    ),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '7-Day Advanced Outlook',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Extended tide windows with solunar peaks and optimal moving-water '
                        'periods — placeholder preview for premium members.',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Last updated · ${TideData.formatUpdatedAt(tide.updatedAt)}',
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
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.tide});

  final TideData tide;

  @override
  Widget build(BuildContext context) {
    final isIncoming = tide.tideDirection == 'Incoming';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.oceanMid,
            AppColors.oceanSurface,
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.aqua.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Current Tide Status',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            tide.currentStatus,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Icon(
                isIncoming ? Icons.trending_up : Icons.trending_down,
                color: AppColors.sand,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                tide.tideDirection,
                style: const TextStyle(
                  color: AppColors.sand,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TideEventCard extends StatelessWidget {
  const _TideEventCard({
    required this.title,
    required this.icon,
    required this.time,
    required this.height,
    required this.accent,
  });

  final String title;
  final IconData icon;
  final DateTime time;
  final double height;
  final Color accent;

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
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: accent, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  TideData.formatTime(time),
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          Text(
            TideData.formatHeight(height),
            style: TextStyle(
              color: accent,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _TideChartPlaceholder extends StatelessWidget {
  const _TideChartPlaceholder();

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
          const Row(
            children: [
              Icon(Icons.show_chart, color: AppColors.aqua, size: 20),
              SizedBox(width: 8),
              Text(
                '24-Hour Tide Chart',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Placeholder preview — full chart coming soon.',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 120,
            width: double.infinity,
            child: CustomPaint(
              painter: _TideWavePainter(),
            ),
          ),
          const SizedBox(height: 8),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Now',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
              ),
              Text(
                '+12 hr',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
              ),
              Text(
                '+24 hr',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TideWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = AppColors.oceanLight.withValues(alpha: 0.25)
      ..strokeWidth = 1;

    for (var i = 1; i < 4; i++) {
      final y = size.height * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final wavePath = Path();
    final fillPath = Path();

    wavePath.moveTo(0, size.height * 0.65);
    fillPath.moveTo(0, size.height);

    for (var x = 0.0; x <= size.width; x += 4) {
      final progress = x / size.width;
      final y = size.height *
          (0.55 +
              0.22 * (1 + math.sin(progress * math.pi * 2)) +
              0.08 * math.sin(progress * math.pi * 4));
      wavePath.lineTo(x, y);
      fillPath.lineTo(x, y);
    }

    fillPath.lineTo(size.width, size.height);
    fillPath.close();

    canvas.drawPath(
      fillPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.aqua.withValues(alpha: 0.35),
            AppColors.aqua.withValues(alpha: 0.05),
          ],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );

    canvas.drawPath(
      wavePath,
      Paint()
        ..color = AppColors.aquaBright
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round,
    );

    final nowX = size.width * 0.15;
    canvas.drawLine(
      Offset(nowX, 0),
      Offset(nowX, size.height),
      Paint()
        ..color = AppColors.sand.withValues(alpha: 0.7)
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _TideEmptyState extends StatelessWidget {
  const _TideEmptyState({required this.areaName});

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
              Icons.waves_outlined,
              size: 56,
              color: AppColors.aqua.withValues(alpha: 0.7),
            ),
            const SizedBox(height: 20),
            const Text(
              'No tide data available',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'We could not find tide predictions for $areaName yet.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                height: 1.45,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
