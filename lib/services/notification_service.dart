/// Placeholder notification contract until push notifications are added.
abstract class NotificationService {
  bool get supportsInAppTestNotifications;

  Future<void> showConditionAlertMatch({
    required String title,
    required String body,
  });
}

class NotificationException implements Exception {
  NotificationException(this.message);

  final String message;

  @override
  String toString() => message;
}
