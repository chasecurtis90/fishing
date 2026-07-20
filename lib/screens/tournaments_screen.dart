import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/tournament.dart';
import '../models/user_profile.dart';
import '../services/tournament_service.dart';
import '../theme/app_colors.dart';
import '../utils/distance_utils.dart';
import '../utils/error_messages.dart';
import '../widgets/app_state_views.dart';
import '../widgets/tournament_poster.dart';
import 'tournament_details_screen.dart';

class TournamentsScreen extends StatefulWidget {
  const TournamentsScreen({
    super.key,
    required this.profile,
    required this.tournamentService,
  });

  final UserProfile profile;
  final TournamentService tournamentService;

  @override
  State<TournamentsScreen> createState() => _TournamentsScreenState();
}

class _TournamentsScreenState extends State<TournamentsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  TournamentDistanceFilter _distanceFilter = TournamentDistanceFilter.miles50;
  int _retryGeneration = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<Tournament> _filterUpcoming(List<Tournament> tournaments) {
    final upcoming = tournaments
        .where((t) => t.status == TournamentStatus.upcoming)
        .toList()
      ..sort((a, b) => a.startDate.compareTo(b.startDate));

    return upcoming.where((tournament) {
      if (_distanceFilter == TournamentDistanceFilter.allFlorida) {
        return tournament.state.toUpperCase() == 'FL';
      }
      final miles = _distanceFilter.miles!;
      final distance = DistanceUtils.milesBetween(
        lat1: widget.profile.latitude,
        lon1: widget.profile.longitude,
        lat2: tournament.latitude,
        lon2: tournament.longitude,
      );
      return distance <= miles;
    }).toList();
  }

  List<Tournament> _filterResults(List<Tournament> tournaments) {
    return tournaments
        .where((t) => t.status == TournamentStatus.completed)
        .toList()
      ..sort((a, b) => b.endDate.compareTo(a.endDate));
  }

  void _openDetails(Tournament tournament) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TournamentDetailsScreen(tournament: tournament),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tournaments',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 6),
              Text(
                'Events near ${widget.profile.homeAreaFull}',
                style: const TextStyle(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
        TabBar(
          controller: _tabController,
          labelColor: AppColors.aquaBright,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.sand,
          tabs: const [
            Tab(text: 'Upcoming'),
            Tab(text: 'Results'),
          ],
        ),
        Expanded(
          child: StreamBuilder<List<Tournament>>(
            key: ValueKey(_retryGeneration),
            stream: widget.tournamentService.watchTournaments(),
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
              return TabBarView(
                controller: _tabController,
                children: [
                  _UpcomingTab(
                    tournaments: _filterUpcoming(tournaments),
                    distanceFilter: _distanceFilter,
                    onFilterChanged: (filter) {
                      setState(() => _distanceFilter = filter);
                    },
                    onOpenDetails: _openDetails,
                  ),
                  _ResultsTab(
                    tournaments: _filterResults(tournaments),
                    onOpenDetails: _openDetails,
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _UpcomingTab extends StatelessWidget {
  const _UpcomingTab({
    required this.tournaments,
    required this.distanceFilter,
    required this.onFilterChanged,
    required this.onOpenDetails,
  });

  final List<Tournament> tournaments;
  final TournamentDistanceFilter distanceFilter;
  final ValueChanged<TournamentDistanceFilter> onFilterChanged;
  final ValueChanged<Tournament> onOpenDetails;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
      itemCount: tournaments.isEmpty ? 2 : tournaments.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final filter in TournamentDistanceFilter.values)
                  FilterChip(
                    label: Text(filter.label),
                    selected: distanceFilter == filter,
                    onSelected: (_) => onFilterChanged(filter),
                    selectedColor: AppColors.aqua.withValues(alpha: 0.25),
                    checkmarkColor: AppColors.aquaBright,
                    labelStyle: TextStyle(
                      color: distanceFilter == filter
                          ? AppColors.textPrimary
                          : AppColors.textSecondary,
                    ),
                  ),
              ],
            ),
          );
        }

        if (tournaments.isEmpty) {
          return const _MessageState(
            icon: Icons.emoji_events_outlined,
            title: 'No upcoming tournaments',
            message:
                'No upcoming events match your distance filter. Try widening the radius or check back soon.',
          );
        }

        final tournament = tournaments[index - 1];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _UpcomingTournamentCard(
            tournament: tournament,
            onTap: () => onOpenDetails(tournament),
          ),
        );
      },
    );
  }
}

