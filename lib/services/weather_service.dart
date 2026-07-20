import '../models/weather_data.dart';

class WeatherServiceException implements Exception {
  WeatherServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}

abstract class WeatherService {
  Stream<WeatherData?> watchWeather({
    required String areaName,
    required double latitude,
    required double longitude,
  });

  Future<WeatherData?> getWeather({
    required String areaName,
    required double latitude,
    required double longitude,
  });
}
