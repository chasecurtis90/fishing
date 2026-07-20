import 'package:flutter/material.dart';

import '../models/tournament.dart';
import '../services/tournament_service.dart';
import '../theme/app_colors.dart';

class AdminTournamentEditorScreen extends StatefulWidget {
  const AdminTournamentEditorScreen({
    super.key,
    required this.tournamentService,
    this.existing,
  });

  final TournamentService tournamentService;
  final Tournament? existing;

  @override
  State<AdminTournamentEditorScreen> createState() =>
      _AdminTournamentEditorScreenState();
}

class _AdminTournamentEditorScreenState
    extends State<AdminTournamentEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _cityController;
  late final TextEditingController _stateController;
  late final TextEditingController _entryFeeController;
  late final TextEditingController _payoutController;
  late final TextEditingController _registrationController;
  late final TextEditingController _speciesController;
  late DateTime _startDate;
  late DateTime _endDate;
  String _fishingType = 'inshore';
  bool _saving = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _nameController = TextEditingController(text: existing?.name ?? '');
    _descriptionController =
        TextEditingController(text: existing?.description ?? '');
    _cityController = TextEditingController(text: existing?.city ?? 'Fort Pierce');
    _stateController = TextEditingController(text: existing?.state ?? 'FL');
    _entryFeeController =
        TextEditingController(text: existing?.entryFee ?? '\$150 per angler');
    _payoutController =
        TextEditingController(text: existing?.payout ?? '\$5,000 total');
    _registrationController = TextEditingController(
      text: existing?.registrationUrl ?? 'https://example.com/register',
    );
    _speciesController = TextEditingController(
      text: existing?.species.join(', ') ?? 'Snook, Redfish',
    );
    _startDate = existing?.startDate ?? DateTime.now().add(const Duration(days: 14));
    _endDate = existing?.endDate ?? _startDate;
    _fishingType = existing?.fishingType ?? 'inshore';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _entryFeeController.dispose();
    _payoutController.dispose();
    _registrationController.dispose();
    _speciesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isStart}) async {
    final initial = isStart ? _startDate : _endDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2024),
      lastDate: DateTime(2035),
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _startDate = picked;
        if (_endDate.isBefore(_startDate)) {
          _endDate = _startDate;
        }
      } else {
        _endDate = picked;
      }
    });
  }

  Tournament _buildDraft() {
    final species = _speciesController.text
        .split(',')
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList();

    return Tournament(
      id: widget.existing?.id ?? '',
      name: _nameController.text.trim(),
      posterUrl: widget.existing?.posterUrl ?? '',
      description: _descriptionController.text.trim(),
      startDate: _startDate,
      endDate: _endDate,
      city: _cityController.text.trim(),
      state: _stateController.text.trim(),
      country: 'USA',
      latitude: widget.existing?.latitude ?? 27.4467,
      longitude: widget.existing?.longitude ?? -80.3256,
      species: species,
      fishingType: _fishingType,
      entryFee: _entryFeeController.text.trim(),
      payout: _payoutController.text.trim(),
      registrationUrl: _registrationController.text.trim(),
      sourceUrl: widget.existing?.sourceUrl ?? _registrationController.text.trim(),
      status: widget.existing?.status ?? TournamentStatus.upcoming,
      createdAt: widget.existing?.createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
      adminSource: 'manual',
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    try {
      final draft = _buildDraft();
      if (_isEditing) {
        await widget.tournamentService.updateTournament(draft);
      } else {
        await widget.tournamentService.createTournament(draft);
      }
      if (!mounted) return;
      Navigator.pop(context);
    } on TournamentServiceException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Tournament' : 'Add Tournament'),
        actions: [
          TextButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Save'),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Tournament Name'),
              validator: (value) =>
                  value == null || value.trim().isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descriptionController,
              maxLines: 4,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _cityController,
                    decoration: const InputDecoration(labelText: 'City'),
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 80,
                  child: TextFormField(
                    controller: _stateController,
                    decoration: const InputDecoration(labelText: 'State'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Start Date'),
              subtitle: Text(
                Tournament.formatDateRange(_startDate, _startDate),
                style: const TextStyle(color: AppColors.aquaBright),
              ),
              trailing: const Icon(Icons.calendar_today),
              onTap: () => _pickDate(isStart: true),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('End Date'),
              subtitle: Text(
                Tournament.formatDateRange(_endDate, _endDate),
                style: const TextStyle(color: AppColors.aquaBright),
              ),
              trailing: const Icon(Icons.calendar_today),
              onTap: () => _pickDate(isStart: false),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _fishingType,
              decoration: const InputDecoration(labelText: 'Fishing Type'),
              items: const [
                DropdownMenuItem(value: 'inshore', child: Text('Inshore')),
                DropdownMenuItem(value: 'offshore', child: Text('Offshore')),
                DropdownMenuItem(value: 'freshwater', child: Text('Freshwater')),
                DropdownMenuItem(value: 'both', child: Text('Both')),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _fishingType = value);
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _speciesController,
              decoration: const InputDecoration(
                labelText: 'Species (comma-separated)',
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _entryFeeController,
              decoration: const InputDecoration(labelText: 'Entry Fee'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _payoutController,
              decoration: const InputDecoration(labelText: 'Payout'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _registrationController,
              decoration: const InputDecoration(labelText: 'Registration URL'),
            ),
          ],
        ),
      ),
    );
  }
}
