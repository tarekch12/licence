import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:khadamati/core/models/social_models.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  CollectionReference<Map<String, dynamic>> _notifications(String userId) =>
      FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('notifications');

  Future<void> tryCreateMessageNotification({
    required String receiverId,
    required String senderName,
    required String messagePreview,
    String? conversationId,
    String? senderId,
  }) async {
    try {
      await createMessageNotification(
        receiverId: receiverId,
        senderName: senderName,
        messagePreview: messagePreview,
        conversationId: conversationId,
        senderId: senderId,
      );
    } catch (_) {}
  }

  Future<void> tryCreateApplicationStatusNotification({
    required String applicantId,
    required String employerName,
    required String offerTitle,
    required String status,
  }) async {
    try {
      await createApplicationStatusNotification(
        applicantId: applicantId,
        employerName: employerName,
        offerTitle: offerTitle,
        status: status,
      );
    } catch (_) {}
  }

  Future<void> tryCreateNewApplicationNotification({
    required String employerId,
    required String applicantName,
    required String offerTitle,
  }) async {
    try {
      await createNewApplicationNotification(
        employerId: employerId,
        applicantName: applicantName,
        offerTitle: offerTitle,
      );
    } catch (_) {}
  }

  Stream<List<AppNotificationItem>> watchNotifications(String userId) {
    if (userId.trim().isEmpty) {
      return Stream.value(const <AppNotificationItem>[]);
    }

    return _notifications(userId).snapshots().map((snapshot) {
      final docs = snapshot.docs.toList()
        ..sort(
          (left, right) => ((right.data()['createdAtMs'] as num?)?.toInt() ?? 0)
              .compareTo(((left.data()['createdAtMs'] as num?)?.toInt() ?? 0)),
        );

      final items = docs.map(_mapNotification).toList(growable: false);
      return List<AppNotificationItem>.unmodifiable(items);
    });
  }

  Future<void> markAllRead(String userId) async {
    if (userId.trim().isEmpty) {
      return;
    }

    final snapshot = await _notifications(
      userId,
    ).where('isRead', isEqualTo: false).get();

    if (snapshot.docs.isEmpty) {
      return;
    }

    final batch = FirebaseFirestore.instance.batch();
    for (final doc in snapshot.docs) {
      batch.update(doc.reference, {'isRead': true});
    }
    await batch.commit();
  }

  Future<void> createMessageNotification({
    required String receiverId,
    required String senderName,
    required String messagePreview,
    String? conversationId,
    String? senderId,
  }) async {
    final normalizedSender = senderName.trim().isEmpty
        ? 'Someone'
        : senderName.trim();
    final preview = messagePreview.trim();
    await _createNotification(
      userId: receiverId,
      type: NotificationType.message,
      title: 'New message',
      subtitle: preview.isEmpty
          ? '$normalizedSender sent you a message.'
          : '$normalizedSender: $preview',
      data: {
        if (conversationId?.trim().isNotEmpty ?? false)
          'conversationId': conversationId!.trim(),
        if (senderId?.trim().isNotEmpty ?? false) 'senderId': senderId!.trim(),
      },
    );
  }

  Future<void> createApplicationStatusNotification({
    required String applicantId,
    required String employerName,
    required String offerTitle,
    required String status,
  }) async {
    final normalizedEmployer = employerName.trim().isEmpty
        ? 'Employer'
        : employerName.trim();
    final normalizedOffer = offerTitle.trim();
    await _createNotification(
      userId: applicantId,
      type: NotificationType.application,
      title: 'Application update',
      subtitle: '$normalizedEmployer marked "$normalizedOffer" as $status.',
      data: {'status': status.trim()},
    );
  }

  Future<void> createNewApplicationNotification({
    required String employerId,
    required String applicantName,
    required String offerTitle,
  }) async {
    final normalizedApplicant = applicantName.trim().isEmpty
        ? 'A worker'
        : applicantName.trim();
    await _createNotification(
      userId: employerId,
      type: NotificationType.application,
      title: 'New application',
      subtitle: '$normalizedApplicant applied for "$offerTitle".',
    );
  }

  Future<void> _createNotification({
    required String userId,
    required NotificationType type,
    required String title,
    required String subtitle,
    Map<String, String> data = const {},
  }) async {
    if (userId.trim().isEmpty) {
      return;
    }

    final nowMs = DateTime.now().millisecondsSinceEpoch;
    await _notifications(userId).add({
      'type': _typeToStorage(type),
      'title': title.trim(),
      'subtitle': subtitle.trim(),
      'isRead': false,
      'createdAt': FieldValue.serverTimestamp(),
      'createdAtMs': nowMs,
      'pushSent': false,
      if (data.isNotEmpty) 'data': data,
    });
  }

  AppNotificationItem _mapNotification(
    QueryDocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final data = snapshot.data();
    return AppNotificationItem(
      id: snapshot.id,
      type: _typeFromStorage((data['type'] as String? ?? '').trim()),
      title: (data['title'] as String? ?? '').trim(),
      subtitle: (data['subtitle'] as String? ?? '').trim(),
      timeLabel: _timeLabelFromMs((data['createdAtMs'] as num?)?.toInt()),
      isRead: data['isRead'] as bool? ?? false,
    );
  }

  String _timeLabelFromMs(int? createdAtMs) {
    if (createdAtMs == null) {
      return 'Now';
    }

    final diff = DateTime.now().millisecondsSinceEpoch - createdAtMs;
    if (diff < 60000) {
      return 'Now';
    }

    final minutes = diff ~/ 60000;
    if (minutes < 60) {
      return '${minutes}m';
    }

    final hours = diff ~/ 3600000;
    if (hours < 24) {
      return '${hours}h';
    }

    final days = diff ~/ 86400000;
    if (days < 7) {
      return '${days}d';
    }

    final weeks = diff ~/ (86400000 * 7);
    return '${weeks}w';
  }

  String _typeToStorage(NotificationType type) {
    switch (type) {
      case NotificationType.message:
        return 'message';
      case NotificationType.like:
        return 'like';
      case NotificationType.comment:
        return 'comment';
      case NotificationType.rating:
        return 'rating';
      case NotificationType.jobMatch:
        return 'jobMatch';
      case NotificationType.application:
        return 'application';
    }
  }

  NotificationType _typeFromStorage(String value) {
    switch (value) {
      case 'message':
        return NotificationType.message;
      case 'like':
        return NotificationType.like;
      case 'comment':
        return NotificationType.comment;
      case 'rating':
        return NotificationType.rating;
      case 'jobMatch':
        return NotificationType.jobMatch;
      case 'application':
        return NotificationType.application;
      default:
        return NotificationType.message;
    }
  }
}
