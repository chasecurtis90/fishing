/// Local placeholder attachment for feed photos before Firebase Storage is wired.
class FeedMediaAttachment {
  const FeedMediaAttachment({
    required this.placeholderKey,
  });

  /// Stable key used by [FeedMediaService] to produce a display URL.
  final String placeholderKey;

  static const maxPhotosPerPost = 4;

  static List<FeedMediaAttachment> placeholderSet(int count) {
    return [
      for (var index = 0; index < count; index++)
        FeedMediaAttachment(placeholderKey: 'catch-${index + 1}'),
    ];
  }
}

/// URI scheme for locally generated feed media until cloud storage is connected.
abstract final class FeedMediaUri {
  static const scheme = 'ktt-local';
  static const host = 'feed-photo';

  static String placeholder(String key) => '$scheme://$host/$key';

  static bool isLocalPlaceholder(String url) =>
      url.startsWith('$scheme://$host/');

  static String? placeholderKey(String url) {
    if (!isLocalPlaceholder(url)) return null;
    final uri = Uri.tryParse(url);
    if (uri == null || uri.pathSegments.isEmpty) return null;
    return uri.pathSegments.last;
  }
}
