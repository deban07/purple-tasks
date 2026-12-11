import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../models/task.dart';

/// Schedules an alarm when a task starts and another when it ends.
class AlarmService {
  AlarmService._();
  static final AlarmService instance = AlarmService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const String _channelId = 'task_alarm_channel_v1';
  static const String _channelName = 'Task alarms';
  static const String _smallIcon = 'ic_stat_alarm';
  static const String _askedExactKey = 'asked_exact_alarm_v1';

  /// Android flag that keeps the sound repeating until the alarm is opened.
  static const int _flagInsistent = 4;

  bool _ready = false;

  Future<void> init() async {
    if (_ready) return;
    tzdata.initializeTimeZones();
    const settings = InitializationSettings(
      android: AndroidInitializationSettings(_smallIcon),
    );
    await _plugin.initialize(settings);
    _ready = true;
  }

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  /// Asks for notification and exact-alarm permissions.
  /// The exact-alarm settings page is opened only once, not on every launch.
  Future<void> requestPermissions() async {
    final android = _android;
    if (android == null) return;
    try {
      await android.requestNotificationsPermission();
      final prefs = await SharedPreferences.getInstance();
      final askedBefore = prefs.getBool(_askedExactKey) ?? false;
      final canExact = await android.canScheduleExactNotifications() ?? true;
      if (!canExact && !askedBefore) {
        await prefs.setBool(_askedExactKey, true);
        await android.requestExactAlarmsPermission();
      }
    } catch (e) {
      debugPrint('Permission request failed: $e');
    }
  }

  NotificationDetails _details() {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: 'Rings when a task starts and when it ends',
        importance: Importance.max,
        priority: Priority.max,
        category: AndroidNotificationCategory.alarm,
        fullScreenIntent: true,
        playSound: true,
        sound: const UriAndroidNotificationSound(
          'content://settings/system/alarm_alert',
        ),
        audioAttributesUsage: AudioAttributesUsage.alarm,
        enableVibration: true,
        icon: _smallIcon,
        color: const Color(0xFF8B5CF6),
        ticker: 'Task alarm',
        additionalFlags: Int32List.fromList(<int>[_flagInsistent]),
      ),
    );
  }

  int _startId(Task t) => t.id * 2;
  int _endId(Task t) => t.id * 2 + 1;

  /// Returns how many alarms were set (0, 1 or 2).
  Future<int> scheduleTask(Task task) async {
    await init();
    if (task.done) return 0;

    final android = _android;
    final canExact = await android?.canScheduleExactNotifications() ?? true;
    final mode = canExact
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;

    final now = DateTime.now().add(const Duration(seconds: 5));
    final range =
        '${formatMinutes(task.startMinutes)} - ${formatMinutes(task.endMinutes)}';
    var count = 0;

    if (task.start.isAfter(now)) {
      await _plugin.zonedSchedule(
        _startId(task),
        'Time to start: ${task.title}',
        'Scheduled for $range',
        tz.TZDateTime.from(task.start, tz.UTC),
        _details(),
        androidScheduleMode: mode,
      );
      count++;
    }

    if (task.end.isAfter(now)) {
      await _plugin.zonedSchedule(
        _endId(task),
        'Time is up: ${task.title}',
        'Your task window ($range) has ended',
        tz.TZDateTime.from(task.end, tz.UTC),
        _details(),
        androidScheduleMode: mode,
      );
      count++;
    }

    return count;
  }

  Future<void> cancelTask(Task task) async {
    await init();
    await _plugin.cancel(_startId(task));
    await _plugin.cancel(_endId(task));
  }
}
