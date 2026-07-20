class WeatherData {
  const WeatherData({
    required this.areaName,
    required this.temperatureF,
    required this.windSpeedMph,
    required this.windDirection,
    required this.pressureMb,
    required this.summary,
    required this.sunrise,
    required this.sunset,
    required this.updatedAt,
  });

  final String areaName;
  final double temperatureF;
  final double windSpeedMph;
  final String windDirection;
  final double pressureMb;
  final String summary;
  final DateTime sunrise;
  final DateTime sunset;
  final DateTime updatedAt;

  String get temperatureLabel => '${temperatureF.round()}°F';

  String get windLabel => '$windDirection ${windSpeedMph.round()} mph';
}
