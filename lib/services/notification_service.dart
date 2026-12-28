import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});

/// Handles background FCM messages (must be top-level).
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('📬 Background message: ${message.messageId}');
}

class NotificationService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  /// Call once from main after Firebase.initializeApp.
  Future<void> initialize() async {
    // Register background handler
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // Request permission (iOS + Android 13+)
    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    // Handle foreground messages
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // Handle notification tap when app is in background (but open)
    FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageOpenedApp);

    // Check for initial message (app opened from terminated state via notification)
    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      _handleMessageOpenedApp(initialMessage);
    }
  }

  /// Saves the FCM token to Firebase so the server can target this device.
  Future<void> saveTokenForUser(String userId) async {
    final token = await _messaging.getToken();
    if (token != null) {
      await FirebaseDatabase.instance
          .ref('users/$userId/fcmTokens/$token')
          .set({
            'token': token,
            'updatedAt': DateTime.now().toIso8601String(),
            'platform': defaultTargetPlatform.name,
          });
      debugPrint('📱 FCM token saved for user $userId');
    }

    // Refresh token when it rotates
    _messaging.onTokenRefresh.listen((newToken) async {
      await FirebaseDatabase.instance
          .ref('users/$userId/fcmTokens/$newToken')
          .set({
            'token': newToken,
            'updatedAt': DateTime.now().toIso8601String(),
            'platform': defaultTargetPlatform.name,
          });
    });
  }

  /// Removes the FCM token on logout so the user stops receiving notifications.
  Future<void> removeTokenForUser(String userId) async {
    final token = await _messaging.getToken();
    if (token != null) {
      await FirebaseDatabase.instance
          .ref('users/$userId/fcmTokens/$token')
          .remove();
    }
    await _messaging.deleteToken();
  }

  void _handleForegroundMessage(RemoteMessage message) {
    debugPrint(
      '📬 Foreground message: ${message.notification?.title} — ${message.notification?.body}',
    );
    // In a real app: show an in-app banner or update a badge counter provider.
  }

  void _handleMessageOpenedApp(RemoteMessage message) {
    debugPrint('🔔 Notification tapped: ${message.data}');
    // Navigate based on message.data payload (e.g. bookId → book detail page).
    // Example: if (message.data['bookId'] != null) context.go(Routes.bookDetailPath(message.data['bookId']));
    // Navigation requires a BuildContext — wire this up via a global navigator key or a provider.
  }
}
