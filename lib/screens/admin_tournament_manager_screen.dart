import 'package:flutter/material.dart';

import '../models/tournament.dart';
import '../services/tournament_service.dart';
import '../theme/app_colors.dart';
import '../utils/error_messages.dart';
import '../widgets/app_state_views.dart';
import 'admin_tournament_editor_screen.dart';

class AdminTournamentManagerScreen extends StatefulWidget {
  const AdminTournamentManagerScreen({
    super.key,
    required this.tournamentService,
  });

  final TournamentService tournamentService;

  @override
  State<AdminTournamentManagerScreen> createState() =>
      _AdminTournamentManagerScreenState();
}

class _AdminTournamentManagerScreenState
    extends State<AdminTournamentManagerScreen> {
  int _retryGeneration = 0;

  TournamentService get tournamentService => widget.tournamentService;

  void _openEditor(BuildContext context, {Tournament? tournament}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AdminTournamentEditorScreen(
          tournamentService: tournamentService,
          existing: tournament,
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, Tournament tournament) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Tournament'),
        content: Text('Delete "${tournament.name}"? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    try {
      await tournamentService.deleteTournament(tournament.id);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tournament deleted.')),
      );
    } on TournamentServiceException catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    }
  }

  Future<void> _markComplete(BuildContext context, Tournament tournament) async {
    try {
      await tournamentService.markTournamentComplete(tournament.id);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tournament marked complete.')),
      );
    } on TournamentServiceException catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tournament Manager')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(context),
        icon: const Icon(Icons.add),
        label: const Text('Add Tournament'),
      ),
      body: StreamBuilder<List<Tournament>>(
        key: ValueKey(_retryGeneration),
        stream: tournamentService.watchTournaments(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const AppLoadingView(message: 'Loading tournaments…');
          }

          if (snapshot.hasError) {
            return AppErrorState(
              message: ErrorMessages.firestore(snapshot.error),
              onRetry: () => setState(() => _retryGeneration++),
            );
          }

          final tournaments = snapshot.data ?? const [];
          if (tournaments.isEmpty) {
            return const Center(
              child: Text(
                'No tournaments yet. Add your first event.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 96),
            itemCount: tournaments.length,
            separatorBuilder: (context, index) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final tournament = tournaments[index];
              final isComplete =
                  tournament.status == TournamentStatus.completed;

              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.oceanSurface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isComplete
                        ? AppColors.textSecondary.withValues(alpha: 0.3)
                        : AppColors.sand.withValues(alpha: 0.3),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            tournament.name,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: isComplete
                                ? AppColors.textSecondary.withValues(alpha: 0.15)
                                : AppColors.sand.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            isComplete ? 'Completed' : 'Upcoming',
                            style: TextStyle(
                              color: isComplete
                                  ? AppColors.textSecondary
                                  : AppColors.sand,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${tournament.locationLabel} · '
                      '${Tournament.formatDateRange(tournament.startDate, tournament.endDate)}',
                      style: const TextStyle(
                        color: AppColors.aquaBright,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        OutlinedButton(
                          onPressed: () =>
                              _openEditor(context, tournament: tournament),
                          child: const Text('Edit'),
                        ),
                        OutlinedButton(
                          onPressed: () => _confirmDelete(context, tournament),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.error,
                          ),
                          child: const Text('Delete'),
                        ),
                        if (!isComplete)
                          FilledButton(
                            onPressed: () =>
                                _markComplete(context, tournament),
                            child: const Text('Mark Complete'),
                          ),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
