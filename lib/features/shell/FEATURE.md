# Shell Feature

## Purpose

Owns the main logged-in app container, bottom navigation, and cross-feature page
composition.

## Folders

- `screens`: main app shell screen.
- `widgets`: bottom navigation UI.

## Main Flow

1. `SessionGate` opens `AppShellScreen` after auth and onboarding are complete.
2. The shell holds the selected tab and high-level callbacks.
3. It composes home, messages, notifications, profile, post detail, and chat
   screens.
4. It passes shared services and selected models into child screens where needed.

## Depends On

- Most feature screens and services, because the shell composes the app.
- `core/routes`, `core/models`, `core/theme`, and language providers.
- `shared/widgets` for shell-level form controls.

## Rule Of Thumb

The shell may depend on features. Features should avoid depending on the shell.
