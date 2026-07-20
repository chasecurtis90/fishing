import '../models/moon_data.dart';
import '../utils/moon_calculator.dart';
import 'moon_service.dart';

/// Calculates moon phase and estimated rise/set times from date and location.
class AstronomyMoonService extends MoonService {
  @override
  Future<MoonData> getMoonData({
    required double latitude,
    required double longitude,
  }) async {
    final now = DateTime.now();
    final phase = MoonCalculator.calculate(now);
    final riseSet = MoonCalculator.estimateRiseSet(
      date: now,
      latitude: latitude,
      longitude: longitude,
      phase: phase.phase,
    );

    return MoonData(
      phaseName: phase.phaseName,
      illuminationPercent: phase.illuminationPercent,
      moonrise: riseSet.moonrise,
      moonset: riseSet.moonset,
      iconKey: phase.iconKey,
      updatedAt: now,
    );
  }
}
