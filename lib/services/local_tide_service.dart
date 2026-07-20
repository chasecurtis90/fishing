import '../models/tide_data.dart';
import 'tide_service.dart';
import 'tide_station_registry.dart';

/// Local tide data with realistic Fort Pierce sample values for Linux dev.
class LocalTideService extends TideService {
  static const _fortPierceArea = 'Fort Pierce, FL';

  @override
  Stream<TideData?> watchTideData(String homeWaters) async* {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    yield _buildSample(homeWaters);
  }

  @override
  Future<TideData?> getTideData(String homeWaters) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return _buildSample(homeWaters);
  }

  TideData? _buildSample(String homeWaters) {
    final station = tideStationForArea(homeWaters);
    if (station == null) {
      return null;
    }

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Realistic Fort Pierce semidiurnal pattern for demo.
    final tideEvents = [
      (time: today.add(const Duration(hours: 3, minutes: 12)), type: 'L', height: 0.3),
      (time: today.add(const Duration(hours: 9, minutes: 42)), type: 'H', height: 3.2),
      (time: today.add(const Duration(hours: 15, minutes: 18)), type: 'L', height: 0.4),
      (time: today.add(const Duration(hours: 21, minutes: 55)), type: 'H', height: 3.0),
      (time: today.add(const Duration(hours: 27, minutes: 30)), type: 'L', height: 0.5),
      (time: today.add(const Duration(hours: 33, minutes: 10)), type: 'H', height: 3.1),
    ];

    final futureHighs =
        tideEvents.where((e) => e.type == 'H' && e.time.isAfter(now)).toList();
    final futureLows =
        tideEvents.where((e) => e.type == 'L' && e.time.isAfter(now)).toList();

    if (futureHighs.isEmpty && futureLows.isEmpty) {
      return null;
    }

    final nextHigh = futureHighs.isNotEmpty
        ? futureHighs.first
        : tideEvents.lastWhere((e) => e.type == 'H');
    final nextLow = futureLows.isNotEmpty
        ? futureLows.first
        : tideEvents.lastWhere((e) => e.type == 'L');

    final pastEvents = tideEvents.where((e) => !e.time.isAfter(now)).toList();
    final lastEvent = pastEvents.isNotEmpty ? pastEvents.last : tideEvents.first;

    final isIncoming = lastEvent.type == 'L' || nextHigh.time.isBefore(nextLow.time);
    final tideDirection = isIncoming ? 'Incoming' : 'Outgoing';
    final currentStatus = isIncoming ? 'Rising' : 'Falling';

    final areaName = homeWaters.trim().isEmpty ? _fortPierceArea : homeWaters;

    return TideData(
      areaName: areaName,
      stationName: station.stationName,
      currentStatus: currentStatus,
      nextHighTime: nextHigh.time,
      nextHighHeight: nextHigh.height,
      nextLowTime: nextLow.time,
      nextLowHeight: nextLow.height,
      tideDirection: tideDirection,
      updatedAt: now,
    );
  }
}
