import '../models/official_fishing_report.dart';
import 'official_reports_service.dart';

/// Local official reports with sample Fort Pierce data for Linux dev.
class LocalOfficialReportsService extends OfficialReportsService {
  static const _fortPierceArea = 'Fort Pierce, FL';

  LocalOfficialReportsService() {
    _reports.addAll([
      _fortPierceSample,
      _fortPierceDraft,
    ]);
  }

  final List<OfficialFishingReport> _reports = [];

  static final OfficialFishingReport _fortPierceSample = OfficialFishingReport(
    id: 'local-fort-pierce-v1',
    areaName: _fortPierceArea,
    reportDate: DateTime(2026, 7, 10),
    overallBiteRating: OverallBiteRating.good,
    overallSummary:
        'Moderate bite window expected around Fort Pierce today. Inshore activity '
        'should pick up on moving water while offshore conditions remain fair for '
        'pelagic species along the Treasure Coast.',
    inshoreReport:
        'Snook and redfish are active near mangrove shorelines and the Fort Pierce '
        'Inlet. Look for clean moving water on the outgoing tide with live pilchards '
        'along shadow lines.',
    offshoreReport:
        'Kingfish and mahi reports remain steady in 60–120 ft off Fort Pierce. '
        'Trolling frozen ballyhoo along color changes and weed lines is the top approach.',
    surfReport:
        'Light surf with small pods of bait along the beach. Whiting and pompano '
        'possible on sand fleas during the first morning light.',
    bestSpecies: ['Snook', 'Redfish', 'Kingfish'],
    recommendedBaits: [
      'Live pilchards inshore',
      'Frozen ballyhoo offshore',
      'Sand fleas surf',
    ],
    bestFishingTimes: '6:00–9:00 AM and 4:00–7:00 PM',
    conditionsSummary:
        'Light east wind, good visibility, and a manageable swell for nearshore runs '
        'around Fort Pierce.',
    tomorrowsOutlook:
        'Similar light wind pattern with a slightly stronger incoming tide should '
        'keep inshore activity steady.',
    premiumOutlook:
        'Premium outlook: strongest solunar window 6:00–9:00 AM with a rising tide. '
        'Expect improved snook activity on the flats through mid-morning, with '
        'offshore kingfish action improving after 9 AM along the 80 ft break.',
    isPremiumLocked: true,
    publishStatus: ReportPublishStatus.published,
    updatedAt: DateTime(2026, 7, 10, 8, 0),
  );

  static final OfficialFishingReport _fortPierceDraft = OfficialFishingReport(
    id: 'local-fort-pierce-draft',
    areaName: _fortPierceArea,
    reportDate: DateTime(2026, 7, 13),
    overallBiteRating: OverallBiteRating.fair,
    overallSummary: 'Draft report for tomorrow — not yet published.',
    inshoreReport: 'Draft inshore notes.',
    offshoreReport: 'Draft offshore notes.',
    surfReport: 'Draft surf notes.',
    bestSpecies: ['Snook'],
    recommendedBaits: ['Live pilchards'],
    bestFishingTimes: 'Dawn',
    conditionsSummary: 'Draft conditions.',
    tomorrowsOutlook: 'Draft outlook.',
    premiumOutlook: 'Draft premium outlook.',
    isPremiumLocked: true,
    publishStatus: ReportPublishStatus.draft,
    updatedAt: DateTime(2026, 7, 12, 18, 0),
  );

  @override
  List<String> get availableAreas => const [
        _fortPierceArea,
        'Stuart, FL',
        'Vero Beach, FL',
        'Sebastian, FL',
      ];

  @override
  Stream<OfficialFishingReport?> watchLatestPublishedReport(String areaName) async* {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    yield _latestPublishedForArea(areaName);
  }

  @override
  Future<OfficialFishingReport?> getLatestPublishedReport(String areaName) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return _latestPublishedForArea(areaName);
  }

  @override
  Stream<List<OfficialFishingReport>> watchAdminReports() async* {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    yield _sortedReports();
  }

  @override
  Future<List<OfficialFishingReport>> getAdminReports() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    return _sortedReports();
  }

  @override
  Future<OfficialFishingReport?> getReportById(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    for (final report in _reports) {
      if (report.id == id) {
        return report;
      }
    }
    return null;
  }

  @override
  Future<OfficialFishingReport> saveReport({
    required OfficialFishingReport report,
    required bool publish,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final status =
        publish ? ReportPublishStatus.published : ReportPublishStatus.draft;
    final saved = report.copyWith(
      id: report.id.isEmpty ? 'local-${DateTime.now().millisecondsSinceEpoch}' : report.id,
      publishStatus: status,
      updatedAt: DateTime.now(),
    );

    final index = _reports.indexWhere((item) => item.id == saved.id);
    if (index >= 0) {
      _reports[index] = saved;
    } else {
      _reports.add(saved);
    }
    return saved;
  }

  @override
  Future<OfficialFishingReport?> duplicateYesterdayReport(String areaName) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    final source = _reports.where((report) {
      if (report.areaName != areaName) return false;
      return _isSameDay(report.reportDate, yesterday);
    }).toList();

    final templateSource = source.isNotEmpty
        ? source.first
        : _latestPublishedForArea(areaName);

    if (templateSource == null) {
      return null;
    }

    final today = DateTime.now();
    final template = templateSource.copyWith(
      id: '',
      reportDate: DateTime(today.year, today.month, today.day),
      publishStatus: ReportPublishStatus.draft,
      updatedAt: DateTime.now(),
    );

    return saveReport(report: template, publish: false);
  }

  int get publishedReportCount => _reports
      .where((report) => report.publishStatus == ReportPublishStatus.published)
      .length;

  void clearAllReports() {
    _reports.clear();
  }

  void seedSampleReportsIfEmpty() {
    if (_reports.isNotEmpty) return;
    _reports.addAll([_fortPierceSample, _fortPierceDraft]);
  }

  OfficialFishingReport? _latestPublishedForArea(String areaName) {
    final published = _reports
        .where(
          (report) =>
              report.areaName == areaName &&
              report.publishStatus == ReportPublishStatus.published,
        )
        .toList()
      ..sort((a, b) => b.reportDate.compareTo(a.reportDate));

    if (published.isEmpty) {
      return null;
    }
    return published.first;
  }

  List<OfficialFishingReport> _sortedReports() {
    final copy = List<OfficialFishingReport>.from(_reports)
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return copy;
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
