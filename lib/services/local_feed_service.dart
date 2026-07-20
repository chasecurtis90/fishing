import 'dart:async';

import '../models/feed_comment.dart';
import '../models/fishing_feed_post.dart';
import '../models/saved_post.dart';
import 'feed_service.dart';

/// In-memory feed store for platforms without Firebase (e.g. local Linux dev).
class LocalFeedService extends FeedService {
  LocalFeedService() {
    _seedSamplePosts();
  }

  final List<FishingFeedPost> _posts = [];
  final List<FeedComment> _comments = [];
  final List<SavedPost> _savedPosts = [];
  final StreamController<List<FishingFeedPost>> _postsController =
      StreamController<List<FishingFeedPost>>.broadcast();
  final Map<String, StreamController<List<FeedComment>>> _commentControllers =
      {};
  final Map<String, StreamController<Set<String>>> _savedControllers = {};

  static const _adminUserId = 'local-admin@ktt.com';

  void _seedSamplePosts() {
    final now = DateTime.now();
    _posts.addAll([
      FishingFeedPost(
        id: 'local-seed-1',
        userId: _adminUserId,
        userName: 'KTT Admin',
        species: 'Snook',
        bait: 'Live pilchards',
        generalLocation: 'Fort Pierce Inlet',
        fishingType: FeedFishingType.inshore,
        notes:
            'Solid morning bite on outgoing tide. Fish held along the jetty rocks.',
        imageUrls: const [
          'ktt-local://feed-photo/catch-1',
          'ktt-local://feed-photo/catch-2',
        ],
        createdAt: now.subtract(const Duration(hours: 5)),
        likeCount: 3,
        commentCount: 1,
        likedByUserIds: const [],
        reportCount: 2,
      ),
      FishingFeedPost(
        id: 'local-seed-2',
        userId: _adminUserId,
        userName: 'KTT Admin',
        species: 'Redfish',
        bait: 'Cut mullet',
        generalLocation: 'Indian River Lagoon',
        fishingType: FeedFishingType.inshore,
        notes: 'Tailers on the flat before noon. Light wind made sight fishing easy.',
        imageUrls: const ['ktt-local://feed-photo/catch-3'],
        createdAt: now.subtract(const Duration(days: 1)),
        likeCount: 1,
        commentCount: 0,
      ),
    ]);

    _comments.add(
      FeedComment(
        id: 'local-comment-1',
        postId: 'local-seed-1',
        userId: _adminUserId,
        userName: 'KTT Admin',
        text: 'Great report — tide was perfect.',
        createdAt: now.subtract(const Duration(hours: 4)),
      ),
    );
  }

  List<FishingFeedPost> get postsSnapshot =>
      List.unmodifiable(_posts.where((post) => post.isVisibleInFeed));

  List<FishingFeedPost> get allPostsSnapshot => List.unmodifiable(_posts);

  int get totalPostCount => _posts.where((post) => !post.isDeleted).length;

  Stream<List<FishingFeedPost>> watchAllPosts() {
    Future<void>.microtask(_emitPosts);
    return _postsController.stream;
  }

  Future<void> hidePost(String postId) async {
    await _updateModeration(postId, (post) => post.copyWith(isHidden: true));
  }

  Future<void> deletePost(String postId) async {
    await _updateModeration(postId, (post) => post.copyWith(isDeleted: true));
  }

  Future<void> restorePost(String postId) async {
    await _updateModeration(
      postId,
      (post) => post.copyWith(isHidden: false, isDeleted: false, reportCount: 0),
    );
  }

  Future<void> _updateModeration(
    String postId,
    FishingFeedPost Function(FishingFeedPost post) transform,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    final index = _posts.indexWhere((post) => post.id == postId);
    if (index == -1) {
      throw FeedException('Post not found.');
    }
    _posts[index] = transform(_posts[index]);
    _emitPosts();
  }

  void clearAllPosts() {
    _posts.clear();
    _comments.clear();
    _emitPosts();
  }

