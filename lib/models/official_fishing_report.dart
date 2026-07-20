import 'package:cloud_firestore/cloud_firestore.dart';

enum OverallBiteRating {
  excellent,
  good,
  fair,
  slow;

  String get label => switch (this) {
        OverallBiteRating.excellent => 'Excellent',
        OverallBiteRating.good => 'Good',
        OverallBiteRating.fair => 'Fair',
        OverallBiteRating.slow => 'Slow',
      };

  static OverallBiteRating fromString(String? value) {
    return OverallBiteRating.values.firstWhere(
      (rating) => rating.name == value?.toLowerCase(),
      orElse: () => OverallBiteRating.fair,
    );
  }
}

enum ReportPublishStatus {
  draft,
  published;

  String get label => name;

  static ReportPublishStatus fromString(String? value) {
    return ReportPublishStatus.values.firstWhere(
      (status) => status.name == value?.toLowerCase(),
      orElse: () => ReportPublishStatus.draft,
    );
  }
}

class OfficialFishingReport {
  const OfficialFishingReport({
    required this.id,
    required this.areaName,
    required this.reportDate,
    required this.overallBiteRating,
    required this.overallSummary,
    required this.inshoreReport,
    required this.offshoreReport,
    required this.surfReport,
    required this.bestSpecies,
    required this.recommendedBaits,
    required this.bestFishingTimes,
    required this.conditionsSummary,
    required this.tomorrowsOutlook,
    required this.premiumOutlook,
    required this.isPremiumLocked,
    required this.publishStatus,
    required this.updatedAt,
  });

  final String id;
  final String areaName;
  final DateTime reportDate;
  final OverallBiteRating overallBiteRating;
  final String overallSummary;
  final String inshoreReport;
  final String offshoreReport;
  final String surfReport;
  final List<String> bestSpecies;
  final List<String> recommendedBaits;
  final String bestFishingTimes;
  final String conditionsSummary;
  final String tomorrowsOutlook;
  final String premiumOutlook;
  final bool isPremiumLocked;
  final ReportPublishStatus publishStatus;
  final DateTime updatedAt;

  bool get isPublished => publishStatus == ReportPublishStatus.published;

  factory OfficialFishingReport.fromFirestore({
    required String id,
    required Map<String, dynamic> data,
  }) {
    return OfficialFishingReport(
      id: id,
      areaName: data['areaName'] as String? ?? '',
      reportDate: _parseDate(data['reportDate']),
      overallBiteRating: OverallBiteRating.fromString(
        data['overallBiteRating'] as String?,
      ),
      overallSummary: data['overallSummary'] as String? ?? '',
      inshoreReport: data['inshoreReport'] as String? ?? '',
      offshoreReport: data['offshoreReport'] as String? ?? '',
      surfReport: data['surfReport'] as String? ?? '',
      bestSpecies: _parseStringList(data['bestSpecies']),
      recommendedBaits: _parseStringList(data['recommendedBaits']),
      bestFishingTimes: data['bestFishingTimes'] as String? ?? '',
      conditionsSummary: data['conditionsSummary'] as String? ?? '',
      tomorrowsOutlook: data['tomorrowsOutlook'] as String? ??
          data['tomorrowOutlook'] as String? ??
          '',
      premiumOutlook: data['premiumOutlook'] as String? ?? '',
      isPremiumLocked: data['isPremiumLocked'] as bool? ?? true,
      publishStatus: ReportPublishStatus.fromString(
        data['publishStatus'] as String? ??
            (data['isPublished'] as bool? ?? false ? 'published' : 'draft'),
      ),
      updatedAt: _parseDate(data['updatedAt']),
    );
  }

  Map<String, dynamic> toFirestoreMap({ReportPublishStatus? publishStatus}) {
    final status = publishStatus ?? this.publishStatus;
    return {
      'areaName': areaName,
      'reportDate': Timestamp.fromDate(
        DateTime(reportDate.year, reportDate.month, reportDate.day),
      ),
      'overallBiteRating': overallBiteRating.name,
      'overallSummary': overallSummary,
      'inshoreReport': inshoreReport,
      'offshoreReport': offshoreReport,
      'surfReport': surfReport,
      'bestSpecies': bestSpecies,
      'recommendedBaits': recommendedBaits,
      'bestFishingTimes': bestFishingTimes,
      'conditionsSummary': conditionsSummary,
      'tomorrowsOutlook': tomorrowsOutlook,
      'premiumOutlook': premiumOutlook,
      'isPremiumLocked': isPremiumLocked,
      'publishStatus': status.label,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  OfficialFishingReport copyWith({
    String? id,
    String? areaName,
    DateTime? reportDate,
    OverallBiteRating? overallBiteRating,
    String? overallSummary,
    String? inshoreReport,
    String? offshoreReport,
    String? surfReport,
    List<String>? bestSpecies,
    List<String>? recommendedBaits,
    String? bestFishingTimes,
    String? conditionsSummary,
    String? tomorrowsOutlook,
    String? premiumOutlook,
    bool? isPremiumLocked,
    ReportPublishStatus? publishStatus,
    DateTime? updatedAt,
  }) {
    return OfficialFishingReport(
      id: id ?? this.id,
      areaName: areaName ?? this.areaName,
      reportDate: reportDate ?? this.reportDate,
      overallBiteRating: overallBiteRating ?? this.overallBiteRating,
      overallSummary: overallSummary ?? this.overallSummary,
      inshoreReport: inshoreReport ?? this.inshoreReport,
      offshoreReport: offshoreReport ?? this.offshoreReport,
      surfReport: surfReport ?? this.surfReport,
      bestSpecies: bestSpecies ?? this.bestSpecies,
      recommendedBaits: recommendedBaits ?? this.recommendedBaits,
      bestFishingTimes: bestFishingTimes ?? this.bestFishingTimes,
      conditionsSummary: conditionsSummary ?? this.conditionsSummary,
      tomorrowsOutlook: tomorrowsOutlook ?? this.tomorrowsOutlook,
      premiumOutlook: premiumOutlook ?? this.premiumOutlook,
      isPremiumLocked: isPremiumLocked ?? this.isPremiumLocked,
      publishStatus: publishStatus ?? this.publishStatus,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  static List<String> _parseStringList(dynamic value) {
    if (value is List) {
      return value.map((item) => item.toString()).toList();
    }
    if (value is String && value.isNotEmpty) {
      return value.split(',').map((item) => item.trim()).toList();
    }
    return const [];
  }

  static DateTime _parseDate(dynamic value) {
    if (value is Timestamp) {
      return value.toDate();
    }
    if (value is DateTime) {
      return value;
    }
    if (value is String) {
      return DateTime.tryParse(value) ?? DateTime.now();
    }
    return DateTime.now();
  }

  static String formatDisplayDate(DateTime date) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  static String formatUpdatedAt(DateTime date) {
    return '${formatDisplayDate(date)} · '
        '${date.hour % 12 == 0 ? 12 : date.hour % 12}:'
        '${date.minute.toString().padLeft(2, '0')} '
        '${date.hour >= 12 ? 'PM' : 'AM'}';
  }
}
