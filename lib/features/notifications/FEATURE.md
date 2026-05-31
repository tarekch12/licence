# Notifications Feature

## Purpose

Owns in-app notifications, Firebase Messaging, local notifications, and the
notifications screen.

## Folders

- `screens`: notification list UI.
- `services`: Firestore notification records, FCM setup, and local notification
  display.
- `widgets`: currently empty, reserved for notification-specific reusable UI.

## Main Flow

1. Other features call `NotificationService` when an important event happens.
2. Notification data is stored in Firestore.
3. `NotificationsScreen` displays the user's notification list.
4. `PushNotificationService` registers the device token and handles FCM events.

## Depends On

- `core/models/social_models.dart` for notification data.
- `firebase_messaging` and `flutter_local_notifications`.
- `auth/services/auth_service.dart` for the current user when registering push
  notifications.
