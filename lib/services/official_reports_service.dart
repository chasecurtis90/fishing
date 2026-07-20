import '../models/official_fishing_report.dart';

/// Thrown when official report operations fail.
class OfficialReportsException implements Exception {
  OfficialReportsException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Shared contract for Firebase and local official report implementations.
abstract class OfficialReportsService {
  List<String> get availableAreas;

  Stream<OfficialFishingReport?> watchLatestPublishedReport(String areaName);

  Future<OfficialFishingReport?> getLatestPublishedReport(String areaName);

  Stream<List<OfficialFishingReport>> watchAdminReports();

  Future<List<OfficialFishingReport>> getAdminReports();

  Future<OfficialFishingReport?> getReportById(String id);

  Future<OfficialFishingReport> saveReport({
    required OfficialFishingReport report,
    required bool publish,
  });

  Future<OfficialFishingReport?> duplicateYesterdayReport(String areaName);
}
