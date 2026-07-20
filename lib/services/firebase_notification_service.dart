import 'notification_service.dart';

/// No-op notification stub for Firebase platforms until push is wired.
class FirebaseNotificationService extends NotificationService {
  @override
  bool get supportsInAppTestNotifications => false;

  @override
  Future<void> showConditionAlertMatch({
    required String title,
    required String body,
  }) async {}
}
