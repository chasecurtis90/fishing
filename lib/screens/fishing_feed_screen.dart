import 'package:flutter/material.dart';

import '../models/fishing_feed_post.dart';
import '../services/auth_service.dart';
import '../services/feed_media_service.dart';
import '../services/feed_service.dart';
import '../services/user_profile_service.dart';
import '../theme/app_colors.dart';
import '../utils/error_messages.dart';
import '../widgets/app_state_views.dart';
import '../widgets/feed_comments_sheet.dart';
import '../widgets/feed_post_actions.dart';
import '../widgets/feed_post_gallery.dart';
import 'add_feed_post_screen.dart';
import 'fullscreen_photo_screen.dart';
import 'public_profile_screen.dart';

enum _FeedFilter { all, inshore, offshore, freshwater }

class FishingFeedScreen extends StatefulWidget {
  const FishingFeedScreen({
    super.key,
    required this.homeArea,
    required this.authService,
    required this.feedService,
    required this.feedMediaService,
    required this.userProfileService,
  });

  final String homeArea;
  final AuthService authService;
  final FeedService feedService;
  final FeedMediaService feedMediaService;
  final UserProfileService userProfileService;

  @override
  State<FishingFeedScreen> createState() => _FishingFeedScreenState();
}

class _FishingFeedScreenState extends State<FishingFeedScreen> {
  _FeedFilter _filter = _FeedFilter.all;
  int _retryGeneration = 0;

