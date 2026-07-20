import 'package:flutter/material.dart';

import '../models/fishing_condition_alert.dart';
import '../models/saved_area.dart';
import '../models/user_profile.dart';
import '../services/condition_alerts_service.dart';
import '../theme/app_colors.dart';

class AlertEditorScreen extends StatefulWidget {
  const AlertEditorScreen({
    super.key,
    required this.profile,
    required this.alertsService,
    required this.userId,
    this.existingAlert,
    this.readOnly = false,
  });

  final UserProfile profile;
  final ConditionAlertsService alertsService;
  final String userId;
  final FishingConditionAlert? existingAlert;
  final bool readOnly;

  @override
  State<AlertEditorScreen> createState() => _AlertEditorScreenState();
}

class _AlertEditorScreenState extends State<AlertEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();

  late SavedArea _selectedArea;
  late double _minimumScore;
  late double _maximumWind;
  late PreferredTideDirection _tideDirection;
  final Set<String> _selectedSpecies = {};
  final Set<String> _selectedWindDirections = {};
  final Set<String> _selectedMoonPhases = {};
  double? _minWaterTemp;
  double? _maxWaterTemp;
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;
  bool _useTimeWindow = false;
  bool _useWaterTemp = false;
  bool _isSaving = false;

  bool get _isEditing => widget.existingAlert != null;

  List<SavedArea> get _savedAreas =>
      SavedArea.forProfile(widget.profile, includeSamples: true);

  List<SavedArea> get _areaOptions {
    final areas = _savedAreas;
    if (areas.any((area) => area.id == _selectedArea.id)) {
      return areas;
    }
    return [...areas, _selectedArea];
  }

  String _formatTime(TimeOfDay? time) {
    if (time == null) return '--:--';
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  List<String> get _speciesOptions {
    if (widget.profile.targetSpecies.isNotEmpty) {
      return widget.profile.targetSpecies;
    }
    return FishingType.inshoreSpecies;
  }

  @override
  void initState() {
    super.initState();
    final alert = widget.existingAlert;
    _selectedArea = alert == null
        ? _savedAreas.first
        : _savedAreas.firstWhere(
            (area) => area.name == alert.areaName,
            orElse: () => SavedArea(
              id: 'custom',
              name: alert.areaName,
              latitude: alert.latitude,
              longitude: alert.longitude,
              radiusMiles: alert.radiusMiles,
            ),
          );
    _nameController.text = alert?.alertName ?? '';
    _minimumScore = alert?.minimumFishingScore ?? 7;
    _maximumWind = alert?.maximumWindSpeedMph ?? 12;
    _tideDirection = alert?.preferredTideDirection ?? PreferredTideDirection.any;
    if (alert != null) {
      _selectedSpecies.addAll(alert.targetSpecies);
      _selectedWindDirections.addAll(alert.preferredWindDirections);
      _selectedMoonPhases.addAll(alert.preferredMoonPhases);
      _minWaterTemp = alert.minimumWaterTemperature;
      _maxWaterTemp = alert.maximumWaterTemperature;
      _useWaterTemp =
          alert.minimumWaterTemperature != null || alert.maximumWaterTemperature != null;
      _startTime = alert.startTime;
      _endTime = alert.endTime;
      _useTimeWindow = alert.hasTimeWindow;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickTime({required bool isStart}) async {
    final initial = isStart
        ? (_startTime ?? const TimeOfDay(hour: 6, minute: 0))
        : (_endTime ?? const TimeOfDay(hour: 10, minute: 0));
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _startTime = picked;
      } else {
        _endTime = picked;
      }
    });
  }

  Future<void> _save() async {
    if (widget.readOnly) {
      Navigator.pop(context);
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      final alert = FishingConditionAlert(
        id: widget.existingAlert?.id ?? '',
        userId: widget.userId,
        alertName: _nameController.text.trim(),
        areaName: _selectedArea.name,
        latitude: _selectedArea.latitude,
        longitude: _selectedArea.longitude,
        radiusMiles: _selectedArea.radiusMiles,
        targetSpecies: _selectedSpecies.toList(),
        minimumFishingScore: _minimumScore,
        maximumWindSpeedMph: _maximumWind,
        preferredWindDirections: _selectedWindDirections.toList(),
        preferredTideDirection: _tideDirection,
        minimumWaterTemperature: _useWaterTemp ? _minWaterTemp : null,
        maximumWaterTemperature: _useWaterTemp ? _maxWaterTemp : null,
        preferredMoonPhases: _selectedMoonPhases.toList(),
        startTime: _useTimeWindow ? _startTime : null,
        endTime: _useTimeWindow ? _endTime : null,
        isEnabled: widget.existingAlert?.isEnabled ?? true,
        lastTriggeredAt: widget.existingAlert?.lastTriggeredAt,
        createdAt: widget.existingAlert?.createdAt ?? DateTime.now(),
      );

      if (_isEditing) {
        await widget.alertsService.updateAlert(alert);
      } else {
        await widget.alertsService.createAlert(alert);
      }

      if (!mounted) return;
      Navigator.pop(context, true);
    } on ConditionAlertsException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.readOnly
              ? 'Preview Alert Builder'
              : _isEditing
                  ? 'Edit Alert'
                  : 'New Alert',
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            if (widget.readOnly)
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.sand.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.sand.withValues(alpha: 0.35)),
                ),
                child: const Text(
                  'Preview mode — saving requires KTT Premium.',
                  style: TextStyle(color: AppColors.sand),
                ),
              ),
            TextFormField(
              controller: _nameController,
              enabled: !widget.readOnly && !_isSaving,
              decoration: const InputDecoration(
                labelText: 'Alert name',
                prefixIcon: Icon(Icons.notifications_active_outlined),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter an alert name';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            _SectionLabel(title: 'Saved area'),
            const SizedBox(height: 8),
            DropdownButtonFormField<SavedArea>(
              initialValue: _selectedArea,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.place_outlined),
              ),
              items: [
                for (final area in _areaOptions)
                  DropdownMenuItem(value: area, child: Text(area.name)),
              ],
              onChanged: widget.readOnly || _isSaving
                  ? null
                  : (value) {
                      if (value != null) setState(() => _selectedArea = value);
                    },
            ),
            const SizedBox(height: 20),
            _SectionLabel(title: 'Target species'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final species in _speciesOptions)
                  FilterChip(
                    label: Text(species),
                    selected: _selectedSpecies.contains(species),
                    onSelected: widget.readOnly || _isSaving
                        ? null
                        : (selected) {
                            setState(() {
                              if (selected) {
                                _selectedSpecies.add(species);
                              } else {
                                _selectedSpecies.remove(species);
                              }
                            });
                          },
                  ),
              ],
            ),
            const SizedBox(height: 20),
            _SectionLabel(title: 'Minimum fishing score'),
            Slider(
              value: _minimumScore,
              min: 4,
              max: 10,
              divisions: 12,
              label: _minimumScore.toStringAsFixed(1),
              onChanged: widget.readOnly || _isSaving
                  ? null
                  : (value) => setState(() => _minimumScore = value),
            ),
            _SectionLabel(title: 'Maximum wind speed (mph)'),
            Slider(
              value: _maximumWind,
              min: 5,
              max: 25,
              divisions: 20,
              label: _maximumWind.round().toString(),
              onChanged: widget.readOnly || _isSaving
                  ? null
                  : (value) => setState(() => _maximumWind = value),
            ),
            const SizedBox(height: 12),
            _SectionLabel(title: 'Preferred wind direction'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final direction in AlertWindDirections.all)
                  FilterChip(
                    label: Text(direction),
                    selected: _selectedWindDirections.contains(direction),
                    onSelected: widget.readOnly || _isSaving
                        ? null
                        : (selected) {
                            setState(() {
                              if (selected) {
                                _selectedWindDirections.add(direction);
                              } else {
                                _selectedWindDirections.remove(direction);
                              }
                            });
                          },
                  ),
              ],
            ),
            const SizedBox(height: 20),
            _SectionLabel(title: 'Preferred tide'),
            const SizedBox(height: 8),
            SegmentedButton<PreferredTideDirection>(
              segments: [
                for (final tide in PreferredTideDirection.values)
                  ButtonSegment(
                    value: tide,
                    label: Text(
                      tide.label,
                      style: const TextStyle(fontSize: 11),
                    ),
                  ),
              ],
              selected: {_tideDirection},
              onSelectionChanged: widget.readOnly || _isSaving
                  ? null
                  : (selection) =>
                      setState(() => _tideDirection = selection.first),
            ),
            const SizedBox(height: 20),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Water temperature range'),
              subtitle: const Text('Optional — uses conditions temperature proxy'),
              value: _useWaterTemp,
              activeThumbColor: AppColors.sand,
              onChanged: widget.readOnly || _isSaving
                  ? null
                  : (value) => setState(() => _useWaterTemp = value),
            ),
            if (_useWaterTemp) ...[
              _SectionLabel(title: 'Min temp °F'),
              Slider(
                value: _minWaterTemp ?? 70,
                min: 60,
                max: 90,
                divisions: 30,
                label: (_minWaterTemp ?? 70).round().toString(),
                onChanged: widget.readOnly || _isSaving
                    ? null
                    : (value) => setState(() => _minWaterTemp = value),
              ),
              _SectionLabel(title: 'Max temp °F'),
              Slider(
                value: _maxWaterTemp ?? 85,
                min: 65,
                max: 95,
                divisions: 30,
                label: (_maxWaterTemp ?? 85).round().toString(),
                onChanged: widget.readOnly || _isSaving
                    ? null
                    : (value) => setState(() => _maxWaterTemp = value),
              ),
            ],
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Moon phase filter'),
              subtitle: const Text('Optional — leave empty for any phase'),
              value: _selectedMoonPhases.isNotEmpty,
              activeThumbColor: AppColors.sand,
              onChanged: widget.readOnly || _isSaving
                  ? null
                  : (value) {
                      setState(() {
                        if (!value) _selectedMoonPhases.clear();
                      });
                    },
            ),
            if (_selectedMoonPhases.isNotEmpty ||
                !widget.readOnly) ...[
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final phase in AlertMoonPhases.all)
                    FilterChip(
                      label: Text(phase, style: const TextStyle(fontSize: 11)),
                      selected: _selectedMoonPhases.contains(phase),
                      onSelected: widget.readOnly || _isSaving
                          ? null
                          : (selected) {
                              setState(() {
                                if (selected) {
                                  _selectedMoonPhases.add(phase);
                                } else {
                                  _selectedMoonPhases.remove(phase);
                                }
                              });
                            },
                    ),
                ],
              ),
              const SizedBox(height: 12),
            ],
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Time-of-day window'),
              subtitle: const Text('Optional active hours for this alert'),
              value: _useTimeWindow,
              activeThumbColor: AppColors.sand,
              onChanged: widget.readOnly || _isSaving
                  ? null
                  : (value) => setState(() {
                        _useTimeWindow = value;
                        _startTime ??= const TimeOfDay(hour: 6, minute: 0);
                        _endTime ??= const TimeOfDay(hour: 10, minute: 0);
                      }),
            ),
            if (_useTimeWindow) ...[
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: widget.readOnly || _isSaving
                          ? null
                          : () => _pickTime(isStart: true),
                      child: Text('Start ${_formatTime(_startTime)}'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: widget.readOnly || _isSaving
                          ? null
                          : () => _pickTime(isStart: false),
                      child: Text('End ${_formatTime(_endTime)}'),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 28),
            ElevatedButton(
              onPressed: _isSaving ? null : _save,
              child: _isSaving
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(widget.readOnly ? 'Close Preview' : 'Save Alert'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        color: AppColors.textSecondary,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
