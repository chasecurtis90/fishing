import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'screens/splash_screen.dart';
import 'services/admin_service.dart';
import 'services/astronomy_moon_service.dart';
import 'services/auth_service.dart';
import 'services/condition_alerts_service.dart';
import 'services/condition_matching_service.dart';
import 'services/feed_media_service.dart';
import 'services/feed_service.dart';
import 'services/firebase_admin_service.dart';
import 'services/firebase_auth_service.dart';
import 'services/firebase_condition_alerts_service.dart';
import 'services/firebase_feed_media_service.dart';
import 'services/firebase_feed_service.dart';
import 'services/firebase_notification_service.dart';
import 'services/firebase_official_reports_service.dart';
import 'services/firebase_tournament_service.dart';
import 'services/firebase_user_profile_service.dart';
import 'services/fishing_score_service.dart';
import 'services/local_admin_service.dart';
import 'services/local_auth_service.dart';
import 'services/local_condition_alerts_service.dart';
import 'services/local_feed_media_service.dart';
import 'services/local_feed_service.dart';
import 'services/local_notification_service.dart';
import 'services/local_official_reports_service.dart';
import 'services/local_tournament_service.dart';
import 'services/local_user_profile_service.dart';
import 'services/local_tide_service.dart';
import 'services/local_weather_service.dart';
import 'services/noaa_tide_service.dart';
import 'services/notification_service.dart';
import 'services/official_reports_service.dart';
import 'services/open_meteo_weather_service.dart';
import 'services/tide_service.dart';
import 'services/tournament_service.dart';
import 'services/user_profile_service.dart';
import 'services/weather_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final AuthService authService;
  final FeedService feedService;
  final FeedMediaService feedMediaService;
  final UserProfileService userProfileService;
  final OfficialReportsService officialReportsService;
  final TideService tideService;
  final WeatherService weatherService;
  final TournamentService tournamentService;
  final ConditionAlertsService conditionAlertsService;
  final NotificationService notificationService;
  final AdminService adminService;

  if (DefaultFirebaseOptions.isConfiguredForCurrentPlatform) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    authService = FirebaseAuthService();
    feedService = FirebaseFeedService();
    feedMediaService = FirebaseFeedMediaService();
    userProfileService = FirebaseUserProfileService();
    officialReportsService = FirebaseOfficialReportsService();
    tideService = NoaaTideService();
    weatherService = OpenMeteoWeatherService();
    tournamentService = FirebaseTournamentService();
    conditionAlertsService = FirebaseConditionAlertsService();
    notificationService = FirebaseNotificationService();
    adminService = FirebaseAdminService(authService: authService);
  } else {
    final localAuthService = LocalAuthService();
    final localFeedService = LocalFeedService();
    authService = localAuthService;
    feedService = localFeedService;
    feedMediaService = LocalFeedMediaService();
    userProfileService = LocalUserProfileService(
      authService: localAuthService,
      postsProvider: () => localFeedService.postsSnapshot,
    );
    officialReportsService = LocalOfficialReportsService();
    tideService = LocalTideService();
    weatherService = LocalWeatherService();
    tournamentService = LocalTournamentService();
    conditionAlertsService = LocalConditionAlertsService();
    notificationService = LocalNotificationService();
    adminService = LocalAdminService(
      authService: localAuthService,
      feedService: localFeedService,
      officialReportsService: officialReportsService,
      tournamentService: tournamentService,
    );
  }

  final moonService = AstronomyMoonService();
  final fishingScoreService = FishingScoreService(
    weatherService: weatherService,
    tideService: tideService,
    moonService: moonService,
  );
  final conditionMatchingService = ConditionMatchingService(
    weatherService: weatherService,
    tideService: tideService,
    moonService: moonService,
    fishingScoreService: fishingScoreService,
  );

  runApp(
    KttFishingApp(
      authService: authService,
      feedService: feedService,
      feedMediaService: feedMediaService,
      userProfileService: userProfileService,
      officialReportsService: officialReportsService,
      tideService: tideService,
      weatherService: weatherService,
      fishingScoreService: fishingScoreService,
      tournamentService: tournamentService,
      conditionAlertsService: conditionAlertsService,
      conditionMatchingService: conditionMatchingService,
      notificationService: notificationService,
      adminService: adminService,
    ),
  );
}

class KttFishingApp extends StatelessWidget {
  const KttFishingApp({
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
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KTT Fishing App',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkOcean,
      home: SplashScreen(
        authService: authService,
        feedService: feedService,
        feedMediaService: feedMediaService,
        userProfileService: userProfileService,
        officialReportsService: officialReportsService,
        tideService: tideService,
        weatherService: weatherService,
        fishingScoreService: fishingScoreService,
        tournamentService: tournamentService,
        conditionAlertsService: conditionAlertsService,
        conditionMatchingService: conditionMatchingService,
        notificationService: notificationService,
        adminService: adminService,
      ),
    );
  }
}
