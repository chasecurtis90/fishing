import '../models/fishing_score.dart';
import '../models/moon_and_bite_snapshot.dart';
import '../models/tide_data.dart';
import '../models/user_profile.dart';
import '../models/weather_data.dart';
import 'moon_service.dart';
import 'tide_service.dart';
import 'weather_service.dart';

class FishingScoreServiceException implements Exception {
  FishingScoreServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Version 1 bite score built from weather, tide, moon, and sun timing.
class FishingScoreService {
  FishingScoreService({
    required this.weatherService,
    required this.tideService,
    required this.moonService,
  });

  final WeatherService weatherService;
  final TideService tideService;
  final MoonService moonService;

  Stream<MoonAndBiteSnapshot?> watchMoonAndBite(UserProfile profile) async* {
    yield await getMoonAndBite(profile);
    await for (final _ in Stream.periodic(const Duration(minutes: 15))) {
      yield await getMoonAndBite(profile);
    }
  }

  Future<MoonAndBiteSnapshot?> getMoonAndBite(UserProfile profile) async {
    return getMoonAndBiteForLocation(
      areaName: profile.homeWaters,
      latitude: profile.latitude,
      longitude: profile.longitude,
      fishingType: profile.fishingType,
      targetSpecies: profile.targetSpecies,
    );
  }

  Future<MoonAndBiteSnapshot?> getMoonAndBiteForLocation({
    required String areaName,
    required double latitude,
    required double longitude,
    FishingType fishingType = FishingType.inshore,
    List<String> targetSpecies = const [],
  }) async {
    try {
      final weather = await weatherService.getWeather(
        areaName: areaName,
        latitude: latitude,
        longitude: longitude,
      );
      final tide = await tideService.getTideData(areaName);
      final moon = await moonService.getMoonData(
        latitude: latitude,
        longitude: longitude,
      );

      if (weather == null) {
        return null;
      }

      final profile = UserProfile.v1(
        name: 'Alert',
        email: 'alert@local',
        fishingType: fishingType,
        targetSpecies: targetSpecies,
      );

      final score = _calculateScore(
        profile: profile,
        weather: weather,
        tide: tide,
        moonPhaseName: moon.phaseName,
        moonIllumination: moon.illuminationPercent,
      );

      return MoonAndBiteSnapshot(moon: moon, fishingScore: score);
    } catch (error) {
      if (error is WeatherServiceException ||
          error is FishingScoreServiceException) {
        throw FishingScoreServiceException(error.toString());
      }
      throw FishingScoreServiceException(
        'Unable to calculate the fishing score right now.',
      );
    }
  }

