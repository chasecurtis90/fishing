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
import '../widgets/app_bottom_nav.dart';
import '../widgets/app_drawer.dart';
import 'admin_dashboard_screen.dart';
import 'fishing_feed_screen.dart';
import 'fishing_reports_screen.dart';
import 'home_screen.dart';
import 'login_screen.dart';
import 'map_screen.dart';
import 'moon_and_bite_screen.dart';
import 'premium_screen.dart';
import 'profile_screen.dart';
import 'settings_screen.dart';
import 'smart_alerts_screen.dart';
import 'tides_screen.dart';
import 'tournaments_screen.dart';

class MainShellScreen extends StatefulWidget {
  const MainShellScreen({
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
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _currentIndex = 0;

  static const _titles = [
    'Home',
    'Feed',
    'Map',
    'Tournaments',
    'Profile',
  ];

  String get _homeArea => widget.authService.currentUser!.homeArea;

  bool get _isPremium => widget.authService.hasPremiumAccess;

  void _refreshPremiumState() {
    setState(() {});
  }

  void _openPremiumScreen() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PremiumScreen(isPremium: _isPremium),
      ),
    );
  }

  void _openPremiumFromDrawer() {
    Navigator.pop(context);
    _openPremiumScreen();
  }

  void _onTabSelected(int index) {
    setState(() => _currentIndex = index);
  }

  void _onDrawerNavigate(int index) {
    Navigator.pop(context);
    setState(() => _currentIndex = index);
  }

  void _openOfficialReports() {
    Navigator.pop(context);
    final profile = widget.authService.currentUser;
    if (profile == null) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FishingReportsScreen(
          profile: profile,
          officialReportsService: widget.officialReportsService,
          isPremium: _isPremium,
          onViewPremium: _openPremiumScreen,
        ),
      ),
    );
  }

  void _openTides() {
    final profile = widget.authService.currentUser;
    if (profile == null) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TidesScreen(
          profile: profile,
          tideService: widget.tideService,
          isPremium: _isPremium,
          onViewPremium: _openPremiumScreen,
        ),
      ),
    );
  }

  void _openSmartAlerts() {
    final profile = widget.authService.currentUser;
    final userId = widget.authService.currentUserId;
    if (profile == null || userId == null) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SmartAlertsScreen(
          profile: profile,
          userId: userId,
          alertsService: widget.conditionAlertsService,
          matchingService: widget.conditionMatchingService,
          notificationService: widget.notificationService,
          isPremium: _isPremium,
          onViewPremium: _openPremiumScreen,
        ),
      ),
    );
  }

  void _openMoonAndBite() {
    final profile = widget.authService.currentUser;
    if (profile == null) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MoonAndBiteScreen(
          profile: profile,
          fishingScoreService: widget.fishingScoreService,
        ),
      ),
    );
  }

  void _openSettings() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SettingsScreen(
          authService: widget.authService,
          onProfileUpdated: () => setState(() {}),
          onSignOut: _signOutFromSettings,
          onAccountDeleted: _signOutFromSettings,
          onViewPremium: _openPremiumScreen,
        ),
      ),
    );
  }

  Future<void> _signOutFromSettings() async {
    await widget.authService.signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => LoginScreen(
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
        ),
      ),
      (_) => false,
    );
  }

  void _openAdminDashboard() {
    Navigator.pop(context);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AdminDashboardScreen(
          authService: widget.authService,
          adminService: widget.adminService,
          officialReportsService: widget.officialReportsService,
          tournamentService: widget.tournamentService,
          onProfileChanged: () => setState(() {}),
        ),
      ),
    );
  }

  Future<void> _signOut() async {
    Navigator.pop(context);
    await widget.authService.signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => LoginScreen(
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
        ),
      ),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = widget.authService.currentUser;

    if (profile == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute<void>(
            builder: (_) => LoginScreen(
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
            ),
          ),
          (_) => false,
        );
      });
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_currentIndex]),
      ),
      drawer: AppDrawer(
        authService: widget.authService,
        currentIndex: _currentIndex,
        onNavigate: _onDrawerNavigate,
        onOpenFishingReports: _openOfficialReports,
        onOpenPremium: _openPremiumFromDrawer,
        onOpenSettings: _openSettings,
        onOpenAdminDashboard: profile.isAdmin == true ? _openAdminDashboard : null,
        onSignOut: _signOut,
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: [
          HomeScreen(
            profile: profile,
            tideService: widget.tideService,
            weatherService: widget.weatherService,
            fishingScoreService: widget.fishingScoreService,
            onOpenMap: () => setState(() => _currentIndex = 2),
            onOpenTournaments: () => setState(() => _currentIndex = 3),
            onOpenFishingReports: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => FishingReportsScreen(
                    profile: profile,
                    officialReportsService: widget.officialReportsService,
                    isPremium: _isPremium,
                    onViewPremium: _openPremiumScreen,
                  ),
                ),
              );
            },
            onOpenTides: _openTides,
            onOpenMoonAndBite: _openMoonAndBite,
            onOpenSmartAlerts: _openSmartAlerts,
            isPremium: _isPremium,
            onViewPremium: _openPremiumScreen,
          ),
          FishingFeedScreen(
            homeArea: _homeArea,
            authService: widget.authService,
            feedService: widget.feedService,
            feedMediaService: widget.feedMediaService,
            userProfileService: widget.userProfileService,
          ),
          MapScreen(homeArea: _homeArea),
          TournamentsScreen(
            profile: profile,
            tournamentService: widget.tournamentService,
          ),
          ProfileScreen(
            authService: widget.authService,
            onViewPremium: _openPremiumScreen,
            onPremiumPreviewChanged: _refreshPremiumState,
            onOpenSmartAlerts: _openSmartAlerts,
            onOpenSettings: _openSettings,
          ),
        ],
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: _currentIndex,
        onTap: _onTabSelected,
      ),
    );
  }
}
