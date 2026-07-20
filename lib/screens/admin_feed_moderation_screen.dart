import 'package:flutter/material.dart';

import '../models/fishing_feed_post.dart';
import '../services/admin_service.dart';
import '../theme/app_colors.dart';
import '../utils/error_messages.dart';
import '../widgets/app_state_views.dart';

class AdminFeedModerationScreen extends StatefulWidget {
  const AdminFeedModerationScreen({
    super.key,
    required this.adminService,
  });

  final AdminService adminService;

  @override
  State<AdminFeedModerationScreen> createState() =>
      _AdminFeedModerationScreenState();
}

class _AdminFeedModerationScreenState extends State<AdminFeedModerationScreen> {
  int _retryGeneration = 0;

  AdminService get adminService => widget.adminService;

  Future<void> _confirmAction(
    BuildContext context, {
    required String title,
    required String message,
    required Future<void> Function() action,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    try {
      await action();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$title completed.')),
      );
    } on AdminServiceException catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Feed Moderation')),
      body: StreamBuilder<List<FishingFeedPost>>(
        key: ValueKey(_retryGeneration),
        stream: adminService.watchModerationPosts(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const AppLoadingView(message: 'Loading moderation queue…');
          }

          if (snapshot.hasError) {
            return AppErrorState(
              message: ErrorMessages.firestore(snapshot.error),
              onRetry: () => setState(() => _retryGeneration++),
            );
          }

          final posts = snapshot.data ?? const [];
          if (posts.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No reported or hidden posts in the moderation queue.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textSecondary, height: 1.4),
                ),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(18),
            itemCount: posts.length,
            separatorBuilder: (context, index) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final post = posts[index];
              return _ModerationCard(
                post: post,
                onHide: () => _confirmAction(
                  context,
                  title: 'Hide post',
                  message: 'Hide this post from the public fishing feed?',
                  action: () => adminService.hideFeedPost(post.id),
                ),
                onDelete: () => _confirmAction(
                  context,
                  title: 'Delete post',
                  message: 'Permanently remove this post from the feed?',
                  action: () => adminService.deleteFeedPost(post.id),
                ),
                onRestore: () => _confirmAction(
                  context,
                  title: 'Restore post',
                  message: 'Restore this post to the public feed?',
                  action: () => adminService.restoreFeedPost(post.id),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _ModerationCard extends StatelessWidget {
  const _ModerationCard({
    required this.post,
    required this.onHide,
    required this.onDelete,
    required this.onRestore,
  });

  final FishingFeedPost post;
  final VoidCallback onHide;
  final VoidCallback onDelete;
  final VoidCallback onRestore;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.oceanSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.sand.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${post.species} · ${post.userName}',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (post.reportCount > 0)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${post.reportCount} reports',
                    style: const TextStyle(
                      color: AppColors.error,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              if (post.isHidden)
                Container(
                  margin: const EdgeInsets.only(left: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.sand.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Hidden',
                    style: TextStyle(
                      color: AppColors.sand,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            post.generalLocation,
            style: const TextStyle(color: AppColors.aquaBright, fontSize: 12),
          ),
          const SizedBox(height: 6),
          Text(
            post.notes,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: AppColors.textSecondary, height: 1.35),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              if (!post.isHidden)
                OutlinedButton.icon(
                  onPressed: onHide,
                  icon: const Icon(Icons.visibility_off_outlined, size: 18),
                  label: const Text('Hide'),
                ),
              OutlinedButton.icon(
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline, size: 18),
                label: const Text('Delete'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side: BorderSide(color: AppColors.error.withValues(alpha: 0.5)),
                ),
              ),
              FilledButton.icon(
                onPressed: onRestore,
                icon: const Icon(Icons.restore, size: 18),
                label: const Text('Restore'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
