/// NOAA CO-OPS station mapping for Treasure Coast home waters.
class TideStation {
  const TideStation({
    required this.areaName,
    required this.stationId,
    required this.stationName,
  });

  final String areaName;
  final String stationId;
  final String stationName;
}

const kTideStations = [
  TideStation(
    areaName: 'Fort Pierce, FL',
    stationId: '8722670',
    stationName: 'Fort Pierce, Indian River',
  ),
  TideStation(
    areaName: 'Stuart, FL',
    stationId: '8722676',
    stationName: 'Stuart, St. Lucie River',
  ),
  TideStation(
    areaName: 'Vero Beach, FL',
    stationId: '8722847',
    stationName: 'Indian River South, Vero Beach',
  ),
  TideStation(
    areaName: 'Sebastian, FL',
    stationId: '8722683',
    stationName: 'Fort Pierce Inlet',
  ),
];

TideStation? tideStationForArea(String homeWaters) {
  final normalized = homeWaters.trim().toLowerCase();
  for (final station in kTideStations) {
    if (station.areaName.toLowerCase() == normalized) {
      return station;
    }
  }

  for (final station in kTideStations) {
    final city = station.areaName.split(',').first.toLowerCase();
    if (normalized.startsWith(city)) {
      return station;
    }
  }

  return kTideStations.first;
}
