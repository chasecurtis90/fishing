import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../models/fishing_condition_alert.dart';
import 'condition_alerts_service.dart';
import 'local_condition_alerts_service.dart';

class FirebaseConditionAlertsService extends ConditionAlertsService {
  FirebaseConditionAlertsService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  static const _collection = 'fishing_condition_alerts';

  final FirebaseFirestore _firestore;

  @override
  Stream<List<FishingConditionAlert>> watchAlerts(String userId) {
    return _firestore
        .collection(_collection)
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (doc) => FishingConditionAlert.fromFirestore(
                  id: doc.id,
                  data: doc.data(),
                ),
              )
              .toList(),
        );
  }

  @override
  Future<FishingConditionAlert> createAlert(
    FishingConditionAlert alert,
  ) async {
    try {
      final docRef = await _firestore.collection(_collection).add(
            alert.toFirestoreMap(),
          );
      return FishingConditionAlert(
        id: docRef.id,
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
        createdAt: alert.createdAt,
      );
    } on FirebaseException catch (error) {
      throw ConditionAlertsException(
        error.message ?? 'Unable to save this alert.',
      );
    }
  }

  @override
  Future<void> updateAlert(FishingConditionAlert alert) async {
    try {
      await _firestore.collection(_collection).doc(alert.id).update({
        'alertName': alert.alertName,
        'areaName': alert.areaName,
        'latitude': alert.latitude,
        'longitude': alert.longitude,
        'radiusMiles': alert.radiusMiles,
        'targetSpecies': alert.targetSpecies,
        'minimumFishingScore': alert.minimumFishingScore,
        'maximumWindSpeedMph': alert.maximumWindSpeedMph,
        'preferredWindDirections': alert.preferredWindDirections,
        'preferredTideDirection': alert.preferredTideDirection.name,
        'minimumWaterTemperature': alert.minimumWaterTemperature,
        'maximumWaterTemperature': alert.maximumWaterTemperature,
        'preferredMoonPhases': alert.preferredMoonPhases,
        'startTime': _timeString(alert.startTime),
        'endTime': _timeString(alert.endTime),
        'isEnabled': alert.isEnabled,
        'lastTriggeredAt': alert.lastTriggeredAt == null
            ? null
            : Timestamp.fromDate(alert.lastTriggeredAt!),
      });
    } on FirebaseException catch (error) {
      throw ConditionAlertsException(
        error.message ?? 'Unable to update this alert.',
      );
    }
  }

  String? _timeString(TimeOfDay? time) {
    if (time == null) return null;
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  @override
  Future<void> deleteAlert({
    required String alertId,
    required String userId,
  }) async {
    try {
      final doc = await _firestore.collection(_collection).doc(alertId).get();
      final owner = doc.data()?['userId'] as String?;
      if (owner != userId) {
        throw ConditionAlertsException('Alert not found.');
      }
      await doc.reference.delete();
    } on FirebaseException catch (error) {
      throw ConditionAlertsException(
        error.message ?? 'Unable to delete this alert.',
      );
    }
  }

  @override
  Future<void> setAlertEnabled({
    required String alertId,
    required String userId,
    required bool isEnabled,
  }) async {
    try {
      final docRef = _firestore.collection(_collection).doc(alertId);
      final doc = await docRef.get();
      if (doc.data()?['userId'] != userId) {
        throw ConditionAlertsException('Alert not found.');
      }
      await docRef.update({'isEnabled': isEnabled});
    } on FirebaseException catch (error) {
      throw ConditionAlertsException(
        error.message ?? 'Unable to update alert status.',
      );
    }
  }

  @override
  Future<void> markAlertTriggered({
    required String alertId,
    required String userId,
    required DateTime triggeredAt,
  }) async {
    try {
      final docRef = _firestore.collection(_collection).doc(alertId);
      final doc = await docRef.get();
      if (doc.data()?['userId'] != userId) return;
      await docRef.update({'lastTriggeredAt': Timestamp.fromDate(triggeredAt)});
    } on FirebaseException catch (_) {}
  }

  @override
  List<FishingConditionAlert> previewAlerts({required String userId}) {
    return LocalConditionAlertsService.previewSamples(userId: userId);
  }
}
