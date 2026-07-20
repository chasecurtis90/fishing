import 'package:cloud_firestore/cloud_firestore.dart';

import 'user_preferences.dart';

enum FishingType {
  inshore,
  offshore,
  both;

  static const inshoreSpecies = [
    'Snook',
    'Redfish',
    'Spotted Seatrout',
    'Tarpon',
    'Flounder',
    'Black Drum',
    'Sheepshead',
    'Jack Crevalle',
    'Ladyfish',
    'Permit',
  ];

  static const offshoreSpecies = [
    'Mahi',
    'Kingfish',
    'Sailfish',
    'Wahoo',
    'Blackfin Tuna',
    'Yellowfin Tuna',
    'Cobia',
    'Amberjack',
    'Grouper',
    'Snapper',
  ];

  String get label => switch (this) {
        FishingType.inshore => 'Inshore',
        FishingType.offshore => 'Offshore',
        FishingType.both => 'Both',
      };

  List<String> get availableSpecies => switch (this) {
        FishingType.inshore => inshoreSpecies,
        FishingType.offshore => offshoreSpecies,
        FishingType.both => [...inshoreSpecies, ...offshoreSpecies],
      };
}

class UserProfile {
  const UserProfile({
    required this.name,
    required this.email,
    required this.homeWaters,
    required this.county,
    required this.city,
    required this.state,
    required this.latitude,
    required this.longitude,
    required this.searchRadius,
    required this.fishingType,
    required this.targetSpecies,
    this.premium = false,
    this.isAdmin = false,
    required this.createdAt,
    this.photoUrl,
    this.preferredFishingStyles = const ['inshore'],
    this.distanceUnit = DistanceUnit.miles,
    this.temperatureUnit = TemperatureUnit.fahrenheit,
    this.notifications = const NotificationPreferences(),
    this.darkModeFollowSystem = true,
  });

  static const defaultHomeLocation = 'Fort Pierce, FL';
  static const defaultRadius = 25.0;
  static const defaultCounty = 'St. Lucie';
  static const defaultLatitude = 27.4467;
  static const defaultLongitude = -80.3256;

  final String name;
  final String email;
  final String homeWaters;
  final String county;
  final String city;
  final String state;
  final double latitude;
  final double longitude;
  final double searchRadius;
  final FishingType fishingType;
  final List<String> targetSpecies;
  final bool premium;
  final bool isAdmin;
  final DateTime createdAt;
  final String? photoUrl;
  final List<String> preferredFishingStyles;
  final DistanceUnit distanceUnit;
  final TemperatureUnit temperatureUnit;
  final NotificationPreferences notifications;
  final bool darkModeFollowSystem;

  bool get isPremium => premium;

  String get homeArea => city;

  String get homeAreaFull => homeWaters;

  String get homeAreaDetail => '$city · $county County, $state';

  String get preferredStylesLabel => preferredFishingStyles
      .map(
        (style) =>
            PreferredFishingStyle.fromString(style)?.label ?? style,
      )
      .join(', ');

  UserProfile copyWith({
    String? name,
    String? email,
    String? homeWaters,
    String? county,
    String? city,
    String? state,
    double? latitude,
    double? longitude,
    double? searchRadius,
    FishingType? fishingType,
    List<String>? targetSpecies,
    bool? premium,
    bool? isAdmin,
    DateTime? createdAt,
    String? photoUrl,
    List<String>? preferredFishingStyles,
    DistanceUnit? distanceUnit,
    TemperatureUnit? temperatureUnit,
    NotificationPreferences? notifications,
    bool? darkModeFollowSystem,
  }) {
    return UserProfile(
      name: name ?? this.name,
      email: email ?? this.email,
      homeWaters: homeWaters ?? this.homeWaters,
      county: county ?? this.county,
      city: city ?? this.city,
      state: state ?? this.state,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      searchRadius: searchRadius ?? this.searchRadius,
      fishingType: fishingType ?? this.fishingType,
      targetSpecies: targetSpecies ?? this.targetSpecies,
      premium: premium ?? this.premium,
      isAdmin: isAdmin ?? this.isAdmin,
      createdAt: createdAt ?? this.createdAt,
      photoUrl: photoUrl ?? this.photoUrl,
      preferredFishingStyles:
          preferredFishingStyles ?? this.preferredFishingStyles,
      distanceUnit: distanceUnit ?? this.distanceUnit,
      temperatureUnit: temperatureUnit ?? this.temperatureUnit,
      notifications: notifications ?? this.notifications,
      darkModeFollowSystem: darkModeFollowSystem ?? this.darkModeFollowSystem,
    );
  }

