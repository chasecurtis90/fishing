import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/fishing_location.dart';
import '../models/user_preferences.dart';
import '../models/user_profile.dart';
import '../services/auth_service.dart';
import '../services/location_service.dart';
import '../theme/app_colors.dart';
import '../widgets/location_picker.dart';

const _appVersion = '1.0.0';

/// App settings and user preferences (V1).
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.authService,
    this.onProfileUpdated,
    this.onSignOut,
    this.onAccountDeleted,
    this.onViewPremium,
  });

  final AuthService authService;
  final VoidCallback? onProfileUpdated;
  final Future<void> Function()? onSignOut;
  final Future<void> Function()? onAccountDeleted;
  final VoidCallback? onViewPremium;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late UserProfile _profile;
  bool _saving = false;

  bool get _isPremium => widget.authService.hasPremiumAccess;

  @override
  void initState() {
    super.initState();
    _profile = widget.authService.currentUser!;
  }

  Future<bool> _saveProfile(UserProfile updated) async {
    setState(() => _saving = true);
    try {
      final saved = await widget.authService.saveUserProfile(updated);
      if (!mounted) return false;
      setState(() {
        _profile = saved;
        _saving = false;
      });
      widget.onProfileUpdated?.call();
      return true;
    } on AuthException catch (error) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.message)),
        );
      }
      return false;
    }
  }

  Future<void> _push(Widget screen) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => screen),
    );
    if (!mounted) return;
    final latest = widget.authService.currentUser;
    if (latest != null) {
      setState(() => _profile = latest);
    }
  }

  String _radiusLabel(double miles) {
    if (_profile.distanceUnit == DistanceUnit.kilometers) {
      final km = (miles * 1.60934).round();
      return '$km km';
    }
    return '${miles.round()} mi';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        actions: [
          if (_saving)
            const Padding(
              padding: EdgeInsets.only(right: 16),
              child: Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
        children: [
          _SettingsSectionHeader(title: 'Account'),
          _SettingsNavTile(
            icon: Icons.person_outline,
            title: 'Edit Profile',
            subtitle: _profile.name,
            onTap: () => _push(
              _EditProfileScreen(
                profile: _profile,
                authService: widget.authService,
                onSave: _saveProfile,
              ),
            ),
          ),
          _SettingsNavTile(
            icon: Icons.badge_outlined,
            title: 'Change Display Name',
            subtitle: _profile.name,
            onTap: () => _push(
              _ChangeDisplayNameScreen(
                profile: _profile,
                onSave: _saveProfile,
              ),
            ),
          ),
          _SettingsNavTile(
            icon: Icons.account_circle_outlined,
            title: 'Change Profile Picture',
            subtitle: _profilePhotoLabel(_profile.photoUrl),
            onTap: () => _push(
              _ChangeProfilePictureScreen(
                profile: _profile,
                onSave: _saveProfile,
              ),
            ),
          ),
          _SettingsInfoTile(
            icon: Icons.email_outlined,
            title: 'Email Address',
            value: _profile.email,
          ),
          _SettingsNavTile(
            icon: Icons.lock_outline,
            title: 'Change Password',
            subtitle: 'Update your sign-in password',
            onTap: () => _push(
              _ChangePasswordScreen(authService: widget.authService),
            ),
          ),
          const SizedBox(height: 20),
          _SettingsSectionHeader(title: 'Home Waters'),
          _SettingsNavTile(
            icon: Icons.place_outlined,
            title: 'Edit Home Waters',
            subtitle: _profile.homeWaters,
            onTap: () => _push(
              _EditHomeWatersScreen(
                profile: _profile,
                onSave: _saveProfile,
              ),
            ),
          ),
          _SettingsNavTile(
            icon: Icons.radar,
            title: 'Change Radius',
            subtitle: _radiusLabel(_profile.searchRadius),
            onTap: () => _push(
              _ChangeRadiusScreen(
                profile: _profile,
                onSave: _saveProfile,
              ),
            ),
          ),
          const SizedBox(height: 20),
          _SettingsSectionHeader(title: 'Preferences'),
          _SettingsNavTile(
            icon: Icons.set_meal_outlined,
            title: 'Favorite Species',
            subtitle: _profile.targetSpecies.isEmpty
                ? 'None selected'
                : _profile.targetSpecies.join(', '),
            onTap: () => _push(
              _FavoriteSpeciesScreen(
                profile: _profile,
                onSave: _saveProfile,
              ),
            ),
          ),
          _SettingsNavTile(
            icon: Icons.waves,
            title: 'Preferred Fishing Type',
            subtitle: _profile.preferredStylesLabel,
            onTap: () => _push(
              _PreferredFishingTypeScreen(
                profile: _profile,
                onSave: _saveProfile,
              ),
            ),
          ),
          _SettingsNavTile(
            icon: Icons.straighten_outlined,
            title: 'Distance Units',
            subtitle: _profile.distanceUnit.label,
            onTap: () => _showUnitPicker<DistanceUnit>(
              title: 'Distance Units',
              values: DistanceUnit.values,
              label: (unit) => unit.label,
              selected: _profile.distanceUnit,
              onSelected: (unit) =>
                  _saveProfile(_profile.copyWith(distanceUnit: unit)),
            ),
          ),
          _SettingsNavTile(
            icon: Icons.thermostat_outlined,
            title: 'Temperature Units',
            subtitle: _profile.temperatureUnit.label,
            onTap: () => _showUnitPicker<TemperatureUnit>(
              title: 'Temperature Units',
              values: TemperatureUnit.values,
              label: (unit) => unit.label,
              selected: _profile.temperatureUnit,
              onSelected: (unit) =>
                  _saveProfile(_profile.copyWith(temperatureUnit: unit)),
            ),
          ),
          const SizedBox(height: 20),
          _SettingsSectionHeader(title: 'Notifications'),
          _SettingsSwitchTile(
            icon: Icons.dynamic_feed_outlined,
            title: 'Fishing Feed',
            subtitle: 'Activity from anglers you follow',
            value: _profile.notifications.fishingFeed,
            onChanged: (value) => _saveProfile(
              _profile.copyWith(
                notifications: _profile.notifications.copyWith(
                  fishingFeed: value,
                ),
              ),
            ),
          ),
          _SettingsSwitchTile(
            icon: Icons.emoji_events_outlined,
            title: 'Tournament Alerts',
            subtitle: 'Registration deadlines and results',
            value: _profile.notifications.tournamentAlerts,
            onChanged: (value) => _saveProfile(
              _profile.copyWith(
                notifications: _profile.notifications.copyWith(
                  tournamentAlerts: value,
                ),
              ),
            ),
          ),
          _SettingsSwitchTile(
            icon: Icons.article_outlined,
            title: 'Official Fishing Reports',
            subtitle: 'KTT admin reports for your area',
            value: _profile.notifications.officialReports,
            onChanged: (value) => _saveProfile(
              _profile.copyWith(
                notifications: _profile.notifications.copyWith(
                  officialReports: value,
                ),
              ),
            ),
          ),
          _SettingsSwitchTile(
            icon: Icons.cloud_outlined,
            title: 'Weather Updates',
            subtitle: 'Forecasts and marine conditions',
            value: _profile.notifications.weatherUpdates,
            onChanged: (value) => _saveProfile(
              _profile.copyWith(
                notifications: _profile.notifications.copyWith(
                  weatherUpdates: value,
                ),
              ),
            ),
          ),
          _SettingsSwitchTile(
            icon: Icons.workspace_premium_outlined,
            title: 'Premium Alerts',
            subtitle: _isPremium
                ? 'Smart condition alerts and premium insights'
                : 'Upgrade to KTT Premium to enable',
            value: _profile.notifications.premiumAlerts,
            locked: !_isPremium,
            onChanged: _isPremium
                ? (value) => _saveProfile(
                      _profile.copyWith(
                        notifications: _profile.notifications.copyWith(
                          premiumAlerts: value,
                        ),
                      ),
                    )
                : null,
            onLockedTap: widget.onViewPremium,
          ),
          const SizedBox(height: 20),
          _SettingsSectionHeader(title: 'App'),
          _SettingsSwitchTile(
            icon: Icons.dark_mode_outlined,
            title: 'Dark Mode',
            subtitle: 'Follow system setting',
            value: _profile.darkModeFollowSystem,
            onChanged: null,
          ),
          _SettingsNavTile(
            icon: Icons.info_outline,
            title: 'About KTT',
            subtitle: 'King Tide Tracker for the Treasure Coast',
            onTap: () => _push(const _AboutKttScreen()),
          ),
          _SettingsNavTile(
            icon: Icons.privacy_tip_outlined,
            title: 'Privacy Policy',
            onTap: () => _push(const _LegalInfoScreen(
              title: 'Privacy Policy',
              body:
                  'KTT Fishing App respects your privacy. Location and account '
                  'data are used to personalize tides, reports, and alerts for '
                  'your home waters. We do not sell personal information.\n\n'
                  'Full policy text will be published at kttfishing.com/privacy.',
            )),
          ),
          _SettingsNavTile(
            icon: Icons.description_outlined,
            title: 'Terms of Service',
            onTap: () => _push(const _LegalInfoScreen(
              title: 'Terms of Service',
              body:
                  'By using KTT Fishing App you agree to use the service '
                  'responsibly and comply with local fishing regulations.\n\n'
                  'Full terms will be published at kttfishing.com/terms.',
            )),
          ),
          _SettingsNavTile(
            icon: Icons.support_agent_outlined,
            title: 'Contact Support',
            subtitle: 'support@kttfishing.com',
            onTap: _contactSupport,
          ),
          _SettingsInfoTile(
            icon: Icons.smartphone_outlined,
            title: 'App Version',
            value: _appVersion,
          ),
          const SizedBox(height: 20),
          _SettingsSectionHeader(title: 'Account Actions'),
          _SettingsNavTile(
            icon: Icons.logout,
            title: 'Sign Out',
            subtitle: 'Sign out of this device',
            titleColor: AppColors.aquaBright,
            onTap: _confirmSignOut,
          ),
          _SettingsNavTile(
            icon: Icons.delete_forever_outlined,
            title: 'Delete Account',
            subtitle: 'Permanently remove your account and data',
            titleColor: AppColors.error,
            onTap: _confirmDeleteAccount,
          ),
        ],
      ),
    );
  }

  Future<void> _showUnitPicker<T>({
    required String title,
    required List<T> values,
    required String Function(T) label,
    required T selected,
    required Future<bool> Function(T) onSelected,
  }) async {
    final picked = await showModalBottomSheet<T>(
      context: context,
      backgroundColor: AppColors.oceanSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              for (final value in values)
                ListTile(
                  title: Text(
                    label(value),
                    style: const TextStyle(color: AppColors.textPrimary),
                  ),
                  trailing: value == selected
                      ? const Icon(Icons.check, color: AppColors.aqua)
                      : null,
                  onTap: () => Navigator.pop(context, value),
                ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );

    if (picked != null && picked != selected) {
      await onSelected(picked);
    }
  }

  Future<void> _contactSupport() async {
    final uri = Uri(
      scheme: 'mailto',
      path: 'support@kttfishing.com',
      query: 'subject=KTT Fishing App Support',
    );
    final launched = await launchUrl(uri);
    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Email support@kttfishing.com')),
      );
    }
  }

  Future<void> _confirmSignOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Sign out of KTT Fishing App on this device?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    if (widget.onSignOut != null) {
      await widget.onSignOut!();
    }
  }

  Future<void> _confirmDeleteAccount() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Account'),
        content: const Text(
          'This permanently deletes your account, profile, and saved preferences. '
          'This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete Account'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      await widget.authService.deleteAccount();
      if (!mounted) return;
      if (widget.onAccountDeleted != null) {
        await widget.onAccountDeleted!();
      }
    } on AuthException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    }
  }
}

