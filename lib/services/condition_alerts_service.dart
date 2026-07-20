import '../models/fishing_condition_alert.dart';

class ConditionAlertsException implements Exception {
  ConditionAlertsException(this.message);

  final String message;

  @override
  String toString() => message;
}

abstract class ConditionAlertsService {
  Stream<List<FishingConditionAlert>> watchAlerts(String userId);

  Future<FishingConditionAlert> createAlert(FishingConditionAlert alert);

  Future<void> updateAlert(FishingConditionAlert alert);

  Future<void> deleteAlert({required String alertId, required String userId});

  Future<void> setAlertEnabled({
    required String alertId,
    required String userId,
    required bool isEnabled,
  });

  Future<void> markAlertTriggered({
    required String alertId,
    required String userId,
    required DateTime triggeredAt,
  });

  /// Read-only sample alerts shown to free users in preview mode.
  List<FishingConditionAlert> previewAlerts({required String userId});
}
