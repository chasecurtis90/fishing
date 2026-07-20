import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/feed_comment.dart';
import '../models/fishing_feed_post.dart';
import '../models/saved_post.dart';
import 'feed_service.dart';

class FirebaseFeedService extends FeedService {
  FirebaseFeedService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  static const _postsCollection = 'fishing_feed_posts';
  static const _commentsCollection = 'comments';
  static const _savedCollection = 'saved_posts';

  final FirebaseFirestore _firestore;

  @override
  Stream<List<FishingFeedPost>> watchFeedPosts() {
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
              .where((post) => post.isVisibleInFeed)
              .toList(),
        );
  }

  @override
  Future<FishingFeedPost> publishFeedPost({
    required String userId,
    required String userName,
    required String species,
    required String bait,
    required String generalLocation,
    required FeedFishingType fishingType,
    required String notes,
    List<String> imageUrls = const [],
  }) async {
    try {
      final post = FishingFeedPost(
        id: '',
        userId: userId,
        userName: userName,
        species: species,
        bait: bait,
        generalLocation: generalLocation,
        fishingType: fishingType,
        notes: notes,
        imageUrls: imageUrls,
        createdAt: DateTime.now(),
      );

      final docRef = await _firestore.collection(_postsCollection).add(
            post.toFirestoreMap(),
          );

      return FishingFeedPost(
        id: docRef.id,
        userId: userId,
        userName: userName,
        species: species,
        bait: bait,
        generalLocation: generalLocation,
        fishingType: fishingType,
        notes: notes,
        imageUrls: imageUrls,
        createdAt: post.createdAt,
      );
    } on FirebaseException catch (error) {
      throw FeedException(
        error.message ?? 'Unable to publish your post. Please try again.',
      );
    }
  }

  @override
  Future<void> toggleLike({
    required String postId,
    required String userId,
  }) async {
    try {
      final docRef = _firestore.collection(_postsCollection).doc(postId);
      await _firestore.runTransaction((transaction) async {
        final snapshot = await transaction.get(docRef);
        if (!snapshot.exists) {
          throw FeedException('Post not found.');
        }

        final post = FishingFeedPost.fromFirestore(
          id: snapshot.id,
          data: snapshot.data() ?? {},
        );
        final liked = post.likedByUserIds.contains(userId);
        final updatedLikes = liked
            ? post.likedByUserIds.where((id) => id != userId).toList()
            : [...post.likedByUserIds, userId];

        transaction.update(docRef, {
          'likedByUserIds': updatedLikes,
          'likeCount': liked ? post.likeCount - 1 : post.likeCount + 1,
        });
      });
    } on FirebaseException catch (error) {
      throw FeedException(
        error.message ?? 'Unable to update like. Please try again.',
      );
    }
  }

  @override
  Future<void> addComment({
    required String postId,
    required String userId,
    required String userName,
    required String text,
  }) async {
    try {
      final trimmed = text.trim();
      if (trimmed.isEmpty) {
        throw FeedException('Comment cannot be empty.');
      }

      final comment = FeedComment(
        id: '',
        postId: postId,
        userId: userId,
        userName: userName,
        text: trimmed,
        createdAt: DateTime.now(),
      );

      final postRef = _firestore.collection(_postsCollection).doc(postId);
      await _firestore.runTransaction((transaction) async {
        final snapshot = await transaction.get(postRef);
        if (!snapshot.exists) {
          throw FeedException('Post not found.');
        }

        final post = FishingFeedPost.fromFirestore(
          id: snapshot.id,
          data: snapshot.data() ?? {},
        );

        final commentRef =
            _firestore.collection(_commentsCollection).doc();
        transaction.set(commentRef, comment.toFirestoreMap());
        transaction.update(postRef, {
          'commentCount': post.commentCount + 1,
        });
      });
    } on FirebaseException catch (error) {
      throw FeedException(
        error.message ?? 'Unable to post comment. Please try again.',
      );
    }
  }

  @override
  Stream<List<FeedComment>> watchComments(String postId) {
    return _firestore
        .collection(_commentsCollection)
        .where('postId', isEqualTo: postId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (doc) => FeedComment.fromFirestore(
                  id: doc.id,
                  data: doc.data(),
                ),
              )
              .toList(),
        );
  }

  @override
  Future<void> toggleSavedPost({
    required String postId,
    required String userId,
  }) async {
    try {
      final existing = await _firestore
          .collection(_savedCollection)
          .where('userId', isEqualTo: userId)
          .where('postId', isEqualTo: postId)
          .limit(1)
          .get();

      if (existing.docs.isNotEmpty) {
        await existing.docs.first.reference.delete();
        return;
      }

      final saved = SavedPost(
        id: '',
        userId: userId,
        postId: postId,
        savedAt: DateTime.now(),
      );
      await _firestore.collection(_savedCollection).add(saved.toFirestoreMap());
    } on FirebaseException catch (error) {
      throw FeedException(
        error.message ?? 'Unable to update saved post. Please try again.',
      );
    }
  }

  @override
  Stream<Set<String>> watchSavedPostIds(String userId) {
    return _firestore
        .collection(_savedCollection)
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => doc.data()['postId'] as String? ?? '')
              .where((id) => id.isNotEmpty)
              .toSet(),
        );
  }
}
