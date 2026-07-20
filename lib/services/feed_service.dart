import '../models/fishing_feed_post.dart';
import '../models/feed_comment.dart';

/// Thrown when feed operations fail.
class FeedException implements Exception {
  FeedException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Shared contract for Firebase and local feed implementations.
abstract class FeedService {
  Stream<List<FishingFeedPost>> watchFeedPosts();

  Future<FishingFeedPost> publishFeedPost({
    required String userId,
    required String userName,
    required String species,
    required String bait,
    required String generalLocation,
    required FeedFishingType fishingType,
    required String notes,
    List<String> imageUrls = const [],
  });

  Future<void> toggleLike({
    required String postId,
    required String userId,
  });

  Future<void> addComment({
    required String postId,
    required String userId,
    required String userName,
    required String text,
  });

  Stream<List<FeedComment>> watchComments(String postId);

  Future<void> toggleSavedPost({
    required String postId,
    required String userId,
  });

  Stream<Set<String>> watchSavedPostIds(String userId);
}
