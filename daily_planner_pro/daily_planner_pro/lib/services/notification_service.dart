import 'dart:io';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:vibration/vibration.dart';

/// Central place for scheduling, cancelling, and reacting to local
/// notifications. Notifications fire even when the app is closed because
/// flutter_local_notifications registers Android AlarmManager/exact-alarm
/// broadcasts under the hood (see android/app/src/main setup in README).
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  /// Called by the UI (task provider) when a "Mark Complete" or "Snooze"
  /// notification action button is tapped.
  static void Function(String taskId, String action)? onActionTapped;

  Future<void> init() async {
    tzdata.initializeTimeZones();
    // Falls back to device local timezone; for a production build wire in
    // `flutter_native_timezone` to set tz.setLocalLocation precisely.
    tz.setLocalLocation(tz.getLocation('Asia/Kolkata'));

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings();
    const initSettings =
        InitializationSettings(android: androidInit, iOS: iosInit);

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onResponse,
      onDidReceiveBackgroundNotificationResponse: _onBackgroundResponse,
    );

    if (Platform.isAndroid) {
      final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await androidPlugin?.requestNotificationsPermission();
      await androidPlugin?.requestExactAlarmsPermission();
      await androidPlugin?.createNotificationChannel(_channel);
    }
  }

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'daily_planner_reminders',
    'Task Reminders',
    description: 'Reminder alarms for Daily Planner Pro tasks',
    importance: Importance.max,
    playSound: true,
    enableVibration: true,
    enableLights: true,
    vibrationPattern: null, // uses default strong pattern; see vibrate()
  );

  static void _onResponse(NotificationResponse response) {
    final taskId = response.payload ?? '';
    final action = response.actionId ?? 'open';
    onActionTapped?.call(taskId, action);
  }

  @pragma('vm:entry-point')
  static void _onBackgroundResponse(NotificationResponse response) {
    final taskId = response.payload ?? '';
    final action = response.actionId ?? 'open';
    onActionTapped?.call(taskId, action);
  }

  /// Schedules (or reschedules) a one-off/repeating reminder for a task.
  /// [notificationId] should be a stable hash of the task id so re-scheduling
  /// updates rather than duplicates.
  Future<void> scheduleReminder({
    required int notificationId,
    required String taskId,
    required String title,
    required String body,
    required DateTime scheduledTime,
    DateTimeComponents? matchComponents, // e.g. daily/weekly repeat
  }) async {
    final androidDetails = AndroidNotificationDetails(
      _channel.id,
      _channel.name,
      channelDescription: _channel.description,
      importance: Importance.max,
      priority: Priority.high,
      enableVibration: true,
      playSound: true,
      fullScreenIntent: true, // wakes screen like an alarm clock
      category: AndroidNotificationCategory.alarm,
      actions: const [
        AndroidNotificationAction('mark_complete', 'Mark Complete'),
        AndroidNotificationAction('snooze_5', 'Snooze 5m'),
        AndroidNotificationAction('snooze_10', 'Snooze 10m'),
        AndroidNotificationAction('snooze_15', 'Snooze 15m'),
      ],
    );
    final details = NotificationDetails(
      android: androidDetails,
      iOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentSound: true,
        interruptionLevel: InterruptionLevel.timeSensitive,
      ),
    );

    await _plugin.zonedSchedule(
      notificationId,
      title,
      body,
      tz.TZDateTime.from(scheduledTime, tz.local),
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: matchComponents,
      payload: taskId,
    );
  }

  Future<void> cancel(int notificationId) => _plugin.cancel(notificationId);

  Future<void> cancelAll() => _plugin.cancelAll();

  /// Fires a short vibration burst — used both for the reminder itself and
  /// for in-app "task completed" haptic feedback.
  Future<void> vibrate({List<int>? pattern}) async {
    final hasVibrator = await Vibration.hasVibrator();
    if (hasVibrator ?? false) {
      await Vibration.vibrate(pattern: pattern ?? [0, 400, 200, 400]);
    }
  }

  /// Deterministic int id so the same task always maps to the same
  /// Android notification id (required by the plugin's int-based API).
  static int idFromTaskId(String taskId) => taskId.hashCode & 0x7fffffff;
}
