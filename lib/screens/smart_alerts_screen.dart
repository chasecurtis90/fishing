import 'package:flutter/material.dart';

import '../models/condition_match_result.dart';
import '../models/fishing_condition_alert.dart';
import '../models/user_profile.dart';
import '../services/condition_alerts_service.dart';
import '../services/condition_matching_service.dart';
import '../services/local_notification_service.dart';
import '../services/notification_service.dart';
import '../theme/app_colors.dart';
import '../utils/error_messages.dart';
import '../widgets/app_state_views.dart';
import 'alert_editor_screen.dart';

class SmartAlertsScreen extends StatefulWidget {
  const SmartAlertsScreen({
    super.key,
    required this.profile,
    required this.userId,
    required this.alertsService,
    required this.matchingService,
    required this.notificationService,
    required this.isPremium,
    this.onViewPremium,
  });

  final UserProfile profile;
  final String userId;
  final ConditionAlertsService alertsService;
  final ConditionMatchingService matchingService;
  final NotificationService notificationService;
  final bool isPremium;
  final VoidCallback? onViewPremium;

  @override
  State<SmartAlertsScreen> createState() => _SmartAlertsScreenState();
}

class _SmartAlertsScreenState extends State<SmartAlertsScreen> {
  final Map<String, ConditionMatchResult> _matchResults = {};
  final Set<String> _evaluating = {};
  bool _checkedMatches = false;
  int _retryGeneration = 0;

  @override
  void initState() {
    super.initState();
    if (widget.notificationService is LocalNotificationService) {
      (widget.notificationService as LocalNotificationService).setHandler(
        _showInAppNotification,
      );
    }
  }

  void _showInAppNotification({required String title, required String body}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.oceanMid,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: AppColors.sand,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(body, style: const TextStyle(color: AppColors.foam)),
          ],
        ),
        duration: const Duration(seconds: 5),
      ),
    );
  }

  Future<void> _evaluateAlerts(List<FishingConditionAlert> alerts) async {
    if (!widget.isPremium || _checkedMatches) return;
    _checkedMatches = true;

    for (final alert in alerts.where((item) => item.isEnabled)) {
      if (!mounted) return;
      setState(() => _evaluating.add(alert.id));
      try {
        final result = await widget.matchingService.evaluate(alert);
        if (!mounted) return;
        setState(() {
          _matchResults[alert.id] = result;
          _evaluating.remove(alert.id);
        });

        if (result.matches &&
            widget.notificationService.supportsInAppTestNotifications) {
          await widget.alertsService.markAlertTriggered(
            alertId: alert.id,
            userId: alert.userId,
            triggeredAt: DateTime.now(),
          );
          await widget.notificationService.showConditionAlertMatch(
            title: 'Smart Alert Matched',
            body: '${alert.alertName} — ${result.summary}',
          );
        }
      } catch (_) {
        if (mounted) setState(() => _evaluating.remove(alert.id));
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Unable to evaluate "${alert.alertName}" right now.'),
            ),
          );
        }
      }
    }
  }

  Future<void> _openEditor({FishingConditionAlert? alert, bool readOnly = false}) async {
    if (!widget.isPremium && !readOnly) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Upgrade to KTT Premium to save smart alerts.'),
        ),
      );
      widget.onViewPremium?.call();
      return;
    }

    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => AlertEditorScreen(
          profile: widget.profile,
          alertsService: widget.alertsService,
          userId: widget.userId,
          existingAlert: alert,
          readOnly: readOnly || !widget.isPremium,
        ),
      ),
    );

    if (saved == true && mounted) {
      setState(() {
        _checkedMatches = false;
        _matchResults.clear();
      });
    }
  }

  Future<void> _toggleEnabled(FishingConditionAlert alert, bool enabled) async {
    if (!widget.isPremium) return;
    try {
      await widget.alertsService.setAlertEnabled(
        alertId: alert.id,
        userId: alert.userId,
        isEnabled: enabled,
      );
    } on ConditionAlertsException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    }
  }

  Future<void> _deleteAlert(FishingConditionAlert alert) async {
    if (!widget.isPremium) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete alert?'),
        content: Text('Remove "${alert.alertName}" permanently?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await widget.alertsService.deleteAlert(
        alertId: alert.id,
        userId: alert.userId,
      );
    } on ConditionAlertsException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    }
  }

  Future<void> _showMatchDetails(FishingConditionAlert alert) async {
    late final ConditionMatchResult result;
    if (_matchResults.containsKey(alert.id)) {
      result = _matchResults[alert.id]!;
    } else {
      setState(() => _evaluating.add(alert.id));
      try {
        result = await widget.matchingService.evaluate(alert);
        if (mounted) _matchResults[alert.id] = result;
      } finally {
        if (mounted) setState(() => _evaluating.remove(alert.id));
      }
    }
    if (!mounted) return;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.oceanSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _MatchDetailsSheet(
        alert: alert,
        result: result,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart Condition Alerts'),
      ),
      body: widget.isPremium ? _buildPremiumBody() : _buildPreviewBody(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(readOnly: !widget.isPremium),
        icon: Icon(widget.isPremium ? Icons.add : Icons.lock_outline),
        label: Text(widget.isPremium ? 'New Alert' : 'Preview Builder'),
      ),
    );
  }

  Widget _buildPremiumBody() {
    return StreamBuilder<List<FishingConditionAlert>>(
      key: ValueKey(_retryGeneration),
      stream: widget.alertsService.watchAlerts(widget.userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const AppLoadingView(message: 'Loading smart alerts…');
        }

        if (snapshot.hasError) {
          return AppErrorState(
            message: ErrorMessages.firestore(snapshot.error),
            onRetry: () => setState(() => _retryGeneration++),
          );
        }

        final alerts = snapshot.data ?? const [];
        if (alerts.isNotEmpty && !_checkedMatches) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _evaluateAlerts(alerts);
          });
        }

        if (alerts.isEmpty) {
          return ListView(
            padding: const EdgeInsets.all(18),
            children: const [
              _HeaderCopy(isPremium: true),
              SizedBox(height: 24),
              _EmptyAlertsState(),
            ],
          );
        }

        return ListView(
          padding: const EdgeInsets.all(18),
          children: [
            const _HeaderCopy(isPremium: true),
            const SizedBox(height: 20),
            for (final alert in alerts) ...[
              _AlertCard(
                alert: alert,
                matchResult: _matchResults[alert.id],
                isEvaluating: _evaluating.contains(alert.id),
                readOnly: false,
                onEdit: () => _openEditor(alert: alert),
                onToggle: (enabled) => _toggleEnabled(alert, enabled),
                onDelete: () => _deleteAlert(alert),
                onShowMatch: () => _showMatchDetails(alert),
              ),
              const SizedBox(height: 12),
            ],
          ],
        );
      },
    );
  }

  Widget _buildPreviewBody() {
    return _PreviewAlertsBody(
      alerts: widget.alertsService.previewAlerts(userId: widget.userId),
      matchingService: widget.matchingService,
      onViewPremium: widget.onViewPremium,
      onPreviewEditor: () => _openEditor(readOnly: true),
    );
  }
}

