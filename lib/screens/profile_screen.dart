import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../theme/app_colors.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.authService,
    this.onViewPremium,
    this.onPremiumPreviewChanged,
    this.onOpenSmartAlerts,
    this.onOpenSettings,
  });

  final AuthService authService;
  final VoidCallback? onViewPremium;
  final VoidCallback? onPremiumPreviewChanged;
  final VoidCallback? onOpenSmartAlerts;
  final VoidCallback? onOpenSettings;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  void _showComingSoon(String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$feature is coming in a future update.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = widget.authService.currentUser;
    final isPremium = widget.authService.hasPremiumAccess;

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Text(
          'Profile',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 24),
        Center(
          child: Column(
            children: [
              CircleAvatar(
                radius: 48,
                backgroundColor: AppColors.aqua.withValues(alpha: 0.2),
                child: Text(
                  _initials(profile?.name ?? 'A'),
                  style: const TextStyle(
                    color: AppColors.aquaBright,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                profile?.name ?? 'Angler',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (profile != null)
                Text(
                  profile.email,
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: isPremium
                      ? AppColors.sand.withValues(alpha: 0.15)
                      : AppColors.oceanMid,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: isPremium
                        ? AppColors.sand.withValues(alpha: 0.45)
                        : AppColors.oceanLight.withValues(alpha: 0.4),
                  ),
                ),
                child: Text(
                  isPremium ? 'KTT Premium Active' : 'Free Plan',
                  style: TextStyle(
                    color: isPremium ? AppColors.sand : AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (profile != null) ...[
          const SizedBox(height: 24),
          _InfoTile(
            icon: Icons.place_outlined,
            title: 'Home Waters',
            value: profile.homeWaters,
          ),
          _InfoTile(
            icon: Icons.map_outlined,
            title: 'County',
            value: '${profile.county} County, ${profile.state}',
          ),
          _InfoTile(
            icon: Icons.radar,
            title: 'Search Radius',
            value: '${profile.searchRadius.round()} miles',
          ),
          _InfoTile(
            icon: Icons.waves,
            title: 'Fishing Type',
            value: profile.fishingType.label,
          ),
          _InfoTile(
            icon: Icons.set_meal_outlined,
            title: 'Target Species',
            value: profile.targetSpecies.join(', '),
          ),
        ],
        const SizedBox(height: 16),
        _ProfileTile(
          icon: Icons.workspace_premium_outlined,
          title: 'KTT Premium',
          subtitle: isPremium
              ? 'Premium features unlocked'
              : 'Upgrade for reports, forecasts, and alerts',
          onTap: widget.onViewPremium,
        ),
        if (widget.authService.supportsPremiumPreview) ...[
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: AppColors.oceanSurface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.sand.withValues(alpha: 0.35)),
            ),
            child: SwitchListTile(
              secondary: const Icon(Icons.developer_mode, color: AppColors.sand),
              title: const Text(
                'Developer Premium Preview',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: const Text(
                'Linux-only toggle to preview premium UI without billing.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
              value: widget.authService.premiumPreviewEnabled,
              activeThumbColor: AppColors.sand,
              onChanged: (enabled) async {
                await widget.authService.setPremiumPreview(enabled);
                widget.onPremiumPreviewChanged?.call();
                setState(() {});
              },
            ),
          ),
        ],
        _ProfileTile(
          icon: Icons.bookmark_outline,
          title: 'Saved Spots',
          subtitle: 'Your favorite fishing locations',
          onTap: () => _showComingSoon('Saved Spots'),
        ),
        _ProfileTile(
          icon: Icons.history,
          title: 'Catch Log',
          subtitle: 'Personal fishing history',
          onTap: () => _showComingSoon('Catch Log'),
        ),
        _ProfileTile(
          icon: Icons.notifications_outlined,
          title: 'Notifications',
          subtitle: 'Smart condition alerts and tournament updates',
          onTap: widget.onOpenSmartAlerts,
        ),
        _ProfileTile(
          icon: Icons.settings_outlined,
          title: 'Settings',
          subtitle: 'Units, privacy, and preferences',
          onTap: widget.onOpenSettings,
        ),
      ],
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.oceanSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.oceanLight.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.aqua),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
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

class _ProfileTile extends StatelessWidget {
  const _ProfileTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.oceanSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.oceanLight.withValues(alpha: 0.4)),
      ),
      child: ListTile(
        leading: Icon(icon, color: AppColors.aqua),
        title: Text(
          title,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
        ),
        trailing: onTap == null
            ? null
            : const Icon(Icons.chevron_right, color: AppColors.textSecondary),
        onTap: onTap,
      ),
    );
  }
}
