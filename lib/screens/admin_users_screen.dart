import 'package:flutter/material.dart';

import '../models/admin_analytics.dart';
import '../services/admin_service.dart';
import '../services/auth_service.dart';
import '../theme/app_colors.dart';
import '../utils/error_messages.dart';
import '../widgets/app_state_views.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({
    super.key,
    required this.adminService,
    required this.authService,
  });

  final AdminService adminService;
  final AuthService authService;

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  int _retryGeneration = 0;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _matches(AdminUserRecord user) {
    if (_query.isEmpty) return true;
    final normalized = _query.toLowerCase();
    return user.name.toLowerCase().contains(normalized) ||
        user.email.toLowerCase().contains(normalized) ||
        user.homeWaters.toLowerCase().contains(normalized);
  }

  Future<void> _updateRole({
    required AdminUserRecord user,
    bool? isPremium,
    bool? isAdmin,
  }) async {
    try {
      await widget.adminService.updateUserRoles(
        userId: user.userId,
        isPremium: isPremium,
        isAdmin: isAdmin,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User updated.')),
      );
    } on AdminServiceException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final showPremiumToggle = widget.authService.supportsPremiumPreview;

    return Scaffold(
      appBar: AppBar(title: const Text('Users')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search by name, email, or home waters',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      ),
              ),
              onChanged: (value) => setState(() => _query = value.trim()),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<AdminUserRecord>>(
              key: ValueKey(_retryGeneration),
              stream: widget.adminService.watchUsers(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting &&
                    !snapshot.hasData) {
                  return const AppLoadingView(message: 'Loading users…');
                }

                if (snapshot.hasError) {
                  return AppErrorState(
                    message: ErrorMessages.firestore(snapshot.error),
                    onRetry: () => setState(() => _retryGeneration++),
                  );
                }

                final users = (snapshot.data ?? const [])
                    .where(_matches)
                    .toList();

                if (users.isEmpty) {
                  return const Center(
                    child: Text(
                      'No users match your search.',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
                  itemCount: users.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final user = users[index];
                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.oceanSurface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: user.isAdmin
                              ? AppColors.sand.withValues(alpha: 0.35)
                              : AppColors.oceanLight.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  user.name,
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              if (user.isAdmin)
                                _RoleChip(
                                  label: 'Admin',
                                  color: AppColors.sand,
                                ),
                              if (user.isPremium)
                                _RoleChip(
                                  label: 'Premium',
                                  color: AppColors.aquaBright,
                                ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            user.email,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            user.homeWaters,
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
                              if (showPremiumToggle)
                                OutlinedButton(
                                  onPressed: () => _updateRole(
                                    user: user,
                                    isPremium: !user.isPremium,
                                  ),
                                  child: Text(
                                    user.isPremium
                                        ? 'Remove Premium'
                                        : 'Grant Premium',
                                  ),
                                ),
                              OutlinedButton(
                                onPressed: () => _updateRole(
                                  user: user,
                                  isAdmin: !user.isAdmin,
                                ),
                                child: Text(
                                  user.isAdmin ? 'Remove Admin' : 'Grant Admin',
                                ),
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
          ),
        ],
      ),
    );
  }
}

class _RoleChip extends StatelessWidget {
  const _RoleChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(left: 6),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
