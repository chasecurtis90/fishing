import '../models/admin_analytics.dart';
import '../models/fishing_feed_post.dart';
import '../models/user_profile.dart';

class AdminServiceException implements Exception {
  AdminServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Admin-only operations: analytics, users, moderation, and dev tools.
abstract class AdminService {
  bool get supportsDevTools;

  Future<AdminAnalytics> fetchAnalytics();

  Stream<List<AdminUserRecord>> watchUsers();

  Future<void> updateUserRoles({
    required String userId,
    bool? isPremium,
    bool? isAdmin,
  });

  Stream<List<FishingFeedPost>> watchModerationPosts();

  Future<void> hideFeedPost(String postId);

  Future<void> deleteFeedPost(String postId);

  Future<void> restoreFeedPost(String postId);

  Future<void> seedSampleData();

  Future<void> clearSampleData();

  Future<UserProfile> togglePremiumForCurrentUser();

  Future<UserProfile> toggleAdminForCurrentUser();

  Future<UserProfile> resetHomeWatersForCurrentUser();
}
