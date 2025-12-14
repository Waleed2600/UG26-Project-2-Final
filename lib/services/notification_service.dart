import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz;
import '../models/reminder.dart';

class NotificationService {
  // Singleton pattern
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();
  bool _isInitialized = false;

  // Getter to check initialization status
  bool get isInitialized => _isInitialized;

  // Initialize both FCM and local notifications
  Future<void> initialize() async {
    // Prevent double initialization
    if (_isInitialized) {
      debugPrint('🔔 Notification service already initialized');
      return;
    }
    // Initialize timezone database for scheduling
    tz.initializeTimeZones();
    
    // Initialize local notifications first
    await _initializeLocalNotifications();
    
    // Then initialize FCM
    await _initializeFCM();
  }

  // Initialize local notifications
  Future<void> _initializeLocalNotifications() async {
    try {
      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
      const initSettings = InitializationSettings(android: androidSettings);
      
      final initialized = await _localNotifications.initialize(
        initSettings,
        onDidReceiveNotificationResponse: _handleNotificationTap,
      );
      
      if (initialized == true) {
        debugPrint('🔔 Local notifications initialized successfully');
        _isInitialized = true;
        
        // Request notification permission (Android 13+)
        await _requestNotificationPermission();
        
        // TEST: Show an IMMEDIATE notification to verify notifications work
        await _localNotifications.show(
          888888,
          'IMMEDIATE TEST',
          'If you see this RIGHT NOW, notifications work!',
          const NotificationDetails(
            android: AndroidNotificationDetails(
              'reminders_channel',
              'Reminders',
              channelDescription: 'Daily check-in reminders',
              importance: Importance.max,
              priority: Priority.high,
              playSound: true,
              enableVibration: true,
              icon: '@mipmap/ic_launcher',
            ),
          ),
        );
        debugPrint('🚨 IMMEDIATE test notification sent (ID: 888888)');
      } else {
        debugPrint('🔔 Local notifications initialization failed');
      }
    } catch (e) {
      debugPrint('🔔 Error initializing local notifications: $e');
    }
  }

  // Request notification permission (Android 13+)
  Future<bool> _requestNotificationPermission() async {
    try {
      final androidPlugin = _localNotifications.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      
      if (androidPlugin != null) {
        final granted = await androidPlugin.requestNotificationsPermission();
        if (granted == true) {
          debugPrint('🔔 Notification permission granted');
          
          // Also check and request exact alarm permission
          final exactAlarmGranted = await androidPlugin.requestExactAlarmsPermission();
          if (exactAlarmGranted == true) {
            debugPrint('🔔 Exact alarm permission granted');
          } else {
            debugPrint('🔔 Exact alarm permission denied or not applicable');
          }
          
          return true;
        } else {
          debugPrint('🔔 Notification permission denied');
          return false;
        }
      }
      return true; // For older Android versions
    } catch (e) {
      debugPrint('🔔 Error requesting notification permission: $e');
      return false;
    }
  }

  // Check if notifications are enabled
  Future<bool> areNotificationsEnabled() async {
    try {
      final androidPlugin = _localNotifications.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      
      if (androidPlugin != null) {
        final granted = await androidPlugin.areNotificationsEnabled();
        return granted ?? false;
      }
      return true;
    } catch (e) {
      debugPrint('🔔 Error checking notification permission: $e');
      return false;
    }
  }