class _PreviewAlertsBody extends StatefulWidget {
  const _PreviewAlertsBody({
    required this.alerts,
    required this.matchingService,
    this.onViewPremium,
    required this.onPreviewEditor,
  });

  final List<FishingConditionAlert> alerts;
  final ConditionMatchingService matchingService;
  final VoidCallback? onViewPremium;
  final VoidCallback onPreviewEditor;

  @override
  State<_PreviewAlertsBody> createState() => _PreviewAlertsBodyState();
}

class _PreviewAlertsBodyState extends State<_PreviewAlertsBody> {
  final Map<String, ConditionMatchResult> _results = {};

  @override
  void initState() {
    super.initState();
    _evaluatePreview();
  }

  Future<void> _evaluatePreview() async {
    for (final alert in widget.alerts) {
      try {
        final result = await widget.matchingService.evaluate(alert);
        if (mounted) setState(() => _results[alert.id] = result);
      } catch (_) {}
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const _HeaderCopy(isPremium: false),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.sand.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.sand.withValues(alpha: 0.35)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Premium Preview',
                style: TextStyle(
                  color: AppColors.sand,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Browse sample alerts and condition matching. Upgrade to save your own alerts.',
                style: TextStyle(color: AppColors.textSecondary, height: 1.45),
              ),
              if (widget.onViewPremium != null) ...[
                const SizedBox(height: 10),
                TextButton(
                  onPressed: widget.onViewPremium,
                  child: const Text('View Premium'),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 20),
        for (final alert in widget.alerts) ...[
          _AlertCard(
            alert: alert,
            matchResult: _results[alert.id],
            readOnly: true,
            onPreviewEditor: widget.onPreviewEditor,
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _HeaderCopy extends StatelessWidget {
  const _HeaderCopy({required this.isPremium});

  final bool isPremium;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Smart Alerts',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        Text(
          isPremium
              ? 'Get notified when bite scores, tides, weather, and moon align for your saved areas.'
              : 'Preview how KTT Premium smart alerts track your ideal fishing windows.',
          style: const TextStyle(color: AppColors.textSecondary, height: 1.45),
        ),
      ],
    );
  }
}

class _EmptyAlertsState extends StatelessWidget {
  const _EmptyAlertsState();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      decoration: BoxDecoration(
        color: AppColors.oceanSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.oceanLight.withValues(alpha: 0.4)),
      ),
      child: Column(
        children: [
          Icon(
            Icons.notifications_active_outlined,
            size: 48,
            color: AppColors.sand.withValues(alpha: 0.8),
          ),
          const SizedBox(height: 16),
          const Text(
            'No alerts yet',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Create an alert to track bite scores, wind, tide, and moon for your favorite areas.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSecondary, height: 1.45),
          ),
        ],
      ),
    );
  }
}

