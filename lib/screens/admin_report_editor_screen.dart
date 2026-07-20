import 'package:flutter/material.dart';

import '../models/official_fishing_report.dart';
import '../services/official_reports_service.dart';
import '../theme/app_colors.dart';

class AdminReportEditorScreen extends StatefulWidget {
  const AdminReportEditorScreen({
    super.key,
    required this.officialReportsService,
    this.existingReport,
  });

  final OfficialReportsService officialReportsService;
  final OfficialFishingReport? existingReport;

  @override
  State<AdminReportEditorScreen> createState() =>
      _AdminReportEditorScreenState();
}

class _AdminReportEditorScreenState extends State<AdminReportEditorScreen> {
  final _formKey = GlobalKey<FormState>();

  late String _reportId;
  late String _selectedArea;
  late DateTime _reportDate;
  late OverallBiteRating _biteRating;
  late ReportPublishStatus _publishStatus;
  DateTime? _lastUpdated;

  late final TextEditingController _overallSummaryController;
  late final TextEditingController _inshoreController;
  late final TextEditingController _offshoreController;
  late final TextEditingController _surfController;
  late final TextEditingController _bestSpeciesController;
  late final TextEditingController _recommendedBaitsController;
  late final TextEditingController _bestTimesController;
  late final TextEditingController _conditionsController;
  late final TextEditingController _tomorrowController;
  late final TextEditingController _premiumController;

  bool _isSaving = false;
  bool _isDuplicating = false;

  @override
  void initState() {
    super.initState();
    final report = widget.existingReport;
    final today = DateTime.now();

    _reportId = report?.id ?? '';
    _selectedArea = report?.areaName ??
        widget.officialReportsService.availableAreas.first;
    _reportDate = report?.reportDate ??
        DateTime(today.year, today.month, today.day);
    _biteRating = report?.overallBiteRating ?? OverallBiteRating.good;
    _publishStatus = report?.publishStatus ?? ReportPublishStatus.draft;
    _lastUpdated = report?.updatedAt;

    _overallSummaryController =
        TextEditingController(text: report?.overallSummary ?? '');
    _inshoreController = TextEditingController(text: report?.inshoreReport ?? '');
    _offshoreController =
        TextEditingController(text: report?.offshoreReport ?? '');
    _surfController = TextEditingController(text: report?.surfReport ?? '');
    _bestSpeciesController = TextEditingController(
      text: report?.bestSpecies.join(', ') ?? '',
    );
    _recommendedBaitsController = TextEditingController(
      text: report?.recommendedBaits.join(', ') ?? '',
    );
    _bestTimesController =
        TextEditingController(text: report?.bestFishingTimes ?? '');
    _conditionsController =
        TextEditingController(text: report?.conditionsSummary ?? '');
    _tomorrowController =
        TextEditingController(text: report?.tomorrowsOutlook ?? '');
    _premiumController =
        TextEditingController(text: report?.premiumOutlook ?? '');
  }

  @override
  void dispose() {
    _overallSummaryController.dispose();
    _inshoreController.dispose();
    _offshoreController.dispose();
    _surfController.dispose();
    _bestSpeciesController.dispose();
    _recommendedBaitsController.dispose();
    _bestTimesController.dispose();
    _conditionsController.dispose();
    _tomorrowController.dispose();
    _premiumController.dispose();
    super.dispose();
  }

  OfficialFishingReport _buildReport() {
    return OfficialFishingReport(
      id: _reportId,
      areaName: _selectedArea,
      reportDate: _reportDate,
      overallBiteRating: _biteRating,
      overallSummary: _overallSummaryController.text.trim(),
      inshoreReport: _inshoreController.text.trim(),
      offshoreReport: _offshoreController.text.trim(),
      surfReport: _surfController.text.trim(),
      bestSpecies: _parseListField(_bestSpeciesController.text),
      recommendedBaits: _parseListField(_recommendedBaitsController.text),
      bestFishingTimes: _bestTimesController.text.trim(),
      conditionsSummary: _conditionsController.text.trim(),
      tomorrowsOutlook: _tomorrowController.text.trim(),
      premiumOutlook: _premiumController.text.trim(),
      isPremiumLocked: true,
      publishStatus: _publishStatus,
      updatedAt: _lastUpdated ?? DateTime.now(),
    );
  }

