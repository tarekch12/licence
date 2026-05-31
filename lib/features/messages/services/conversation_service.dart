import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:khadamati/core/models/app_flow.dart';
import 'package:khadamati/core/models/firebase_user_profile.dart';
import 'package:khadamati/core/models/firestore_conversation.dart';
import 'package:khadamati/core/models/social_models.dart';
import 'package:khadamati/features/notifications/services/notification_service.dart';
import 'package:khadamati/features/profile/services/user_profile_service.dart';

class ConversationService {
  ConversationService._();

  static final ConversationService instance = ConversationService._();

  CollectionReference<Map<String, dynamic>> get _conversations =>
      FirebaseFirestore.instance.collection('conversations');

  Stream<List<FirestoreConversation>> watchConversations(String currentUserId) {
    if (currentUserId.trim().isEmpty) {
      return Stream.value(const <FirestoreConversation>[]);
    }

    return _conversations
        .where('participantIds', arrayContains: currentUserId)
        .snapshots()
        .asyncMap((snapshot) async {
          final items = await Future.wait(
            snapshot.docs.map((doc) => _mapConversation(doc, currentUserId)),
          );

          final conversations =
              items.whereType<FirestoreConversation>().toList()..sort(
                (left, right) =>
                    (right.lastMessageAt?.millisecondsSinceEpoch ?? 0)
                        .compareTo(
                          left.lastMessageAt?.millisecondsSinceEpoch ?? 0,
                        ),
              );
          return List<FirestoreConversation>.unmodifiable(conversations);
        });
  }

  Stream<List<ChatMessage>> watchMessages(
    String conversationId,
    String currentUserId,
  ) {
    return _conversations
        .doc(conversationId)
        .collection('messages')
        .snapshots()
        .map((snapshot) {
          final messages =
              snapshot.docs
                  .map((doc) => _mapMessage(doc, currentUserId))
                  .whereType<ChatMessage>()
                  .toList()
                ..sort((left, right) => left.sentAt.compareTo(right.sentAt));
          return List<ChatMessage>.unmodifiable(messages);
        });
  }

  Future<String> ensureConversation({
    required AppUser currentUser,
    required AppUser peer,
  }) async {
    final snapshot = await _conversations
        .where('participantIds', arrayContains: currentUser.id)
        .get();

    for (final doc in snapshot.docs) {
      final ids = _stringList(doc.data()['participantIds']);
      if (ids.contains(peer.id)) {
        return doc.id;
      }
    }

    final createdAtMs = DateTime.now().millisecondsSinceEpoch;
    final doc = _conversations.doc();
    await doc.set({
      'participantIds': <String>[currentUser.id, peer.id],
      'participantNames': <String, String>{
        currentUser.id: currentUser.name,
        peer.id: peer.name,
      },
      'participantAvatarUrls': <String, String>{
        currentUser.id: currentUser.avatarUrl,
        peer.id: peer.avatarUrl,
      },
      'participantLocations': <String, String>{
        currentUser.id: currentUser.location,
        peer.id: peer.location,
      },
      'participantAccountTypes': <String, String>{
        currentUser.id: accountTypeToStorage(currentUser.role),
        peer.id: accountTypeToStorage(peer.role),
      },
      'participantAges': <String, int>{
        currentUser.id: currentUser.age,
        peer.id: peer.age,
      },
      'participantSkills': <String, List<String>>{
        currentUser.id: currentUser.skills,
        peer.id: peer.skills,
      },
      'participantCategories': <String, List<String>>{
        currentUser.id: currentUser.categories,
        peer.id: peer.categories,
      },
      'participantExperience': <String, String>{
        currentUser.id: currentUser.experience,
        peer.id: peer.experience,
      },
      'unreadCounts': <String, int>{currentUser.id: 0, peer.id: 0},
      'onlineStatuses': <String, bool>{currentUser.id: true, peer.id: false},
      'lastMessage': '',
      'lastMessageAtMs': createdAtMs,
      'updatedAtMs': createdAtMs,
      'createdAtMs': createdAtMs,
    });
    return doc.id;
  }

