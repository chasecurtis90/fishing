import '../models/feed_media_attachment.dart';
import 'feed_media_service.dart';

/// Generates local placeholder URIs for feed photos on platforms without Storage.
class LocalFeedMediaService extends FeedMediaService {
  @override
  bool get supportsLocalPlaceholders => true;

  @override
  Future<List<String>> uploadPostImages(
    List<FeedMediaAttachment> attachments,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (attachments.isEmpty) return const [];
    if (attachments.length > FeedMediaAttachment.maxPhotosPerPost) {
      throw FeedMediaException(
        'You can attach up to ${FeedMediaAttachment.maxPhotosPerPost} photos.',
      );
    }
    return [
      for (final attachment in attachments)
        FeedMediaUri.placeholder(attachment.placeholderKey),
    ];
  }
}
