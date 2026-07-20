import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/tide_data.dart';
import 'tide_service.dart';
import 'tide_station_registry.dart';

/// Fetches tide predictions from the NOAA CO-OPS API (no API key required).
class NoaaTideService extends TideService {
  NoaaTideService({http.Client? client}) : _client = client ?? http.Client();

  static const _baseUrl = 'https://api.tidesandcurrents.noaa.gov/api/prod/datagetter';

  final http.Client _client;

  @override
  Stream<TideData?> watchTideData(String homeWaters) async* {
    yield await getTideData(homeWaters);
    await for (final _ in Stream.periodic(const Duration(minutes: 15))) {
      yield await getTideData(homeWaters);
    }
  }

  @override
  Future<TideData?> getTideData(String homeWaters) async {
    final station = tideStationForArea(homeWaters);
    if (station == null) {
      return null;
    }

    try {
      final now = DateTime.now();
      final beginDate = _formatApiDate(now.subtract(const Duration(days: 1)));
      final endDate = _formatApiDate(now.add(const Duration(days: 2)));

      final uri = Uri.parse(_baseUrl).replace(
        queryParameters: {
          'product': 'predictions',
          'application': 'NOS.COOPS.TAC.WL',
          'begin_date': beginDate,
          'end_date': endDate,
          'datum': 'MLLW',
          'station': station.stationId,
          'time_zone': 'lst_ldt',
          'units': 'english',
          'interval': 'hilo',
          'format': 'json',
        },
      );

      final response = await _client.get(uri).timeout(const Duration(seconds: 12));
      if (response.statusCode != 200) {
        throw TideServiceException('Tide data is temporarily unavailable.');
      }

      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final predictions = body['predictions'] as List<dynamic>?;
      if (predictions == null || predictions.isEmpty) {
        return null;
      }

      return _parsePredictions(
        homeWaters: homeWaters,
        station: station,
        predictions: predictions,
        now: now,
      );
    } on TideServiceException {
      rethrow;
    } catch (_) {
      throw TideServiceException(
        'Unable to load tide data right now. Check your connection and try again.',
      );
    }
  }

  TideData _parsePredictions({
    required String homeWaters,
    required TideStation station,
    required List<dynamic> predictions,
    required DateTime now,
  }) {
    final events = <({DateTime time, double height, String type})>[];

    for (final entry in predictions) {
      if (entry is! Map<String, dynamic>) continue;
      final rawTime = entry['t'] as String?;
      final rawHeight = entry['v'] as String?;
      final type = entry['type'] as String?;
      if (rawTime == null || rawHeight == null || type == null) continue;

      final time = DateTime.parse(rawTime.replaceFirst(' ', 'T'));
      events.add((
        time: time,
        height: double.parse(rawHeight),
        type: type,
      ));
    }

    if (events.isEmpty) {
      throw TideServiceException('No tide predictions were returned for this area.');
    }

    events.sort((a, b) => a.time.compareTo(b.time));

    final futureHighs = events.where((e) => e.type == 'H' && e.time.isAfter(now));
    final futureLows = events.where((e) => e.type == 'L' && e.time.isAfter(now));

    final nextHigh = futureHighs.isNotEmpty
        ? futureHighs.first
        : events.lastWhere((e) => e.type == 'H');
    final nextLow = futureLows.isNotEmpty
        ? futureLows.first
        : events.lastWhere((e) => e.type == 'L');

    final pastEvents = events.where((e) => !e.time.isAfter(now)).toList();
    final lastEvent = pastEvents.isNotEmpty ? pastEvents.last : events.first;

    final isIncoming = lastEvent.type == 'L' || nextHigh.time.isBefore(nextLow.time);
    final tideDirection = isIncoming ? 'Incoming' : 'Outgoing';
    final currentStatus = isIncoming ? 'Rising' : 'Falling';

    return TideData(
      areaName: homeWaters,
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

  String _formatApiDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}$month$day';
  }
}
