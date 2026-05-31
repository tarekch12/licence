import 'package:khadamati/core/models/app_flow.dart';

class FirebaseUserProfile {
  const FirebaseUserProfile({
    required this.uid,
    required this.email,
    required this.accountType,
    required this.onboardingComplete,
    required this.displayName,
    this.avatarUrl = '',
    this.avatarStoragePath = '',
    this.contactName = '',
    this.companyName = '',
    this.phone = '',
    this.location = '',
    this.domain = '',
    this.experience = '',
    this.age,
    this.categories = const [],
    this.cvFile = '',
    this.averageRating = 0,
    this.ratingCount = 0,
    this.completedJobs = 0,
    this.likes = 0,
    this.dislikes = 0,
  });

  final String uid;
  final String email;
  final AccountType accountType;
  final bool onboardingComplete;
  final String displayName;
  final String avatarUrl;
  final String avatarStoragePath;
  final String contactName;
  final String companyName;
  final String phone;
  final String location;
  final String domain;
  final String experience;
  final int? age;
  final List<String> categories;
  final String cvFile;
  final double averageRating;
  final int ratingCount;
  final int completedJobs;
  final int likes;
  final int dislikes;

  factory FirebaseUserProfile.fromMap(String uid, Map<String, dynamic> data) {
    return FirebaseUserProfile(
      uid: uid,
      email: (data['email'] as String? ?? '').trim(),
      accountType:
          accountTypeFromStorage(
            (data['accountType'] as String? ?? '').trim(),
          ) ??
          AccountType.candidate,
      onboardingComplete: data['onboardingComplete'] as bool? ?? false,
      displayName: (data['displayName'] as String? ?? '').trim(),
      avatarUrl: (data['avatarUrl'] as String? ?? '').trim(),
      avatarStoragePath: (data['avatarStoragePath'] as String? ?? '').trim(),
      contactName: (data['contactName'] as String? ?? '').trim(),
      companyName: (data['companyName'] as String? ?? '').trim(),
      phone: (data['phone'] as String? ?? '').trim(),
      location: (data['location'] as String? ?? '').trim(),
      domain: (data['domain'] as String? ?? '').trim(),
      experience: (data['experience'] as String? ?? '').trim(),
      age: data['age'] as int?,
      categories: ((data['categories'] as List<dynamic>? ?? const <dynamic>[])
          .whereType<String>()
          .map((value) => value.trim())
          .where((value) => value.isNotEmpty)
          .toList(growable: false)),
      cvFile: (data['cvFile'] as String? ?? '').trim(),
      averageRating: (data['averageRating'] as num?)?.toDouble() ?? 0,
      ratingCount: (data['ratingCount'] as num?)?.toInt() ?? 0,
      completedJobs: (data['completedJobs'] as num?)?.toInt() ?? 0,
      likes: (data['likes'] as num?)?.toInt() ?? 0,
      dislikes: (data['dislikes'] as num?)?.toInt() ?? 0,
    );
  }
}

String accountTypeToStorage(AccountType type) {
  switch (type) {
    case AccountType.candidate:
      return 'candidate';
    case AccountType.poster:
      return 'poster';
  }
}

AccountType? accountTypeFromStorage(String value) {
  switch (value) {
    case 'candidate':
      return AccountType.candidate;
    case 'poster':
      return AccountType.poster;
    default:
      return null;
  }
}
