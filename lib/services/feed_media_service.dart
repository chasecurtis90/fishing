import '../models/feed_media_attachment.dart';

/// Uploads feed post photos. Swap implementations when Firebase Storage is ready.
abstract class FeedMediaService {
  /// Resolves attachments to URLs stored on feed posts.
  Future<List<String>> uploadPostImages(List<FeedMediaAttachment> attachments);

  /// Whether the UI should offer local placeholder attachments (Linux dev mode).
  bool get supportsLocalPlaceholders;
}

class FeedMediaException implements Exception {
  FeedMediaException(this.message);

  final String message;

  @override
  String toString() => message;
}
