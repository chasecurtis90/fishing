import 'package:flutter/material.dart';

import '../models/admin_analytics.dart';
import '../services/admin_service.dart';
import '../services/auth_service.dart';
import '../services/official_reports_service.dart';
import '../services/tournament_service.dart';
import '../theme/app_colors.dart';
import 'admin_feed_moderation_screen.dart';
import 'admin_reports_list_screen.dart';
import 'admin_tournament_manager_screen.dart';
import 'admin_users_screen.dart';

/// KTT Admin Dashboard — accessible only when [AuthService.currentUser.isAdmin].
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({
    super.key,
    required this.authService,
    required this.adminService,
    required this.officialReportsService,
    required this.tournamentService,
    this.onProfileChanged,
  });

  final AuthService authService;
  final AdminService adminService;
  final OfficialReportsService officialReportsService;
  final TournamentService tournamentService;
  final VoidCallback? onProfileChanged;

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  AdminAnalytics? _analytics;
  bool _loadingAnalytics = true;
  String? _analyticsError;

  @override
  void initState() {
    super.initState();
    _guardAccess();
    _loadAnalytics();
  }

  void _guardAccess() {
    if (widget.authService.currentUser?.isAdmin != true) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Admin access required.')),
        );
      });
    }
  }

  Future<void> _loadAnalytics() async {
    setState(() {
      _loadingAnalytics = true;
      _analyticsError = null;
    });
    try {
      final analytics = await widget.adminService.fetchAnalytics();
      if (!mounted) return;
      setState(() {
        _analytics = analytics;
        _loadingAnalytics = false;
      });
    } on AdminServiceException catch (error) {
      if (!mounted) return;
      setState(() {
        _analyticsError = error.message;
        _loadingAnalytics = false;
      });
    }
  }

  Future<void> _runDevAction(
    String label,
    Future<void> Function() action,
  ) async {
    try {
      await action();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$label completed.')),
      );
      widget.onProfileChanged?.call();
      await _loadAnalytics();
    } on AdminServiceException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.authService.currentUser?.isAdmin != true) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
            tooltip: 'Refresh analytics',
            onPressed: _loadAnalytics,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
        children: [
          _AdminHeroBanner(name: widget.authService.currentUser!.name),
          const SizedBox(height: 20),
          _AdminSectionHeader(title: 'Analytics Dashboard'),
          _AnalyticsPanel(
            analytics: _analytics,
            loading: _loadingAnalytics,
            error: _analyticsError,
          ),
          const SizedBox(height: 20),
          _AdminSectionHeader(title: 'Official Fishing Reports'),
          _AdminNavCard(
            icon: Icons.article_outlined,
            title: 'Manage Reports',
            subtitle: 'Create, edit, save drafts, and publish official reports',
            accent: AppColors.sand,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => AdminReportsListScreen(
                  officialReportsService: widget.officialReportsService,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          _AdminSectionHeader(title: 'Fishing Feed Moderation'),
          _AdminNavCard(
            icon: Icons.flag_outlined,
            title: 'Moderation Queue',
            subtitle: 'Review reported posts, hide, delete, or restore content',
            accent: AppColors.aqua,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => AdminFeedModerationScreen(
                  adminService: widget.adminService,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          _AdminSectionHeader(title: 'Tournament Manager'),
          _AdminNavCard(
            icon: Icons.emoji_events_outlined,
            title: 'Manage Tournaments',
            subtitle: 'Add, edit, delete, and mark tournaments complete',
            accent: AppColors.sand,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => AdminTournamentManagerScreen(
                  tournamentService: widget.tournamentService,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          _AdminSectionHeader(title: 'Users'),
          _AdminNavCard(
            icon: Icons.group_outlined,
            title: 'User Management',
            subtitle: 'Search users and manage premium or admin roles',
            accent: AppColors.aquaBright,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => AdminUsersScreen(
                  adminService: widget.adminService,
                  authService: widget.authService,
                ),
              ),
            ),
          ),
          if (widget.adminService.supportsDevTools) ...[
            const SizedBox(height: 20),
            _AdminSectionHeader(title: 'Development Tools'),
            _DevToolButton(
              icon: Icons.cloud_upload_outlined,
              label: 'Seed Sample Data',
              onPressed: () => _runDevAction(
                'Seed sample data',
                widget.adminService.seedSampleData,
              ),
            ),
            _DevToolButton(
              icon: Icons.delete_sweep_outlined,
              label: 'Clear Sample Data',
              onPressed: () => _runDevAction(
                'Clear sample data',
                widget.adminService.clearSampleData,
              ),
            ),
            _DevToolButton(
              icon: Icons.workspace_premium_outlined,
              label: 'Toggle Premium (Current User)',
              onPressed: () => _runDevAction(
                'Premium toggle',
                () async {
                  await widget.adminService.togglePremiumForCurrentUser();
                },
              ),
            ),
            _DevToolButton(
              icon: Icons.admin_panel_settings_outlined,
              label: 'Toggle Admin (Current User)',
              onPressed: () => _runDevAction(
                'Admin toggle',
                () async {
                  await widget.adminService.toggleAdminForCurrentUser();
                },
              ),
            ),
            _DevToolButton(
              icon: Icons.place_outlined,
              label: 'Reset Home Waters (Current User)',
              onPressed: () => _runDevAction(
                'Home waters reset',
                () async {
                  await widget.adminService.resetHomeWatersForCurrentUser();
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _AdminHeroBanner extends StatelessWidget {
  const _AdminHeroBanner({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.oceanMid, AppColors.deepOcean],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.sand.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.sand.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.shield_outlined, color: AppColors.sand),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'KTT Admin',
                  style: TextStyle(
                    color: AppColors.sand,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    letterSpacing: 0.5,
                  ),
                ),
                Text(
                  name,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Text(
                  'Manage reports, moderation, tournaments, and users',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminSectionHeader extends StatelessWidget {
  const _AdminSectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: const TextStyle(
          color: AppColors.sand,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

class _AnalyticsPanel extends StatelessWidget {
  const _AnalyticsPanel({
    required this.analytics,
    required this.loading,
    this.error,
  });

  final AdminAnalytics? analytics;
  final bool loading;
  final String? error;

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (error != null) {
      return Text(error!, style: const TextStyle(color: AppColors.error));
    }

    final data = analytics!;
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        _MetricCard(label: 'Total Users', value: '${data.totalUsers}'),
        _MetricCard(label: 'Premium Users', value: '${data.premiumUsers}'),
        _MetricCard(label: 'Feed Posts', value: '${data.feedPosts}'),
        _MetricCard(
          label: 'Reports Published',
          value: '${data.publishedReports}',
        ),
        _MetricCard(
          label: 'Active Tournaments',
          value: '${data.activeTournaments}',
        ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 150,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.oceanSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.sand.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: const TextStyle(
              color: AppColors.sand,
              fontSize: 24,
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

class _AdminNavCard extends StatelessWidget {
  const _AdminNavCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accent,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.oceanSurface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: accent.withValues(alpha: 0.35)),
          ),
          child: Row(
            children: [
              Icon(icon, color: accent),
              const SizedBox(width: 14),
              Expanded(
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
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: accent.withValues(alpha: 0.8)),
            ],
          ),
        ),
      ),
    );
  }
}

class _DevToolButton extends StatelessWidget {
  const _DevToolButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.oceanSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.sand.withValues(alpha: 0.25)),
      ),
      child: ListTile(
        leading: Icon(icon, color: AppColors.sand),
        title: Text(
          label,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        trailing: const Icon(Icons.play_arrow, color: AppColors.sand),
        onTap: onPressed,
      ),
    );
  }
}
