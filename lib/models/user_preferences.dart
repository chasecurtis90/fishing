import 'user_profile.dart';

/// Preferred fishing styles stored on the user profile.
enum PreferredFishingStyle {
  inshore,
  offshore,
  freshwater,
  surf,
  kayak;

  String get label => switch (this) {
        PreferredFishingStyle.inshore => 'Inshore',
        PreferredFishingStyle.offshore => 'Offshore',
        PreferredFishingStyle.freshwater => 'Freshwater',
        PreferredFishingStyle.surf => 'Surf',
        PreferredFishingStyle.kayak => 'Kayak',
      };

  static PreferredFishingStyle? fromString(String value) {
    for (final style in PreferredFishingStyle.values) {
      if (style.name == value) return style;
    }
    return null;
  }
}

enum DistanceUnit {
  miles,
  kilometers;

  String get label => switch (this) {
        DistanceUnit.miles => 'Miles',
        DistanceUnit.kilometers => 'Kilometers',
      };

  String get abbreviation => switch (this) {
        DistanceUnit.miles => 'mi',
        DistanceUnit.kilometers => 'km',
      };

  static DistanceUnit fromString(String? value) {
    return DistanceUnit.values.firstWhere(
      (unit) => unit.name == value,
      orElse: () => DistanceUnit.miles,
    );
  }
}

enum TemperatureUnit {
  fahrenheit,
  celsius;

  String get label => switch (this) {
        TemperatureUnit.fahrenheit => 'Fahrenheit (°F)',
        TemperatureUnit.celsius => 'Celsius (°C)',
      };

  static TemperatureUnit fromString(String? value) {
    return TemperatureUnit.values.firstWhere(
      (unit) => unit.name == value,
      orElse: () => TemperatureUnit.fahrenheit,
    );
  }
}

/// Notification toggles persisted on the user Firestore profile.
class NotificationPreferences {
  const NotificationPreferences({
    this.fishingFeed = true,
    this.tournamentAlerts = true,
    this.officialReports = true,
    this.weatherUpdates = true,
    this.premiumAlerts = true,
  });

  final bool fishingFeed;
  final bool tournamentAlerts;
  final bool officialReports;
  final bool weatherUpdates;
  final bool premiumAlerts;

  NotificationPreferences copyWith({
    bool? fishingFeed,
    bool? tournamentAlerts,
    bool? officialReports,
    bool? weatherUpdates,
    bool? premiumAlerts,
  }) {
    return NotificationPreferences(
      fishingFeed: fishingFeed ?? this.fishingFeed,
      tournamentAlerts: tournamentAlerts ?? this.tournamentAlerts,
      officialReports: officialReports ?? this.officialReports,
      weatherUpdates: weatherUpdates ?? this.weatherUpdates,
      premiumAlerts: premiumAlerts ?? this.premiumAlerts,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'fishingFeed': fishingFeed,
      'tournamentAlerts': tournamentAlerts,
      'officialReports': officialReports,
      'weatherUpdates': weatherUpdates,
      'premiumAlerts': premiumAlerts,
    };
  }

  factory NotificationPreferences.fromMap(Map<String, dynamic>? map) {
    if (map == null) return const NotificationPreferences();
    return NotificationPreferences(
      fishingFeed: map['fishingFeed'] as bool? ?? true,
      tournamentAlerts: map['tournamentAlerts'] as bool? ?? true,
      officialReports: map['officialReports'] as bool? ?? true,
      weatherUpdates: map['weatherUpdates'] as bool? ?? true,
      premiumAlerts: map['premiumAlerts'] as bool? ?? true,
    );
  }
}

/// Species available for favorite-species multi-select in settings.
abstract final class SettingsSpeciesOptions {
  static List<String> get all => {
        ...FishingType.inshoreSpecies,
        ...FishingType.offshoreSpecies,
        'Largemouth Bass',
        'Peacock Bass',
        'Pompano',
      }.toList()
        ..sort();
}

/// Local placeholder keys for profile photos until Storage is connected.
abstract final class ProfilePhotoPlaceholder {
  static const options = ['ocean', 'gold', 'aqua'];

  static String uriFor(String key) => 'ktt-local://profile-photo/$key';
}