String _profilePhotoLabel(String? photoUrl) {
  if (photoUrl == null || photoUrl.isEmpty) return 'Default avatar';
  final key = photoUrl.split('/').last;
  return switch (key) {
    'ocean' => 'Ocean',
    'gold' => 'Gold',
    'aqua' => 'Aqua',
    _ => 'Custom',
  };
}

Color _profilePhotoColor(String? photoUrl) {
  final key = photoUrl?.split('/').last ?? '';
  return switch (key) {
    'gold' => AppColors.sand,
    'aqua' => AppColors.aquaBright,
    _ => AppColors.aqua,
  };
}

Widget _profileAvatar(UserProfile profile, {double radius = 24}) {
  return CircleAvatar(
    radius: radius,
    backgroundColor: _profilePhotoColor(profile.photoUrl).withValues(alpha: 0.25),
    child: profile.photoUrl == null
        ? Text(
            _initials(profile.name),
            style: TextStyle(
              color: _profilePhotoColor(profile.photoUrl),
              fontWeight: FontWeight.bold,
              fontSize: radius * 0.75,
            ),
          )
        : Icon(
            Icons.person,
            color: _profilePhotoColor(profile.photoUrl),
            size: radius,
          ),
  );
}

String _initials(String name) {
  final parts = name.trim().split(RegExp(r'\s+'));
  if (parts.isEmpty) return '?';
  if (parts.length == 1) return parts.first[0].toUpperCase();
  return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
}

