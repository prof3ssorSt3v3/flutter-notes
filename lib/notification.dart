import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/material.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:flutter_timezone/flutter_timezone.dart';

class NotificationService {
  final notificationsPlugin = FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  //INITIALIZE PLUGIN
  Future<void> initNotification() async {
    if (_isInitialized) return;

    //init timezone handling
    tz.initializeTimeZones();
    final TimezoneInfo currentTimeZone = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(currentTimeZone.identifier));

    //android setup
    const initSettingsAndroid = AndroidInitializationSettings('@mipmap/ic_launcher');
    //from /android/app/src/main/res folders
    notificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    //ios setup
    const initSettingsIOS = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    //init settings
    const initSettings = InitializationSettings(
      android: initSettingsAndroid,
      iOS: initSettingsIOS,
    );

    //initialize the plugin
    await notificationsPlugin.initialize(initSettings);

    _isInitialized = true;
  }

  //DETAILS SETUP
  NotificationDetails notificationDetails() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        'giftr_channel_id',
        'Giftr Channel',
        channelDescription: 'Giftr notification channel',
        importance: Importance.max,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );
  }

  //IMMEDIATE NOTIFICATIONS
  Future<void> showNotification({int id = 0, String? title, String? body}) async {
    debugPrint('showNotification right now');

    return notificationsPlugin.show(
      id,
      title,
      body,
      const NotificationDetails(),
    );
  }

  //SCHEDULED NOTIFICATIONS
  Future<void> scheduleNotification({
    int id = 0,
    required String title,
    required String body,
    int hour = 12, // 0 - 23
    int minute = 1, // 0 - 59
    required int year,
    required int month,
    required int day,
  }) async {
    //current time/date in device time and timezone
    var now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(tz.local, year, month, day, hour, minute);

    debugPrint(now.toString());

    await notificationsPlugin.zonedSchedule(
      id,
      title,
      body,
      scheduled,
      notificationDetails(),
      //android specific
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }
}
