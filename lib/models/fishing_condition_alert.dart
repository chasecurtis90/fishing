import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

/// Preferred tide state for a smart condition alert.
enum PreferredTideDirection {
  any,
  incoming,
  outgoing,
  high,
  low;

  String get label => switch (this) {
        PreferredTideDirection.any => 'Any tide',
        PreferredTideDirection.incoming => 'Incoming',
        PreferredTideDirection.outgoing => 'Outgoing',
        PreferredTideDirection.high => 'High tide',
        PreferredTideDirection.low => 'Low tide',
      };

  static PreferredTideDirection fromString(String value) {
    return PreferredTideDirection.values.firstWhere(
      (item) => item.name == value,
      orElse: () => PreferredTideDirection.any,
    );
  }
}

/// All supported wind compass labels for alert preferences.
abstract final class AlertWindDirections {
  static const all = [
    'N',
    'NE',
    'E',
    'SE',
    'S',
    'SW',
    'W',
    'NW',
  ];
}

/// Moon phase labels aligned with [MoonCalculator] output.
abstract final class AlertMoonPhases {
  static const all = [
    'New Moon',
    'Waxing Crescent',
    'First Quarter',
    'Waxing Gibbous',
    'Full Moon',
    'Waning Gibbous',
    'Last Quarter',
    'Waning Crescent',
  ];
}