  Future<void> _openAddPost() async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => AddFeedPostScreen(
          authService: widget.authService,
          feedService: widget.feedService,
          feedMediaService: widget.feedMediaService,
        ),
      ),
    );
  }

  void _openProfile(String userId) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PublicProfileScreen(
          userId: userId,
          userProfileService: widget.userProfileService,
        ),
      ),
    );
  }

  void _openPhotos(List<String> imageUrls, int initialIndex) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FullScreenPhotoScreen(
          imageUrls: imageUrls,
          initialIndex: initialIndex,
        ),
      ),
    );
  }

  List<FishingFeedPost> _applyFilter(List<FishingFeedPost> posts) {
    return switch (_filter) {
      _FeedFilter.all => posts,
      _FeedFilter.inshore => posts
          .where((post) => post.fishingType == FeedFishingType.inshore)
          .toList(),
      _FeedFilter.offshore => posts
          .where((post) => post.fishingType == FeedFishingType.offshore)
          .toList(),
      _FeedFilter.freshwater => posts
          .where((post) => post.fishingType == FeedFishingType.freshwater)
          .toList(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = widget.authService.currentUserId;

    return Scaffold(
      body: StreamBuilder<Set<String>>(
        stream: currentUserId == null
            ? Stream.value(<String>{})
            : widget.feedService.watchSavedPostIds(currentUserId),
        builder: (context, savedSnapshot) {
          final savedPostIds = savedSnapshot.data ?? {};

          return StreamBuilder<List<FishingFeedPost>>(
            key: ValueKey(_retryGeneration),
            stream: widget.feedService.watchFeedPosts(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting &&
                  !snapshot.hasData) {
                return const AppLoadingView(message: 'Loading fishing feed…');
              }

              if (snapshot.hasError) {
                return AppErrorState(
                  message: ErrorMessages.firestore(snapshot.error),
                  onRetry: () => setState(() => _retryGeneration++),
                );
              }

              final allPosts = snapshot.data ?? const [];
              final posts = _applyFilter(allPosts);

              return RefreshIndicator(
                onRefresh: () async {
                  setState(() => _retryGeneration++);
                  await Future<void>.delayed(const Duration(milliseconds: 300));
                },
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(18, 18, 18, 0),
                      sliver: SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Fishing Feed',
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Member catch posts and notes near ${widget.homeArea}.',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 20),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  _FilterChip(
                                    label: 'All',
                                    selected: _filter == _FeedFilter.all,
                                    onSelected: () =>
                                        setState(() => _filter = _FeedFilter.all),
                                  ),
                                  const SizedBox(width: 8),
                                  _FilterChip(
                                    label: 'Inshore',
                                    selected: _filter == _FeedFilter.inshore,
                                    onSelected: () => setState(
                                      () => _filter = _FeedFilter.inshore,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  _FilterChip(
                                    label: 'Offshore',
                                    selected: _filter == _FeedFilter.offshore,
                                    onSelected: () => setState(
                                      () => _filter = _FeedFilter.offshore,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  _FilterChip(
                                    label: 'Freshwater',
                                    selected: _filter == _FeedFilter.freshwater,
                                    onSelected: () => setState(
                                      () => _filter = _FeedFilter.freshwater,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),
                          ],
                        ),
                      ),
                    ),
                    if (allPosts.isEmpty)
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        sliver: SliverToBoxAdapter(
                          child: AppEmptyState(
                            icon: Icons.dynamic_feed_outlined,
                            title: 'No feed posts yet',
                            subtitle:
                                'Be the first to share a catch post near ${widget.homeArea}.',
                          ),
                        ),
                      )
                    else if (posts.isEmpty)
                      const SliverPadding(
                        padding: EdgeInsets.symmetric(horizontal: 18, vertical: 32),
                        sliver: SliverToBoxAdapter(
                          child: Text(
                            'No feed posts match this filter.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AppColors.textSecondary),
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
                        sliver: SliverList.separated(
                          itemCount: posts.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final post = posts[index];
                            return _FeedPostCard(
                              post: post,
                              feedService: widget.feedService,
                              currentUserId: currentUserId,
                              currentUserName:
                                  widget.authService.currentUser?.name,
                              isSaved: savedPostIds.contains(post.id),
                              onOpenProfile: () => _openProfile(post.userId),
                              onOpenPhoto: (photoIndex) =>
                                  _openPhotos(post.imageUrls, photoIndex),
                            );
                          },
                        ),
                      ),
                  ],
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddPost,
        tooltip: 'Add fishing post',
        icon: const Icon(Icons.add),
        label: const Text('Add Post'),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      selectedColor: AppColors.aqua.withValues(alpha: 0.35),
      checkmarkColor: AppColors.aquaBright,
      labelStyle: TextStyle(
        color: selected ? AppColors.textPrimary : AppColors.textSecondary,
      ),
      side: BorderSide(
        color: selected
            ? AppColors.aqua
            : AppColors.oceanLight.withValues(alpha: 0.5),
      ),
      onSelected: (_) => onSelected(),
    );
  }
}

class _FeedPostCard extends StatelessWidget {
  const _FeedPostCard({
    required this.post,
    required this.feedService,
    required this.currentUserId,
    required this.currentUserName,
    required this.isSaved,
    required this.onOpenProfile,
    required this.onOpenPhoto,
  });

  final FishingFeedPost post;
  final FeedService feedService;
  final String? currentUserId;
  final String? currentUserName;
  final bool isSaved;
  final VoidCallback onOpenProfile;
  final void Function(int index) onOpenPhoto;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.oceanSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.oceanLight.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.set_meal,
                          color: AppColors.aqua,
                          size: 22,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            post.species,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        Text(
                          FishingFeedPost.formatTimeAgo(post.createdAt),
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      post.generalLocation,
                      style: const TextStyle(
                        color: AppColors.aquaBright,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Bait: ${post.bait}',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 4),
                    InkWell(
                      onTap: onOpenProfile,
                      borderRadius: BorderRadius.circular(6),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Text(
                          post.userName,
                          style: const TextStyle(
                            color: AppColors.sand,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            decoration: TextDecoration.underline,
                            decorationColor: AppColors.sand,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (post.imageUrls.isNotEmpty) ...[
            const SizedBox(height: 12),
            FeedPostGallery(
              imageUrls: post.imageUrls,
              onPhotoTap: onOpenPhoto,
            ),
          ],
          const SizedBox(height: 10),
          Text(
            post.notes,
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
          ),
          const SizedBox(height: 4),
          FeedPostActions(
            post: post,
            feedService: feedService,
            currentUserId: currentUserId,
            isSaved: isSaved,
            onComment: () => FeedCommentsSheet.show(
              context,
              post: post,
              feedService: feedService,
              currentUserId: currentUserId,
              currentUserName: currentUserName,
            ),
          ),
        ],
      ),
    );
  }
}
