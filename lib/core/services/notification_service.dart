import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});

class NotificationService {
  static const int dailyReminderId = 1001;
  static const int streakAtRiskId = 1002;
  static const int sessionCompleteId = 1003;
  static const int vesselFullId = 1004;

  static const String _reminderChannelId = 'flow_reminders';
  static const String _sessionChannelId = 'flow_sessions';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) {
      return;
    }

    tz.initializeTimeZones();
    await _configureLocalTimeZone();

    const initializationSettings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );
    await _plugin.initialize(initializationSettings);
    _initialized = true;
  }

  Future<bool> requestPermission() async {
    await initialize();
    final androidImplementation = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    return await androidImplementation?.requestNotificationsPermission() ?? true;
  }

  Future<void> scheduleDailyReminder(String time24h) async {
    await initialize();

    await _plugin.zonedSchedule(
      dailyReminderId,
      'Time to flow',
      'Your vessel is waiting.',
      _nextOccurrence(time24h),
      _reminderDetails,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> cancelDailyReminder() async {
    await initialize();
    await _plugin.cancel(dailyReminderId);
  }

  Future<void> scheduleStreakAtRisk(String time24h) async {
    await initialize();

    await _plugin.zonedSchedule(
      streakAtRiskId,
      'Your streak is at risk',
      'A short session tonight keeps your flow moving.',
      _nextOccurrence(time24h),
      _reminderDetails,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> cancelStreakAtRisk() async {
    await initialize();
    await _plugin.cancel(streakAtRiskId);
  }

  Future<void> showSessionComplete({
    required String label,
    required int completedCount,
  }) async {
    await initialize();

    await _plugin.show(
      sessionCompleteId,
      'Session complete',
      '$label finished. $completedCount session${completedCount == 1 ? '' : 's'} completed today.',
      _sessionDetails,
    );
  }

  Future<void> showVesselFull() async {
    await initialize();

    await _plugin.show(
      vesselFullId,
      'Vessel full',
      'Today\'s vessel is full. You hit your flow target.',
      _sessionDetails,
    );
  }

  tz.TZDateTime _nextOccurrence(String time24h) {
    final parts = time24h.split(':');
    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);
    final now = tz.TZDateTime.now(tz.local);

    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    if (!scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    return scheduled;
  }

  NotificationDetails get _reminderDetails {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        _reminderChannelId,
        'Flow reminders',
        channelDescription: 'Daily and streak reminders for Flow.',
        importance: Importance.high,
        priority: Priority.high,
      ),
    );
  }

  NotificationDetails get _sessionDetails {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        _sessionChannelId,
        'Flow sessions',
        channelDescription: 'Session completion notifications for Flow.',
        importance: Importance.high,
        priority: Priority.high,
      ),
    );
  }

  Future<void> _configureLocalTimeZone() async {
    if (!Platform.isAndroid) {
      return;
    }

    final timezoneName = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(timezoneName));
  }
}