  Future<void> sendMessage({
    required String conversationId,
    required AppUser currentUser,
    required AppUser peer,
    required String text,
  }) async {
    final normalizedText = text.trim();
    if (normalizedText.isEmpty) {
      return;
    }

    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final conversationRef = _conversations.doc(conversationId);
    final messageRef = conversationRef.collection('messages').doc();
    final batch = FirebaseFirestore.instance.batch();

    batch.set(messageRef, {
      'text': normalizedText,
      'senderId': currentUser.id,
      'receiverId': peer.id,
      'sentAt': FieldValue.serverTimestamp(),
      'sentAtMs': nowMs,
    });

    batch.set(conversationRef, {
      'participantIds': <String>[currentUser.id, peer.id],
      'participantNames': <String, String>{
        currentUser.id: currentUser.name,
        peer.id: peer.name,
      },
      'participantAvatarUrls': <String, String>{
        currentUser.id: currentUser.avatarUrl,
        peer.id: peer.avatarUrl,
      },
      'participantLocations': <String, String>{
        currentUser.id: currentUser.location,
        peer.id: peer.location,
      },
      'participantAccountTypes': <String, String>{
        currentUser.id: accountTypeToStorage(currentUser.role),
        peer.id: accountTypeToStorage(peer.role),
      },
      'participantAges': <String, int>{
        currentUser.id: currentUser.age,
        peer.id: peer.age,
      },
      'participantSkills': <String, List<String>>{
        currentUser.id: currentUser.skills,
        peer.id: peer.skills,
      },
      'participantCategories': <String, List<String>>{
        currentUser.id: currentUser.categories,
        peer.id: peer.categories,
      },
      'participantExperience': <String, String>{
        currentUser.id: currentUser.experience,
        peer.id: peer.experience,
      },
      'lastMessage': normalizedText,
      'lastSenderId': currentUser.id,
      'lastMessageAt': FieldValue.serverTimestamp(),
      'lastMessageAtMs': nowMs,
      'updatedAtMs': nowMs,
    }, SetOptions(merge: true));

    await batch.commit();

    await conversationRef.update({
      'unreadCounts.${currentUser.id}': 0,
      'unreadCounts.${peer.id}': FieldValue.increment(1),
    });

    await NotificationService.instance.tryCreateMessageNotification(
      receiverId: peer.id,
      senderName: currentUser.name,
      messagePreview: normalizedText,
      conversationId: conversationId,
      senderId: currentUser.id,
    );
  }

  Future<void> markConversationRead({
    required String conversationId,
    required String currentUserId,
  }) async {
    if (conversationId.trim().isEmpty || currentUserId.trim().isEmpty) {
      return;
    }

    try {
      await _conversations.doc(conversationId).update({
        'unreadCounts.$currentUserId': 0,
      });
    } catch (_) {}
  }

  Future<FirestoreConversation?> _mapConversation(
    QueryDocumentSnapshot<Map<String, dynamic>> snapshot,
    String currentUserId,
  ) async {
    final data = snapshot.data();
    final ids = _stringList(data['participantIds']);
    final peerId = ids.firstWhere(
      (id) => id != currentUserId,
      orElse: () => (data['peerId'] as String? ?? '').trim(),
    );

    if (peerId.isEmpty) {
      return null;
    }

    final names = _stringMap(data['participantNames']);
    final avatars = _stringMap(data['participantAvatarUrls']);
    final locations = _stringMap(data['participantLocations']);
    final experiences = _stringMap(data['participantExperience']);
    final accountTypes = _stringMap(data['participantAccountTypes']);
    final unreadCounts = _mapOf(data['unreadCounts']);
    final onlineStatuses = _mapOf(data['onlineStatuses']);
    final ageMap = _mapOf(data['participantAges']);
    final skillsMap = _mapOf(data['participantSkills']);
    final categoriesMap = _mapOf(data['participantCategories']);
    final participants = _mapOf(data['participants']);
    final peerData = participants[peerId];
    final peerMap = peerData is Map
        ? Map<String, dynamic>.from(peerData)
        : const <String, dynamic>{};

    FirebaseUserProfile? profile;
    if ((names[peerId] ?? '').isEmpty ||
        (avatars[peerId] ?? '').isEmpty ||
        (locations[peerId] ?? '').isEmpty) {
      profile = await UserProfileService.instance.fetchProfile(peerId);
    }

    final role =
        accountTypeFromStorage(
          _firstNonEmpty(
            accountTypes[peerId],
            peerMap['accountType'] as String?,
            profile == null ? null : accountTypeToStorage(profile.accountType),
          ),
        ) ??
        (profile?.accountType ?? AccountType.candidate);

    final name = _firstNonEmpty(
      names[peerId],
      peerMap['name'] as String?,
      peerMap['displayName'] as String?,
      profile?.displayName,
      profile?.companyName,
      profile?.contactName,
      'Unknown user',
    );
    final avatarUrl = _firstNonEmpty(
      avatars[peerId],
      peerMap['avatarUrl'] as String?,
      profile?.avatarUrl,
    );
    final location = _firstNonEmpty(
      locations[peerId],
      peerMap['location'] as String?,
      profile?.location,
    );
    final experience = _firstNonEmpty(
      experiences[peerId],
      peerMap['experience'] as String?,
      profile?.experience,
      role == AccountType.poster ? 'Employer account' : 'Professional',
    );
    final age = _intFromAny(ageMap[peerId], peerMap['age'], profile?.age) ?? 0;
    final skills = _stringList(
      skillsMap[peerId] ??
          peerMap['skills'] ??
          (profile == null
              ? const <String>[]
              : (profile.domain.isEmpty
                    ? profile.categories
                    : <String>[profile.domain])),
    );
    final categories = _stringList(
      categoriesMap[peerId] ?? peerMap['categories'] ?? profile?.categories,
    );

    return FirestoreConversation(
      id: snapshot.id,
      peer: AppUser(
        id: peerId,
        name: name,
        role: role,
        avatarUrl: avatarUrl,
        location: location,
        skills: skills,
        experience: experience,
        age: age,
        averageRating: _doubleFromAny(peerMap['averageRating']) ?? 0,
        ratingCount: _intFromAny(peerMap['ratingCount']) ?? 0,
        completedJobs: _intFromAny(peerMap['completedJobs']) ?? 0,
        categories: categories,
        cvFile: profile?.cvFile,
      ),
      lastMessage: _firstNonEmpty(
        data['lastMessage'] as String?,
        peerMap['lastMessage'] as String?,
      ),
      lastMessageAt: _dateTimeFromAny(
        data['lastMessageAt'],
        data['lastMessageAtMs'],
        data['updatedAt'],
        data['updatedAtMs'],
        data['createdAt'],
        data['createdAtMs'],
      ),
      unreadCount:
          _intFromAny(unreadCounts[currentUserId], data['unreadCount']) ?? 0,
      isPeerOnline:
          _boolFromAny(onlineStatuses[peerId], peerMap['isOnline']) ?? false,
    );
  }

