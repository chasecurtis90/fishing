import '../models/fishing_location.dart';

/// Local location lookup — no GPS API or Firebase yet.
class LocationService {
  static const defaultRadiusMiles = 25.0;

  static const _locations = [
    FishingLocation(
      city: 'Fort Pierce',
      county: 'St. Lucie',
      state: 'FL',
      latitude: 27.4467,
      longitude: -80.3256,
    ),
    FishingLocation(
      city: 'Stuart',
      county: 'Martin',
      state: 'FL',
      latitude: 27.1975,
      longitude: -80.2528,
    ),
    FishingLocation(
      city: 'Jensen Beach',
      county: 'Martin',
      state: 'FL',
      latitude: 27.2545,
      longitude: -80.2298,
    ),
    FishingLocation(
      city: 'Port Salerno',
      county: 'Martin',
      state: 'FL',
      latitude: 27.1442,
      longitude: -80.2017,
    ),
    FishingLocation(
      city: 'Hobe Sound',
      county: 'Martin',
      state: 'FL',
      latitude: 27.0595,
      longitude: -80.1364,
    ),
    FishingLocation(
      city: 'Sebastian',
      county: 'Indian River',
      state: 'FL',
      latitude: 27.8164,
      longitude: -80.4706,
    ),
    FishingLocation(
      city: 'Vero Beach',
      county: 'Indian River',
      state: 'FL',
      latitude: 27.6386,
      longitude: -80.3973,
    ),
    FishingLocation(
      city: 'Fellsmere',
      county: 'Indian River',
      state: 'FL',
      latitude: 27.7678,
      longitude: -80.6014,
    ),
    FishingLocation(
      city: 'Port St. Lucie',
      county: 'St. Lucie',
      state: 'FL',
      latitude: 27.2939,
      longitude: -80.3503,
    ),
    FishingLocation(
      city: 'Indiantown',
      county: 'Martin',
      state: 'FL',
      latitude: 27.0273,
      longitude: -80.4856,
    ),
  ];

  /// Simulates device GPS for the Treasure Coast region.
  Future<FishingLocation> getCurrentLocation() async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
    return _locations.first;
  }

  List<FishingLocation> search(String query) {
    return _locations.where((loc) => loc.matchesQuery(query)).toList();
  }

  List<FishingLocation> get allLocations => List.unmodifiable(_locations);
}
