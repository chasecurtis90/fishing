import '../models/home_dashboard_data.dart';
import '../models/user_profile.dart';

/// Stub dashboard data for tournament placeholders.
class HomeDashboardService {
  HomeDashboardData buildForProfile(UserProfile profile) {
    return HomeDashboardData(
      upcomingTournament: '${profile.homeArea} Kingfish Classic',
      tournamentDate: 'Jul 19, 2026',
      tournamentLocation: '${profile.homeArea} Marina',
    );
  }
}
