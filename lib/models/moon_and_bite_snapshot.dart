import 'fishing_score.dart';
import 'moon_data.dart';

class MoonAndBiteSnapshot {
  const MoonAndBiteSnapshot({
    required this.moon,
    required this.fishingScore,
  });

  final MoonData moon;
  final FishingScore fishingScore;
}
