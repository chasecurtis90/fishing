import 'package:flutter/material.dart';

import '../models/public_user_profile.dart';
import '../services/user_profile_service.dart';
import '../theme/app_colors.dart';
import '../utils/error_messages.dart';
import '../widgets/app_state_views.dart';

/// Public profile page opened when tapping a feed author's name.
class PublicProfileScreen extends StatelessWidget {
  const PublicProfileScreen({
    super.key,
    required this.userId,
    required this.userProfileService,
  });

  final String userId;
  final UserProfileService userProfileService;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Angler Profile'),
      ),
      body: StreamBuilder<PublicUserProfile?>(
        stream: userProfileService.watchPublicProfile(userId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const AppLoadingView(message: 'Loading profile…');
          }

          if (snapshot.hasError) {
            return AppErrorState(
              message: ErrorMessages.firestore(snapshot.error),
            );
          }

          final profile = snapshot.data;
          if (profile == null) {
            return const _ProfileMessage(
              icon: Icons.person_off_outlined,
              title: 'Profile not found',
              message: 'This angler profile is unavailable.',
            );
          }

          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              _ProfileHeader(profile: profile),
              const SizedBox(height: 24),
              _ProfileStatRow(profile: profile),
              const SizedBox(height: 24),
              _ProfileSection(
                title: 'Home Waters',
                child: Text(
                  profile.homeWaters,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    height: 1.45,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _ProfileSection(
                title: 'Favorite Species',
                child: profile.favoriteSpecies.isEmpty
                    ? const Text(
                        'No favorite species listed yet.',
                        style: TextStyle(color: AppColors.textSecondary),
                      )
                    : Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final species in profile.favoriteSpecies)
                            Chip(
                              label: Text(species),
                              backgroundColor:
                                  AppColors.oceanMid.withValues(alpha: 0.6),
                              side: BorderSide(
                                color: AppColors.aqua.withValues(alpha: 0.35),
                              ),
                            ),
                        ],
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.profile});

  final PublicUserProfile profile;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0A2F45), AppColors.oceanMid, Color(0xFF16627F)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.sand.withValues(alpha: 0.35)),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 42,
            backgroundColor: AppColors.deepOcean.withValues(alpha: 0.55),
            child: profile.photoUrl == null
                ? Text(
                    profile.initials,
                    style: const TextStyle(
                      color: AppColors.sand,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  )
                : null,
          ),
          const SizedBox(height: 14),
          Text(
            profile.displayName,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (profile.isPremium) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.sand.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(999),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.workspace_premium_rounded,
                    color: AppColors.sand,
                    size: 16,
                  ),
                  SizedBox(width: 6),
                  Text(
                    'KTT Premium',
                    style: TextStyle(
                      color: AppColors.sand,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 8),
          Text(
            PublicUserProfile.formatJoinDate(profile.joinDate),
            style: const TextStyle(color: AppColors.foam),
          ),
        ],
      ),
    );
  }
}

class _ProfileStatRow extends StatelessWidget {
  const _ProfileStatRow({required this.profile});

  final PublicUserProfile profile;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            icon: Icons.set_meal_outlined,
            label: 'Catches Posted',
            value: '${profile.totalCatchesPosted}',
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.oceanSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.oceanLight.withValues(alpha: 0.4)),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.aqua),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _ProfileSection extends StatelessWidget {
  const _ProfileSection({
    required this.title,
    required this.child,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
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
            title,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _ProfileMessage extends StatelessWidget {
  const _ProfileMessage({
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
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: AppColors.textSecondary),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
