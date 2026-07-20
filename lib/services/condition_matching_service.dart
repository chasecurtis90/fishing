import 'package:flutter/material.dart';

import '../models/condition_match_result.dart';
import '../models/fishing_condition_alert.dart';
import '../models/moon_data.dart';
import '../models/tide_data.dart';
import '../models/weather_data.dart';
import 'fishing_score_service.dart';
import 'moon_service.dart';
import 'tide_service.dart';
import 'weather_service.dart';

/// Evaluates smart condition alerts against live weather, tide, moon, and score data.
class ConditionMatchingService {
  ConditionMatchingService({
    required this.weatherService,
    required this.tideService,
    required this.moonService,
    required this.fishingScoreService,
  });

  final WeatherService weatherService;
  final TideService tideService;
  final MoonService moonService;
  final FishingScoreService fishingScoreService;

  Future<ConditionMatchResult> evaluate(FishingConditionAlert alert) async {
    final weather = await weatherService.getWeather(
      areaName: alert.areaName,
      latitude: alert.latitude,
      longitude: alert.longitude,
    );
    final tide = await tideService.getTideData(alert.areaName);
    final moon = await moonService.getMoonData(
      latitude: alert.latitude,
      longitude: alert.longitude,
    );
    final snapshot = await fishingScoreService.getMoonAndBiteForLocation(
      areaName: alert.areaName,
      latitude: alert.latitude,
      longitude: alert.longitude,
      targetSpecies: alert.targetSpecies,
    );

    if (weather == null || snapshot == null) {
      return const ConditionMatchResult(
        matches: false,
        summary: 'Unable to load current conditions for this alert.',
        details: [],
      );
    }

    final score = snapshot.fishingScore.score;
    final details = <ConditionMatchDetail>[
      _checkFishingScore(alert, score),
      _checkWindSpeed(alert, weather),
      _checkWindDirection(alert, weather),
      _checkTide(alert, tide),
      _checkWaterTemperature(alert, weather),
      _checkMoonPhase(alert, moon),
      _checkTimeWindow(alert),
      _checkTargetSpecies(alert, snapshot.fishingScore.recommendedSpecies),
    ];

    final matches = details.every((detail) => detail.passed);
    final passed = details.where((detail) => detail.passed).length;
    final summary = matches
        ? 'All ${details.length} conditions match for ${alert.areaName}.'
        : '$passed of ${details.length} conditions match for ${alert.areaName}.';

    return ConditionMatchResult(
      matches: matches,
      summary: summary,
      details: details,
    );
  }

  ConditionMatchDetail _checkFishingScore(
    FishingConditionAlert alert,
    double score,
  ) {
    final passed = score >= alert.minimumFishingScore;
    return ConditionMatchDetail(
      label: 'Fishing score',
      passed: passed,
      explanation: passed
          ? 'Score ${score.toStringAsFixed(1)} meets minimum ${alert.minimumFishingScore.toStringAsFixed(1)}.'
          : 'Score ${score.toStringAsFixed(1)} is below minimum ${alert.minimumFishingScore.toStringAsFixed(1)}.',
    );
  }

  ConditionMatchDetail _checkWindSpeed(
    FishingConditionAlert alert,
    WeatherData weather,
  ) {
    final passed = weather.windSpeedMph <= alert.maximumWindSpeedMph;
    return ConditionMatchDetail(
      label: 'Wind speed',
      passed: passed,
      explanation: passed
          ? 'Wind ${weather.windSpeedMph.round()} mph is within max ${alert.maximumWindSpeedMph.round()} mph.'
          : 'Wind ${weather.windSpeedMph.round()} mph exceeds max ${alert.maximumWindSpeedMph.round()} mph.',
    );
  }

  ConditionMatchDetail _checkWindDirection(
    FishingConditionAlert alert,
    WeatherData weather,
  ) {
    if (alert.preferredWindDirections.isEmpty) {
      return const ConditionMatchDetail(
        label: 'Wind direction',
        passed: true,
        explanation: 'Any wind direction accepted.',
      );
    }
    final passed = alert.preferredWindDirections.contains(weather.windDirection);
    return ConditionMatchDetail(
      label: 'Wind direction',
      passed: passed,
      explanation: passed
          ? 'Wind from ${weather.windDirection} matches preferred directions.'
          : 'Wind from ${weather.windDirection} is not in preferred directions (${alert.preferredWindDirections.join(', ')}).',
    );
  }

