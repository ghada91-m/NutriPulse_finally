import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/services/notification_service.dart';
import '../models/reminder_model.dart';
import '../services/reminder_service.dart';
import '../widgets/add_reminder_sheet.dart';
import '../widgets/reminder_card.dart';

class RemindersScreen extends StatefulWidget {
  const RemindersScreen({super.key});

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  List<ReminderModel> _reminders = [];
  bool _loading = true;
  String? _error;
  String? _notificationWarning;
  final Set<int> _togglingIds = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
      _notificationWarning = null;
    });
    try {
      final reminders = await ReminderService.getAll();
      if (mounted) setState(() => _reminders = reminders);

      final permissions = await NotificationService.ensurePermissions(
        requestExactAlarms: reminders.any((r) => r.isEnabled),
      );
      final scheduleResults = await NotificationService.scheduleAll(reminders);

      if (mounted) {
        setState(() {
          _notificationWarning = _notificationWarningFor(
            permissions: permissions,
            results: scheduleResults,
          );
        });
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'Failed to load reminders. Pull down to retry.',
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _toggle(ReminderModel reminder) async {
    setState(() => _togglingIds.add(reminder.id));
    try {
      await ReminderService.toggle(reminder.id);
      final updated = reminder.copyWith(isEnabled: !reminder.isEnabled);
      if (mounted) {
        setState(() {
          _reminders = _reminders
              .map((r) => r.id == reminder.id ? updated : r)
              .toList();
        });
      }

      final permissions = await NotificationService.ensurePermissions(
        requestExactAlarms: updated.isEnabled,
      );
      final scheduleResult = await NotificationService.scheduleReminder(
        updated,
      );
      _surfaceNotificationStatus(
        permissions: permissions,
        results: [scheduleResult],
      );
    } catch (_) {
      // API call failed — revert the optimistic toggle.
      if (mounted) setState(() => _togglingIds.remove(reminder.id));
      return;
    }
    if (mounted) setState(() => _togglingIds.remove(reminder.id));
  }

  Future<void> _delete(ReminderModel reminder) async {
    // Optimistic removal from the list.
    setState(() {
      _reminders = _reminders.where((r) => r.id != reminder.id).toList();
    });
    try {
      await ReminderService.delete(reminder.id);
      // Cancel the notification for the deleted reminder.
      await NotificationService.cancelReminder(reminder.id);
    } catch (_) {
      // Restore the card if the API call failed.
      if (mounted) setState(() => _reminders = [..._reminders, reminder]);
      _showSnack('Failed to delete reminder.');
    }
  }

  void _openSheet({ReminderModel? initial}) async {
    final result = await showModalBottomSheet<ReminderModel>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddReminderSheet(initial: initial),
    );
    if (result == null) return;
    setState(() {
      if (initial != null) {
        _reminders = _reminders
            .map((r) => r.id == result.id ? result : r)
            .toList();
      } else {
        _reminders = [..._reminders, result];
      }
    });

    final permissions = await NotificationService.ensurePermissions(
      requestExactAlarms: result.isEnabled,
    );
    final scheduleResult = await NotificationService.scheduleReminder(result);
    _surfaceNotificationStatus(
      permissions: permissions,
      results: [scheduleResult],
    );
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _surfaceNotificationStatus({
    required NotificationPermissionStatus permissions,
    required List<NotificationScheduleResult> results,
  }) {
    final warning = _notificationWarningFor(
      permissions: permissions,
      results: results,
    );

    if (mounted) setState(() => _notificationWarning = warning);

    final message = _snackFor(results);
    if (message != null) _showSnack(message);
  }

  String? _notificationWarningFor({
    required NotificationPermissionStatus permissions,
    required List<NotificationScheduleResult> results,
  }) {
    if (!permissions.notificationsAllowed ||
        results.any(
          (r) => r.status == NotificationScheduleStatus.notificationsDisabled,
        )) {
      return 'Notifications are turned off for NutriPulse. Enable them in system settings to receive reminders.';
    }

    if ((permissions.exactAlarmsRequested && !permissions.exactAlarmsAllowed) ||
        results.any(
          (r) => r.status == NotificationScheduleStatus.scheduledInexact,
        )) {
      return 'Exact alarm access is off. Android may deliver reminders a little late until exact alarms are allowed.';
    }

    if (results.any((r) => r.status == NotificationScheduleStatus.expired)) {
      return 'One-time reminders set in the past are saved but not scheduled.';
    }

    if (results.any(
      (r) =>
          r.status == NotificationScheduleStatus.failed ||
          r.status == NotificationScheduleStatus.notReady,
    )) {
      return 'NutriPulse could not schedule one or more reminders on this device.';
    }

    return null;
  }

  String? _snackFor(List<NotificationScheduleResult> results) {
    if (results.any(
      (r) => r.status == NotificationScheduleStatus.notificationsDisabled,
    )) {
      return 'Reminder saved, but notifications are disabled.';
    }

    if (results.any(
      (r) => r.status == NotificationScheduleStatus.scheduledInexact,
    )) {
      return 'Reminder saved. Allow exact alarms for precise Android delivery.';
    }

    if (results.any((r) => r.status == NotificationScheduleStatus.expired)) {
      return 'Reminder saved, but this time is already in the past.';
    }

    if (results.any(
      (r) =>
          r.status == NotificationScheduleStatus.failed ||
          r.status == NotificationScheduleStatus.notReady,
    )) {
      return 'Reminder saved, but notification scheduling failed.';
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        backgroundColor: scheme.primary,
        onPressed: () => _openSheet(),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _load,
          color: scheme.primary,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              // Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Icon(
                              Icons.arrow_back,
                              color: tokens.textPrimary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Reminders',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                color: tokens.textPrimary,
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () => _openSheet(),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: scheme.primary,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.add,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    'Add',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Padding(
                        padding: const EdgeInsets.only(left: 40),
                        child: Text(
                          'Curate your daily rhythm for optimal NutriPulse.',
                          style: TextStyle(
                            fontSize: 13,
                            color: tokens.textSecondary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),

              // Error banner
              if (_error != null)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.error_outline,
                            color: Colors.red.shade400,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _error!,
                              style: TextStyle(
                                color: Colors.red.shade700,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

              if (_notificationWarning != null)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.amber.shade50,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.notifications_active_outlined,
                            color: Colors.amber.shade800,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _notificationWarning!,
                              style: TextStyle(
                                color: Colors.amber.shade900,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

              // Loading skeletons
              if (_loading)
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, i) => const _SkeletonCard(),
                      childCount: 3,
                    ),
                  ),
                ),

              // Empty state
              if (!_loading && _error == null && _reminders.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: tokens.chipBackground,
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Icon(
                            Icons.notifications_none,
                            size: 40,
                            color: scheme.primary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No reminders yet',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: tokens.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Tap + to add your first reminder',
                          style: TextStyle(
                            fontSize: 14,
                            color: tokens.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              // Reminder list
              if (!_loading && _reminders.isNotEmpty)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate((_, i) {
                      final r = _reminders[i];
                      return ReminderCard(
                        reminder: r,
                        toggling: _togglingIds.contains(r.id),
                        onToggle: (_) => _toggle(r),
                        onEdit: () => _openSheet(initial: r),
                        onDelete: () => _delete(r),
                      );
                    }, childCount: _reminders.length),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard();

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: tokens.cardSurface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: tokens.border,
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 13,
                  width: 130,
                  decoration: BoxDecoration(
                    color: tokens.border,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  height: 10,
                  width: 80,
                  decoration: BoxDecoration(
                    color: tokens.chipBackground,
                    borderRadius: BorderRadius.circular(5),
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
