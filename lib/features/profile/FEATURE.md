# Profile Feature

## Purpose

Owns onboarding profiles, current user profile, public profile, worker CV,
profile settings, user files, and profile persistence.

## Folders

- `screens`: candidate, poster, worker category, worker CV, public profile,
  current profile, and settings pages.
- `services`: Firestore profile data and Firebase Storage uploads.
- `widgets`: profile header and rating display.

## Main Flow

1. Onboarding screens collect profile details after auth.
2. `UserProfileService` saves profile data to Firestore.
3. `StorageService` uploads images, documents, and CV files.
4. Current/public profile screens read profile models and render them.
5. Settings screen updates theme/language preferences through core providers.

## Depends On

- `core/models` for account flow and profile shapes.
- `auth/services/auth_service.dart` for the current user.
- `location` feature for address selection and map links.
- `signal` feature when public profiles can be reported.
- `shared/widgets` for common inputs and language controls.
