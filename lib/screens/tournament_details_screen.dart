import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/tournament.dart';
import '../theme/app_colors.dart';
import '../widgets/tournament_poster.dart';

class TournamentDetailsScreen extends StatelessWidget {
  const TournamentDetailsScreen({
    super.key,
    required this.tournament,
  });

  final Tournament tournament;

  Future<void> _openUrl(String url, BuildContext context) async {
    if (url.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Link not available yet.')),
      );
      return;
    }
    final uri = Uri.tryParse(url);
    if (uri == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid link.')),
      );
      return;
    }
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to open link.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tournament Details'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: TournamentPoster(
              posterUrl: tournament.posterUrl,
              height: 240,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            tournament.name,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 10),
          _DetailRow(
            icon: Icons.calendar_today_outlined,
            label: 'Date',
            value: Tournament.formatDateRange(
              tournament.startDate,
              tournament.endDate,
            ),
          ),
          _DetailRow(
            icon: Icons.place_outlined,
            label: 'Location',
            value: tournament.fullLocationLabel,
          ),
          _DetailRow(
            icon: Icons.set_meal_outlined,
            label: 'Species',
            value: tournament.species.join(', '),
          ),
          _DetailRow(
            icon: Icons.waves_outlined,
            label: 'Fishing Type',
            value: _formatFishingType(tournament.fishingType),
          ),
          _DetailRow(
            icon: Icons.payments_outlined,
            label: 'Entry Fee',
            value: tournament.entryFee,
          ),
          _DetailRow(
            icon: Icons.emoji_events_outlined,
            label: 'Payout',
            value: tournament.payout,
          ),
          const SizedBox(height: 16),
          const Text(
            'Description',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            tournament.description,
            style: const TextStyle(
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => _openUrl(tournament.registrationUrl, context),
            icon: const Icon(Icons.how_to_reg_outlined),
            label: const Text('Register'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => _openUrl(tournament.sourceUrl, context),
            icon: const Icon(Icons.open_in_new),
            label: const Text('Source'),
          ),
        ],
      ),
    );
  }

  static String _formatFishingType(String value) {
    return switch (value) {
      'inshore' => 'Inshore',
      'offshore' => 'Offshore',
      'freshwater' => 'Freshwater',
      'both' => 'Both',
      _ => value,
    };
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.aqua, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
