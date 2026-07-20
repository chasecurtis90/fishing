import 'package:flutter/material.dart';

import '../services/admin_service.dart';
import '../services/auth_service.dart';
import '../services/condition_alerts_service.dart';
import '../services/condition_matching_service.dart';
import '../services/feed_media_service.dart';
import '../services/feed_service.dart';
import '../services/fishing_score_service.dart';
import '../services/notification_service.dart';
import '../services/official_reports_service.dart';
import '../services/tide_service.dart';
import '../services/tournament_service.dart';
import '../services/user_profile_service.dart';
import '../services/weather_service.dart';
import '../theme/app_colors.dart';
import '../widgets/ktt_logo.dart';
import 'login_screen.dart';
import 'main_shell_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    required this.authService,
    required this.feedService,
    required this.feedMediaService,
    required this.userProfileService,
    required this.officialReportsService,
    required this.tideService,
    required this.weatherService,
    required this.fishingScoreService,
    required this.tournamentService,
    required this.conditionAlertsService,
    required this.conditionMatchingService,
    required this.notificationService,
    required this.adminService,
  });

  final AuthService authService;
  final FeedService feedService;
  final FeedMediaService feedMediaService;
  final UserProfileService userProfileService;
  final OfficialReportsService officialReportsService;
  final TideService tideService;
  final WeatherService weatherService;
  final FishingScoreService fishingScoreService;
  final TournamentService tournamentService;
  final ConditionAlertsService conditionAlertsService;
  final ConditionMatchingService conditionMatchingService;
  final NotificationService notificationService;
  final AdminService adminService;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _scale = Tween<double>(begin: 0.85, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
    _controller.forward();
    _navigateFromSplash();
  }

  MainShellScreen _buildMainShell() {
    return MainShellScreen(
      authService: widget.authService,
      feedService: widget.feedService,
      feedMediaService: widget.feedMediaService,
      userProfileService: widget.userProfileService,
      officialReportsService: widget.officialReportsService,
      tideService: widget.tideService,
      weatherService: widget.weatherService,
      fishingScoreService: widget.fishingScoreService,
      tournamentService: widget.tournamentService,
      conditionAlertsService: widget.conditionAlertsService,
      conditionMatchingService: widget.conditionMatchingService,
      notificationService: widget.notificationService,
      adminService: widget.adminService,
    );
  }

  LoginScreen _buildLogin() {
    return LoginScreen(
      authService: widget.authService,
      feedService: widget.feedService,
      feedMediaService: widget.feedMediaService,
      userProfileService: widget.userProfileService,
      officialReportsService: widget.officialReportsService,
      tideService: widget.tideService,
      weatherService: widget.weatherService,
      fishingScoreService: widget.fishingScoreService,
      tournamentService: widget.tournamentService,
      conditionAlertsService: widget.conditionAlertsService,
      conditionMatchingService: widget.conditionMatchingService,
      notificationService: widget.notificationService,
      adminService: widget.adminService,
    );
  }

  Future<void> _navigateFromSplash() async {
    await Future<void>.delayed(const Duration(seconds: 2));
    if (!mounted) return;

    var restored = widget.authService.isLoggedIn;
    if (!restored) {
      restored = await widget.authService.restoreSession();
    }
    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => restored ? _buildMainShell() : _buildLogin(),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.deepOcean,
              Color(0xFF0A2A3D),
              AppColors.oceanMid,
            ],
          ),
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fade,
            child: ScaleTransition(
              scale: _scale,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const KttLogo(size: 120, showGlow: true),
                  const SizedBox(height: 28),
                  const Text(
                    'KTT Fishing App',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Treasure Coast Fishing Hub',
                    style: TextStyle(
                      color: AppColors.foam,
                      fontSize: 16,
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 48),
                  const SizedBox(
                    width: 28,
                    height: 28,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: AppColors.aqua,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
