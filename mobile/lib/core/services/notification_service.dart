import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../../features/reminders/models/reminder_model.dart';

enum NotificationScheduleStatus {
  scheduledExact,
  scheduledInexact,
  disabled,
  expired,
  notificationsDisabled,
  notReady,
  failed,
}

class NotificationPermissionStatus {
  final bool notificationsAllowed;
  final bool exactAlarmsAllowed;
  final bool exactAlarmsRequested;

  const NotificationPermissionStatus({
    required this.notificationsAllowed,
    required this.exactAlarmsAllowed,
    required this.exactAlarmsRequested,
  });
}

class NotificationScheduleResult {
  final NotificationScheduleStatus status;
  final DateTime? scheduledFor;

  const NotificationScheduleResult(this.status, {this.scheduledFor});

  bool get isScheduled =>
      status == NotificationScheduleStatus.scheduledExact ||
      status == NotificationScheduleStatus.scheduledInexact;

  bool get isExact => status == NotificationScheduleStatus.scheduledExact;
}

class NotificationService {
  static final _plugin = FlutterLocalNotificationsPlugin();

  static bool _ready = false;
  static bool _timeZonesInitialized = false;

  static const _channelId = 'nutripulse_reminders';
  static const _channelName = 'NutriPulse Reminders';
  static const _channelDesc = 'Reminders for your health goals';

