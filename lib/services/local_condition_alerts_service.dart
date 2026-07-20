import 'dart:async';

import 'package:flutter/material.dart';

import '../models/fishing_condition_alert.dart';
import 'condition_alerts_service.dart';

/// In-memory smart alerts for Linux dev mode.
class LocalConditionAlertsService extends ConditionAlertsService {
  LocalConditionAlertsService() {
    _alerts.addAll(
      previewSamples(userId: 'local-admin@ktt.com'),
    );
  }

  final List<FishingConditionAlert> _alerts = [];
  final StreamController<List<FishingConditionAlert>> _controller =
      StreamController<List<FishingConditionAlert>>.broadcast();

  static List<FishingConditionAlert> previewSamples({required String userId}) {
    final now = DateTime.now();
    return [
      FishingConditionAlert(
        id: 'local-alert-preview-1',
        userId: userId,
        alertName: 'Morning Snook Window',
        areaName: 'Fort Pierce, FL',
        latitude: 27.4467,
        longitude: -80.3256,
        radiusMiles: 25,
        targetSpecies: const ['Snook', 'Redfish'],
        minimumFishingScore: 7,
        maximumWindSpeedMph: 12,
        preferredWindDirections: const ['NE', 'E'],
        preferredTideDirection: PreferredTideDirection.incoming,
        minimumWaterTemperature: 72,
        maximumWaterTemperature: 86,
        preferredMoonPhases: const ['New Moon', 'First Quarter'],
        startTime: const TimeOfDay(hour: 6, minute: 0),
        endTime: const TimeOfDay(hour: 10, minute: 0),
        isEnabled: true,
        lastTriggeredAt: now.subtract(const Duration(hours: 2)),
        createdAt: now.subtract(const Duration(days: 3)),
      ),
      FishingConditionAlert(
        id: 'local-alert-preview-2',
        userId: userId,
        alertName: 'Lagoon Redfish Push',
        areaName: 'Stuart, FL',
        latitude: 27.1975,
        longitude: -80.2528,
        radiusMiles: 25,
        targetSpecies: const ['Redfish', 'Spotted Seatrout'],
        minimumFishingScore: 6.5,
        maximumWindSpeedMph: 15,
        preferredWindDirections: const [],
        preferredTideDirection: PreferredTideDirection.outgoing,
        preferredMoonPhases: const [],
        isEnabled: false,
        createdAt: now.subtract(const Duration(days: 5)),
      ),
    ];
  }

  @override
  Stream<List<FishingConditionAlert>> watchAlerts(String userId) {
    Future<void>.microtask(() => _emit(userId));
    return _controller.stream.map(
      (alerts) => alerts.where((alert) => alert.userId == userId).toList(),
    );
  }

  @override
  Future<FishingConditionAlert> createAlert(
    FishingConditionAlert alert,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final saved = FishingConditionAlert(
      id: 'local-alert-${DateTime.now().microsecondsSinceEpoch}',
      userId: alert.userId,
      alertName: alert.alertName,
      areaName: alert.areaName,
      latitude: alert.latitude,
      longitude: alert.longitude,
      radiusMiles: alert.radiusMiles,
      targetSpecies: alert.targetSpecies,
      minimumFishingScore: alert.minimumFishingScore,
      maximumWindSpeedMph: alert.maximumWindSpeedMph,
      preferredWindDirections: alert.preferredWindDirections,
      preferredTideDirection: alert.preferredTideDirection,
      minimumWaterTemperature: alert.minimumWaterTemperature,
      maximumWaterTemperature: alert.maximumWaterTemperature,
      preferredMoonPhases: alert.preferredMoonPhases,
      startTime: alert.startTime,
      endTime: alert.endTime,
      isEnabled: alert.isEnabled,
      lastTriggeredAt: alert.lastTriggeredAt,
      createdAt: DateTime.now(),
    );
    _alerts.insert(0, saved);
    _emit(alert.userId);
    return saved;
  }

  @override
  Future<void> updateAlert(FishingConditionAlert alert) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final index = _alerts.indexWhere((item) => item.id == alert.id);
    if (index == -1) {
      throw ConditionAlertsException('Alert not found.');
    }
    _alerts[index] = alert;
    _emit(alert.userId);
  }

  @override
  Future<void> deleteAlert({
    required String alertId,
    required String userId,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    _alerts.removeWhere(
      (alert) => alert.id == alertId && alert.userId == userId,
    );
    _emit(userId);
  }

  @override
  Future<void> setAlertEnabled({
    required String alertId,
    required String userId,
    required bool isEnabled,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    final index = _alerts.indexWhere(
      (alert) => alert.id == alertId && alert.userId == userId,
    );
    if (index == -1) {
      throw ConditionAlertsException('Alert not found.');
    }
    _alerts[index] = _alerts[index].copyWith(isEnabled: isEnabled);
    _emit(userId);
  }

  @override
  Future<void> markAlertTriggered({
    required String alertId,
    required String userId,
    required DateTime triggeredAt,
  }) async {
    final index = _alerts.indexWhere(
      (alert) => alert.id == alertId && alert.userId == userId,
    );
    if (index == -1) return;
    _alerts[index] = _alerts[index].copyWith(lastTriggeredAt: triggeredAt);
    _emit(userId);
  }

  @override
  List<FishingConditionAlert> previewAlerts({required String userId}) {
    return previewSamples(userId: userId);
  }

  void _emit(String userId) {
    if (_controller.isClosed) return;
    _controller.add(List.unmodifiable(_alerts));
  }

  void dispose() {
    _controller.close();
  }
}
