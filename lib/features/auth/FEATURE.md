# Auth Feature

## Purpose

Owns sign in, sign up, Google authentication, email verification, and account
type selection.

## Folders

- `screens`: login/signup choices, auth form, account type, verify email.
- `services`: Firebase Auth and Google Sign-In calls.
- `providers`: Riverpod auth state and profile-aware auth helpers.
- `widgets`: auth-only UI pieces such as the auth shell and Google icon.

## Main Flow

1. User opens an auth screen.
2. Screen calls `AuthService` directly or through `auth_providers`.
3. Firebase Auth returns the user/session state.
4. `SessionGate` reacts and sends the user to verification, onboarding, or the
   app shell.

## Depends On

- `core/models` for app flow and user profile types.
- `core/providers/language_providers.dart` for translated UI strings.
- `core/routes/app_routes.dart` for navigation names.
- `profile/services/user_profile_service.dart` when auth needs profile data.