class _SettingsSectionHeader extends StatelessWidget {
  const _SettingsSectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          color: AppColors.textSecondary,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

class _SettingsNavTile extends StatelessWidget {
  const _SettingsNavTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
    this.titleColor,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final Color? titleColor;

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
          style: TextStyle(
            color: titleColor ?? AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: subtitle == null
            ? null
            : Text(
                subtitle!,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
        trailing: onTap == null
            ? null
            : const Icon(Icons.chevron_right, color: AppColors.textSecondary),
        onTap: onTap,
      ),
    );
  }
}

class _SettingsInfoTile extends StatelessWidget {
  const _SettingsInfoTile({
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

class _SettingsSwitchTile extends StatelessWidget {
  const _SettingsSwitchTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    this.onChanged,
    this.locked = false,
    this.onLockedTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final bool locked;
  final VoidCallback? onLockedTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.oceanSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.oceanLight.withValues(alpha: 0.4)),
      ),
      child: SwitchListTile(
        secondary: Icon(icon, color: locked ? AppColors.textSecondary : AppColors.aqua),
        title: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: locked ? AppColors.textSecondary : AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (locked)
              const Padding(
                padding: EdgeInsets.only(left: 8),
                child: Icon(Icons.lock, size: 16, color: AppColors.sand),
              ),
          ],
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
        ),
        value: locked ? false : value,
        activeThumbColor: AppColors.aqua,
        onChanged: locked ? (_) => onLockedTap?.call() : onChanged,
      ),
    );
  }
}

