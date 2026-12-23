import 'dart:async';

import 'package:aarongonzales01/constants/app_constants.dart';
import 'package:aarongonzales01/features/notifications/data/notifications_api.dart';
import 'package:aarongonzales01/features/notifications/presentation/notifications_screen.dart';
import 'package:aarongonzales01/helpers/di.dart';
import 'package:aarongonzales01/helpers/navigation_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Push notifications and the unread badge.
///
/// Push works only when Firebase started (see main.dart). Without it the app
/// still shows the in-app notification list; nothing here throws.
///
/// This uses FCM registration tokens (getToken/onTokenRefresh/deleteToken).
/// firebase_messaging 17 deprecates them in favour of installation IDs for
/// "direct send", but the backend's FCM library sends to registration
/// tokens, so moving needs a matching backend change.
// ignore_for_file: deprecated_member_use
final class PushNotifications {
  PushNotifications._();

  /// Unread notifications for the bell badge on both home screens.
  static final ValueNotifier<int> unreadCount = ValueNotifier<int>(0);

  static bool _listening = false;
  static bool _openWhenSignedIn = false;

  static bool get _firebaseReady {
    try {
      return Firebase.apps.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  static bool get _signedIn => appData.read(kKeyIsLoggedIn) == true;

  /// Called once at startup, after Firebase.
  static Future<void> start() async {
    if (!_firebaseReady || _listening) return;
    _listening = true;
    final messaging = FirebaseMessaging.instance;

    // iOS shows the banner itself while the app is open; Android does not,
    // so _showInApp covers that case.
    await messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );
    FirebaseMessaging.onMessage.listen(_showInApp);
    FirebaseMessaging.onMessageOpenedApp.listen((_) => _openList());
    messaging.onTokenRefresh.listen(_register);

    // The app was launched by tapping a notification.
    if (await messaging.getInitialMessage() != null) _openWhenSignedIn = true;
  }

  /// Called when a signed-in home screen opens: asks for permission once,
  /// links this phone to the sign-in, and loads the unread count.
  static Future<void> onSignedIn() async {
    unawaited(refreshUnreadCount());
    if (_firebaseReady) {
      try {
        final messaging = FirebaseMessaging.instance;
        await messaging.requestPermission();
        final token = await messaging.getToken();
        if (token != null) await _register(token);
      } catch (error) {
        // No APNs token yet on iOS, or Play services missing. Push stays off;
        // the in-app list still works.
        debugPrint('Push registration skipped: ${error.runtimeType}');
      }
    }
    if (_openWhenSignedIn) {
      _openWhenSignedIn = false;
      _openList();
    }
  }

  static Future<void> refreshUnreadCount() async {
    if (!_signedIn) return;
    try {
      final page = await NotificationsApi.instance.fetch(perPage: 1);
      unreadCount.value = page.unreadCount;
    } catch (_) {
      // Keep the last known count when offline.
    }
  }

  /// Stops pushes for the signed-out user reaching this phone, even if the
  /// logout request never reached the server.
  static Future<void> onSignedOut() async {
    unreadCount.value = 0;
    if (!_firebaseReady) return;
    try {
      await FirebaseMessaging.instance.deleteToken();
    } catch (_) {
      // Best effort.
    }
  }

  static Future<void> _register(String token) async {
    if (!_signedIn) return;
    try {
      await NotificationsApi.instance.registerPushToken(token);
    } catch (_) {
      // Retried on the next app open or token refresh.
    }
  }

  static void _showInApp(RemoteMessage message) {
    unawaited(refreshUnreadCount());
    if (defaultTargetPlatform != TargetPlatform.android) return;

    final title = message.notification?.title ?? '';
    final body = message.notification?.body ?? '';
    if (title.isEmpty && body.isEmpty) return;

    Get.snackbar(
      title,
      body,
      snackPosition: SnackPosition.TOP,
      backgroundColor: const Color(0xFF13222E),
      colorText: Colors.white,
      margin: const EdgeInsets.all(12),
      duration: const Duration(seconds: 4),
      icon: const Icon(Icons.notifications_rounded, color: Color(0xFF2490FF)),
      onTap: (_) => _openList(),
    );
  }

  static void _openList() {
    if (!_signedIn) return;
    final navigator = NavigationService.navigatorKey.currentState;
    if (navigator == null) {
      _openWhenSignedIn = true;
      return;
    }
    navigator.push(
      MaterialPageRoute<void>(builder: (_) => const NotificationsScreen()),
    );
  }
}
