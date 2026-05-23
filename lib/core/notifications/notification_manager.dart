import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationManager {
  // Singleton instance
  static final NotificationManager _instance = NotificationManager._internal();
  factory NotificationManager() => _instance;
  NotificationManager._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;

  /// Initializes the local notifications plugin with high priority channels.
  Future<void> init() async {
    if (_isInitialized) return;

    // 1. Android settings: Define channel details and standard launcher icon
    // Using @mipmap/ic_launcher (or @drawable/ic_stat_name) which is standard in Flutter.
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // 2. iOS/Darwin settings: Request permissions in init if needed
    const DarwinInitializationSettings initializationSettingsDarwin =
        DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        );

    const InitializationSettings initializationSettings =
        InitializationSettings(
          android: initializationSettingsAndroid,
          iOS: initializationSettingsDarwin,
        );

    // Initialize
    await _notificationsPlugin.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        // Handle notification click if needed
      },
    );

    // Create high importance channel for Android (required for showing heads-up notification)
    if (Platform.isAndroid) {
      const AndroidNotificationChannel channel = AndroidNotificationChannel(
        'budget_alerts_channel', // id
        'Budget Alerts', // title
        description:
            'Alerts you when you exceed your set budget limit', // description
        importance: Importance.max,
        playSound: true,
        enableVibration: true,
      );

      await _notificationsPlugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.createNotificationChannel(channel);
    }

    _isInitialized = true;
  }

  /// Request permissions dynamically for Android 13+ / iOS
  Future<bool> requestPermissions() async {
    if (Platform.isAndroid) {
      final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
          _notificationsPlugin
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >();
      return await androidImplementation?.requestNotificationsPermission() ??
          false;
    } else if (Platform.isIOS) {
      final IOSFlutterLocalNotificationsPlugin? iosImplementation =
          _notificationsPlugin
              .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin
              >();
      return await iosImplementation?.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          ) ??
          false;
    }
    return true;
  }

  /// Displays an instant push notification when the budget threshold is crossed.
  Future<void> showLimitAlertNotification({
    required double currentExpense,
    required double limit,
  }) async {
    await init(); // Ensure initialized

    final AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'budget_alerts_channel',
          'Budget Alerts',
          channelDescription:
              'Alerts you when you exceed your set budget limit',
          importance: Importance.max,
          priority: Priority.high,
          ticker: 'ticker',
          color: const Color(0xFFEF4444), // Crimson Red
          styleInformation: const BigTextStyleInformation(''),
        );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    final String expenseString = currentExpense.toStringAsFixed(2);
    final String limitString = limit.toStringAsFixed(2);

    await _notificationsPlugin.show(
      id: 999, // Unique ID for budget warnings
      title: '⚠️ Budget Limit Exceeded!',
      body:
          'Your monthly expenses are at ₹$expenseString, which has crossed your ₹$limitString threshold. Please spend mindfully!',
      notificationDetails: platformChannelSpecifics,
    );
  }
}