class _EditProfileScreen extends StatelessWidget {
  const _EditProfileScreen({
    required this.profile,
    required this.authService,
    required this.onSave,
  });

  final UserProfile profile;
  final AuthService authService;
  final Future<bool> Function(UserProfile) onSave;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Center(child: _profileAvatar(profile, radius: 48)),
          const SizedBox(height: 16),
          Center(
            child: Text(
              profile.name,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 22,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Center(
            child: Text(
              profile.email,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ),
          const SizedBox(height: 24),
          _SettingsNavTile(
            icon: Icons.badge_outlined,
            title: 'Display Name',
            subtitle: profile.name,
            onTap: () async {
              await Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) => _ChangeDisplayNameScreen(
                    profile: profile,
                    onSave: onSave,
                  ),
                ),
              );
            },
          ),
          _SettingsNavTile(
            icon: Icons.account_circle_outlined,
            title: 'Profile Picture',
            subtitle: _profilePhotoLabel(profile.photoUrl),
            onTap: () async {
              await Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) => _ChangeProfilePictureScreen(
                    profile: profile,
                    onSave: onSave,
                  ),
                ),
              );
            },
          ),
          _SettingsInfoTile(
            icon: Icons.email_outlined,
            title: 'Email Address',
            value: profile.email,
          ),
        ],
      ),
    );
  }
}

