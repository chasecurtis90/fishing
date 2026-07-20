/// Summary metrics for the admin analytics dashboard.
class AdminAnalytics {
  const AdminAnalytics({
    required this.totalUsers,
    required this.premiumUsers,
    required this.feedPosts,
    required this.publishedReports,
    required this.activeTournaments,
  });

  final int totalUsers;
  final int premiumUsers;
  final int feedPosts;
  final int publishedReports;
  final int activeTournaments;
}

/// Registered user row for admin user management.
class AdminUserRecord {
  const AdminUserRecord({
    required this.userId,
    required this.name,
    required this.email,
    required this.homeWaters,
    required this.isPremium,
    required this.isAdmin,
    required this.createdAt,
  });

  final String userId;
  final String name;
  final String email;
  final String homeWaters;
  final bool isPremium;
  final bool isAdmin;
  final DateTime createdAt;
}