  ChatMessage? _mapMessage(
    QueryDocumentSnapshot<Map<String, dynamic>> snapshot,
    String currentUserId,
  ) {
    final data = snapshot.data();
    final text = (data['text'] as String? ?? '').trim();
    if (text.isEmpty) {
      return null;
    }

    final senderId = (data['senderId'] as String? ?? '').trim();
    final sentAt =
        _dateTimeFromAny(data['sentAt'], data['sentAtMs'], data['createdAt']) ??
        DateTime.fromMillisecondsSinceEpoch(0);

    return ChatMessage(
      id: snapshot.id,
      text: text,
      sentAt: sentAt,
      isMine: senderId == currentUserId,
    );
  }

  List<String> _stringList(Object? raw) {
    if (raw is List) {
      return raw
          .whereType<String>()
          .map((value) => value.trim())
          .where((value) => value.isNotEmpty)
          .toList(growable: false);
    }
    return const <String>[];
  }

  Map<String, dynamic> _mapOf(Object? raw) {
    if (raw is Map) {
      return raw.map((key, value) => MapEntry(key.toString(), value));
    }
    return const <String, dynamic>{};
  }

  Map<String, String> _stringMap(Object? raw) {
    return _mapOf(raw).map(
      (key, value) => MapEntry(
        key,
        value is String ? value.trim() : value.toString().trim(),
      ),
    );
  }

  String _firstNonEmpty(
    String? a, [
    String? b,
    String? c,
    String? d,
    String? e,
    String? f,
    String? g,
  ]) {
    final values = <String?>[a, b, c, d, e, f, g];
    for (final value in values) {
      if (value != null && value.trim().isNotEmpty) {
        return value.trim();
      }
    }
    return '';
  }

  int? _intFromAny([Object? a, Object? b, Object? c]) {
    for (final value in <Object?>[a, b, c]) {
      if (value is int) {
        return value;
      }
      if (value is num) {
        return value.toInt();
      }
      if (value is String) {
        final parsed = int.tryParse(value.trim());
        if (parsed != null) {
          return parsed;
        }
      }
    }
    return null;
  }

  double? _doubleFromAny([Object? a, Object? b]) {
    for (final value in <Object?>[a, b]) {
      if (value is double) {
        return value;
      }
      if (value is num) {
        return value.toDouble();
      }
      if (value is String) {
        final parsed = double.tryParse(value.trim());
        if (parsed != null) {
          return parsed;
        }
      }
    }
    return null;
  }

  bool? _boolFromAny([Object? a, Object? b]) {
    for (final value in <Object?>[a, b]) {
      if (value is bool) {
        return value;
      }
      if (value is String) {
        if (value == 'true') {
          return true;
        }
        if (value == 'false') {
          return false;
        }
      }
    }
    return null;
  }

  DateTime? _dateTimeFromAny([
    Object? a,
    Object? b,
    Object? c,
    Object? d,
    Object? e,
    Object? f,
  ]) {
    for (final value in <Object?>[a, b, c, d, e, f]) {
      if (value is Timestamp) {
        return value.toDate();
      }
      if (value is DateTime) {
        return value;
      }
      if (value is int) {
        return DateTime.fromMillisecondsSinceEpoch(value);
      }
      if (value is num) {
        return DateTime.fromMillisecondsSinceEpoch(value.toInt());
      }
      if (value is String) {
        final parsedInt = int.tryParse(value.trim());
        if (parsedInt != null) {
          return DateTime.fromMillisecondsSinceEpoch(parsedInt);
        }
        final parsedDate = DateTime.tryParse(value.trim());
        if (parsedDate != null) {
          return parsedDate;
        }
      }
    }
    return null;
  }
}
