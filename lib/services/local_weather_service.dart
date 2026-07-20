import '../models/weather_data.dart';
import 'weather_service.dart';

/// Realistic Fort Pierce weather sample for Linux dev.
class LocalWeatherService extends WeatherService {
  static const _fortPierceArea = 'Fort Pierce, FL';

  @override
  Stream<WeatherData?> watchWeather({
    required String areaName,
    required double latitude,
    required double longitude,
  }) async* {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    yield _buildSample(areaName);
  }

  @override
  Future<WeatherData?> getWeather({
    required String areaName,
    required double latitude,
    required double longitude,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return _buildSample(areaName);
  }

  WeatherData _buildSample(String areaName) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return WeatherData(
      areaName: areaName.trim().isEmpty ? _fortPierceArea : areaName,
      temperatureF: 82,
      windSpeedMph: 8,
      windDirection: 'NE',
      pressureMb: 1016,
      summary: 'Partly cloudy · Light chop',
      sunrise: today.add(const Duration(hours: 6, minutes: 32)),
      sunset: today.add(const Duration(hours: 20, minutes: 15)),
      updatedAt: now,
    );
  }
}
