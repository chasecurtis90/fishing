import '../models/tide_data.dart';

/// Thrown when tide data cannot be loaded.
class TideServiceException implements Exception {
  TideServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Shared contract for NOAA and local tide implementations.
abstract class TideService {
  Stream<TideData?> watchTideData(String homeWaters);

  Future<TideData?> getTideData(String homeWaters);
}
