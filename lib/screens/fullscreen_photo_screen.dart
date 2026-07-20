import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../widgets/feed_post_image.dart';

/// Full-screen photo viewer for feed post images.
class FullScreenPhotoScreen extends StatefulWidget {
  const FullScreenPhotoScreen({
    super.key,
    required this.imageUrls,
    this.initialIndex = 0,
  });

  final List<String> imageUrls;
  final int initialIndex;

  @override
  State<FullScreenPhotoScreen> createState() => _FullScreenPhotoScreenState();
}

class _FullScreenPhotoScreenState extends State<FullScreenPhotoScreen> {
  late final PageController _controller;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _controller = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: AppColors.textPrimary,
        title: Text('${_currentIndex + 1} / ${widget.imageUrls.length}'),
      ),
      body: PageView.builder(
        controller: _controller,
        itemCount: widget.imageUrls.length,
        onPageChanged: (index) => setState(() => _currentIndex = index),
        itemBuilder: (context, index) {
          return InteractiveViewer(
            minScale: 0.8,
            maxScale: 4,
            child: Center(
              child: FeedPostImage(
                imageUrl: widget.imageUrls[index],
                fit: BoxFit.contain,
                borderRadius: 0,
              ),
            ),
          );
        },
      ),
    );
  }
}
