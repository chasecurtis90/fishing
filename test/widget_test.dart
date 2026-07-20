import 'package:flutter_test/flutter_test.dart';

import 'package:king_tide/main.dart';
import 'package:king_tide/services/astronomy_moon_service.dart';
import 'package:king_tide/services/condition_matching_service.dart';
import 'package:king_tide/services/fishing_score_service.dart';
import 'package:king_tide/services/local_admin_service.dart';
import 'package:king_tide/services/local_auth_service.dart';
import 'package:king_tide/services/local_condition_alerts_service.dart';
import 'package:king_tide/services/local_feed_media_service.dart';
import 'package:king_tide/services/local_feed_service.dart';
import 'package:king_tide/services/local_notification_service.dart';
import 'package:king_tide/services/local_official_reports_service.dart';
import 'package:king_tide/services/local_tide_service.dart';
import 'package:king_tide/services/local_tournament_service.dart';
import 'package:king_tide/services/local_user_profile_service.dart';
import 'package:king_tide/services/local_weather_service.dart';

void main() {
  testWidgets('Splash screen shows app title', (WidgetTester tester) async {
    final authService = LocalAuthService();
    final feedService = LocalFeedService();
    final officialReportsService = LocalOfficialReportsService();
    final tournamentService = LocalTournamentService();
    final tideService = LocalTideService();
    final weatherService = LocalWeatherService();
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

    await tester.pumpWidget(
      KttFishingApp(
        authService: authService,
        feedService: feedService,
        feedMediaService: LocalFeedMediaService(),
        userProfileService: LocalUserProfileService(
          authService: authService,
          postsProvider: () => feedService.postsSnapshot,
        ),
        officialReportsService: officialReportsService,
        tideService: tideService,
        weatherService: weatherService,
        fishingScoreService: fishingScoreService,
        tournamentService: tournamentService,
        conditionAlertsService: LocalConditionAlertsService(),
        conditionMatchingService: conditionMatchingService,
        notificationService: LocalNotificationService(),
        adminService: LocalAdminService(
          authService: authService,
          feedService: feedService,
          officialReportsService: officialReportsService,
          tournamentService: tournamentService,
        ),
      ),
    );

    expect(find.text('KTT Fishing App'), findsOneWidget);
    expect(find.text('Treasure Coast Fishing Hub'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });
}
