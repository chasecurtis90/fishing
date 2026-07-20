import 'moon_data.dart';

class FishingScore {
  const FishingScore({
    required this.score,
    required this.ratingText,
    required this.explanation,
    required this.bestStartTime,
    required this.bestEndTime,
    required this.recommendedSpecies,
    required this.updatedAt,
  });

  final double score;
  final String ratingText;
  final String explanation;
  final DateTime bestStartTime;
  final DateTime bestEndTime;
  final List<String> recommendedSpecies;
  final DateTime updatedAt;

  String get scoreLabel => score.toStringAsFixed(1);

  String get bestBiteWindow =>
      '${MoonData.formatTime(bestStartTime)} – ${MoonData.formatTime(bestEndTime)}';
}
