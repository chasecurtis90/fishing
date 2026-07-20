import '../models/feed_media_attachment.dart';
import 'feed_media_service.dart';
import 'local_feed_media_service.dart';

/// Firebase feed media stub — returns URLs ready for Storage integration later.
///
/// When Firebase Storage is connected, replace the upload body here without
/// changing feed UI code.
class FirebaseFeedMediaService extends FeedMediaService {
  FirebaseFeedMediaService({LocalFeedMediaService? fallback})
      : _fallback = fallback ?? LocalFeedMediaService();

  final LocalFeedMediaService _fallback;

  @override
  bool get supportsLocalPlaceholders => false;

  @override
  Future<List<String>> uploadPostImages(
    List<FeedMediaAttachment> attachments,
  ) async {
    if (attachments.isEmpty) return const [];

    // TODO(storage): Upload bytes to Firebase Storage and return download URLs.
    // For V1, persist placeholder URIs so the UI pipeline matches production.
    return _fallback.uploadPostImages(attachments);
  }
}