  static Future<void> init() async {
    try {
      await _initTimeZone();

      const android = AndroidInitializationSettings('@mipmap/ic_launcher');
      const ios = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
        defaultPresentAlert: true,
        defaultPresentBadge: true,
        defaultPresentSound: true,
        defaultPresentBanner: true,
        defaultPresentList: true,
      );

      _ready =
          await _plugin.initialize(
            const InitializationSettings(android: android, iOS: ios),
          ) ??
          false;
    } catch (_) {
      _ready = false;
    }
  }

  static Future<void> requestPermissions() async {
    await ensurePermissions();
  }

  static Future<NotificationPermissionStatus> ensurePermissions({
    bool requestExactAlarms = false,
  }) async {
    await _ensureReady();
    if (!_ready) {
      return const NotificationPermissionStatus(
        notificationsAllowed: false,
        exactAlarmsAllowed: false,
        exactAlarmsRequested: false,
      );
    }

    try {
      if (Platform.isAndroid) {
        final android = _androidPlugin;
        var notificationsAllowed =
            await android?.areNotificationsEnabled() ?? true;

        if (!notificationsAllowed) {
          notificationsAllowed =
              await android?.requestNotificationsPermission() ?? false;
        }

        var exactAlarmsAllowed = true;
        if (requestExactAlarms) {
          exactAlarmsAllowed = await canScheduleExactNotifications();
          if (!exactAlarmsAllowed) {
            exactAlarmsAllowed =
                await android?.requestExactAlarmsPermission() ?? false;
          }
        }

        return NotificationPermissionStatus(
          notificationsAllowed: notificationsAllowed,
          exactAlarmsAllowed: exactAlarmsAllowed,
          exactAlarmsRequested: requestExactAlarms,
        );
      }

      if (Platform.isIOS) {
        final allowed =
            await _plugin
                .resolvePlatformSpecificImplementation<
                  IOSFlutterLocalNotificationsPlugin
                >()
                ?.requestPermissions(alert: true, badge: true, sound: true) ??
            false;

        return NotificationPermissionStatus(
          notificationsAllowed: allowed,
          exactAlarmsAllowed: true,
          exactAlarmsRequested: false,
        );
      }
    } catch (_) {
      return const NotificationPermissionStatus(
        notificationsAllowed: false,
        exactAlarmsAllowed: false,
        exactAlarmsRequested: false,
      );
    }

    return const NotificationPermissionStatus(
      notificationsAllowed: true,
      exactAlarmsAllowed: true,
      exactAlarmsRequested: false,
    );
  }

  static Future<bool> canScheduleExactNotifications() async {
    await _ensureReady();
    if (!_ready || !Platform.isAndroid) return _ready;

    try {
      return await _androidPlugin?.canScheduleExactNotifications() ?? true;
    } catch (_) {
      return false;
    }
  }

  static Future<NotificationScheduleResult> scheduleReminder(
    ReminderModel reminder,
  ) async {
    await _ensureReady();
    if (!_ready) {
      return const NotificationScheduleResult(
        NotificationScheduleStatus.notReady,
      );
    }

    try {
      await _initTimeZone();
      await _plugin.cancel(reminder.id);

      if (!reminder.isEnabled) {
        return const NotificationScheduleResult(
          NotificationScheduleStatus.disabled,
        );
      }

      if (!await _notificationsAllowed()) {
        return const NotificationScheduleResult(
          NotificationScheduleStatus.notificationsDisabled,
        );
      }

      final scheduled = _nextOccurrenceFor(reminder);
      if (scheduled == null) {
        return const NotificationScheduleResult(
          NotificationScheduleStatus.expired,
        );
      }

      final scheduleMode = await _scheduleMode();
      final exact = await _scheduleZoned(
        id: reminder.id,
        title: reminder.title,
        body: (reminder.description?.isNotEmpty ?? false)
            ? reminder.description
            : null,
        when: scheduled,
        details: _notificationDetails(),
        scheduleMode: scheduleMode,
        matchComponents: reminder.isDaily ? DateTimeComponents.time : null,
      );

      return NotificationScheduleResult(
        exact
            ? NotificationScheduleStatus.scheduledExact
            : NotificationScheduleStatus.scheduledInexact,
        scheduledFor: scheduled,
      );
    } catch (_) {
      return const NotificationScheduleResult(
        NotificationScheduleStatus.failed,
      );
    }
  }

  static Future<List<NotificationScheduleResult>> scheduleAll(
    List<ReminderModel> reminders,
  ) async {
    final results = <NotificationScheduleResult>[];
    for (final reminder in reminders) {
      results.add(await scheduleReminder(reminder));
    }
    return results;
  }

  static Future<void> cancelReminder(int id) async {
    await _ensureReady();
    if (!_ready) return;

    try {
      await _plugin.cancel(id);
    } catch (_) {}
  }

  static Future<void> cancelAllReminders() async {
    await _ensureReady();
    if (!_ready) return;

    try {
      await _plugin.cancelAll();
    } catch (_) {}
  }

  static Future<void> _ensureReady() async {
    if (_ready) return;
    await init();
  }

  static Future<void> _initTimeZone() async {
    if (!_timeZonesInitialized) {
      tz.initializeTimeZones();
      _timeZonesInitialized = true;
    }

    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (_) {
      tz.setLocalLocation(tz.UTC);
    }
  }

  static AndroidFlutterLocalNotificationsPlugin? get _androidPlugin => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  static Future<bool> _notificationsAllowed() async {
    if (!Platform.isAndroid) return true;

    try {
      return await _androidPlugin?.areNotificationsEnabled() ?? true;
    } catch (_) {
      return true;
    }
  }

  static tz.TZDateTime? _nextOccurrenceFor(ReminderModel reminder) {
    final time = reminder.timeParts;
    final now = tz.TZDateTime.now(tz.local);

    if (reminder.isDaily) {
      var scheduled = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day,
        time.hour,
        time.minute,
      );

      if (!scheduled.isAfter(now)) {
        scheduled = tz.TZDateTime(
          tz.local,
          now.year,
          now.month,
          now.day + 1,
          time.hour,
          time.minute,
        );
      }

      return scheduled;
    }

    final date = reminder.date;
    if (date == null) return null;

    final scheduled = tz.TZDateTime(
      tz.local,
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );

    return scheduled.isAfter(now) ? scheduled : null;
  }

  static NotificationDetails _notificationDetails() =>
      const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDesc,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          category: AndroidNotificationCategory.reminder,
          visibility: NotificationVisibility.public,
          channelShowBadge: true,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
          presentBanner: true,
          presentList: true,
        ),
      );

  static Future<AndroidScheduleMode> _scheduleMode() async {
    if (!Platform.isAndroid) return AndroidScheduleMode.exactAllowWhileIdle;

    final canScheduleExact = await canScheduleExactNotifications();
    return canScheduleExact
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;
  }

  static Future<bool> _scheduleZoned({
    required int id,
    required String title,
    required String? body,
    required tz.TZDateTime when,
    required NotificationDetails details,
    required AndroidScheduleMode scheduleMode,
    DateTimeComponents? matchComponents,
  }) async {
    try {
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        when,
        details,
        androidScheduleMode: scheduleMode,
        matchDateTimeComponents: matchComponents,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );

      return scheduleMode == AndroidScheduleMode.exactAllowWhileIdle ||
          !Platform.isAndroid;
    } catch (_) {
      if (scheduleMode != AndroidScheduleMode.exactAllowWhileIdle) rethrow;

      await _plugin.zonedSchedule(
        id,
        title,
        body,
        when,
        details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: matchComponents,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );

      return false;
    }
  }
}
