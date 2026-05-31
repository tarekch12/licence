# Home Feature

## Purpose

Owns the feed, job offer display, post details, job applications, and post UI.

## Folders

- `screens`: feed and post detail pages.
- `services`: job offer and application Firestore operations.
- `widgets`: post cards, image carousel, and feed notification icon.

## Main Flow

1. Feed screen asks `JobOfferService` for job offers.
2. Job offers are converted into `core/models` objects.
3. `PostCard` renders each item and exposes actions.
4. Application actions call `ApplicationService`.
5. Application events can create notifications through the notifications feature.

## Depends On

- `core/models` for posts, applications, and account flow.
- `core/providers/language_providers.dart` for text.
- `core/theme/app_theme.dart` for styling.
- `location` feature for map/address display.
- `notifications` feature for application notifications.