  /// Persisted user settings map for Firestore `users/{uid}` updates.
  Map<String, dynamic> toFirestoreSettingsMap() {
    return {
      'displayName': name,
      'email': email,
      'homeLocation': homeWaters,
      'county': county,
      'city': city,
      'state': state,
      'lat': latitude,
      'lng': longitude,
      'radius': searchRadius,
      'fishingType': fishingType.name,
      'targetSpecies': targetSpecies,
      'photoUrl': photoUrl,
      'preferredFishingStyles': preferredFishingStyles,
      'distanceUnit': distanceUnit.name,
      'temperatureUnit': temperatureUnit.name,
      'notifications': notifications.toMap(),
      'darkModeFollowSystem': darkModeFollowSystem,
    };
  }

  static Map<String, dynamic> toV1FirestoreData({
    required String uid,
    required String email,
    required String displayName,
  }) {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'createdAt': FieldValue.serverTimestamp(),
      'isPremium': false,
      'homeLocation': defaultHomeLocation,
      'radius': defaultRadius,
      'preferredFishingStyles': const ['inshore'],
      'distanceUnit': DistanceUnit.miles.name,
      'temperatureUnit': TemperatureUnit.fahrenheit.name,
      'notifications': const NotificationPreferences().toMap(),
      'darkModeFollowSystem': true,
    };
  }

  static Map<String, dynamic> toFirestoreDataFromOnboarding({
    required String uid,
    required String email,
    required String displayName,
    required String county,
    required String city,
    required String state,
    required double latitude,
    required double longitude,
    required double searchRadius,
    required FishingType fishingType,
    required List<String> targetSpecies,
  }) {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'createdAt': FieldValue.serverTimestamp(),
      'isPremium': false,
      'homeLocation': homeWatersFor(city: city, state: state),
      'county': county,
      'city': city,
      'state': state,
      'lat': latitude,
      'lng': longitude,
      'radius': searchRadius,
      'fishingType': fishingType.name,
      'targetSpecies': targetSpecies,
      'preferredFishingStyles': [fishingType.name],
      'distanceUnit': DistanceUnit.miles.name,
      'temperatureUnit': TemperatureUnit.fahrenheit.name,
      'notifications': const NotificationPreferences().toMap(),
      'darkModeFollowSystem': true,
    };
  }

  factory UserProfile.fromOnboarding({
    required String name,
    required String email,
    required String county,
    required String city,
    required String state,
    required double latitude,
    required double longitude,
    required double searchRadius,
    required FishingType fishingType,
    required List<String> targetSpecies,
  }) {
    return UserProfile(
      name: name,
      email: email,
      homeWaters: homeWatersFor(city: city, state: state),
      county: county,
      city: city,
      state: state,
      latitude: latitude,
      longitude: longitude,
      searchRadius: searchRadius,
      fishingType: fishingType,
      targetSpecies: targetSpecies,
      preferredFishingStyles: [fishingType.name],
      createdAt: DateTime.now(),
    );
  }

  factory UserProfile.v1({
    required String name,
    required String email,
    FishingType fishingType = FishingType.inshore,
    List<String> targetSpecies = const [],
    bool isAdmin = false,
    DateTime? createdAt,
  }) {
    final locationParts = _parseHomeFishingArea(defaultHomeLocation);
    return UserProfile(
      name: name,
      email: email,
      homeWaters: defaultHomeLocation,
      county: defaultCounty,
      city: locationParts.city,
      state: locationParts.state,
      latitude: defaultLatitude,
      longitude: defaultLongitude,
      searchRadius: defaultRadius,
      fishingType: fishingType,
      targetSpecies: targetSpecies,
      premium: false,
      isAdmin: isAdmin,
      preferredFishingStyles: [fishingType.name],
      createdAt: createdAt ?? DateTime.now(),
    );
  }

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    final fishingTypeName =
        map['fishingType'] as String? ?? FishingType.inshore.name;
    final displayName =
        map['displayName'] as String? ?? map['name'] as String? ?? '';
    final homeLocation = map['homeLocation'] as String? ??
        map['homeFishingArea'] as String? ??
        map['homeWaters'] as String? ??
        _homeWatersFromParts(
          map['city'] as String?,
          map['state'] as String?,
        );
    final locationParts = _parseHomeFishingArea(homeLocation);
    final notificationMap = map['notifications'] as Map<String, dynamic>?;

    return UserProfile(
      name: displayName,
      email: map['email'] as String? ?? '',
      homeWaters: homeLocation,
      county: map['county'] as String? ?? defaultCounty,
      city: map['city'] as String? ?? locationParts.city,
      state: map['state'] as String? ?? locationParts.state,
      latitude: (map['lat'] as num?)?.toDouble() ??
          (map['latitude'] as num?)?.toDouble() ??
          defaultLatitude,
      longitude: (map['lng'] as num?)?.toDouble() ??
          (map['longitude'] as num?)?.toDouble() ??
          defaultLongitude,
      searchRadius: (map['radius'] as num?)?.toDouble() ??
          (map['radiusMiles'] as num?)?.toDouble() ??
          (map['searchRadius'] as num?)?.toDouble() ??
          defaultRadius,
      fishingType: FishingType.values.firstWhere(
        (type) => type.name == fishingTypeName,
        orElse: () => FishingType.inshore,
      ),
      targetSpecies: List<String>.from(
        map['targetSpecies'] as List<dynamic>? ?? const [],
      ),
      premium: map['isPremium'] as bool? ?? map['premium'] as bool? ?? false,
      isAdmin: map['isAdmin'] as bool? ?? false,
      createdAt: _parseCreatedAt(map['createdAt']),
      photoUrl: map['photoUrl'] as String?,
      preferredFishingStyles: List<String>.from(
        map['preferredFishingStyles'] as List<dynamic>? ??
            [fishingTypeName],
      ),
      distanceUnit: DistanceUnit.fromString(map['distanceUnit'] as String?),
      temperatureUnit:
          TemperatureUnit.fromString(map['temperatureUnit'] as String?),
      notifications: NotificationPreferences.fromMap(notificationMap),
      darkModeFollowSystem: map['darkModeFollowSystem'] as bool? ?? true,
    );
  }

  static ({String city, String state}) _parseHomeFishingArea(
    String homeFishingArea,
  ) {
    final parts = homeFishingArea
        .split(',')
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) {
      return (city: '', state: '');
    }
    if (parts.length == 1) {
      return (city: parts.first, state: '');
    }
    return (city: parts.first, state: parts.last);
  }

  static String homeWatersFor({required String city, required String state}) {
    return _homeWatersFromParts(city, state);
  }

  static String _homeWatersFromParts(String? city, String? state) {
    final trimmedCity = city?.trim() ?? '';
    final trimmedState = state?.trim() ?? '';
    if (trimmedCity.isEmpty) return trimmedState;
    if (trimmedState.isEmpty) return trimmedCity;
    return '$trimmedCity, $trimmedState';
  }

  static DateTime _parseCreatedAt(dynamic value) {
    if (value is Timestamp) {
      return value.toDate();
    }
    if (value is DateTime) {
      return value;
    }
    if (value is String) {
      return DateTime.tryParse(value) ?? DateTime.now();
    }
    return DateTime.now();
  }
}