class _ResultsTab extends StatelessWidget {
  const _ResultsTab({
    required this.tournaments,
    required this.onOpenDetails,
  });

  final List<Tournament> tournaments;
  final ValueChanged<Tournament> onOpenDetails;

  @override
  Widget build(BuildContext context) {
    if (tournaments.isEmpty) {
      return const _MessageState(
        icon: Icons.leaderboard_outlined,
        title: 'No results yet',
        message:
            'Completed tournament results will appear here once events wrap up.',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
      itemCount: tournaments.length,
      itemBuilder: (context, index) {
        final tournament = tournaments[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _ResultTournamentCard(
            tournament: tournament,
            onOpenDetails: () => onOpenDetails(tournament),
          ),
        );
      },
    );
  }
}

class _UpcomingTournamentCard extends StatelessWidget {
  const _UpcomingTournamentCard({
    required this.tournament,
    required this.onTap,
  });

  final Tournament tournament;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          decoration: BoxDecoration(
            color: AppColors.oceanSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.oceanLight.withValues(alpha: 0.4)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TournamentPoster(
                posterUrl: tournament.posterUrl,
                height: 160,
                onTap: onTap,
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tournament.name,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      Tournament.formatDateRange(
                        tournament.startDate,
                        tournament.endDate,
                      ),
                      style: const TextStyle(
                        color: AppColors.aquaBright,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      tournament.fullLocationLabel,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResultTournamentCard extends StatelessWidget {
  const _ResultTournamentCard({
    required this.tournament,
    required this.onOpenDetails,
  });

  final Tournament tournament;
  final VoidCallback onOpenDetails;

  Future<void> _openResultsUrl() async {
    final url = tournament.resultsUrl;
    if (url == null || url.isEmpty) return;
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final hasResults = tournament.hasResults;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.oceanSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.oceanLight.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tournament.name,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${Tournament.formatDateRange(tournament.startDate, tournament.endDate)} · ${tournament.locationLabel}',
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 12),
          if (hasResults) ...[
            _ResultRow(label: 'Winner', value: tournament.winnerName!),
            if (tournament.winningCatch != null &&
                tournament.winningCatch!.isNotEmpty)
              _ResultRow(label: 'Catch', value: tournament.winningCatch!),
            if (tournament.winningWeightOrLength != null &&
                tournament.winningWeightOrLength!.isNotEmpty)
              _ResultRow(
                label: 'Weight / Length',
                value: tournament.winningWeightOrLength!,
              ),
            const SizedBox(height: 12),
            Row(
              children: [
                if (tournament.resultsUrl != null &&
                    tournament.resultsUrl!.isNotEmpty)
                  OutlinedButton.icon(
                    onPressed: _openResultsUrl,
                    icon: const Icon(Icons.open_in_new, size: 18),
                    label: const Text('Results Link'),
                  ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: onOpenDetails,
                  child: const Text('Details'),
                ),
              ],
            ),
          ] else
            const Text(
              'Results pending — check back after the event wraps up.',
              style: TextStyle(color: AppColors.textSecondary, height: 1.4),
            ),
        ],
      ),
    );
  }
}

class _ResultRow extends StatelessWidget {
  const _ResultRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageState extends StatelessWidget {
  const _MessageState({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 56, color: AppColors.aqua.withValues(alpha: 0.75)),
            const SizedBox(height: 20),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                height: 1.45,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
