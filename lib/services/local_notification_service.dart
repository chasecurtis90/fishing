import 'dart:async';

import 'notification_service.dart';

typedef InAppNotificationHandler = void Function({
  required String title,
  required String body,
});

/// Linux dev placeholder that surfaces in-app alert match notifications.
class LocalNotificationService extends NotificationService {
  LocalNotificationService({this.onShowNotification});

  InAppNotificationHandler? onShowNotification;

  @override
  bool get supportsInAppTestNotifications => true;

  void setHandler(InAppNotificationHandler handler) {
    onShowNotification = handler;
  }

  @override
  Future<void> showConditionAlertMatch({
    required String title,
    required String body,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    onShowNotification?.call(title: title, body: body);
  }
}
