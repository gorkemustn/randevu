import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../models/app_time.dart';

/// Randevu saatine 15 dk kala işletme sahibine yerel push bildirimi gönderir.
/// Gerçek bir telefon araması / IVR değildir — klasik uygulama içi bildirim.
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  static const int reminderMinutesBefore = 15;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;

    tz_data.initializeTimeZones();
    try {
      final localTimeZone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(localTimeZone.identifier));
    } catch (_) {
      // Bilinmeyen/okunamayan zaman dilimi — UTC ile devam et.
    }

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    await _plugin.initialize(
      const InitializationSettings(android: androidInit, iOS: iosInit),
    );
    _initialized = true;
  }

  Future<bool> requestPermission() async {
    final androidImpl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final iosImpl = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();

    final androidGranted =
        await androidImpl?.requestNotificationsPermission() ?? true;
    final iosGranted = await iosImpl?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        ) ??
        true;
    return androidGranted && iosGranted;
  }

  /// [appointmentId] bildirim id'si olarak kullanılır (tek randevu = tek bildirim).
  Future<void> scheduleAppointmentReminder({
    required int appointmentId,
    required DateTime date,
    required AppTime startTime,
    required String customerLabel,
  }) async {
    final appointmentDateTime = DateTime(
      date.year,
      date.month,
      date.day,
      startTime.hour,
      startTime.minute,
    );
    final reminderTime = appointmentDateTime
        .subtract(const Duration(minutes: reminderMinutesBefore));

    if (reminderTime.isBefore(DateTime.now())) {
      return;
    }

    final scheduled = tz.TZDateTime.from(reminderTime, tz.local);

    await _plugin.zonedSchedule(
      appointmentId,
      'Yaklaşan randevu',
      '$customerLabel — ${startTime.format()}',
      scheduled,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'appointment_reminders',
          'Randevu Hatırlatmaları',
          channelDescription: 'Randevu saatine 15 dakika kala hatırlatma',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> cancelReminder(int appointmentId) async {
    await _plugin.cancel(appointmentId);
  }
}
