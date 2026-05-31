import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:khadamati/core/models/signal_model.dart';

class SignalService {
  SignalService._();

  static final SignalService _instance = SignalService._();

  static SignalService get instance => _instance;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static const String _signalsCollection = 'signals';

  String _signalId({
    required String senderId,
    required String signaledUserId,
  }) {
    final encodedSenderId = base64Url.encode(utf8.encode(senderId));
    final encodedSignaledUserId = base64Url.encode(utf8.encode(signaledUserId));
    return '${encodedSenderId}_$encodedSignaledUserId';
  }

  /// Submit a signal (report) for a user
  Future<void> submitSignal({
    required String senderId,
    required String signaledUserId,
    required String reason,
  }) async {
    if (senderId == signaledUserId) {
      throw SignalException('You cannot signal yourself');
    }

    if (reason.trim().isEmpty) {
      throw SignalException('Reason cannot be empty');
    }

    if (reason.trim().length < 10) {
      throw SignalException('Reason must be at least 10 characters');
    }

    final signalId = _signalId(
      senderId: senderId,
      signaledUserId: signaledUserId,
    );
    final signalRef = _firestore.collection(_signalsCollection).doc(signalId);

    final signal = Signal(
      id: signalId,
      senderId: senderId,
      signaledUserId: signaledUserId,
      reason: reason.trim(),
      createdAt: DateTime.now(),
    );

    try {
      await _firestore.runTransaction((transaction) async {
        final existingSignal = await transaction.get(signalRef);
        if (existingSignal.exists) {
          throw const SignalException('You have already reported this user');
        }

        transaction.set(signalRef, signal.toFirestore());
      });
    } on FirebaseException catch (e) {
      throw SignalException('Failed to submit signal: ${e.message}');
    } on SignalException {
      rethrow;
    } catch (e) {
      throw SignalException('An unexpected error occurred');
    }
  }

  /// Get all signals for a specific user
  Future<List<Signal>> getUserSignals(String userId) async {
    try {
      final snapshot = await _firestore
          .collection(_signalsCollection)
          .where('signaledUserId', isEqualTo: userId)
          .get();

      return snapshot.docs
          .map((doc) => Signal.fromFirestore(doc.data()))
          .toList();
    } on FirebaseException catch (e) {
      throw SignalException('Failed to fetch signals: ${e.message}');
    } catch (e) {
      throw SignalException('An unexpected error occurred');
    }
  }

  /// Check if a user has already signaled another user
  Future<bool> hasUserSignaled(String senderId, String signaledUserId) async {
    try {
      final signalId = _signalId(
        senderId: senderId,
        signaledUserId: signaledUserId,
      );
      final snapshot = await _firestore
          .collection(_signalsCollection)
          .doc(signalId)
          .get();

      return snapshot.exists;
    } catch (e) {
      return false;
    }
  }
}

class SignalException implements Exception {
  const SignalException(this.message);

  final String message;

  @override
  String toString() => message;
}