  ConditionMatchDetail _checkTide(
    FishingConditionAlert alert,
    TideData? tide,
  ) {
    if (alert.preferredTideDirection == PreferredTideDirection.any) {
      return const ConditionMatchDetail(
        label: 'Tide',
        passed: true,
        explanation: 'Any tide state accepted.',
      );
    }

    if (tide == null) {
      return const ConditionMatchDetail(
        label: 'Tide',
        passed: false,
        explanation: 'Tide data unavailable.',
      );
    }

    final passed = switch (alert.preferredTideDirection) {
      PreferredTideDirection.incoming => tide.tideDirection == 'Incoming',
      PreferredTideDirection.outgoing => tide.tideDirection == 'Outgoing',
      PreferredTideDirection.high => tide.nextTideEvent.label == 'High',
      PreferredTideDirection.low => tide.nextTideEvent.label == 'Low',
      PreferredTideDirection.any => true,
    };

    final expected = alert.preferredTideDirection.label;
    return ConditionMatchDetail(
      label: 'Tide',
      passed: passed,
      explanation: passed
          ? 'Current tide fits $expected preference (${tide.tideDirection}, next ${tide.nextTideEvent.label}).'
          : 'Current tide (${tide.tideDirection}, next ${tide.nextTideEvent.label}) does not fit $expected preference.',
    );
  }

  ConditionMatchDetail _checkWaterTemperature(
    FishingConditionAlert alert,
    WeatherData weather,
  ) {
    if (alert.minimumWaterTemperature == null &&
        alert.maximumWaterTemperature == null) {
      return const ConditionMatchDetail(
        label: 'Water temperature',
        passed: true,
        explanation: 'No water temperature range set.',
      );
    }

    // V1 uses air temperature as a proxy until dedicated water temp is available.
    final temp = weather.temperatureF;
    final min = alert.minimumWaterTemperature;
    final max = alert.maximumWaterTemperature;
    final belowMin = min != null && temp < min;
    final aboveMax = max != null && temp > max;
    final passed = !belowMin && !aboveMax;

    return ConditionMatchDetail(
      label: 'Water temperature',
      passed: passed,
      explanation: passed
          ? 'Estimated conditions temp ${temp.round()}°F fits your range.'
          : 'Estimated conditions temp ${temp.round()}°F is outside your range.',
    );
  }

  ConditionMatchDetail _checkMoonPhase(
    FishingConditionAlert alert,
    MoonData moon,
  ) {
    if (alert.preferredMoonPhases.isEmpty) {
      return const ConditionMatchDetail(
        label: 'Moon phase',
        passed: true,
        explanation: 'Any moon phase accepted.',
      );
    }

    final passed = alert.preferredMoonPhases.contains(moon.phaseName);
    return ConditionMatchDetail(
      label: 'Moon phase',
      passed: passed,
      explanation: passed
          ? '${moon.phaseName} matches preferred phases.'
          : '${moon.phaseName} is not in preferred phases (${alert.preferredMoonPhases.join(', ')}).',
    );
  }

  ConditionMatchDetail _checkTimeWindow(FishingConditionAlert alert) {
    if (!alert.hasTimeWindow) {
      return const ConditionMatchDetail(
        label: 'Time window',
        passed: true,
        explanation: 'Any time of day accepted.',
      );
    }

    final now = TimeOfDay.now();
    final passed = _isWithinWindow(now, alert.startTime!, alert.endTime!);
    return ConditionMatchDetail(
      label: 'Time window',
      passed: passed,
      explanation: passed
          ? 'Current time is within ${FishingConditionAlert.formatTimeWindow(alert.startTime, alert.endTime)}.'
          : 'Current time is outside ${FishingConditionAlert.formatTimeWindow(alert.startTime, alert.endTime)}.',
    );
  }

  ConditionMatchDetail _checkTargetSpecies(
    FishingConditionAlert alert,
    List<String> recommendedSpecies,
  ) {
    if (alert.targetSpecies.isEmpty) {
      return const ConditionMatchDetail(
        label: 'Target species',
        passed: true,
        explanation: 'No target species filter set.',
      );
    }

    final overlap = recommendedSpecies
        .where((species) => alert.targetSpecies.contains(species))
        .toList();
    final passed = overlap.isNotEmpty;
    return ConditionMatchDetail(
      label: 'Target species',
      passed: passed,
      explanation: passed
          ? 'Recommended species include ${overlap.join(', ')}.'
          : 'Recommended species (${recommendedSpecies.join(', ')}) do not overlap targets (${alert.targetSpecies.join(', ')}).',
    );
  }

  bool _isWithinWindow(TimeOfDay now, TimeOfDay start, TimeOfDay end) {
    final nowMinutes = now.hour * 60 + now.minute;
    final startMinutes = start.hour * 60 + start.minute;
    final endMinutes = end.hour * 60 + end.minute;

    if (startMinutes <= endMinutes) {
      return nowMinutes >= startMinutes && nowMinutes <= endMinutes;
    }
    return nowMinutes >= startMinutes || nowMinutes <= endMinutes;
  }
}
