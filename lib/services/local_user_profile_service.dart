import 'dart:async';

import '../models/fishing_feed_post.dart';
import '../models/public_user_profile.dart';
import 'local_auth_service.dart';
import 'user_profile_service.dart';

/// In-memory public profiles for Linux dev mode.
class LocalUserProfileService extends UserProfileService {
  LocalUserProfileService({
    required this.authService,
    List<FishingFeedPost> Function()? postsProvider,
  }) : _postsProvider = postsProvider ?? (() => const []);

  final LocalAuthService authService;
  final List<FishingFeedPost> Function() _postsProvider;

  @override
  Future<PublicUserProfile?> fetchPublicProfile(String userId) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    return _buildProfile(userId);
  }

  @override
  Stream<PublicUserProfile?> watchPublicProfile(String userId) {
    final controller = StreamController<PublicUserProfile?>();
    Future<void>.microtask(() async {
      controller.add(await fetchPublicProfile(userId));
    });
    return controller.stream;
  }

  PublicUserProfile? _buildProfile(String userId) {
    final profile = authService.getProfileByUserId(userId);
    if (profile == null) return null;

    final catchCount =
        _postsProvider().where((post) => post.userId == userId).length;

    return PublicUserProfile.fromUserProfile(
      userId: userId,
      profile: profile,
      totalCatchesPosted: catchCount,
    );
  }
}
