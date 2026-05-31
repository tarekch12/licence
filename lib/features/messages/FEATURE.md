# Messages Feature

## Purpose

Owns conversation lists, chat screens, message sending, and conversation data.

## Folders

- `screens`: messages list and single chat screen.
- `services`: Firestore conversation and message operations.
- `widgets`: conversation list item UI.

## Main Flow

1. Messages screen asks `ConversationService` for user conversations.
2. The service maps Firestore data into `FirestoreConversation` and social
   models.
3. Selecting a conversation opens `ChatScreen`.
4. Sending a message writes through `ConversationService`.
5. Message events can create notification records.

## Depends On

- `core/models` for conversations and user-facing social data.
- `core/providers/language_providers.dart` for text.
- `notifications/services/notification_service.dart` for message notifications.
- `profile/services/user_profile_service.dart` for participant profile details.
