import 'package:flutter/material.dart';

import '../models/feed_media_attachment.dart';
import '../models/fishing_feed_post.dart';
import '../services/auth_service.dart';
import '../services/feed_media_service.dart';
import '../services/feed_service.dart';
import '../theme/app_colors.dart';
import '../widgets/feed_post_image.dart';

class AddFeedPostScreen extends StatefulWidget {
  const AddFeedPostScreen({
    super.key,
    required this.authService,
    required this.feedService,
    required this.feedMediaService,
  });

  final AuthService authService;
  final FeedService feedService;
  final FeedMediaService feedMediaService;

  @override
  State<AddFeedPostScreen> createState() => _AddFeedPostScreenState();
}

class _AddFeedPostScreenState extends State<AddFeedPostScreen> {
  final _formKey = GlobalKey<FormState>();
  final _baitController = TextEditingController();
  final _generalLocationController = TextEditingController();
  final _notesController = TextEditingController();

  String? _selectedSpecies;
  FeedFishingType _fishingType = FeedFishingType.inshore;
  bool _isPublishing = false;
  final List<FeedMediaAttachment> _attachments = [];

  @override
  void dispose() {
    _baitController.dispose();
    _generalLocationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _addPlaceholderPhoto() {
    if (_attachments.length >= FeedMediaAttachment.maxPhotosPerPost) return;
    setState(() {
      _attachments.add(
        FeedMediaAttachment(
          placeholderKey: 'catch-${_attachments.length + 1}',
        ),
      );
    });
  }

  void _removeAttachment(int index) {
    setState(() => _attachments.removeAt(index));
  }

  Future<void> _publishPost() async {
    if (!_formKey.currentState!.validate()) return;

    final userId = widget.authService.currentUserId;
    final userName = widget.authService.currentUser?.name;
    if (userId == null || userName == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You must be signed in to publish a feed post.'),
        ),
      );
      return;
    }

    setState(() => _isPublishing = true);
    try {
      List<String> imageUrls = const [];
      if (_attachments.isNotEmpty) {
        imageUrls =
            await widget.feedMediaService.uploadPostImages(_attachments);
      }

      await widget.feedService.publishFeedPost(
        userId: userId,
        userName: userName,
        species: _selectedSpecies!,
        bait: _baitController.text.trim(),
        generalLocation: _generalLocationController.text.trim(),
        fishingType: _fishingType,
        notes: _notesController.text.trim(),
        imageUrls: imageUrls,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Feed post published successfully.')),
      );
      Navigator.of(context).pop(true);
    } on FeedException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    } on FeedMediaException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    } finally {
      if (mounted) setState(() => _isPublishing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final supportsPlaceholders = widget.feedMediaService.supportsLocalPlaceholders;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Feed Post'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: _selectedSpecies,
                  decoration: const InputDecoration(
                    labelText: 'Species',
                    prefixIcon: Icon(Icons.set_meal_outlined),
                  ),
                  items: [
                    for (final species in FishingFeedPost.speciesOptions)
                      DropdownMenuItem(
                        value: species,
                        child: Text(species),
                      ),
                  ],
                  onChanged: _isPublishing
                      ? null
                      : (value) => setState(() => _selectedSpecies = value),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Select a species';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _baitController,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Bait',
                    hintText: 'e.g. Live pilchards, soft plastic',
                    prefixIcon: Icon(Icons.bubble_chart_outlined),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Enter the bait used';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _generalLocationController,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'General Location',
                    hintText: 'e.g. Fort Pierce Inlet, Stuart Flats',
                    prefixIcon: Icon(Icons.place_outlined),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Enter a general location';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                const Text(
                  'Fishing Type',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 10),
                SegmentedButton<FeedFishingType>(
                  segments: [
                    for (final type in FeedFishingType.values)
                      ButtonSegment(
                        value: type,
                        label: Text(type.label),
                      ),
                  ],
                  selected: {_fishingType},
                  onSelectionChanged: _isPublishing
                      ? null
                      : (selection) {
                          setState(() => _fishingType = selection.first);
                        },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _notesController,
                  maxLines: 4,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Notes',
                    hintText: 'Tide, conditions, bite details…',
                    alignLabelWithHint: true,
                    prefixIcon: Icon(Icons.notes_outlined),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Add a few notes about the catch';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    const Text(
                      'Photos',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${_attachments.length}/${FeedMediaAttachment.maxPhotosPerPost}',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (_attachments.isEmpty)
                  _PhotoPickerEmpty(
                    supportsPlaceholders: supportsPlaceholders,
                    onAdd: _addPlaceholderPhoto,
                    isDisabled: _isPublishing,
                  )
                else
                  SizedBox(
                    height: 110,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _attachments.length +
                          (_attachments.length <
                                  FeedMediaAttachment.maxPhotosPerPost
                              ? 1
                              : 0),
                      separatorBuilder: (_, _) => const SizedBox(width: 10),
                      itemBuilder: (context, index) {
                        if (index < _attachments.length) {
                          final attachment = _attachments[index];
                          final previewUrl = FeedMediaUri.placeholder(
                            attachment.placeholderKey,
                          );
                          return Stack(
                            children: [
                              FeedPostImage(
                                imageUrl: previewUrl,
                                width: 110,
                                height: 110,
                              ),
                              Positioned(
                                top: 4,
                                right: 4,
                                child: Material(
                                  color: Colors.black54,
                                  shape: const CircleBorder(),
                                  child: InkWell(
                                    customBorder: const CircleBorder(),
                                    onTap: _isPublishing
                                        ? null
                                        : () => _removeAttachment(index),
                                    child: const Padding(
                                      padding: EdgeInsets.all(4),
                                      child: Icon(
                                        Icons.close,
                                        size: 16,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        }

                        return _AddPhotoTile(
                          onTap: _isPublishing ? null : _addPlaceholderPhoto,
                        );
                      },
                    ),
                  ),
                if (!supportsPlaceholders) ...[
                  const SizedBox(height: 8),
                  const Text(
                    'Firebase Storage upload will replace local placeholders on mobile.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
                const SizedBox(height: 28),
                ElevatedButton(
                  onPressed: _isPublishing ? null : _publishPost,
                  child: _isPublishing
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Publish Post'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PhotoPickerEmpty extends StatelessWidget {
  const _PhotoPickerEmpty({
    required this.supportsPlaceholders,
    required this.onAdd,
    required this.isDisabled,
  });

  final bool supportsPlaceholders;
  final VoidCallback onAdd;
  final bool isDisabled;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: isDisabled ? null : onAdd,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 140,
        decoration: BoxDecoration(
          color: AppColors.oceanSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.oceanLight.withValues(alpha: 0.45),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.add_a_photo_outlined,
              color: AppColors.textSecondary,
              size: 36,
            ),
            const SizedBox(height: 10),
            Text(
              supportsPlaceholders
                  ? 'Add placeholder catch photos'
                  : 'Add catch photos',
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddPhotoTile extends StatelessWidget {
  const _AddPhotoTile({this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 110,
        height: 110,
        decoration: BoxDecoration(
          color: AppColors.oceanMid,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.oceanLight.withValues(alpha: 0.4)),
        ),
        child: const Icon(
          Icons.add_a_photo_outlined,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}
