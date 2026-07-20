/// Maps raw exceptions and service errors to user-friendly copy.
abstract final class ErrorMessages {
  static String friendly(Object? error, {String fallback = 'Something went wrong. Please try again.'}) {
    if (error == null) return fallback;

    final message = error.toString().trim();
    if (message.isEmpty) return fallback;

    // Already friendly short messages from domain exceptions.
    if (!_looksTechnical(message)) return message;

    final lower = message.toLowerCase();

    if (_matchesAny(lower, ['network', 'socket', 'connection', 'offline', 'unavailable'])) {
      return 'Network connection problem. Check your internet and try again.';
    }
    if (_matchesAny(lower, ['permission-denied', 'permission denied'])) {
      return 'You do not have permission to perform this action.';
    }
    if (_matchesAny(lower, ['unauthenticated', 'not authorized', 'sign in'])) {
      return 'Please sign in again to continue.';
    }
    if (_matchesAny(lower, ['not-found', 'not found'])) {
      return 'The requested item could not be found.';
    }
    if (_matchesAny(lower, ['firebase', 'firestore', 'cloud_firestore'])) {
      return 'Unable to reach KTT servers. Please try again in a moment.';
    }
    if (_matchesAny(lower, ['timeout', 'deadline', 'timed out'])) {
      return 'The request timed out. Please try again.';
    }
    if (_matchesAny(lower, ['too-many-requests', 'quota'])) {
      return 'Too many requests. Please wait a moment and try again.';
    }

    return fallback;
  }

  static String auth(Object? error) => friendly(
        error,
        fallback: 'Authentication failed. Please check your credentials and try again.',
      );

  static String network(Object? error) => friendly(
        error,
        fallback: 'Network error. Check your connection and try again.',
      );

  static String firestore(Object? error) => friendly(
        error,
        fallback: 'Unable to load data right now. Please try again.',
      );

  static bool _looksTechnical(String message) {
    return message.contains('Exception') ||
        message.contains('Error:') ||
        message.contains('firebase') ||
        message.contains('Firebase') ||
        message.length > 120;
  }

  static bool _matchesAny(String value, List<String> needles) {
    for (final needle in needles) {
      if (value.contains(needle)) return true;
    }
    return false;
  }
}
