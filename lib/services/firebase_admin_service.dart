import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/admin_analytics.dart';
import '../models/fishing_feed_post.dart';
import '../models/official_fishing_report.dart';
import '../models/tournament.dart';
import '../models/user_profile.dart';
import 'admin_service.dart';
import 'auth_service.dart';

class FirebaseAdminService extends AdminService {
  FirebaseAdminService({
    FirebaseFirestore? firestore,
    required this._authService,
  }) : _firestore = firestore ?? FirebaseFirestore.instance;

  static const _usersCollection = 'users';
  static const _postsCollection = 'fishing_feed_posts';
  static const _reportsCollection = 'official_fishing_reports';
  static const _tournamentsCollection = 'tournaments';

  final FirebaseFirestore _firestore;
  final AuthService _authService;

  @override
  bool get supportsDevTools => false;

  @override
  Future<AdminAnalytics> fetchAnalytics() async {
    try {
      final usersSnapshot = await _firestore.collection(_usersCollection).get();
      final postsSnapshot = await _firestore.collection(_postsCollection).get();
      final reportsSnapshot =
          await _firestore.collection(_reportsCollection).get();
      final tournamentsSnapshot =
          await _firestore.collection(_tournamentsCollection).get();

      final users = usersSnapshot.docs;
      final premiumUsers = users.where((doc) {
        final data = doc.data();
        return data['isPremium'] as bool? ?? data['premium'] as bool? ?? false;
      }).length;

      final feedPosts = postsSnapshot.docs.where((doc) {
        final data = doc.data();
        final isDeleted = data['isDeleted'] as bool? ?? false;
        return !isDeleted;
      }).length;

      final publishedReports = reportsSnapshot.docs.where((doc) {
        final status = doc.data()['publishStatus'] as String? ?? '';
        return status.toLowerCase() == ReportPublishStatus.published.name;
      }).length;

      final activeTournaments = tournamentsSnapshot.docs.where((doc) {
        final status = doc.data()['status'] as String? ?? '';
        return status.toLowerCase() == TournamentStatus.upcoming.label;
      }).length;

      return AdminAnalytics(
        totalUsers: users.length,
        premiumUsers: premiumUsers,
        feedPosts: feedPosts,
        publishedReports: publishedReports,
        activeTournaments: activeTournaments,
      );
    } on FirebaseException catch (error) {
      throw AdminServiceException(
        error.message ?? 'Unable to load analytics.',
      );
    }
  }

  @override
  Stream<List<AdminUserRecord>> watchUsers() {
    return _firestore.collection(_usersCollection).snapshots().map(
          (snapshot) => snapshot.docs
              .map((doc) => _userRecordFromDoc(doc.id, doc.data()))
              .toList()
            ..sort((a, b) => a.name.compareTo(b.name)),
        );
  }

  AdminUserRecord _userRecordFromDoc(String id, Map<String, dynamic> data) {
    final profile = UserProfile.fromMap({...data, 'uid': id});
    return AdminUserRecord(
      userId: id,
      name: profile.name,
      email: profile.email,
      homeWaters: profile.homeWaters,
      isPremium: profile.isPremium,
      isAdmin: profile.isAdmin,
      createdAt: profile.createdAt,
    );
  }

  @override
  Future<void> updateUserRoles({
    required String userId,
    bool? isPremium,
    bool? isAdmin,
  }) async {
    final updates = <String, dynamic>{};
    if (isPremium != null) updates['isPremium'] = isPremium;
    if (isAdmin != null) updates['isAdmin'] = isAdmin;
    if (updates.isEmpty) return;

    try {
      await _firestore.collection(_usersCollection).doc(userId).update(updates);
      final currentId = _authService.currentUserId;
      if (currentId == userId && _authService.currentUser != null) {
        final current = _authService.currentUser!;
        await _authService.saveUserProfile(
          current.copyWith(
            premium: isPremium ?? current.isPremium,
            isAdmin: isAdmin ?? current.isAdmin,
          ),
        );
      }
    } on FirebaseException catch (error) {
      throw AdminServiceException(
        error.message ?? 'Unable to update user roles.',
      );
    }
  }

  @override
  Stream<List<FishingFeedPost>> watchModerationPosts() {
    return _firestore
        .collection(_postsCollection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (doc) => FishingFeedPost.fromFirestore(
                  id: doc.id,
                  data: doc.data(),
                ),
              )
              .where(
                (post) =>
                    !post.isDeleted &&
                    (post.reportCount > 0 || post.isHidden),
              )
              .toList(),
        );
  }

  Future<void> _updatePost(String postId, Map<String, dynamic> updates) async {
    try {
      await _firestore.collection(_postsCollection).doc(postId).update(updates);
    } on FirebaseException catch (error) {
      throw AdminServiceException(
        error.message ?? 'Unable to update post.',
      );
    }
  }

  @override
  Future<void> hideFeedPost(String postId) =>
      _updatePost(postId, {'isHidden': true});

  @override
  Future<void> deleteFeedPost(String postId) =>
      _updatePost(postId, {'isDeleted': true});

  @override
  Future<void> restoreFeedPost(String postId) => _updatePost(
        postId,
        {'isHidden': false, 'isDeleted': false, 'reportCount': 0},
      );

  @override
  Future<void> seedSampleData() async {
    throw AdminServiceException('Sample seeding is only available on Linux.');
  }

  @override
  Future<void> clearSampleData() async {
    throw AdminServiceException('Sample clearing is only available on Linux.');
  }

  @override
  Future<UserProfile> togglePremiumForCurrentUser() async {
    throw AdminServiceException('Use user management to update premium status.');
  }

  @override
  Future<UserProfile> toggleAdminForCurrentUser() async {
    throw AdminServiceException('Use user management to update admin status.');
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
}
