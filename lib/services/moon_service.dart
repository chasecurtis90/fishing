import '../models/moon_data.dart';

abstract class MoonService {
  Future<MoonData> getMoonData({
    required double latitude,
    required double longitude,
  });
}
