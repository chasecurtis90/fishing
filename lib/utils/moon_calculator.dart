import 'dart:math' as math;

/// Lightweight moon phase and rise/set estimates for Version 1.
abstract final class MoonCalculator {
  static const _synodicMonth = 29.530588853;

  static ({String phaseName, int illuminationPercent, String iconKey, double phase}) calculate(
    DateTime dateTime,
  ) {
    final jd = _julianDate(dateTime.toUtc());
    final daysSinceNew = (jd - 2451549.5) % _synodicMonth;
    final phase = daysSinceNew / _synodicMonth;
    final illumination = ((1 - math.cos(phase * 2 * math.pi)) / 2 * 100).round();

    if (phase < 0.03 || phase > 0.97) {
      return (
        phaseName: 'New Moon',
        illuminationPercent: illumination,
        iconKey: 'new_moon',
        phase: phase,
      );
    }
    if (phase < 0.22) {
      return (
        phaseName: 'Waxing Crescent',
        illuminationPercent: illumination,
        iconKey: 'waxing_crescent',
        phase: phase,
      );
    }
    if (phase < 0.28) {
      return (
        phaseName: 'First Quarter',
        illuminationPercent: illumination,
        iconKey: 'first_quarter',
        phase: phase,
      );
    }
    if (phase < 0.47) {
      return (
        phaseName: 'Waxing Gibbous',
        illuminationPercent: illumination,
        iconKey: 'waxing_gibbous',
        phase: phase,
      );
    }
    if (phase < 0.53) {
      return (
        phaseName: 'Full Moon',
        illuminationPercent: illumination,
        iconKey: 'full_moon',
        phase: phase,
      );
    }
    if (phase < 0.72) {
      return (
        phaseName: 'Waning Gibbous',
        illuminationPercent: illumination,
        iconKey: 'waning_gibbous',
        phase: phase,
      );
    }
    if (phase < 0.78) {
      return (
        phaseName: 'Last Quarter',
        illuminationPercent: illumination,
        iconKey: 'last_quarter',
        phase: phase,
      );
    }
    return (
      phaseName: 'Waning Crescent',
      illuminationPercent: illumination,
      iconKey: 'waning_crescent',
      phase: phase,
    );
  }

  static ({DateTime moonrise, DateTime moonset}) estimateRiseSet({
    required DateTime date,
    required double latitude,
    required double longitude,
    required double phase,
  }) {
    final dayStart = DateTime(date.year, date.month, date.day);
    final latFactor = (latitude.abs() / 90) * 90;
    final lonFactor = ((longitude + 180) % 360) / 360 * 120;

    final riseMinutes = ((phase * 24 * 60) + lonFactor + latFactor * 0.25).round() % (24 * 60);
    final setMinutes = (riseMinutes + 12 * 60 + 35) % (24 * 60);

    return (
      moonrise: dayStart.add(Duration(minutes: riseMinutes)),
      moonset: dayStart.add(Duration(minutes: setMinutes)),
    );
  }

  static double _julianDate(DateTime utc) {
    var year = utc.year;
    var month = utc.month;
    final day = utc.day +
        utc.hour / 24.0 +
        utc.minute / 1440.0 +
        utc.second / 86400.0;

    if (month <= 2) {
      year -= 1;
      month += 12;
    }

    final a = (year / 100).floor();
    final b = 2 - a + (a / 4).floor();

    return (365.25 * (year + 4716)).floor() +
        (30.6001 * (month + 1)).floor() +
        day +
        b -
        1524.5;
  }
}
