# Signal Feature Integration Guide

## Overview
The signal feature has been implemented to allow users to report other users on the platform. This guide explains how to integrate the signal button into the `PublicProfileScreen`.

## Files Created

1. **`lib/models/signal_model.dart`** - Signal data model
   - Contains `Signal` class with Firestore serialization methods

2. **`lib/services/signal_service.dart`** - Business logic for signals
   - `submitSignal()` - Submit a new signal
   - `getUserSignals()` - Fetch signals for a user
   - `hasUserSignaled()` - Check if user already signaled
   - `SignalException` - Custom exception handling

3. **`lib/widgets/signal_button.dart`** - Reusable signal button component
   - `SignalButton` widget - Complete implementation with dialog
   - Handles loading, error states, and duplication prevention
   - Shows "Reported" state after user signals

## Integration Steps

### Step 1: Update Imports in `public_profile_screen.dart`

Add this import at the top of the file:
```dart
import 'package:licence/widgets/signal_button.dart';
```

### Step 2: Add Signal Button to AppBar Actions

In the `SliverAppBar` `actions` property (around line 111), update the code:

**Current code:**
```dart
actions: [
  if (onMessageTap != null)
    Padding(
      padding: const EdgeInsets.only(right: 12),
      child: IconButton(
        onPressed: onMessageTap,
        icon: const Icon(Icons.send_rounded),
      ),
    ),
],
```

**Updated code:**
```dart
actions: [
  SignalButton(
    targetUser: user,
    size: 24,
  ),
  if (onMessageTap != null)
    Padding(
      padding: const EdgeInsets.only(right: 12),
      child: IconButton(
        onPressed: onMessageTap,
        icon: const Icon(Icons.send_rounded),
      ),
    ),
],
```

### Step 3: Add Signal Button Below Send Message Button (Optional)

For better UX, you can also add a labeled signal button below the send message button (around line 335):

**Current code:**
```dart
if (onMessageTap != null) ...[
  const SizedBox(height: 18),
  SizedBox(
    width: double.infinity,
    child: FilledButton.icon(
      onPressed: onMessageTap,
      style: FilledButton.styleFrom(
        backgroundColor: DzColors.primary,
        minimumSize: const Size(double.infinity, 54),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
      ),
      icon: const Icon(Icons.send_rounded),
      label: Text(strings.sendMessage),
    ),
  ),
],
```

**Updated code:**
```dart
if (onMessageTap != null) ...[
  const SizedBox(height: 18),
  SizedBox(
    width: double.infinity,
    child: FilledButton.icon(
      onPressed: onMessageTap,
      style: FilledButton.styleFrom(
        backgroundColor: DzColors.primary,
        minimumSize: const Size(double.infinity, 54),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
      ),
      icon: const Icon(Icons.send_rounded),
      label: Text(strings.sendMessage),
    ),
  ),
],
const SizedBox(height: 12),
SizedBox(
  width: double.infinity,
  child: SignalButton(
    targetUser: user,
    showLabel: true,
  ),
),
```

## Firestore Collection Structure

The signals are stored in a `signals` collection with the following structure:

```
/signals/{signalId}
  ├── id: string (document ID)
  ├── senderId: string (ID of user reporting)
  ├── signaledUserId: string (ID of reported user)
  ├── reason: string (reason for signal, 10-500 chars)
  └── createdAt: timestamp
```

## Features

✅ **Duplicate Prevention** - Users cannot signal the same user twice
✅ **Validation** - Reason must be 10-500 characters
✅ **Self-Reporting Prevention** - Users cannot signal themselves
✅ **Loading States** - Shows loading indicator during submission
✅ **Error Handling** - Displays user-friendly error messages
✅ **Dark Mode Support** - Fully theme-aware colors
✅ **State Management** - Tracks if user has already signaled
✅ **Dialog UX** - Clear, focused dialog for entering reason

## Usage Notes

- The signal button is theme-aware and adapts to light/dark modes
- Users can only signal other users (not themselves)
- The button shows "Reported" state after submission
- Signal submission includes validation of the reason text
- All signals are stored with timestamps for moderation tracking

## API Reference

### SignalService Methods

```dart
// Submit a new signal
Future<void> submitSignal({
  required String senderId,
  required String signaledUserId,
  required String reason,
})

// Get all signals for a user
Future<List<Signal>> getUserSignals(String userId)

// Check if user has already signaled another user
Future<bool> hasUserSignaled(String senderId, String signaledUserId)
```

### SignalButton Widget

```dart
SignalButton(
  targetUser: appUser,        // Required: The user being viewed/signaled
  size: 40,                   // Optional: Icon size (default: 40)
  showLabel: false,           // Optional: Show text label (default: false)
)
```

## Testing

To test the signal feature:

1. Navigate to another user's public profile
2. Click the signal button (flag icon in AppBar or labeled button below Send Message)
3. Enter a reason (minimum 10 characters)
4. Click "Report"
5. Verify the signal is stored in Firestore `signals` collection
6. Try signaling the same user again - you should see "You have already reported this user"

## Localization

Add these strings to your localization files if not already present:
- `reportUser` - Button label
- `reportReason` - Dialog title
- `reportReasonHint` - Text field hint
- `submitReport` - Submit button

You can customize the dialog content by modifying `signal_button.dart`.
