class MoonData {
  const MoonData({
    required this.phaseName,
    required this.illuminationPercent,
    required this.moonrise,
    required this.moonset,
    required this.iconKey,
    required this.updatedAt,
  });

  final String phaseName;
  final int illuminationPercent;
  final DateTime moonrise;
  final DateTime moonset;
  final String iconKey;
  final DateTime updatedAt;

  String get illuminationLabel => '$illuminationPercent% illuminated';

  static String formatTime(DateTime time) {
    final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }
}
