import 'dart:math' as math;

/// Great-circle distance helpers for tournament distance filters.
abstract final class DistanceUtils {
  static const earthRadiusMiles = 3958.8;

  static double milesBetween({
    required double lat1,
    required double lon1,
    required double lat2,
    required double lon2,
  }) {
    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_toRadians(lat1)) *
            math.cos(_toRadians(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadiusMiles * c;
  }

  static double _toRadians(double degrees) => degrees * math.pi / 180;
}

enum TournamentDistanceFilter {
  miles25('25 mi', 25),
  miles50('50 mi', 50),
  miles100('100 mi', 100),
  miles250('250 mi', 250),
  allFlorida('All Florida', null);

  const TournamentDistanceFilter(this.label, this.miles);

  final String label;
  final int? miles;
}
