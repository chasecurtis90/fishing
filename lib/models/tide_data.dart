class TideData {
  const TideData({
    required this.areaName,
    required this.stationName,
    required this.currentStatus,
    required this.nextHighTime,
    required this.nextHighHeight,
    required this.nextLowTime,
    required this.nextLowHeight,
    required this.tideDirection,
    required this.updatedAt,
  });

  final String areaName;
  final String stationName;
  final String currentStatus;
  final DateTime nextHighTime;
  final double nextHighHeight;
  final DateTime nextLowTime;
  final double nextLowHeight;
  final String tideDirection;
  final DateTime updatedAt;

  /// Summary for the Home dashboard card — whichever tide comes next.
  String get nextTideSummary {
    final next = nextTideEvent;
    return '${next.label} ${formatTime(next.time)} · ${formatHeight(next.height)}';
  }

  ({String label, DateTime time, double height}) get nextTideEvent {
    final now = DateTime.now();
    final candidates = <({String label, DateTime time, double height})>[];

    if (nextHighTime.isAfter(now)) {
      candidates.add(
        (label: 'High', time: nextHighTime, height: nextHighHeight),
      );
    }
    if (nextLowTime.isAfter(now)) {
      candidates.add(
        (label: 'Low', time: nextLowTime, height: nextLowHeight),
      );
    }

    if (candidates.isEmpty) {
      if (nextHighTime.isBefore(nextLowTime)) {
        return (label: 'High', time: nextHighTime, height: nextHighHeight);
      }
      return (label: 'Low', time: nextLowTime, height: nextLowHeight);
    }

    candidates.sort((a, b) => a.time.compareTo(b.time));
    return candidates.first;
  }

  static String formatTime(DateTime time) {
    final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }

  static String formatHeight(double height) {
    return '${height.toStringAsFixed(1)} ft';
  }

  static String formatUpdatedAt(DateTime time) {
    return '${formatTime(time)} · ${time.month}/${time.day}/${time.year}';
  }
}