class _ChangeDisplayNameScreen extends StatefulWidget {
  const _ChangeDisplayNameScreen({
    required this.profile,
    required this.onSave,
  });

  final UserProfile profile;
  final Future<bool> Function(UserProfile) onSave;

  @override
  State<_ChangeDisplayNameScreen> createState() =>
      _ChangeDisplayNameScreenState();
}

class _ChangeDisplayNameScreenState extends State<_ChangeDisplayNameScreen> {
  late final TextEditingController _controller;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.profile.name);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _controller.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a display name.')),
      );
      return;
    }

    setState(() => _saving = true);
    final ok = await widget.onSave(widget.profile.copyWith(name: name));
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Change Display Name'),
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
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: TextField(
          controller: _controller,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Display Name',
            hintText: 'Your name on KTT',
          ),
          onSubmitted: (_) => _save(),
        ),
      ),
    );
  }
}

class _ChangeProfilePictureScreen extends StatefulWidget {
  const _ChangeProfilePictureScreen({
    required this.profile,
    required this.onSave,
  });

  final UserProfile profile;
  final Future<bool> Function(UserProfile) onSave;

  @override
  State<_ChangeProfilePictureScreen> createState() =>
      _ChangeProfilePictureScreenState();
}

class _ChangeProfilePictureScreenState
    extends State<_ChangeProfilePictureScreen> {
  late String? _selectedKey;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _selectedKey = widget.profile.photoUrl?.split('/').last;
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final photoUrl = _selectedKey == null
        ? null
        : ProfilePhotoPlaceholder.uriFor(_selectedKey!);
    final ok = await widget.onSave(
      widget.profile.copyWith(photoUrl: photoUrl),
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Change Profile Picture'),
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
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text(
            'Choose an avatar color for V1. Photo uploads coming in a future update.',
            style: TextStyle(color: AppColors.textSecondary, height: 1.4),
          ),
          const SizedBox(height: 20),
          _PhotoOption(
            label: 'Default (initials)',
            selected: _selectedKey == null,
            avatar: CircleAvatar(
              radius: 28,
              backgroundColor: AppColors.aqua.withValues(alpha: 0.2),
              child: Text(
                _initials(widget.profile.name),
                style: const TextStyle(
                  color: AppColors.aquaBright,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
            ),
            onTap: () => setState(() => _selectedKey = null),
          ),
          for (final key in ProfilePhotoPlaceholder.options)
            _PhotoOption(
              label: _profilePhotoLabel(ProfilePhotoPlaceholder.uriFor(key)),
              selected: _selectedKey == key,
              avatar: CircleAvatar(
                radius: 28,
                backgroundColor: _profilePhotoColor(
                  ProfilePhotoPlaceholder.uriFor(key),
                ).withValues(alpha: 0.25),
                child: Icon(
                  Icons.person,
                  color: _profilePhotoColor(ProfilePhotoPlaceholder.uriFor(key)),
                  size: 32,
                ),
              ),
              onTap: () => setState(() => _selectedKey = key),
            ),
        ],
      ),
    );
  }
}

class _PhotoOption extends StatelessWidget {
  const _PhotoOption({
    required this.label,
    required this.selected,
    required this.avatar,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Widget avatar;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: selected
            ? AppColors.aqua.withValues(alpha: 0.12)
            : AppColors.oceanSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: selected ? AppColors.aqua : AppColors.oceanLight.withValues(alpha: 0.4),
          width: selected ? 1.5 : 1,
        ),
      ),
      child: ListTile(
        leading: avatar,
        title: Text(
          label,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        trailing: selected
            ? const Icon(Icons.check_circle, color: AppColors.aqua)
            : null,
        onTap: onTap,
      ),
    );
  }
}

class _ChangePasswordScreen extends StatefulWidget {
  const _ChangePasswordScreen({required this.authService});