  void seedSamplePostsIfEmpty() {
    if (_posts.isNotEmpty) return;
    _seedSamplePosts();
    _emitPosts();
  }

  @override
  Stream<List<FishingFeedPost>> watchFeedPosts() {
    Future<void>.microtask(_emitPosts);
    return _postsController.stream.map(
      (posts) => posts.where((post) => post.isVisibleInFeed).toList(),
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
    await Future<void>.delayed(const Duration(milliseconds: 400));

    final post = FishingFeedPost(
      id: 'local-${DateTime.now().microsecondsSinceEpoch}',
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

    _posts.insert(0, post);
    _emitPosts();
    return post;
  }

  @override
  Future<void> toggleLike({
    required String postId,
    required String userId,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    final index = _posts.indexWhere((post) => post.id == postId);
    if (index == -1) {
      throw FeedException('Post not found.');
    }

    final post = _posts[index];
    final liked = post.likedByUserIds.contains(userId);
    final updatedLikes = liked
        ? post.likedByUserIds.where((id) => id != userId).toList()
        : [...post.likedByUserIds, userId];

    _posts[index] = post.copyWith(
      likedByUserIds: updatedLikes,
      likeCount: liked ? post.likeCount - 1 : post.likeCount + 1,
    );
    _emitPosts();
  }

  @override
  Future<void> addComment({
    required String postId,
    required String userId,
    required String userName,
    required String text,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final index = _posts.indexWhere((post) => post.id == postId);
    if (index == -1) {
      throw FeedException('Post not found.');
    }

    final comment = FeedComment(
      id: 'local-comment-${DateTime.now().microsecondsSinceEpoch}',
      postId: postId,
      userId: userId,
      userName: userName,
      text: text.trim(),
      createdAt: DateTime.now(),
    );
    _comments.add(comment);

    final post = _posts[index];
    _posts[index] = post.copyWith(commentCount: post.commentCount + 1);
    _emitPosts();
    _emitComments(postId);
  }

  @override
  Stream<List<FeedComment>> watchComments(String postId) {
    final controller = _commentControllers.putIfAbsent(
      postId,
      () => StreamController<List<FeedComment>>.broadcast(),
    );
    Future<void>.microtask(() => _emitComments(postId));
    return controller.stream;
  }

  @override
  Future<void> toggleSavedPost({
    required String postId,
    required String userId,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    final existingIndex = _savedPosts.indexWhere(
      (saved) => saved.userId == userId && saved.postId == postId,
    );

    if (existingIndex >= 0) {
      _savedPosts.removeAt(existingIndex);
    } else {
      _savedPosts.add(
        SavedPost(
          id: 'local-saved-${DateTime.now().microsecondsSinceEpoch}',
          userId: userId,
          postId: postId,
          savedAt: DateTime.now(),
        ),
      );
    }
    _emitSaved(userId);
  }

  @override
  Stream<Set<String>> watchSavedPostIds(String userId) {
    final controller = _savedControllers.putIfAbsent(
      userId,
      () => StreamController<Set<String>>.broadcast(),
    );
    Future<void>.microtask(() => _emitSaved(userId));
    return controller.stream;
  }

  void _emitPosts() {
    if (_postsController.isClosed) return;
    _postsController.add(List.unmodifiable(_posts));
  }

  void _emitComments(String postId) {
    final controller = _commentControllers[postId];
    if (controller == null || controller.isClosed) return;
    final comments = _comments
        .where((comment) => comment.postId == postId)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    controller.add(comments);
  }

  void _emitSaved(String userId) {
    final controller = _savedControllers[userId];
    if (controller == null || controller.isClosed) return;
    final ids = _savedPosts
        .where((saved) => saved.userId == userId)
        .map((saved) => saved.postId)
        .toSet();
    controller.add(ids);
  }

  void dispose() {
    _postsController.close();
    for (final controller in _commentControllers.values) {
      controller.close();
    }
    for (final controller in _savedControllers.values) {
      controller.close();
    }
  }
}
