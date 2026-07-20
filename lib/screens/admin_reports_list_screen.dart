import 'package:flutter/material.dart';

import '../models/official_fishing_report.dart';
import '../services/official_reports_service.dart';
import '../theme/app_colors.dart';
import '../utils/error_messages.dart';
import '../widgets/app_state_views.dart';
import 'admin_report_editor_screen.dart';

class AdminReportsListScreen extends StatefulWidget {
  const AdminReportsListScreen({
    super.key,
    required this.officialReportsService,
  });

  final OfficialReportsService officialReportsService;

  @override
  State<AdminReportsListScreen> createState() => _AdminReportsListScreenState();
}

class _AdminReportsListScreenState extends State<AdminReportsListScreen> {
  int _retryGeneration = 0;

  void _openEditor(BuildContext context, {OfficialFishingReport? report}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AdminReportEditorScreen(
          officialReportsService: widget.officialReportsService,
          existingReport: report,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Report Editor'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(context),
        tooltip: 'Create new report',
        icon: const Icon(Icons.add),
        label: const Text('New Report'),
      ),
      body: StreamBuilder<List<OfficialFishingReport>>(
        key: ValueKey(_retryGeneration),
        stream: widget.officialReportsService.watchAdminReports(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const AppLoadingView(message: 'Loading reports…');
          }

          if (snapshot.hasError) {
            return AppErrorState(
              message: ErrorMessages.firestore(snapshot.error),
              onRetry: () => setState(() => _retryGeneration++),
            );
          }

          final reports = snapshot.data ?? const [];
          if (reports.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.article_outlined,
                      size: 56,
                      color: AppColors.aqua.withValues(alpha: 0.75),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'No official reports yet',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Create a new report or duplicate yesterday\'s report to get started.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.textSecondary, height: 1.45),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 96),
            itemCount: reports.length,
            separatorBuilder: (context, index) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final report = reports[index];
              final isPublished =
                  report.publishStatus == ReportPublishStatus.published;

              return Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => _openEditor(context, report: report),
                  borderRadius: BorderRadius.circular(16),
                  child: Ink(
                    decoration: BoxDecoration(
                      color: AppColors.oceanSurface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.oceanLight.withValues(alpha: 0.4),
                      ),
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                report.areaName,
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                OfficialFishingReport.formatDisplayDate(
                                  report.reportDate,
                                ),
                                style: const TextStyle(
                                  color: AppColors.aquaBright,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${report.overallBiteRating.label} · '
                                'Updated ${OfficialFishingReport.formatUpdatedAt(report.updatedAt)}',
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: isPublished
                                ? AppColors.success.withValues(alpha: 0.2)
                                : AppColors.sand.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            isPublished ? 'Published' : 'Draft',
                            style: TextStyle(
                              color: isPublished
                                  ? AppColors.success
                                  : AppColors.sand,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