  List<String> _parseListField(String value) {
    return value
        .split(',')
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _reportDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() => _reportDate = picked);
    }
  }

  Future<void> _save({required bool publish}) async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      final saved = await widget.officialReportsService.saveReport(
        report: _buildReport(),
        publish: publish,
      );
      if (!mounted) return;
      setState(() {
        _reportId = saved.id;
        _publishStatus = saved.publishStatus;
        _lastUpdated = saved.updatedAt;
        _isSaving = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            publish ? 'Report published.' : 'Draft saved.',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    }
  }

  Future<void> _duplicateYesterday() async {
    setState(() => _isDuplicating = true);
    try {
      final duplicated = await widget.officialReportsService
          .duplicateYesterdayReport(_selectedArea);
      if (!mounted) return;
      setState(() => _isDuplicating = false);

      if (duplicated == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No report found to duplicate for this area.'),
          ),
        );
        return;
      }

      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => AdminReportEditorScreen(
            officialReportsService: widget.officialReportsService,
            existingReport: duplicated,
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _isDuplicating = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isPublished = _publishStatus == ReportPublishStatus.published;

    return Scaffold(
      appBar: AppBar(
        title: Text(_reportId.isEmpty ? 'New Report' : 'Edit Report'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 120),
          children: [
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _selectedArea,
                    decoration: const InputDecoration(labelText: 'Area name'),
                    items: [
                      for (final area
                          in widget.officialReportsService.availableAreas)
                        DropdownMenuItem(value: area, child: Text(area)),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _selectedArea = value);
                      }
                    },
                  ),
                ),
                const SizedBox(width: 12),
                OutlinedButton(
                  onPressed: _pickDate,
                  child: Text(
                    OfficialFishingReport.formatDisplayDate(_reportDate),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'Overall bite rating',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final rating in OverallBiteRating.values)
                  ChoiceChip(
                    label: Text(rating.label),
                    selected: _biteRating == rating,
                    onSelected: (_) => setState(() => _biteRating = rating),
                    selectedColor: AppColors.aqua.withValues(alpha: 0.25),
                    labelStyle: TextStyle(
                      color: _biteRating == rating
                          ? AppColors.aquaBright
                          : AppColors.textSecondary,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _StatusChip(
                  label: isPublished ? 'Published' : 'Draft',
                  color: isPublished ? AppColors.success : AppColors.sand,
                ),
                if (_lastUpdated != null) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Last updated · '
                      '${OfficialFishingReport.formatUpdatedAt(_lastUpdated!)}',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 20),
            _EditorField(
              controller: _overallSummaryController,
              label: 'Overall summary',
              maxLines: 4,
              required: true,
            ),
            _EditorField(
              controller: _inshoreController,
              label: 'Inshore report',
              maxLines: 4,
            ),
            _EditorField(
              controller: _offshoreController,
              label: 'Offshore report',
              maxLines: 4,
            ),
            _EditorField(
              controller: _surfController,
              label: 'Surf report',
              maxLines: 4,
            ),
            _EditorField(
              controller: _bestSpeciesController,
              label: 'Best species (comma separated)',
            ),
            _EditorField(
              controller: _recommendedBaitsController,
              label: 'Recommended baits (comma separated)',
            ),
            _EditorField(
              controller: _bestTimesController,
              label: 'Best fishing times',
            ),
            _EditorField(
              controller: _conditionsController,
              label: 'Conditions summary',
              maxLines: 3,
            ),
            _EditorField(
              controller: _tomorrowController,
              label: 'Tomorrow\'s outlook',
              maxLines: 3,
            ),
            _EditorField(
              controller: _premiumController,
              label: 'Premium detailed outlook',
              maxLines: 4,
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _isDuplicating ? null : _duplicateYesterday,
              icon: _isDuplicating
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.copy_outlined),
              label: const Text('Duplicate Yesterday\'s Report'),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _isSaving ? null : () => _save(publish: false),
                  child: _isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Save Draft'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: _isSaving ? null : () => _save(publish: true),
                  child: const Text('Publish'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EditorField extends StatelessWidget {
  const _EditorField({
    required this.controller,
    required this.label,
    this.maxLines = 1,
    this.required = false,
  });

  final TextEditingController controller;
  final String label;
  final int maxLines;
  final bool required;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        decoration: InputDecoration(labelText: label),
        validator: required
            ? (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Required';
                }
                return null;
              }
            : null,
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
