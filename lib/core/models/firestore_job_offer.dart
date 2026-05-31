import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:khadamati/core/models/app_flow.dart';
import 'package:khadamati/core/models/social_models.dart';

class FirestoreJobOffer {
  const FirestoreJobOffer({
    required this.id,
    required this.employerId,
    required this.employerName,
    required this.employerAvatarUrl,
    required this.employerLocation,
    required this.employerSkills,
    required this.employerExperience,
    required this.employerAge,
    required this.employerAverageRating,
    required this.employerRatingCount,
    required this.employerCompletedJobs,
    required this.employerCategories,
    required this.title,
    required this.description,
    required this.category,
    required this.skills,
    required this.location,
    required this.createdAtMs,
    this.salary,
    this.imageUrls = const [],
    this.commentCount = 0,
    this.likeCount = 0,
  });

  final String id;
  final String employerId;
  final String employerName;
  final String employerAvatarUrl;
  final String employerLocation;
  final List<String> employerSkills;
  final String employerExperience;
  final int employerAge;
  final double employerAverageRating;
  final int employerRatingCount;
  final int employerCompletedJobs;
  final List<String> employerCategories;
  final String title;
  final String description;
  final String category;
  final List<String> skills;
  final String location;
  final int createdAtMs;
  final String? salary;
  final List<String> imageUrls;
  final int commentCount;
  final int likeCount;

  factory FirestoreJobOffer.fromSnapshot(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final data = snapshot.data() ?? const <String, dynamic>{};
    final rawSalary = data['salary'];
    final createdAtMs =
        (data['createdAtMs'] as num?)?.toInt() ??
        ((data['createdAt'] as Timestamp?)?.millisecondsSinceEpoch ??
            DateTime.now().millisecondsSinceEpoch);

    return FirestoreJobOffer(
      id: snapshot.id,
      employerId: (data['employerId'] as String? ?? '').trim(),
      employerName: (data['employerName'] as String? ?? '').trim(),
      employerAvatarUrl: (data['employerAvatarUrl'] as String? ?? '').trim(),
      employerLocation: (data['employerLocation'] as String? ?? '').trim(),
      employerSkills: _readStringList(data['employerSkills']),
      employerExperience: (data['employerExperience'] as String? ?? '').trim(),
      employerAge: (data['employerAge'] as num?)?.toInt() ?? 30,
      employerAverageRating:
          (data['employerAverageRating'] as num?)?.toDouble() ?? 0,
      employerRatingCount: (data['employerRatingCount'] as num?)?.toInt() ?? 0,
      employerCompletedJobs:
          (data['employerCompletedJobs'] as num?)?.toInt() ?? 0,
      employerCategories: _readStringList(data['employerCategories']),
      title: (data['title'] as String? ?? '').trim(),
      description: (data['description'] as String? ?? '').trim(),
      category: (data['category'] as String? ?? '').trim(),
      skills: _readStringList(data['skills']),
      location: (data['location'] as String? ?? '').trim(),
      createdAtMs: createdAtMs,
      salary: rawSalary is String && rawSalary.trim().isNotEmpty
          ? rawSalary.trim()
          : null,
      imageUrls: _readStringList(data['imageUrls']),
      commentCount: (data['commentCount'] as num?)?.toInt() ?? 0,
      likeCount: (data['likeCount'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'employerId': employerId,
      'employerName': employerName,
      'employerAvatarUrl': employerAvatarUrl,
      'employerLocation': employerLocation,
      'employerSkills': List<String>.unmodifiable(employerSkills),
      'employerExperience': employerExperience,
      'employerAge': employerAge,
      'employerAverageRating': employerAverageRating,
      'employerRatingCount': employerRatingCount,
      'employerCompletedJobs': employerCompletedJobs,
      'employerCategories': List<String>.unmodifiable(employerCategories),
      'title': title,
      'description': description,
      'category': category,
      'skills': List<String>.unmodifiable(skills),
      'location': location,
      'salary': salary,
      'imageUrls': List<String>.unmodifiable(imageUrls),
      'commentCount': commentCount,
      'likeCount': likeCount,
      'createdAtMs': createdAtMs,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  JobPost toJobPost() {
    final offerSkills = <String>[
      if (category.isNotEmpty) category,
      ...skills,
    ].toSet().toList(growable: false);

    final employer = AppUser(
      id: employerId.isEmpty ? 'employer-$id' : employerId,
      name: employerName.isEmpty ? 'Employer' : employerName,
      role: AccountType.poster,
      avatarUrl: employerAvatarUrl.isEmpty
          ? 'https://i.pravatar.cc/150?img=12'
          : employerAvatarUrl,
      location: employerLocation.isEmpty ? location : employerLocation,
      skills: employerSkills.isEmpty
          ? <String>[if (category.isNotEmpty) category]
          : employerSkills,
      experience: employerExperience.isEmpty
          ? 'Employer account'
          : employerExperience,
      age: employerAge,
      averageRating: employerAverageRating,
      ratingCount: employerRatingCount,
      completedJobs: employerCompletedJobs,
      categories: employerCategories,
    );

    return JobPost(
      id: id,
      employer: employer,
      title: title,
      description: description,
      skills: offerSkills,
      location: location,
      postedAtLabel: _formatRelative(createdAtMs),
      commentCount: commentCount,
      likeCount: likeCount,
      salary: salary,
      imageUrls: imageUrls,
    );
  }

  static List<String> _readStringList(Object? value) {
    return (value as List<dynamic>? ?? const <dynamic>[])
        .whereType<String>()
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList(growable: false);
  }

  static String _formatRelative(int createdAtMs) {
    final difference = DateTime.now().difference(
      DateTime.fromMillisecondsSinceEpoch(createdAtMs),
    );

    if (difference.inMinutes < 1) {
      return 'Now';
    }
    if (difference.inHours < 1) {
      return '${difference.inMinutes}m';
    }
    if (difference.inDays < 1) {
      return '${difference.inHours}h';
    }
    if (difference.inDays < 7) {
      return '${difference.inDays}d';
    }
    final weeks = (difference.inDays / 7).floor();
    return '${weeks}w';
  }
}
