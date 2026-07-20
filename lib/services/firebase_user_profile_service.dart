import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/public_user_profile.dart';
import '../models/user_profile.dart';
import 'user_profile_service.dart';

class FirebaseUserProfileService extends UserProfileService {
  FirebaseUserProfileService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  static const _usersCollection = 'users';
  static const _postsCollection = 'fishing_feed_posts';

  final FirebaseFirestore _firestore;

  @override
  Future<PublicUserProfile?> fetchPublicProfile(String userId) async {
    try {
      final userDoc =
          await _firestore.collection(_usersCollection).doc(userId).get();
      if (!userDoc.exists) return null;

      final profile = UserProfile.fromMap(userDoc.data() ?? {});
      final catchCount = await _countPostsForUser(userId);
      return PublicUserProfile.fromUserProfile(
        userId: userId,
        profile: profile,
        totalCatchesPosted: catchCount,
      );
    } on FirebaseException catch (error) {
      throw UserProfileException(
        error.message ?? 'Unable to load this profile.',
      );
    }
  }

  @override
  Stream<PublicUserProfile?> watchPublicProfile(String userId) {
    return _firestore.collection(_usersCollection).doc(userId).snapshots().asyncMap(
      (snapshot) async {
        if (!snapshot.exists) return null;
        final profile = UserProfile.fromMap(snapshot.data() ?? {});
        final catchCount = await _countPostsForUser(userId);
        return PublicUserProfile.fromUserProfile(
          userId: userId,
          profile: profile,
          totalCatchesPosted: catchCount,
        );
      },
    );
  }

  Future<int> _countPostsForUser(String userId) async {
    final snapshot = await _firestore
        .collection(_postsCollection)
        .where('userId', isEqualTo: userId)
        .count()
        .get();
    return snapshot.count ?? 0;
  }
}
