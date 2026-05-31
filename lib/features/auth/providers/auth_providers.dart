import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khadamati/core/models/firebase_user_profile.dart';
import 'package:khadamati/features/auth/services/auth_service.dart';
import 'package:khadamati/features/profile/services/user_profile_service.dart';

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService.instance;
});

final userProfileServiceProvider = Provider<UserProfileService>((ref) {
  return UserProfileService.instance;
});

final authStateChangesProvider = StreamProvider<User?>((ref) {
  return ref.watch(authServiceProvider).authStateChanges();
});

final currentUserProvider = Provider<User?>((ref) {
  return ref.watch(authStateChangesProvider).valueOrNull;
});

final userProfileProvider = StreamProvider.family<FirebaseUserProfile?, String>(
  (ref, uid) {
    return ref.watch(userProfileServiceProvider).watchProfile(uid);
  },
);

final authControllerProvider = AsyncNotifierProvider<AuthController, void>(
  AuthController.new,
);

enum VerifyEmailAction { refresh, resend, signOut }

final verifyEmailActionProvider = StateProvider.autoDispose<VerifyEmailAction?>(
  (ref) {
    return null;
  },
);

class AuthController extends AsyncNotifier<void> {
  AuthService get _authService => ref.read(authServiceProvider);

  @override
  FutureOr<void> build() {}

  Future<void> signIn({required String email, required String password}) async {
    state = const AsyncLoading();

    try {
      await _authService.signIn(email: email, password: password);
      state = const AsyncData(null);
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      rethrow;
    }
  }

  Future<void> signInWithGoogle() async {
    state = const AsyncLoading();

    try {
      await _authService.signInWithGoogle();
      state = const AsyncData(null);
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      rethrow;
    }
  }

  Future<String?> signUp({
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();

    try {
      await _authService.signUp(email: email, password: password);

      String? verificationWarning;
      try {
        await _authService.sendEmailVerification();
      } catch (error) {
        verificationWarning = _authService.mapException(error);
      }

      state = const AsyncData(null);
      return verificationWarning;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      rethrow;
    }
  }

  Future<void> sendPasswordReset(String email) async {
    state = const AsyncLoading();

    try {
      await _authService.sendPasswordResetEmail(email);
      state = const AsyncData(null);
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      rethrow;
    }
  }

  Future<bool> refreshCurrentUserVerification() async {
    state = const AsyncLoading();

    try {
      final user = await _authService.reloadCurrentUser();
      state = const AsyncData(null);
      return user?.emailVerified ?? false;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      rethrow;
    }
  }

  Future<void> resendEmailVerification() async {
    state = const AsyncLoading();

    try {
      await _authService.sendEmailVerification();
      state = const AsyncData(null);
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      rethrow;
    }
  }

  Future<void> signOut() async {
    state = const AsyncLoading();

    try {
      await _authService.signOut();
      state = const AsyncData(null);
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      rethrow;
    }
  }
}
