import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import '../core/constants/app_constants.dart';

// ============================================================
// NOTIFICATION SERVICE
// Handles Firebase Cloud Messaging (FCM) for push notifications.
// This is our unique Smart Notification System feature.
//
// Notification types:
//   urgent   = immediate attention needed (red)
//   normal   = standard message (indigo)
//   reminder = event reminder (amber)
//
// VIVA POINT: "I categorised notifications into three types
// so parents can immediately understand the priority of each
// notification they receive, which is a key novelty of EduLink."
// ============================================================

class NotificationService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  // ----------------------------------------------------------
  // INITIALIZE
  // Call this once in main.dart after Firebase.initializeApp()
  // Sets up permissions and foreground notification handler.
  // ----------------------------------------------------------
  Future<void> initialize() async {
    // Request permission from the user (required on iOS,
    // optional on Android but good practice)
    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // Get the FCM device token for this device
    // This token is used to send notifications to specific devices
    final String? token = await _messaging.getToken();
    debugPrint('FCM Token: $token');

    // Handle notifications when app is in foreground
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // Handle notification tap when app is in background
    FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);
  }

  // ----------------------------------------------------------
  // GET FCM TOKEN
  // Returns the device token. Used if you want to save it
  // to Firestore for targeted notifications.
  // ----------------------------------------------------------
  Future<String?> getToken() async {
    return await _messaging.getToken();
  }

  // ----------------------------------------------------------
  // HANDLE FOREGROUND MESSAGE
  // Called when a notification arrives while app is open.
  // Logs the notification type for debugging.
  // ----------------------------------------------------------
  void _handleForegroundMessage(RemoteMessage message) {
    final String type =
        message.data['notificationType'] ?? AppConstants.notifNormal;

    debugPrint('Foreground notification received');
    debugPrint('Type: $type');
    debugPrint('Title: ${message.notification?.title}');
    debugPrint('Body: ${message.notification?.body}');
  }

  // ----------------------------------------------------------
  // HANDLE NOTIFICATION TAP
  // Called when user taps a notification from background.
  // You can add navigation logic here later.
  // ----------------------------------------------------------
  void _handleNotificationTap(RemoteMessage message) {
    debugPrint('Notification tapped: ${message.data}');
  }

  // ----------------------------------------------------------
  // GET NOTIFICATION COLOR
  // Returns the correct color based on notification type.
  // Used in UI to display colored badges on message cards.
  // ----------------------------------------------------------
  static Color getNotificationColor(String type) {
    return AppConstants.notifColors[type] ?? AppConstants.notifColors[AppConstants.notifNormal]!;
  }

  // ----------------------------------------------------------
  // GET NOTIFICATION LABEL
  // Returns the display label for a notification type.
  // e.g. 'urgent' -> 'Urgent'
  // ----------------------------------------------------------
  static String getNotificationLabel(String type) {
    return AppConstants.notifLabels[type] ?? 'Message';
  }
}

// ============================================================
// BACKGROUND MESSAGE HANDLER
// This must be a top-level function (outside any class).
// It handles FCM messages when the app is fully closed.
// Registered in main.dart with:
// FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler)
// ============================================================
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('Background message received: ${message.messageId}');
}