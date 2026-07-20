import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'feed_post_image.dart';

/// Swipeable photo gallery for feed posts with one or more images.
class FeedPostGallery extends StatefulWidget {
  const FeedPostGallery({
    super.key,
    required this.imageUrls,
    this.height = 220,
    this.onPhotoTap,
  });

  final List<String> imageUrls;
  final double height;
  final void Function(int index)? onPhotoTap;

  @override
  State<FeedPostGallery> createState() => _FeedPostGalleryState();
}

class _FeedPostGalleryState extends State<FeedPostGallery> {
  late final PageController _controller;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _controller = PageController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.imageUrls.isEmpty) {
      return const SizedBox.shrink();
    }

    if (widget.imageUrls.length == 1) {
      return FeedPostImage(
        imageUrl: widget.imageUrls.first,
        height: widget.height,
        width: double.infinity,
        onTap: widget.onPhotoTap == null
            ? null
            : () => widget.onPhotoTap!(0),
      );
    }

    return Column(
      children: [
        SizedBox(
          height: widget.height,
          child: PageView.builder(
            controller: _controller,
            itemCount: widget.imageUrls.length,
            onPageChanged: (index) => setState(() => _currentIndex = index),
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: FeedPostImage(
                  imageUrl: widget.imageUrls[index],
                  height: widget.height,
                  width: double.infinity,
                  onTap: widget.onPhotoTap == null
                      ? null
                      : () => widget.onPhotoTap!(index),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var index = 0; index < widget.imageUrls.length; index++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: _currentIndex == index ? 18 : 7,
                height: 7,
                decoration: BoxDecoration(
                  color: _currentIndex == index
                      ? AppColors.sand
                      : AppColors.textSecondary.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