class _AlertCard extends StatelessWidget {
  const _AlertCard({
    required this.alert,
    this.matchResult,
    this.isEvaluating = false,
    required this.readOnly,
    this.onEdit,
    this.onToggle,
    this.onDelete,
    this.onShowMatch,
    this.onPreviewEditor,
  });

  final FishingConditionAlert alert;
  final ConditionMatchResult? matchResult;
  final bool isEvaluating;
  final bool readOnly;
  final VoidCallback? onEdit;
  final ValueChanged<bool>? onToggle;
  final VoidCallback? onDelete;
  final VoidCallback? onShowMatch;
  final VoidCallback? onPreviewEditor;

  @override
  Widget build(BuildContext context) {
    final matchesNow = matchResult?.matches ?? false;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.oceanSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: matchesNow
              ? AppColors.sand.withValues(alpha: 0.55)
              : AppColors.oceanLight.withValues(alpha: 0.4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      alert.alertName,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      alert.areaName,
                      style: const TextStyle(
                        color: AppColors.aquaBright,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              if (!readOnly)
                Switch(
                  value: alert.isEnabled,
                  activeThumbColor: AppColors.sand,
                  onChanged: onToggle,
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.sand.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    'PREVIEW',
                    style: TextStyle(
                      color: AppColors.sand,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _InfoChip(
                icon: Icons.set_meal_outlined,
                label: alert.targetSpecies.isEmpty
                    ? 'Any species'
                    : alert.targetSpecies.take(2).join(', '),
              ),
              _InfoChip(
                icon: Icons.speed_outlined,
                label: 'Score ≥ ${alert.minimumFishingScore.toStringAsFixed(1)}',
              ),
              _InfoChip(
                icon: Icons.air_outlined,
                label: 'Wind ≤ ${alert.maximumWindSpeedMph.round()} mph',
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            FishingConditionAlert.formatLastTriggered(alert.lastTriggeredAt),
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
          ),
          if (isEvaluating) ...[
            const SizedBox(height: 10),
            const LinearProgressIndicator(minHeight: 2),
          ] else if (matchResult != null) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(
                  matchResult!.matches
                      ? Icons.check_circle_outline
                      : Icons.info_outline,
                  size: 16,
                  color: matchResult!.matches
                      ? AppColors.success
                      : AppColors.textSecondary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    matchResult!.summary,
                    style: TextStyle(
                      color: matchResult!.matches
                          ? AppColors.success
                          : AppColors.textSecondary,
                      fontSize: 12,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              if (!readOnly) ...[
                TextButton.icon(
                  onPressed: onShowMatch,
                  icon: const Icon(Icons.insights_outlined, size: 18),
                  label: const Text('Details'),
                ),
                TextButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('Edit'),
                ),
                IconButton(
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline),
                  color: AppColors.textSecondary,
                ),
              ] else
                TextButton.icon(
                  onPressed: onPreviewEditor,
                  icon: const Icon(Icons.visibility_outlined, size: 18),
                  label: const Text('Preview Builder'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.oceanMid.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.aqua),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _MatchDetailsSheet extends StatelessWidget {
  const _MatchDetailsSheet({
    required this.alert,
    required this.result,
  });

  final FishingConditionAlert alert;
  final ConditionMatchResult result;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.textSecondary.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              alert.alertName,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              result.summary,
              style: TextStyle(
                color: result.matches ? AppColors.success : AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: result.details.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final detail = result.details[index];
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        detail.passed
                            ? Icons.check_circle_outline
                            : Icons.cancel_outlined,
                        size: 18,
                        color: detail.passed
                            ? AppColors.success
                            : AppColors.error,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              detail.label,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              detail.explanation,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                height: 1.4,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
