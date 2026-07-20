import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/weather_data.dart';
import 'weather_service.dart';

/// Fetches weather from Open-Meteo (no API key required).
class OpenMeteoWeatherService extends WeatherService {
  OpenMeteoWeatherService({http.Client? client}) : _client = client ?? http.Client();

  static const _baseUrl = 'https://api.open-meteo.com/v1/forecast';

  final http.Client _client;

  @override
  Stream<WeatherData?> watchWeather({
    required String areaName,
    required double latitude,
    required double longitude,
  }) async* {
    yield await getWeather(
      areaName: areaName,
      latitude: latitude,
      longitude: longitude,
    );
    await for (final _ in Stream.periodic(const Duration(minutes: 30))) {
      yield await getWeather(
        areaName: areaName,
        latitude: latitude,
        longitude: longitude,
      );
    }
  }

  @override
  Future<WeatherData?> getWeather({
    required String areaName,
    required double latitude,
    required double longitude,
  }) async {
    try {
      final uri = Uri.parse(_baseUrl).replace(
        queryParameters: {
          'latitude': latitude.toString(),
          'longitude': longitude.toString(),
          'current': 'temperature_2m,wind_speed_10m,wind_direction_10m,surface_pressure,weather_code',
          'daily': 'sunrise,sunset',
          'timezone': 'America/New_York',
          'wind_speed_unit': 'mph',
          'temperature_unit': 'fahrenheit',
        },
      );

      final response = await _client.get(uri).timeout(const Duration(seconds: 12));
      if (response.statusCode != 200) {
        throw WeatherServiceException('Weather data is temporarily unavailable.');
      }

      final body = jsonDecode(response.body) as Map<String, dynamic>;
      return _parseResponse(areaName: areaName, body: body);
    } on WeatherServiceException {
      rethrow;
    } catch (_) {
      throw WeatherServiceException(
        'Unable to load weather right now. Check your connection and try again.',
      );
    }
  }

  WeatherData _parseResponse({
    required String areaName,
    required Map<String, dynamic> body,
  }) {
    final current = body['current'] as Map<String, dynamic>? ?? {};
    final daily = body['daily'] as Map<String, dynamic>? ?? {};
    final sunrises = daily['sunrise'] as List<dynamic>? ?? [];
    final sunsets = daily['sunset'] as List<dynamic>? ?? [];

    final windDirectionDegrees = (current['wind_direction_10m'] as num?)?.toDouble() ?? 0;
    final weatherCode = current['weather_code'] as int? ?? 0;

    return WeatherData(
      areaName: areaName,
      temperatureF: (current['temperature_2m'] as num?)?.toDouble() ?? 0,
      windSpeedMph: (current['wind_speed_10m'] as num?)?.toDouble() ?? 0,
      windDirection: _windDirectionLabel(windDirectionDegrees),
      pressureMb: (current['surface_pressure'] as num?)?.toDouble() ?? 1013,
      summary: _weatherSummary(weatherCode),
      sunrise: sunrises.isNotEmpty
          ? DateTime.parse(sunrises.first as String)
          : DateTime.now(),
      sunset: sunsets.isNotEmpty
          ? DateTime.parse(sunsets.first as String)
          : DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  static String _windDirectionLabel(double degrees) {
    const directions = ['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'];
    final index = ((degrees + 22.5) % 360 / 45).floor();
    return directions[index % directions.length];
  }

  static String _weatherSummary(int code) {
    if (code == 0) return 'Clear skies';
    if (code <= 3) return 'Partly cloudy';
    if (code <= 48) return 'Foggy';
    if (code <= 67) return 'Rain nearby';
    if (code <= 77) return 'Snow nearby';
    if (code <= 82) return 'Showers';
    if (code <= 86) return 'Snow showers';
    return 'Thunderstorms possible';
  }
}
