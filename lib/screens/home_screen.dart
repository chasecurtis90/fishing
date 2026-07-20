import 'package:flutter/material.dart';

import '../models/moon_and_bite_snapshot.dart';
import '../models/tide_data.dart';
import '../models/user_profile.dart';
import '../models/weather_data.dart';
import '../services/fishing_score_service.dart';
import '../services/home_dashboard_service.dart';
import '../services/tide_service.dart';
import '../services/weather_service.dart';
import '../theme/app_colors.dart';
import '../widgets/app_state_views.dart';
import '../widgets/dashboard_card.dart';
import '../widgets/ktt_logo.dart';
import '../widgets/premium_gate.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.profile,
    required this.tideService,
    required this.weatherService,
    required this.fishingScoreService,
    this.onOpenMap,
    this.onOpenTournaments,
    this.onOpenFishingReports,
    this.onOpenTides,
    this.onOpenMoonAndBite,
    this.onOpenSmartAlerts,
    required this.isPremium,
    this.onViewPremium,
  });

  final UserProfile profile;
  final TideService tideService;
  final WeatherService weatherService;
  final FishingScoreService fishingScoreService;
  final bool isPremium;
  final VoidCallback? onViewPremium;
  final VoidCallback? onOpenMap;
  final VoidCallback? onOpenTournaments;
  final VoidCallback? onOpenFishingReports;
  final VoidCallback? onOpenTides;
  final VoidCallback? onOpenMoonAndBite;
  final VoidCallback? onOpenSmartAlerts;

  static final _dashboardService = HomeDashboardService();

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  String get _firstName {
    final trimmed = profile.name.trim();
    if (trimmed.isEmpty) return 'Captain';
    return trimmed.split(RegExp(r'\s+')).first;
  }

  @override
  Widget build(BuildContext context) {
    final data = _dashboardService.buildForProfile(profile);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _HeroHeader(
            greeting: '$_greeting, $_firstName',
            homeWaters: profile.homeAreaFull,
            homeDetail: profile.homeAreaDetail,
            radius: profile.searchRadius.round(),
            fishingType: profile.fishingType.label,
          ),
          const SizedBox(height: 22),
          _MoonAndBiteHomeCard(
            profile: profile,
            fishingScoreService: fishingScoreService,
            onTap: onOpenMoonAndBite,
          ),
          const SizedBox(height: 22),
          const DashboardSectionLabel(
            title: 'Conditions',
            subtitle: 'Live data for your home waters',
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _HomeWeatherCard(
                  profile: profile,
                  weatherService: weatherService,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _HomeTideCard(
                  homeWaters: profile.homeWaters,
                  tideService: tideService,
                  onTap: onOpenTides,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          PremiumGate(
            isPremium: isPremium,
            title: '7-Day Weather Forecast',
            lockedMessage:
                'Unlock a full 7-day marine forecast with wind, pressure, and rain '
                'outlook for ${profile.homeArea}.',
            onViewPremium: onViewPremium,
            child: DashboardCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      DashboardIconBadge(
                        icon: Icons.calendar_month_outlined,
                        color: AppColors.aquaBright,
                        size: 20,
                      ),
                      SizedBox(width: 8),
                      Text(
                        '7-Day Forecast',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Mon 82° · Tue 84° · Wed 83° · Thu 85° · Fri 84° · Sat 83° · Sun 82°',
                    style: const TextStyle(color: AppColors.textSecondary, height: 1.45),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          PremiumGate(
            isPremium: isPremium,
            title: 'Smart Condition Alerts',
            lockedMessage:
                'Premium alerts notify you when bite scores, tides, and weather align.',
            onViewPremium: onViewPremium,
            onPreview: onOpenSmartAlerts,
            child: DashboardCard(
              onTap: onOpenSmartAlerts,
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const DashboardIconBadge(
                    icon: Icons.notifications_active_outlined,
                    color: AppColors.sand,
                    size: 20,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      'Alerts enabled for ${profile.homeArea} — next check at 6:00 AM.',
                      style: const TextStyle(color: AppColors.textSecondary, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          isPremium
              ? DashboardCard(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const DashboardIconBadge(
                        icon: Icons.bookmark_border_outlined,
                        color: AppColors.sand,
                        size: 20,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Saved Home Waters',
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${profile.homeWaters} · Stuart, FL · Vero Beach, FL',
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                )
              : PremiumLockedDashboardCard(
                  title: 'Saved Home Waters',
                  subtitle: 'Save and switch between multiple Home Waters locations.',
                  onViewPremium: onViewPremium,
                ),
          const SizedBox(height: 22),
          const DashboardSectionLabel(title: 'Explore'),
          const SizedBox(height: 14),
          DashboardCard(
            onTap: onOpenFishingReports,
            showChevron: true,
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.oceanMid, AppColors.oceanSurface],
            ),
            child: Row(
              children: [
                const DashboardIconBadge(
                  icon: Icons.article_outlined,
                  color: AppColors.aquaBright,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Official Fishing Reports',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'KTT area outlook for ${profile.homeArea}',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          DashboardCard(
            onTap: onOpenTournaments,
            showChevron: true,
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.oceanMid, AppColors.oceanSurface],
            ),
            child: Row(
              children: [
                const DashboardIconBadge(
                  icon: Icons.emoji_events_rounded,
                  color: AppColors.sand,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Upcoming Tournament',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.4,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        data.upcomingTournament,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${data.tournamentDate} · ${data.tournamentLocation}',
                        style: const TextStyle(
                          color: AppColors.foam,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          DashboardCard(
            onTap: onOpenMap,
            showChevron: true,
            borderColor: AppColors.aqua.withValues(alpha: 0.45),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.aqua.withValues(alpha: 0.22),
                AppColors.oceanSurface,
              ],
            ),
            child: Row(
              children: [
                const DashboardIconBadge(
                  icon: Icons.map_rounded,
                  color: AppColors.aquaBright,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Open Map',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Spots, ramps, and reefs around ${profile.homeArea}',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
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

class _HeroHeader extends StatelessWidget {
  const _HeroHeader({
    required this.greeting,
    required this.homeWaters,
    required this.homeDetail,
    required this.radius,
    required this.fishingType,
  });

  final String greeting;
  final String homeWaters;
  final String homeDetail;
  final int radius;
  final String fishingType;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0A2F45), AppColors.oceanMid, Color(0xFF16627F)],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.aqua.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: AppColors.aqua.withValues(alpha: 0.12),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Center(child: KttLogo(size: 56)),
          const SizedBox(height: 16),
          Text(
            greeting,
            style: const TextStyle(
              color: AppColors.foam,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.deepOcean.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.water_rounded,
                  color: AppColors.aquaBright,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Home Waters',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            homeWaters,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            homeDetail,
            style: const TextStyle(color: AppColors.foam, fontSize: 14),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _HeroChip(icon: Icons.radar, label: '$radius mi radius'),
              _HeroChip(icon: Icons.waves, label: fishingType),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroChip extends StatelessWidget {
  const _HeroChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.deepOcean.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.oceanLight.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.sand),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _MoonAndBiteHomeCard extends StatelessWidget {
  const _MoonAndBiteHomeCard({
    required this.profile,
    required this.fishingScoreService,
    this.onTap,
  });

  final UserProfile profile;
  final FishingScoreService fishingScoreService;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<MoonAndBiteSnapshot?>(
      stream: fishingScoreService.watchMoonAndBite(profile),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const DashboardCard(child: AppShimmerCard(height: 120));
        }

        if (snapshot.hasError || snapshot.data == null) {
          return DashboardCard(
            onTap: onTap,
            showChevron: onTap != null,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Moon & Bite',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  snapshot.hasError
                      ? 'Unable to load — tap for details'
                      : 'No bite outlook available',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          );
        }

        final moon = snapshot.data!.moon;
        final score = snapshot.data!.fishingScore;

        return DashboardCard(
          onTap: onTap,
          showChevron: onTap != null,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.success.withValues(alpha: 0.14),
              AppColors.oceanSurface,
            ],
          ),
          borderColor: AppColors.sand.withValues(alpha: 0.3),
          child: Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.sand.withValues(alpha: 0.9),
                      AppColors.sand.withValues(alpha: 0.15),
                      Colors.transparent,
                    ],
                    stops: const [0.35, 0.7, 1.0],
                  ),
                  border: Border.all(color: AppColors.sand.withValues(alpha: 0.35)),
                ),
                child: Icon(
                  _moonIcon(moon.iconKey),
                  color: AppColors.sand,
                  size: 28,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Moon & Bite',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      moon.phaseName,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Score ${score.scoreLabel}/10 · ${score.ratingText}',
                      style: const TextStyle(color: AppColors.aquaBright, fontSize: 13),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Best bite ${score.bestBiteWindow}',
                      style: const TextStyle(color: AppColors.foam, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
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

class _HomeWeatherCard extends StatelessWidget {
  const _HomeWeatherCard({
    required this.profile,
    required this.weatherService,
  });

  final UserProfile profile;
  final WeatherService weatherService;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<WeatherData?>(
      stream: weatherService.watchWeather(
        areaName: profile.homeWaters,
        latitude: profile.latitude,
        longitude: profile.longitude,
      ),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const DashboardCard(
            padding: EdgeInsets.all(16),
            child: AppShimmerCard(height: 120),
          );
        }

        if (snapshot.hasError || snapshot.data == null) {
          return const DashboardCard(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DashboardIconBadge(
                  icon: Icons.wb_cloudy_rounded,
                  color: AppColors.aquaBright,
                  size: 20,
                ),
                SizedBox(height: 14),
                Text(
                  'Weather',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  'Weather unavailable',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          );
        }

        final weather = snapshot.data!;
        return DashboardCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const DashboardIconBadge(
                icon: Icons.wb_cloudy_rounded,
                color: AppColors.aquaBright,
                size: 20,
              ),
              const SizedBox(height: 14),
              const Text(
                'Weather',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                weather.temperatureLabel,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                weather.windLabel,
                style: const TextStyle(color: AppColors.foam, fontSize: 12),
              ),
              const SizedBox(height: 8),
              Text(
                weather.summary,
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
              const SizedBox(height: 6),
              Text(
                profile.homeArea,
                style: const TextStyle(
                  color: AppColors.aqua,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _HomeTideCard extends StatelessWidget {
  const _HomeTideCard({
    required this.homeWaters,
    required this.tideService,
    this.onTap,
  });

  final String homeWaters;
  final TideService tideService;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<TideData?>(
      stream: tideService.watchTideData(homeWaters),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const DashboardCard(
            padding: EdgeInsets.all(16),
            child: AppShimmerCard(height: 120),
          );
        }

        if (snapshot.hasError || snapshot.data == null) {
          return DashboardCard(
            onTap: onTap,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const DashboardIconBadge(
                  icon: Icons.waves_rounded,
                  color: AppColors.aqua,
                  size: 20,
                ),
                const SizedBox(height: 14),
                const Text(
                  'Tides',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  snapshot.hasError
                      ? 'Unable to load — tap for details'
                      : 'No tide data available',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          );
        }

        final tide = snapshot.data!;
        return DashboardCard(
          onTap: onTap,
          showChevron: onTap != null,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const DashboardIconBadge(
                icon: Icons.waves_rounded,
                color: AppColors.aqua,
                size: 20,
              ),
              const SizedBox(height: 14),
              const Text(
                'Tides',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Next tide',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                tide.nextTideSummary,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                tide.tideDirection,
                style: const TextStyle(color: AppColors.foam, fontSize: 12),
              ),
            ],
          ),
        );
      },
    );
  }
}
