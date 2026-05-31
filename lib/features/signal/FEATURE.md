# Signal Feature

## Purpose

Owns user reporting: report button, report dialog, and report persistence.

## Folders

- `services`: report creation and storage.
- `widgets`: report button and dialog.

## Main Flow

1. A screen renders `SignalButton` for reportable content or users.
2. `SignalButton` opens `SignalDialog`.
3. The dialog collects a report reason.
4. `SignalService` saves the report using `SignalModel`.

## Depends On

- `core/models/signal_model.dart` for report data.
- `core/models/social_models.dart` when reporting a profile or social item.
- `auth/services/auth_service.dart` for the current reporter.