  final AuthService authService;

  @override
  State<_ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<_ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _saving = false;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    try {
      await widget.authService.changePassword(
        currentPassword: _currentController.text,
        newPassword: _newController.text,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password updated successfully.')),
      );
      Navigator.pop(context);
    } on AuthException catch (error) {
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
      appBar: AppBar(title: const Text('Change Password')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _currentController,
                obscureText: _obscureCurrent,
                decoration: InputDecoration(
                  labelText: 'Current Password',
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureCurrent
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                    onPressed: () =>
                        setState(() => _obscureCurrent = !_obscureCurrent),
                  ),
                ),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Enter current password' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _newController,
                obscureText: _obscureNew,
                decoration: InputDecoration(
                  labelText: 'New Password',
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureNew
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                    onPressed: () => setState(() => _obscureNew = !_obscureNew),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Enter a new password';
                  }
                  if (value.length < 6) {
                    return 'Password must be at least 6 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _confirmController,
                obscureText: _obscureNew,
                decoration: const InputDecoration(
                  labelText: 'Confirm New Password',
                ),
                validator: (value) {
                  if (value != _newController.text) {
                    return 'Passwords do not match';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Update Password'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EditHomeWatersScreen extends StatefulWidget {
  const _EditHomeWatersScreen({
    required this.profile,
    required this.onSave,
  });

  final UserProfile profile;
  final Future<bool> Function(UserProfile) onSave;

  @override
  State<_EditHomeWatersScreen> createState() => _EditHomeWatersScreenState();
}

class _EditHomeWatersScreenState extends State<_EditHomeWatersScreen> {
  final _locationService = LocationService();
  late FishingLocation _selected;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _selected = FishingLocation(
      city: widget.profile.city,
      county: widget.profile.county,
      state: widget.profile.state,
      latitude: widget.profile.latitude,
      longitude: widget.profile.longitude,
    );
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final ok = await widget.onSave(
      widget.profile.copyWith(
        homeWaters: UserProfile.homeWatersFor(
          city: _selected.city,
          state: _selected.state,
        ),
        county: _selected.county,
        city: _selected.city,
        state: _selected.state,
        latitude: _selected.latitude,
        longitude: _selected.longitude,
      ),
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Home Waters'),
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
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text(
            'Search cities and counties across the Treasure Coast.',
            style: TextStyle(color: AppColors.textSecondary, height: 1.4),
          ),
          const SizedBox(height: 16),
          LocationPicker(
            locationService: _locationService,
            selectedLocation: _selected,
            onLocationSelected: (location) => setState(() => _selected = location),
          ),
        ],
      ),
    );
  }
}

class _ChangeRadiusScreen extends StatefulWidget {
  const _ChangeRadiusScreen({
    required this.profile,
    required this.onSave,
  });

  final UserProfile profile;
  final Future<bool> Function(UserProfile) onSave;

  @override
  State<_ChangeRadiusScreen> createState() => _ChangeRadiusScreenState();
}

class _ChangeRadiusScreenState extends State<_ChangeRadiusScreen> {
  late double _radius;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _radius = widget.profile.searchRadius;
  }

  String get _unitLabel =>
      widget.profile.distanceUnit == DistanceUnit.kilometers ? 'km' : 'mi';

