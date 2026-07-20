import 'package:flutter/material.dart';

import '../models/official_fishing_report.dart';
import '../models/user_profile.dart';
import '../services/official_reports_service.dart';
import '../theme/app_colors.dart';
import '../utils/error_messages.dart';
import '../widgets/app_state_views.dart';
import '../widgets/premium_gate.dart';

class FishingReportsScreen extends StatefulWidget {
  const FishingReportsScreen({
    super.key,
    required this.profile,
    required this.officialReportsService,
    required this.isPremium,
    this.onViewPremium,
  });

  final UserProfile profile;
  final OfficialReportsService officialReportsService;
  final bool isPremium;
  final VoidCallback? onViewPremium;

  @override
  State<FishingReportsScreen> createState() => _FishingReportsScreenState();
}

class _FishingReportsScreenState extends State<FishingReportsScreen> {
  late String _selectedArea;
  int _retryGeneration = 0;

  @override
  void initState() {
    super.initState();
    _selectedArea = widget.profile.homeWaters;
  }

  Future<void> _changeArea() async {
    final areas = widget.officialReportsService.availableAreas;
    if (areas.isEmpty) return;

    final selected = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(24, 8, 24, 16),
                child: Text(
                  'Change Area',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              for (final area in areas)
                ListTile(
                  leading: Icon(
                    area == _selectedArea
                        ? Icons.check_circle
                        : Icons.place_outlined,
                    color: area == _selectedArea
                        ? AppColors.aquaBright
                        : AppColors.textSecondary,
                  ),
                  title: Text(area),
                  onTap: () => Navigator.pop(context, area),
                ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );

    if (selected != null && selected != _selectedArea) {
      setState(() => _selectedArea = selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fishing Reports'),
        actions: [
          TextButton.icon(
            onPressed: _changeArea,
            icon: const Icon(Icons.swap_horiz, size: 20),
            label: const Text('Change Area'),
          ),
        ],
      ),
      body: StreamBuilder<OfficialFishingReport?>(
        key: ValueKey('$_selectedArea-$_retryGeneration'),
        stream: widget.officialReportsService.watchLatestPublishedReport(_selectedArea),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const AppLoadingView(message: 'Loading official report…');
          }

          if (snapshot.hasError) {
            return AppErrorState(
              message: ErrorMessages.firestore(snapshot.error),
              onRetry: () => setState(() => _retryGeneration++),
            );
          }

          final report = snapshot.data;
          if (report == null) {
            return _EmptyOfficialReportState(
              areaName: _selectedArea,
              onChangeArea: _changeArea,
            );
          }

          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Text(
                'Official KTT Area Report',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'Curated outlook for $_selectedArea.',
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 8),
              Text(
                'Latest report · ${OfficialFishingReport.formatDisplayDate(report.reportDate)}',
                style: const TextStyle(
                  color: AppColors.aquaBright,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 24),
              _ReportSection(
                title: 'Overall Bite Rating',
                icon: Icons.speed_outlined,
                child: Text(
                  report.overallBiteRating.label,
                  style: const TextStyle(
                    color: AppColors.sand,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              _ReportSection(
                title: 'Overall Summary',
                icon: Icons.summarize_outlined,
                child: Text(
                  report.overallSummary,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    height: 1.45,
                  ),
                ),
              ),
              _ReportSection(
                title: 'Inshore Report',
                icon: Icons.waves,
                child: Text(
                  report.inshoreReport,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    height: 1.45,
                  ),
                ),
              ),
              _ReportSection(
                title: 'Offshore Report',
                icon: Icons.sailing_outlined,
                child: Text(
                  report.offshoreReport,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    height: 1.45,
                  ),
                ),
              ),
              if (report.surfReport.isNotEmpty)
                _ReportSection(
                  title: 'Surf Report',
                  icon: Icons.beach_access_outlined,
                  child: Text(
                    report.surfReport,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      height: 1.45,
                    ),
                  ),
                ),
              _ReportSection(
                title: 'Best Species',
                icon: Icons.set_meal_outlined,
                child: Text(
                  report.bestSpecies.join(', '),
                  style: const TextStyle(
                    color: AppColors.aquaBright,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              _ReportSection(
                title: 'Recommended Baits',
                icon: Icons.bubble_chart_outlined,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final bait in report.recommendedBaits)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              '• ',
                              style: TextStyle(color: AppColors.sand),
                            ),
                            Expanded(
                              child: Text(
                                bait,
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              _ReportSection(
                title: 'Conditions Summary',
                icon: Icons.cloud_outlined,
                child: Text(
                  report.conditionsSummary,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    height: 1.45,
                  ),
                ),
              ),
              if (report.bestFishingTimes.isNotEmpty)
                _ReportSection(
                  title: 'Best Fishing Times',
                  icon: Icons.schedule_outlined,
                  child: Text(
                    report.bestFishingTimes,
                    style: const TextStyle(
                      color: AppColors.aquaBright,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              if (report.tomorrowsOutlook.isNotEmpty)
                _ReportSection(
                  title: 'Tomorrow\'s Outlook',
                  icon: Icons.wb_sunny_outlined,
                  child: Text(
                    report.tomorrowsOutlook,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      height: 1.45,
                    ),
                  ),
                ),
              _ReportSection(
                title: 'Premium Detailed Outlook',
                icon: Icons.lock_outline,
                child: PremiumGate(
                  isPremium: widget.isPremium,
                  title: 'Premium Detailed Outlook',
                  lockedMessage:
                      'Unlock tide windows, solunar timing, and a full 7-day species '
                      'outlook for $_selectedArea.',
                  previewText: report.premiumOutlook,
                  onViewPremium: widget.onViewPremium,
                  child: Text(
                    report.premiumOutlook,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      height: 1.45,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _EmptyOfficialReportState extends StatelessWidget {
  const _EmptyOfficialReportState({
    required this.areaName,
    required this.onChangeArea,
  });

  final String areaName;
  final VoidCallback onChangeArea;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.article_outlined,
              size: 56,
              color: AppColors.aqua.withValues(alpha: 0.7),
            ),
            const SizedBox(height: 20),
            const Text(
              'No official report available',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'KTT has not published an official fishing report for $areaName yet.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary, height: 1.45),
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: onChangeArea,
              icon: const Icon(Icons.swap_horiz),
              label: const Text('Try Another Area'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReportSection extends StatelessWidget {
  const _ReportSection({
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.oceanSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.oceanLight.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.aqua, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}
