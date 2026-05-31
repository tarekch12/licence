import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:khadamati/core/models/app_flow.dart';
import 'package:khadamati/core/models/social_models.dart';

enum ApplicationStatus { pending, accepted, completed }

String applicationStatusToString(ApplicationStatus status) {
  switch (status) {
    case ApplicationStatus.pending:
      return 'pending';
    case ApplicationStatus.accepted:
      return 'accepted';
    case ApplicationStatus.completed:
      return 'completed';
  }
}

ApplicationStatus applicationStatusFromString(String? value) {
  switch (value) {
    case 'accepted':
      return ApplicationStatus.accepted;
    case 'completed':
      return ApplicationStatus.completed;
    default:
      return ApplicationStatus.pending;
  }
}

class JobApplication {
  const JobApplication({
    required this.id,
    required this.offerId,
    required this.offerTitle,
    required this.employerId,
    required this.applicant,
    required this.createdAtMs,
    this.applicationStatus = ApplicationStatus.pending,
    this.employerRecommended,
  });

  final String id;
  final String offerId;
  final String offerTitle;
  final String employerId;
  final AppUser applicant;
  final int createdAtMs;
  final ApplicationStatus applicationStatus;
  final bool? employerRecommended;

  JobApplication copyWith({
    String? offerTitle,
    String? employerId,
    AppUser? applicant,
    ApplicationStatus? applicationStatus,
    bool? employerRecommended,
  }) {
    return JobApplication(
      id: id,
      offerId: offerId,
      offerTitle: offerTitle ?? this.offerTitle,
      employerId: employerId ?? this.employerId,
      applicant: applicant ?? this.applicant,
      createdAtMs: createdAtMs,
      applicationStatus: applicationStatus ?? this.applicationStatus,
      employerRecommended: employerRecommended ?? this.employerRecommended,
    );
  }

  factory JobApplication.fromSnapshot(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final data = snapshot.data() ?? const <String, dynamic>{};
    final createdAtMs =
        (data['createdAtMs'] as num?)?.toInt() ??
        ((data['createdAt'] as Timestamp?)?.millisecondsSinceEpoch ??
            DateTime.now().millisecondsSinceEpoch);
    final applicantCategories = _readStringList(data['applicantCategories']);
    final applicantSkills = _readStringList(data['applicantSkills']);

    return JobApplication(
      id: snapshot.id,
      offerId: (data['offerId'] as String? ?? '').trim(),
      offerTitle: (data['offerTitle'] as String? ?? '').trim(),
      employerId: (data['employerId'] as String? ?? '').trim(),
      createdAtMs: createdAtMs,
      applicationStatus: applicationStatusFromString(
        (data['applicationStatus'] as String?)?.trim(),
      ),
      employerRecommended: data['employerRecommended'] as bool?,
      applicant: AppUser(
        id: (data['applicantId'] as String? ?? '').trim(),
        name: (data['applicantName'] as String? ?? '').trim(),
        role: AccountType.candidate,
        avatarUrl: (data['applicantAvatarUrl'] as String? ?? '').trim(),
        location: (data['applicantLocation'] as String? ?? '').trim(),
        skills: applicantSkills.isEmpty ? applicantCategories : applicantSkills,
        experience: (data['applicantExperience'] as String? ?? '').trim(),
        age: (data['applicantAge'] as num?)?.toInt() ?? 0,
        averageRating:
            (data['applicantAverageRating'] as num?)?.toDouble() ?? 0,
        ratingCount: (data['applicantRatingCount'] as num?)?.toInt() ?? 0,
        completedJobs: (data['applicantCompletedJobs'] as num?)?.toInt() ?? 0,
        likes: (data['applicantLikes'] as num?)?.toInt() ?? 0,
        dislikes: (data['applicantDislikes'] as num?)?.toInt() ?? 0,
        categories: applicantCategories,
        cvFile: (data['applicantCvFile'] as String? ?? '').trim(),
        email: (data['applicantEmail'] as String? ?? '').trim(),
        phone: (data['applicantPhone'] as String? ?? '').trim(),
      ),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'offerId': offerId,
      'offerTitle': offerTitle,
      'employerId': employerId,
      'applicationStatus': applicationStatusToString(applicationStatus),
      'employerRecommended': employerRecommended,
      'applicantId': applicant.id,
      'applicantName': applicant.name,
      'applicantAvatarUrl': applicant.avatarUrl,
      'applicantLocation': applicant.location,
      'applicantSkills': List<String>.unmodifiable(applicant.skills),
      'applicantExperience': applicant.experience,
      'applicantAge': applicant.age,
      'applicantAverageRating': applicant.averageRating,
      'applicantRatingCount': applicant.ratingCount,
      'applicantCompletedJobs': applicant.completedJobs,
      'applicantLikes': applicant.likes,
      'applicantDislikes': applicant.dislikes,
      'applicantCategories': List<String>.unmodifiable(applicant.categories),
      'applicantCvFile': (applicant.cvFile ?? '').trim(),
      'applicantEmail': applicant.email,
      'applicantPhone': applicant.phone,
      'createdAtMs': createdAtMs,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  static List<String> _readStringList(Object? value) {
    return (value as List<dynamic>? ?? const <dynamic>[])
        .whereType<String>()
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList(growable: false);
  }
}