  double get _displayRadius {
    if (widget.profile.distanceUnit == DistanceUnit.kilometers) {
      return _radius * 1.60934;
    }
    return _radius;
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final ok = await widget.onSave(
      widget.profile.copyWith(searchRadius: _radius),
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Change Radius'),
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
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'How far from home waters should reports and alerts search?',
              style: TextStyle(color: AppColors.textSecondary, height: 1.4),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: Slider(
                    value: _radius,
                    min: 5,
                    max: 50,
                    divisions: 9,
                    label: '${_displayRadius.round()} $_unitLabel',
                    onChanged: (value) => setState(() => _radius = value),
                  ),
                ),
                Text(
                  '${_displayRadius.round()} $_unitLabel',
                  style: const TextStyle(
                    color: AppColors.aquaBright,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FavoriteSpeciesScreen extends StatefulWidget {
  const _FavoriteSpeciesScreen({
    required this.profile,
    required this.onSave,
  });

  final UserProfile profile;
  final Future<bool> Function(UserProfile) onSave;

  @override
  State<_FavoriteSpeciesScreen> createState() => _FavoriteSpeciesScreenState();
}

class _FavoriteSpeciesScreenState extends State<_FavoriteSpeciesScreen> {
  late Set<String> _selected;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _selected = widget.profile.targetSpecies.toSet();
  }

  void _toggle(String species) {
    setState(() {
      if (_selected.contains(species)) {
        _selected.remove(species);
      } else {
        _selected.add(species);
      }
    });
  }

  Future<void> _save() async {
    if (_selected.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select at least one species.')),
      );
      return;
    }

    setState(() => _saving = true);
    final ok = await widget.onSave(
      widget.profile.copyWith(targetSpecies: _selected.toList()..sort()),
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorite Species'),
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
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final species in SettingsSpeciesOptions.all)
                FilterChip(
                  label: Text(species),
                  selected: _selected.contains(species),
                  onSelected: (_) => _toggle(species),
                  selectedColor: AppColors.aqua.withValues(alpha: 0.25),
                  checkmarkColor: AppColors.aquaBright,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PreferredFishingTypeScreen extends StatefulWidget {
  const _PreferredFishingTypeScreen({
    required this.profile,
    required this.onSave,
  });

  final UserProfile profile;
  final Future<bool> Function(UserProfile) onSave;

  @override
  State<_PreferredFishingTypeScreen> createState() =>
      _PreferredFishingTypeScreenState();
}

class _PreferredFishingTypeScreenState
    extends State<_PreferredFishingTypeScreen> {
  late Set<String> _selected;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _selected = widget.profile.preferredFishingStyles.toSet();
  }

  void _toggle(PreferredFishingStyle style) {
    setState(() {
      if (_selected.contains(style.name)) {
        if (_selected.length > 1) {
          _selected.remove(style.name);
        }
      } else {
        _selected.add(style.name);
      }
    });
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final styles = _selected.toList()..sort();
    final ok = await widget.onSave(
      widget.profile.copyWith(preferredFishingStyles: styles),
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Preferred Fishing Type'),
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
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text(
            'Select all styles that match how you fish.',
            style: TextStyle(color: AppColors.textSecondary, height: 1.4),
          ),
          const SizedBox(height: 16),
          for (final style in PreferredFishingStyle.values)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: _selected.contains(style.name)
                    ? AppColors.aqua.withValues(alpha: 0.12)
                    : AppColors.oceanSurface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: _selected.contains(style.name)
                      ? AppColors.aqua
                      : AppColors.oceanLight.withValues(alpha: 0.4),
                ),
              ),
              child: CheckboxListTile(
                value: _selected.contains(style.name),
                onChanged: (_) => _toggle(style),
                title: Text(
                  style.label,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                activeColor: AppColors.aqua,
                controlAffinity: ListTileControlAffinity.leading,
              ),
            ),
        ],
      ),
    );
  }
}

class _AboutKttScreen extends StatelessWidget {
  const _AboutKttScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About KTT')),
      body: const Padding(
        padding: EdgeInsets.all(18),
        child: Text(
          'King Tide Tracker (KTT) Fishing App helps Treasure Coast anglers '
          'plan trips with local tides, weather, official reports, tournaments, '
          'and a community fishing feed.\n\n'
          'Version 1 focuses on St. Lucie and Martin counties with premium '
          'forecasts, smart condition alerts, and saved home waters.',
          style: TextStyle(color: AppColors.textSecondary, height: 1.5),
        ),
      ),
    );
  }
}

class _LegalInfoScreen extends StatelessWidget {
  const _LegalInfoScreen({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: Text(
          body,
          style: const TextStyle(color: AppColors.textSecondary, height: 1.5),
        ),
      ),
    );
  }
}