class FishingConditionAlert {
  const FishingConditionAlert({
    required this.id,
    required this.userId,
    required this.alertName,
    required this.areaName,
    required this.latitude,
    required this.longitude,
    required this.radiusMiles,
    required this.targetSpecies,
    required this.minimumFishingScore,
    required this.maximumWindSpeedMph,
    required this.preferredWindDirections,
    required this.preferredTideDirection,
    this.minimumWaterTemperature,
    this.maximumWaterTemperature,
    required this.preferredMoonPhases,
    this.startTime,
    this.endTime,
    required this.isEnabled,
    this.lastTriggeredAt,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final String alertName;
  final String areaName;
  final double latitude;
  final double longitude;
  final double radiusMiles;
  final List<String> targetSpecies;
  final double minimumFishingScore;
  final double maximumWindSpeedMph;
  final List<String> preferredWindDirections;
  final PreferredTideDirection preferredTideDirection;
  final double? minimumWaterTemperature;
  final double? maximumWaterTemperature;
  final List<String> preferredMoonPhases;
  final TimeOfDay? startTime;
  final TimeOfDay? endTime;
  final bool isEnabled;
  final DateTime? lastTriggeredAt;
  final DateTime createdAt;

  bool get hasTimeWindow => startTime != null && endTime != null;

  FishingConditionAlert copyWith({
    String? alertName,
    String? areaName,
    double? latitude,
    double? longitude,
    double? radiusMiles,
    List<String>? targetSpecies,
    double? minimumFishingScore,
    double? maximumWindSpeedMph,
    List<String>? preferredWindDirections,
    PreferredTideDirection? preferredTideDirection,
    double? minimumWaterTemperature,
    double? maximumWaterTemperature,
    List<String>? preferredMoonPhases,
    TimeOfDay? startTime,
    TimeOfDay? endTime,
    bool? isEnabled,
    DateTime? lastTriggeredAt,
  }) {
    return FishingConditionAlert(
      id: id,
      userId: userId,
      alertName: alertName ?? this.alertName,
      areaName: areaName ?? this.areaName,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      radiusMiles: radiusMiles ?? this.radiusMiles,
      targetSpecies: targetSpecies ?? this.targetSpecies,
      minimumFishingScore: minimumFishingScore ?? this.minimumFishingScore,
      maximumWindSpeedMph: maximumWindSpeedMph ?? this.maximumWindSpeedMph,
      preferredWindDirections:
          preferredWindDirections ?? this.preferredWindDirections,
      preferredTideDirection:
          preferredTideDirection ?? this.preferredTideDirection,
      minimumWaterTemperature:
          minimumWaterTemperature ?? this.minimumWaterTemperature,
      maximumWaterTemperature:
          maximumWaterTemperature ?? this.maximumWaterTemperature,
      preferredMoonPhases: preferredMoonPhases ?? this.preferredMoonPhases,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      isEnabled: isEnabled ?? this.isEnabled,
      lastTriggeredAt: lastTriggeredAt ?? this.lastTriggeredAt,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toFirestoreMap() {
    return {
      'userId': userId,
      'alertName': alertName,
      'areaName': areaName,
      'latitude': latitude,
      'longitude': longitude,
      'radiusMiles': radiusMiles,
      'targetSpecies': targetSpecies,
      'minimumFishingScore': minimumFishingScore,
      'maximumWindSpeedMph': maximumWindSpeedMph,
      'preferredWindDirections': preferredWindDirections,
      'preferredTideDirection': preferredTideDirection.name,
      'minimumWaterTemperature': minimumWaterTemperature,
      'maximumWaterTemperature': maximumWaterTemperature,
      'preferredMoonPhases': preferredMoonPhases,
      'startTime': _timeToString(startTime),
      'endTime': _timeToString(endTime),
      'isEnabled': isEnabled,
      'lastTriggeredAt': lastTriggeredAt == null
          ? null
          : Timestamp.fromDate(lastTriggeredAt!),
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  factory FishingConditionAlert.fromFirestore({
    required String id,
    required Map<String, dynamic> data,
  }) {
    return FishingConditionAlert(
      id: id,
      userId: data['userId'] as String? ?? '',
      alertName: data['alertName'] as String? ?? '',
      areaName: data['areaName'] as String? ?? '',
      latitude: (data['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (data['longitude'] as num?)?.toDouble() ?? 0,
      radiusMiles: (data['radiusMiles'] as num?)?.toDouble() ?? 25,
      targetSpecies: List<String>.from(
        data['targetSpecies'] as List<dynamic>? ?? const [],
      ),
      minimumFishingScore:
          (data['minimumFishingScore'] as num?)?.toDouble() ?? 6,
      maximumWindSpeedMph:
          (data['maximumWindSpeedMph'] as num?)?.toDouble() ?? 15,
      preferredWindDirections: List<String>.from(
        data['preferredWindDirections'] as List<dynamic>? ?? const [],
      ),
      preferredTideDirection: PreferredTideDirection.fromString(
        data['preferredTideDirection'] as String? ?? 'any',
      ),
      minimumWaterTemperature:
          (data['minimumWaterTemperature'] as num?)?.toDouble(),
      maximumWaterTemperature:
          (data['maximumWaterTemperature'] as num?)?.toDouble(),
      preferredMoonPhases: List<String>.from(
        data['preferredMoonPhases'] as List<dynamic>? ?? const [],
      ),
      startTime: _parseTime(data['startTime']),
      endTime: _parseTime(data['endTime']),
      isEnabled: data['isEnabled'] as bool? ?? true,
      lastTriggeredAt: _parseDateTime(data['lastTriggeredAt']),
      createdAt: _parseDateTime(data['createdAt']) ?? DateTime.now(),
    );
  }

  static String? _timeToString(TimeOfDay? time) {
    if (time == null) return null;
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  static TimeOfDay? _parseTime(dynamic value) {
    if (value is! String || value.isEmpty) return null;
    final parts = value.split(':');
    if (parts.length != 2) return null;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return null;
    return TimeOfDay(hour: hour, minute: minute);
  }

  static DateTime? _parseDateTime(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    return null;
  }

  static String formatLastTriggered(DateTime? dateTime) {
    if (dateTime == null) return 'Never matched';
    final difference = DateTime.now().difference(dateTime);
    if (difference.inMinutes < 1) return 'Matched just now';
    if (difference.inMinutes < 60) {
      return 'Matched ${difference.inMinutes}m ago';
    }
    if (difference.inHours < 24) {
      return 'Matched ${difference.inHours}h ago';
    }
    return 'Matched ${dateTime.month}/${dateTime.day}/${dateTime.year}';
  }

  static String formatTimeWindow(TimeOfDay? start, TimeOfDay? end) {
    if (start == null || end == null) return 'Any time';
    return '${_formatTimeOfDay(start)} – ${_formatTimeOfDay(end)}';
  }

  static String _formatTimeOfDay(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }
}
