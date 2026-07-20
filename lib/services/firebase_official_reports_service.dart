import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/official_fishing_report.dart';
import 'official_reports_service.dart';

class FirebaseOfficialReportsService extends OfficialReportsService {
  FirebaseOfficialReportsService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  static const _collection = 'official_fishing_reports';

  static const _availableAreas = [
    'Fort Pierce, FL',
    'Stuart, FL',
    'Vero Beach, FL',
    'Sebastian, FL',
  ];

  final FirebaseFirestore _firestore;

  @override
  List<String> get availableAreas => _availableAreas;

  @override
  Stream<OfficialFishingReport?> watchLatestPublishedReport(String areaName) {
    return _firestore
        .collection(_collection)
        .where('areaName', isEqualTo: areaName)
        .where('publishStatus', isEqualTo: ReportPublishStatus.published.label)
        .orderBy('reportDate', descending: true)
        .limit(1)
        .snapshots()
        .map((snapshot) {
      if (snapshot.docs.isEmpty) {
        return null;
      }
      final doc = snapshot.docs.first;
      return OfficialFishingReport.fromFirestore(
        id: doc.id,
        data: doc.data(),
      );
    });
  }

  @override
  Future<OfficialFishingReport?> getLatestPublishedReport(String areaName) async {
    try {
      final snapshot = await _firestore
          .collection(_collection)
          .where('areaName', isEqualTo: areaName)
          .where('publishStatus', isEqualTo: ReportPublishStatus.published.label)
          .orderBy('reportDate', descending: true)
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) {
        return null;
      }

      final doc = snapshot.docs.first;
      return OfficialFishingReport.fromFirestore(
        id: doc.id,
        data: doc.data(),
      );
    } on FirebaseException catch (error) {
      throw OfficialReportsException(
        error.message ?? 'Unable to load the official fishing report.',
      );
    }
  }

  @override
  Stream<List<OfficialFishingReport>> watchAdminReports() {
    return _firestore
        .collection(_collection)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (doc) => OfficialFishingReport.fromFirestore(
                  id: doc.id,
                  data: doc.data(),
                ),
              )
              .toList(),
        );
  }

  @override
  Future<List<OfficialFishingReport>> getAdminReports() async {
    try {
      final snapshot = await _firestore
          .collection(_collection)
          .orderBy('updatedAt', descending: true)
          .get();

      return snapshot.docs
          .map(
            (doc) => OfficialFishingReport.fromFirestore(
              id: doc.id,
              data: doc.data(),
            ),
          )
          .toList();
    } on FirebaseException catch (error) {
      throw OfficialReportsException(
        error.message ?? 'Unable to load admin reports.',
      );
    }
  }

  @override
  Future<OfficialFishingReport?> getReportById(String id) async {
    try {
      final doc = await _firestore.collection(_collection).doc(id).get();
      if (!doc.exists || doc.data() == null) {
        return null;
      }
      return OfficialFishingReport.fromFirestore(
        id: doc.id,
        data: doc.data()!,
      );
    } on FirebaseException catch (error) {
      throw OfficialReportsException(
        error.message ?? 'Unable to load the report.',
      );
    }
  }

  @override
  Future<OfficialFishingReport> saveReport({
    required OfficialFishingReport report,
    required bool publish,
  }) async {
    try {
      final status = publish
          ? ReportPublishStatus.published
          : ReportPublishStatus.draft;
      final data = report.toFirestoreMap(publishStatus: status);

      if (report.id.isEmpty) {
        final docRef = await _firestore.collection(_collection).add(data);
        final saved = await docRef.get();
        return OfficialFishingReport.fromFirestore(
          id: docRef.id,
          data: saved.data()!,
        );
      }

      await _firestore.collection(_collection).doc(report.id).set(
            data,
            SetOptions(merge: true),
          );
      final saved = await _firestore.collection(_collection).doc(report.id).get();
      return OfficialFishingReport.fromFirestore(
        id: report.id,
        data: saved.data()!,
      );
    } on FirebaseException catch (error) {
      throw OfficialReportsException(
        error.message ?? 'Unable to save the report.',
      );
    }
  }

  @override
  Future<OfficialFishingReport?> duplicateYesterdayReport(String areaName) async {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    final start = DateTime(yesterday.year, yesterday.month, yesterday.day);
    final end = start.add(const Duration(days: 1));

    try {
      final snapshot = await _firestore
          .collection(_collection)
          .where('areaName', isEqualTo: areaName)
          .where(
            'reportDate',
            isGreaterThanOrEqualTo: Timestamp.fromDate(start),
          )
          .where(
            'reportDate',
            isLessThan: Timestamp.fromDate(end),
          )
          .limit(1)
          .get();

      OfficialFishingReport? source;
      if (snapshot.docs.isNotEmpty) {
        final doc = snapshot.docs.first;
        source = OfficialFishingReport.fromFirestore(
          id: doc.id,
          data: doc.data(),
        );
      } else {
        source = await getLatestPublishedReport(areaName);
      }

      if (source == null) {
        return null;
      }

      final today = DateTime.now();
      final template = source.copyWith(
        id: '',
        reportDate: DateTime(today.year, today.month, today.day),
        publishStatus: ReportPublishStatus.draft,
        updatedAt: DateTime.now(),
      );

      return saveReport(report: template, publish: false);
    } on FirebaseException catch (error) {
      throw OfficialReportsException(
        error.message ?? 'Unable to duplicate yesterday\'s report.',
      );
    }
  }
}
