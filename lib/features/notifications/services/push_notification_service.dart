import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:khadamati/firebase_options.dart';
import 'package:khadamati/features/auth/services/auth_service.dart';

const String _notificationChannelId = 'khadamati_notifications';
const String _notificationChannelName = 'Licencie Notifications';
const String _notificationChannelDescription =
    'Notifications for new messages and app updates.';

final FlutterLocalNotificationsPlugin _localNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

class PushNotificationService {
  PushNotificationService._();

  static final PushNotificationService instance = PushNotificationService._();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  bool _initialized = false;

  String? _currentUserId;
  String? _fcmToken;

  Future<void> initialize() async {
    if (_initialized) {
      return;
    }

    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    await _initializeLocalNotifications();

    // Request notification permission (Android 13+, iOS, macOS)
    await _messaging.requestPermission(alert: true, badge: true, sound: true);

    await _messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    FirebaseMessaging.onMessage.listen(_handleRemoteMessage);

    FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageOpenedApp);

    FirebaseMessaging.instance.getInitialMessage().then((message) {
      if (message != null) {
        _handleMessageOpenedApp(message);
      }
    });

    FirebaseMessaging.instance.onTokenRefresh.listen((token) async {
      _fcmToken = token;

      if (_currentUserId != null) {
        await _registerTokenForUser(_currentUserId!, token);
      }
    });

    _fcmToken = await _messaging.getToken();

    debugPrint('FCM TOKEN: $_fcmToken');

    _bindAuthState();

    _initialized = true;
  }

  void _bindAuthState() {
    AuthService.instance.authStateChanges().listen((user) async {
      if (user == null) {
        _currentUserId = null;
        return;
      }

      _currentUserId = user.uid;

      if (_fcmToken != null) {
        await _registerTokenForUser(user.uid, _fcmToken!);
      }
    });
  }

  Future<void> _initializeLocalNotifications() async {
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    const darwinSettings = DarwinInitializationSettings();

    const initializationSettings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
      macOS: darwinSettings,
    );

    await _localNotificationsPlugin.initialize(
      settings: initializationSettings,
    );
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      const AndroidNotificationChannel channel = AndroidNotificationChannel(
        _notificationChannelId,
        _notificationChannelName,
        description: _notificationChannelDescription,
        importance: Importance.high,
      );

      await _localNotificationsPlugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.createNotificationChannel(channel);
    }
  }

  Future<void> _handleRemoteMessage(RemoteMessage message) async {
    if (message.notification == null) {
      return;
    }

    await _showLocalNotification(message);
  }

  void _handleMessageOpenedApp(RemoteMessage message) {
    debugPrint('Notification clicked: ${message.notification?.title}');

    // Add navigation/deep-link logic here later if needed.
  }

  Future<void> _showLocalNotification(RemoteMessage message) async {
    final notification = message.notification;

    if (notification == null) {
      return;
    }

    const androidDetails = AndroidNotificationDetails(
      _notificationChannelId,
      _notificationChannelName,
      channelDescription: _notificationChannelDescription,
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      icon: '@mipmap/ic_launcher',
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotificationsPlugin.show(
      id: message.hashCode,
      title: notification.title,
      body: notification.body,
      notificationDetails: notificationDetails,
      payload: message.data['conversationId'] as String?,
    );
  }

  Future<void> _registerTokenForUser(String userId, String token) async {
    if (userId.trim().isEmpty || token.trim().isEmpty) {
      return;
    }

    try {
      await FirebaseFirestore.instance.collection('users').doc(userId).set({
        'notificationTokens': FieldValue.arrayUnion([token]),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Failed to register FCM token: $e');
    }
  }

  Future<void> removeCurrentToken() async {
    final userId = _currentUserId;
    final token = _fcmToken;

    if (userId == null || token == null || token.trim().isEmpty) {
      return;
    }

    try {
      await FirebaseFirestore.instance.collection('users').doc(userId).update({
        'notificationTokens': FieldValue.arrayRemove([token]),
      });
    } catch (e) {
      debugPrint('Failed to remove FCM token: $e');
    }
  }
}
