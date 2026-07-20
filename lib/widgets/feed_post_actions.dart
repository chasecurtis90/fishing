import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/fishing_feed_post.dart';
import '../services/feed_service.dart';
import '../theme/app_colors.dart';

/// Like, comment, share, and save actions for a feed post card.
class FeedPostActions extends StatelessWidget {
  const FeedPostActions({
    super.key,
    required this.post,
    required this.feedService,
    required this.currentUserId,
    required this.isSaved,
    this.onComment,
    this.onShare,
  });

  final FishingFeedPost post;
  final FeedService feedService;
  final String? currentUserId;
  final bool isSaved;
  final VoidCallback? onComment;
  final VoidCallback? onShare;

  @override
  Widget build(BuildContext context) {
    final liked = currentUserId != null && post.isLikedBy(currentUserId!);

    return Row(
      children: [
        _ActionButton(
          icon: liked ? Icons.favorite : Icons.favorite_border,
          label: post.likeCount > 0 ? '${post.likeCount}' : 'Like',
          active: liked,
          onPressed: currentUserId == null
              ? null
              : () => _toggleLike(context),
        ),
        _ActionButton(
          icon: Icons.chat_bubble_outline,
          label: post.commentCount > 0 ? '${post.commentCount}' : 'Comment',
          onPressed: onComment,
        ),
        _ActionButton(
          icon: Icons.ios_share_outlined,
          label: 'Share',
          onPressed: onShare ?? () => _sharePost(context),
        ),
        _ActionButton(
          icon: isSaved ? Icons.bookmark : Icons.bookmark_border,
          label: 'Save',
          active: isSaved,
          onPressed: currentUserId == null
              ? null
              : () => _toggleSave(context),
        ),
      ],
    );
  }

  Future<void> _toggleLike(BuildContext context) async {
    try {
      await feedService.toggleLike(
        postId: post.id,
        userId: currentUserId!,
      );
    } on FeedException catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    }
  }

  Future<void> _toggleSave(BuildContext context) async {
    try {
      await feedService.toggleSavedPost(
        postId: post.id,
        userId: currentUserId!,
      );
    } on FeedException catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    }
  }

  void _sharePost(BuildContext context) {
    final text =
        '${post.species} at ${post.generalLocation} — shared from KTT Fishing';
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Post details copied to clipboard.')),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    this.onPressed,
    this.active = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.sand : AppColors.textSecondary;

    return Expanded(
      child: TextButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 18, color: color),
        label: Text(
          label,
          style: TextStyle(color: color, fontSize: 12),
        ),
      ),
    );
  }
}
