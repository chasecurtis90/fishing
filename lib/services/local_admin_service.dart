import 'dart:async';

import '../models/admin_analytics.dart';
import '../models/fishing_feed_post.dart';
import '../models/user_profile.dart';
import 'admin_service.dart';
import 'auth_service.dart';
import 'feed_service.dart';
import 'local_auth_service.dart';
import 'local_feed_service.dart';
import 'local_official_reports_service.dart';
import 'local_tournament_service.dart';
import 'official_reports_service.dart';
import 'tournament_service.dart';

/// Linux dev admin backend backed by in-memory services.
class LocalAdminService extends AdminService {
  LocalAdminService({
    required this._authService,
    required this._feedService,
    required this._officialReportsService,
    required this._tournamentService,
  });

  final AuthService _authService;
  final FeedService _feedService;
  final OfficialReportsService _officialReportsService;
  final TournamentService _tournamentService;

  final StreamController<List<AdminUserRecord>> _usersController =
      StreamController<List<AdminUserRecord>>.broadcast();

  LocalAuthService get _localAuth => _authService as LocalAuthService;
  LocalFeedService get _localFeed => _feedService as LocalFeedService;
  LocalOfficialReportsService get _localReports =>
      _officialReportsService as LocalOfficialReportsService;
  LocalTournamentService get _localTournaments =>
      _tournamentService as LocalTournamentService;

  @override
  bool get supportsDevTools => true;

  @override
  Future<AdminAnalytics> fetchAnalytics() async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    return AdminAnalytics(
      totalUsers: _localAuth.registeredUserCount,
      premiumUsers: _localAuth.premiumUserCount,
      feedPosts: _localFeed.totalPostCount,
      publishedReports: _localReports.publishedReportCount,
      activeTournaments: _localTournaments.activeCount,
    );
  }

  @override
  Stream<List<AdminUserRecord>> watchUsers() async* {
    yield _buildUserRecords();
    yield* _usersController.stream;
  }

  List<AdminUserRecord> _buildUserRecords() {
    return _localAuth.allUsers
        .map(
          (entry) => AdminUserRecord(
            userId: entry.userId,
            name: entry.profile.name,
            email: entry.profile.email,
            homeWaters: entry.profile.homeWaters,
            isPremium: entry.profile.isPremium,
            isAdmin: entry.profile.isAdmin,
            createdAt: entry.profile.createdAt,
          ),
        )
        .toList()
      ..sort((a, b) => a.name.compareTo(b.name));
  }

  void _emitUsers() {
    if (_usersController.isClosed) return;
    _usersController.add(_buildUserRecords());
  }

  @override
  Future<void> updateUserRoles({
    required String userId,
    bool? isPremium,
    bool? isAdmin,
  }) async {
    await _localAuth.updateUserProfileById(
      userId: userId,
      isPremium: isPremium,
      isAdmin: isAdmin,
    );
    _emitUsers();
  }

  @override
  Stream<List<FishingFeedPost>> watchModerationPosts() {
    return _localFeed.watchAllPosts().map(
          (posts) => posts
              .where(
                (post) =>
                    !post.isDeleted &&
                    (post.reportCount > 0 || post.isHidden),
              )
              .toList(),
        );
  }

  @override
  Future<void> hideFeedPost(String postId) => _localFeed.hidePost(postId);

  @override
  Future<void> deleteFeedPost(String postId) => _localFeed.deletePost(postId);

  @override
  Future<void> restoreFeedPost(String postId) => _localFeed.restorePost(postId);

  @override
  Future<void> seedSampleData() async {
    _localFeed.seedSamplePostsIfEmpty();
    _localReports.seedSampleReportsIfEmpty();
    _localTournaments.seedSampleDataIfEmpty();
  }

  @override
  Future<void> clearSampleData() async {
    _localFeed.clearAllPosts();
    _localReports.clearAllReports();
    _localTournaments.clearAll();
  }

  @override
  Future<UserProfile> togglePremiumForCurrentUser() async {
    final current = _authService.currentUser;
    if (current == null) {
      throw AdminServiceException('You must be signed in.');
    }
    final userId = _authService.currentUserId!;
    await updateUserRoles(
      userId: userId,
      isPremium: !current.isPremium,
    );
    return _authService.currentUser!;
  }

  @override
  Future<UserProfile> toggleAdminForCurrentUser() async {
    final current = _authService.currentUser;
    if (current == null) {
      throw AdminServiceException('You must be signed in.');
    }
    final userId = _authService.currentUserId!;
    await updateUserRoles(
      userId: userId,
      isAdmin: !current.isAdmin,
    );
    return _authService.currentUser!;
  }

  @override
  Future<UserProfile> resetHomeWatersForCurrentUser() async {
    final current = _authService.currentUser;
    if (current == null) {
      throw AdminServiceException('You must be signed in.');
    }
    return _authService.saveUserProfile(
      current.copyWith(
        homeWaters: UserProfile.defaultHomeLocation,
        county: UserProfile.defaultCounty,
        city: 'Fort Pierce',
        state: 'FL',
        latitude: UserProfile.defaultLatitude,
        longitude: UserProfile.defaultLongitude,
        searchRadius: UserProfile.defaultRadius,
      ),
    );
  }

  void dispose() {
    _usersController.close();
  }
}
