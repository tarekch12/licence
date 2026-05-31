# App Data Flow

This file explains how data moves through the app after the feature-first
restructure.

## Startup

1. `main.dart` initializes Flutter bindings, Firebase, push notifications, and
   shared preferences.
2. `JobConnectApp` configures theme, localization, routes, and the first screen.
3. `SessionGate` reads the auth/profile state and decides which flow to show:
   auth, email verification, onboarding, or the main app shell.

## Shared Layers

- `core/models` contains app-wide data shapes used by multiple features.
- `core/providers` contains global Riverpod state such as language, theme, and
  auth state access.
- `core/routes` contains named route constants.
- `core/theme` contains visual theme definitions.
- `core/localization` contains language and string lookup helpers.
- `shared/widgets` contains reusable UI pieces that are not owned by one feature.

## Feature Pattern

Each feature follows the same basic direction:

`screens -> widgets -> services -> Firebase / platform APIs`

- Screens own the page-level state and user actions.
- Widgets render reusable pieces inside the feature.
- Services handle Firebase, storage, maps, push, or other external work.
- Models from `core/models` describe the data passed between layers.

## Auth Flow

`auth/screens` collects login, signup, account type, and email verification input.
`auth/providers/auth_providers.dart` exposes auth state to the app.
`auth/services/auth_service.dart` talks to Firebase Auth and Google Sign-In.

When auth changes, `SessionGate` receives the new state and sends the user to the
correct screen.

## Profile Flow

Profile screens collect candidate, poster, worker, CV, settings, and public
profile data. `profile/services/user_profile_service.dart` reads and writes
Firestore profile documents. `profile/services/storage_service.dart` uploads
files and images.

Profile data is shared with other features through `core/models`, especially
`FirebaseUserProfile` and the social profile models.

## Home Flow

`home/screens/home_feed_screen.dart` renders job posts and feed actions.
`home/services/job_offer_service.dart` creates, updates, and reads job offers.
`home/services/application_service.dart` handles applications and related
notifications.

Home UI uses `post_card.dart`, `image_carousel.dart`, and location widgets from
the location feature.

## Messages Flow

`messages/screens/messages_screen.dart` lists conversations.
`messages/screens/chat_screen.dart` shows a single conversation.
`messages/services/conversation_service.dart` reads/writes conversation and
message data, and asks the notifications feature to create notification records.

## Notifications Flow

`notifications/services/notification_service.dart` stores in-app notifications
in Firestore. `notifications/services/push_notification_service.dart` manages
Firebase Messaging and local notifications.

The home and messages features call notification services when user-visible
events happen.

## Location Flow

`location/widgets/location_autocomplete_field.dart` collects location input.
`location/screens/map_location_picker_screen.dart` lets users pick coordinates.
`location/services/places_service.dart` resolves addresses and suggestions.
`location/services/maps_service.dart` opens map links.

Profile and home depend on this feature for address entry and display.

## Signal Flow

`signal/widgets/signal_button.dart` opens the report dialog.
`signal/widgets/signal_dialog.dart` collects the report reason.
`signal/services/signal_service.dart` saves reports using `SignalModel`.

Signal is intentionally small and reusable because it can appear from public
profile or content surfaces.

## Shell Flow

`shell/screens/app_shell_screen.dart` coordinates the main logged-in experience:
bottom navigation, feed, messages, profile, post details, notifications, and
shared callbacks.

The shell imports other features because it composes them. Feature services
should not depend on the shell.