  // Initialize FCM
  Future<void> _initializeFCM() async {
    try {
      // Request permission for notifications
      NotificationSettings settings = await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );

      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        debugPrint('User granted FCM permission');
        
        // Get FCM token
        String? token = await _messaging.getToken();
        debugPrint('FCM Token: $token');
        
        // Listen for foreground messages
        FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
        
        // Listen for background messages
        FirebaseMessaging.onMessageOpenedApp.listen(_handleBackgroundMessage);
      } else {
        debugPrint('User declined FCM permission');
      }
    } catch (e) {
      debugPrint('Error initializing FCM: $e');
    }
  }

  // Handle notification tap
  void _handleNotificationTap(NotificationResponse response) {
    debugPrint('🔔 Notification tapped: ${response.payload}');
  }

  // Handle messages when app is in foreground
  void _handleForegroundMessage(RemoteMessage message) {
    debugPrint('Foreground message received: ${message.notification?.title}');
  }

  // Handle messages when app is opened from background
  void _handleBackgroundMessage(RemoteMessage message) {
    debugPrint('Background message opened: ${message.notification?.title}');
  }

  // Schedule daily notification for a reminder
  Future<void> scheduleReminder(Reminder reminder) async {
    if (!_isInitialized) {
      debugPrint('⏰ ERROR: Cannot schedule reminder ${reminder.id} - local notifications not initialized');
      debugPrint('⏰ Attempting to initialize now...');
      await initialize();
      if (!_isInitialized) {
        debugPrint('⏰ FATAL: Failed to initialize notifications');
        return;
      }
    }

    if (!reminder.enabled) {
      debugPrint('⏰ Skipping disabled reminder: ${reminder.id}');
      return;
    }

    try {
      final notificationId = _getNotificationId(reminder.id);
      
      // Cancel existing notification first
      await _localNotifications.cancel(notificationId);
      
      // Create notification details
      const androidDetails = AndroidNotificationDetails(
        'reminders_channel',
        'Reminders',
        channelDescription: 'Daily check-in reminders',
        importance: Importance.high,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
      );
      const notificationDetails = NotificationDetails(android: androidDetails);

      if (reminder.isDaily) {
        // Schedule daily notification
        final now = tz.TZDateTime.now(tz.local);
        var scheduledDate = tz.TZDateTime(
          tz.local,
          now.year,
          now.month,
          now.day,
          reminder.hour,
          reminder.minute,
        );
        
        debugPrint('⏰ Current time: $now');
        debugPrint('⏰ Current hour: ${now.hour}, minute: ${now.minute}');
        debugPrint('⏰ Initial scheduled time: $scheduledDate');
        
        // If time has passed today, schedule for tomorrow
        if (scheduledDate.isBefore(now)) {
          scheduledDate = scheduledDate.add(const Duration(days: 1));
          debugPrint('⏰ Time passed, rescheduled to tomorrow: $scheduledDate');
        }

        final tzScheduledDate = scheduledDate;
        debugPrint('⏰ TZ scheduled time: $tzScheduledDate');
        debugPrint('⏰ Time until notification: ${tzScheduledDate.difference(now)}');
        debugPrint('⏰ Notification ID: $notificationId');
        
        // TEST: Schedule a test notification 10 seconds from now
        final testTime = now.add(const Duration(seconds: 10));
        await _localNotifications.zonedSchedule(
          999999,
          'TEST NOTIFICATION',
          'If you see this in 10 seconds, notifications work!',
          testTime,
          const NotificationDetails(
            android: AndroidNotificationDetails(
              'reminders_channel',
              'Reminders',
              channelDescription: 'Daily check-in reminders',
              importance: Importance.max,
              priority: Priority.high,
              playSound: true,
              enableVibration: true,
              icon: '@mipmap/ic_launcher',
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
        );
        debugPrint('🧪 TEST notification scheduled for 10 seconds from now (ID: 999999)');

        await _localNotifications.zonedSchedule(
          notificationId,
          reminder.title,
          'Time for your daily check-in',
          tzScheduledDate,
          const NotificationDetails(
            android: AndroidNotificationDetails(
              'reminders_channel',
              'Reminders',
              channelDescription: 'Daily check-in reminders',
              importance: Importance.max,
              priority: Priority.high,
              playSound: true,
              enableVibration: true,
              icon: '@mipmap/ic_launcher',
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          matchDateTimeComponents: DateTimeComponents.time, // Repeat daily
        );

        debugPrint('⏰ Scheduled daily reminder: id=${reminder.id}, time=${reminder.formattedTime}, notifId=$notificationId');
        
        // Verify the notification was scheduled
        final pendingNotifications = await _localNotifications.pendingNotificationRequests();
        debugPrint('📋 Total pending notifications: ${pendingNotifications.length}');
        final thisNotification = pendingNotifications.where((n) => n.id == notificationId);
        if (thisNotification.isNotEmpty) {
          debugPrint('✅ Verified notification is pending: $notificationId');
        } else {
          debugPrint('⚠️ WARNING: Notification not found in pending list!');
        }
      } else {
        // Schedule for specific days of week
        for (final dayOfWeek in reminder.daysOfWeek) {
          final scheduledDate = _getNextDateForDay(dayOfWeek, reminder.hour, reminder.minute);
          
          // Use a unique ID for each day
          final dayNotificationId = notificationId + dayOfWeek;
          
          await _localNotifications.zonedSchedule(
            dayNotificationId,
            reminder.title,
            'Time for your check-in',
            tz.TZDateTime.from(scheduledDate, tz.local),
            notificationDetails,
            androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
            uiLocalNotificationDateInterpretation:
                UILocalNotificationDateInterpretation.absoluteTime,
            matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
          );
        }

        debugPrint('⏰ Scheduled weekly reminder: id=${reminder.id}, days=${reminder.daysText}, time=${reminder.formattedTime}');
      }
    } catch (e) {
      debugPrint('⏰ Error scheduling reminder ${reminder.id}: $e');
      rethrow;
    }
  }

  // Cancel a scheduled reminder
  Future<void> cancelReminder(String reminderId) async {
    try {
      final notificationId = _getNotificationId(reminderId);
      
      // Cancel daily notification
      await _localNotifications.cancel(notificationId);
      
      // Cancel all weekly variations (1-7)
      for (int day = 1; day <= 7; day++) {
        await _localNotifications.cancel(notificationId + day);
      }
      
      debugPrint('⏰ Cancelled reminder: id=$reminderId, notifId=$notificationId');
    } catch (e) {
      debugPrint('⏰ Error cancelling reminder $reminderId: $e');
    }
  }

  // Cancel all notifications
  Future<void> cancelAllReminders() async {
    try {
      await _localNotifications.cancelAll();
      debugPrint('⏰ Cancelled all reminders');
    } catch (e) {
      debugPrint('⏰ Error cancelling all reminders: $e');
    }
  }

  // Get pending notifications (for debugging)
  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    return await _localNotifications.pendingNotificationRequests();
  }

  // Convert reminder ID to stable notification ID
  int _getNotificationId(String reminderId) {
    // Use hash code to get stable integer ID
    return reminderId.hashCode.abs() % 2147483647; // Max Android notification ID
  }

  // Get next occurrence of a specific day of week
  DateTime _getNextDateForDay(int dayOfWeek, int hour, int minute) {
    final now = DateTime.now();
    var date = DateTime(now.year, now.month, now.day, hour, minute);
    
    // dayOfWeek: 1=Monday, 7=Sunday
    // DateTime.weekday: 1=Monday, 7=Sunday (same!)
    while (date.weekday != dayOfWeek || date.isBefore(now)) {
      date = date.add(const Duration(days: 1));
    }
    
    return date;
  }

  // Get FCM token
  Future<String?> getToken() async {
    return await _messaging.getToken();
  }

  // Subscribe to topic
  Future<void> subscribeToTopic(String topic) async {
    await _messaging.subscribeToTopic(topic);
    debugPrint('Subscribed to topic: $topic');
  }

  // Unsubscribe from topic
  Future<void> unsubscribeFromTopic(String topic) async {
    await _messaging.unsubscribeFromTopic(topic);
    debugPrint('Unsubscribed from topic: $topic');
  }
}