  FishingScore _calculateScore({
    required UserProfile profile,
    required WeatherData weather,
    required TideData? tide,
    required String moonPhaseName,
    required int moonIllumination,
  }) {
    final now = DateTime.now();
    var points = 5.0;
    final reasons = <String>[];

    // Wind speed: light to moderate is best for inshore fishing.
    final wind = weather.windSpeedMph;
    if (wind >= 5 && wind <= 12) {
      points += 1.2;
      reasons.add('comfortable wind');
    } else if (wind > 12 && wind <= 18) {
      points += 0.4;
      reasons.add('manageable wind');
    } else if (wind > 18) {
      points -= 1.5;
      reasons.add('strong wind');
    } else {
      points -= 0.3;
      reasons.add('very light wind');
    }

    // Barometric pressure: stable or slightly higher is favorable.
    final pressure = weather.pressureMb;
    if (pressure >= 1014 && pressure <= 1022) {
      points += 1.0;
      reasons.add('stable pressure');
    } else if (pressure >= 1008 && pressure < 1014) {
      points += 0.3;
    } else if (pressure < 1008) {
      points -= 1.0;
      reasons.add('low pressure');
    }

    // Tide direction and proximity to the next tide change.
    var minutesUntilNextTide = 180;
    var tideDirection = 'steady water';
    if (tide != null) {
      tideDirection = tide.tideDirection.toLowerCase();
      final nextTide = tide.nextTideEvent;
      minutesUntilNextTide = nextTide.time.difference(now).inMinutes;

      if (tide.tideDirection == 'Incoming') {
        points += 1.0;
        reasons.add('incoming tide');
      } else {
        points += 0.5;
        reasons.add('outgoing tide');
      }

      if (minutesUntilNextTide <= 120) {
        points += 1.2;
        reasons.add('tide change soon');
      } else if (minutesUntilNextTide <= 240) {
        points += 0.5;
      }
    }

    // Moon phase: major and minor moon phases often boost activity.
    if (moonPhaseName == 'Full Moon' ||
        moonPhaseName == 'New Moon' ||
        moonPhaseName == 'First Quarter' ||
        moonPhaseName == 'Last Quarter') {
      points += 0.8;
      reasons.add('strong moon phase');
    } else if (moonIllumination >= 35 && moonIllumination <= 75) {
      points += 0.4;
      reasons.add('favorable moon light');
    }

    // Sunrise and sunset windows: dawn and dusk are prime bite periods.
    final sunriseWindow = weather.sunrise.difference(now).inMinutes.abs();
    final sunsetWindow = weather.sunset.difference(now).inMinutes.abs();
    if (sunriseWindow <= 90 || sunsetWindow <= 90) {
      points += 1.0;
      reasons.add('prime sun window');
    } else if (sunriseWindow <= 150 || sunsetWindow <= 150) {
      points += 0.4;
    }

    final score = points.clamp(0.0, 10.0);
    final ratingText = _ratingText(score);
    final biteWindow = _bestBiteWindow(
      now: now,
      weather: weather,
      tide: tide,
    );
    final explanation = _buildExplanation(
      homeArea: profile.homeArea,
      reasons: reasons,
      tideDirection: tideDirection,
      moonPhaseName: moonPhaseName,
    );
    final species = _recommendedSpecies(profile: profile, score: score, tide: tide);

    return FishingScore(
      score: double.parse(score.toStringAsFixed(1)),
      ratingText: ratingText,
      explanation: explanation,
      bestStartTime: biteWindow.start,
      bestEndTime: biteWindow.end,
      recommendedSpecies: species,
      updatedAt: now,
    );
  }

  static String _ratingText(double score) {
    if (score >= 8.5) return 'Excellent';
    if (score >= 7.0) return 'Good';
    if (score >= 5.5) return 'Fair';
    return 'Slow';
  }

  static ({DateTime start, DateTime end}) _bestBiteWindow({
    required DateTime now,
    required WeatherData weather,
    TideData? tide,
  }) {
    final candidates = <DateTime>[weather.sunrise.add(const Duration(minutes: 30))];

    if (tide != null) {
      final nextTide = tide.nextTideEvent;
      candidates.add(nextTide.time.subtract(const Duration(hours: 1)));
    }

    candidates.sort((a, b) {
      final aDiff = a.difference(now).inMinutes.abs();
      final bDiff = b.difference(now).inMinutes.abs();
      return aDiff.compareTo(bDiff);
    });

    var start = candidates.first;
    if (start.isBefore(now)) {
      start = now.add(const Duration(minutes: 15));
    }

    final end = start.add(const Duration(hours: 3));
    return (start: start, end: end);
  }

  static String _buildExplanation({
    required String homeArea,
    required List<String> reasons,
    required String tideDirection,
    required String moonPhaseName,
  }) {
    final highlights = reasons.take(3).join(', ');
    if (highlights.isEmpty) {
      return 'Conditions around $homeArea are mixed today. Focus on moving water and shaded structure.';
    }
    return 'Score driven by $highlights with a $tideDirection and $moonPhaseName near $homeArea.';
  }

  static List<String> _recommendedSpecies({
    required UserProfile profile,
    required double score,
    required TideData? tide,
  }) {
    if (profile.targetSpecies.isNotEmpty) {
      return profile.targetSpecies.take(3).toList();
    }

    final incoming = tide?.tideDirection == 'Incoming';
    if (profile.fishingType == FishingType.offshore || score >= 7.5) {
      return incoming
          ? ['Kingfish', 'Mahi', 'Cobia']
          : ['Snapper', 'Grouper', 'Amberjack'];
    }
    if (profile.fishingType == FishingType.inshore) {
      return incoming
          ? ['Snook', 'Redfish', 'Spotted Seatrout']
          : ['Sheepshead', 'Flounder', 'Black Drum'];
    }
    return incoming
        ? ['Snook', 'Kingfish', 'Redfish']
        : ['Sheepshead', 'Snapper', 'Flounder'];
  }
}
