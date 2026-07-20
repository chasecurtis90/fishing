import 'user_profile.dart';

/// A saved fishing area used when creating smart condition alerts.
class SavedArea {
  const SavedArea({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.radiusMiles,
  });

  final String id;
  final String name;
  final double latitude;
  final double longitude;
  final double radiusMiles;

  static List<SavedArea> forProfile(UserProfile profile, {bool includeSamples = true}) {
    final areas = <SavedArea>[
      SavedArea(
        id: 'home',
        name: profile.homeWaters,
        latitude: profile.latitude,
        longitude: profile.longitude,
        radiusMiles: profile.searchRadius,
      ),
    ];

    if (includeSamples) {
      areas.addAll(const [
        SavedArea(
          id: 'stuart',
          name: 'Stuart, FL',
          latitude: 27.1975,
          longitude: -80.2528,
          radiusMiles: 25,
        ),
        SavedArea(
          id: 'vero-beach',
          name: 'Vero Beach, FL',
          latitude: 27.6386,
          longitude: -80.3973,
          radiusMiles: 25,
        ),
      ]);
    }

    return areas;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is SavedArea && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
