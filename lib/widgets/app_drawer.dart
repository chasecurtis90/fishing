import 'package:flutter/material.dart';

import '../models/nav_item.dart';
import '../services/auth_service.dart';
import '../theme/app_colors.dart';
import '../widgets/ktt_logo.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({
    super.key,
    required this.authService,
    required this.currentIndex,
    required this.onNavigate,
    required this.onOpenFishingReports,
    this.onOpenPremium,
    this.onOpenSettings,
    this.onOpenAdminDashboard,
    required this.onSignOut,
  });

  final AuthService authService;
  final int currentIndex;
  final ValueChanged<int> onNavigate;
  final VoidCallback onOpenFishingReports;
  final VoidCallback? onOpenPremium;
  final VoidCallback? onOpenSettings;
  final VoidCallback? onOpenAdminDashboard;
  final VoidCallback onSignOut;

  static const _items = [
    NavItem(label: 'Home', icon: Icons.home_outlined, routeIndex: 0),
    NavItem(label: 'Feed', icon: Icons.dynamic_feed_outlined, routeIndex: 1),
    NavItem(label: 'Map', icon: Icons.map_outlined, routeIndex: 2),
    NavItem(label: 'Tournaments', icon: Icons.emoji_events_outlined, routeIndex: 3),
    NavItem(label: 'Profile', icon: Icons.person_outline, routeIndex: 4),
  ];

  @override
  Widget build(BuildContext context) {
    final user = authService.currentUser;

    return Drawer(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.oceanMid, AppColors.deepOcean],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const KttLogo(size: 72),
                  const SizedBox(height: 12),
                  const Text(
                    'KTT Fishing App',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user?.name ?? 'Angler',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.foam, fontSize: 15),
                  ),
                  if (user != null) ...[
                    Text(
                      user.email,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user.homeWaters,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.aquaBright,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  for (final item in _items)
                    ListTile(
                      leading: Icon(
                        item.icon,
                        color: currentIndex == item.routeIndex
                            ? AppColors.aqua
                            : AppColors.textSecondary,
                      ),
                      title: Text(
                        item.label,
                        style: TextStyle(
                          color: currentIndex == item.routeIndex
                              ? AppColors.textPrimary
                              : AppColors.textSecondary,
                          fontWeight: currentIndex == item.routeIndex
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                      selected: currentIndex == item.routeIndex,
                      selectedTileColor: AppColors.aqua.withValues(alpha: 0.12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      onTap: () => onNavigate(item.routeIndex),
                    ),
                  ListTile(
                    leading: const Icon(
                      Icons.article_outlined,
                      color: AppColors.textSecondary,
                    ),
                    title: const Text(
                      'Fishing Reports',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                    onTap: onOpenFishingReports,
                  ),
                  ListTile(
                    leading: Icon(
                      Icons.workspace_premium_outlined,
                      color: authService.hasPremiumAccess
                          ? AppColors.sand
                          : AppColors.textSecondary,
                    ),
                    title: Text(
                      authService.hasPremiumAccess
                          ? 'KTT Premium'
                          : 'Upgrade to Premium',
                      style: TextStyle(
                        color: authService.hasPremiumAccess
                            ? AppColors.sand
                            : AppColors.textSecondary,
                      ),
                    ),
                    onTap: onOpenPremium,
                  ),
                  if (user?.isAdmin == true && onOpenAdminDashboard != null)
                    ListTile(
                      leading: const Icon(
                        Icons.admin_panel_settings_outlined,
                        color: AppColors.sand,
                      ),
                      title: const Text(
                        'Admin Dashboard',
                        style: TextStyle(color: AppColors.sand),
                      ),
                      onTap: onOpenAdminDashboard,
                    ),
                  const Divider(indent: 16, endIndent: 16),
                  ListTile(
                    leading: const Icon(Icons.settings_outlined, color: AppColors.textSecondary),
                    title: const Text(
                      'Settings',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                    onTap: () {
                      Navigator.pop(context);
                      onOpenSettings?.call();
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.logout, color: AppColors.error),
                    title: const Text(
                      'Sign Out',
                      style: TextStyle(color: AppColors.error),
                    ),
                    onTap: onSignOut,
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Treasure Coast Fishing Hub',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
