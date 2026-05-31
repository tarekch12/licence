import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:khadamati/core/models/job_application.dart';
import 'package:khadamati/core/models/social_models.dart';
import 'package:khadamati/features/notifications/services/notification_service.dart';

class ApplicationService {
  ApplicationService._();

  static final ApplicationService instance = ApplicationService._();

  CollectionReference<Map<String, dynamic>> get _applications =>
      FirebaseFirestore.instance.collection('applications');

  CollectionReference<Map<String, dynamic>> get _offres =>
      FirebaseFirestore.instance.collection('offres');

  CollectionReference<Map<String, dynamic>> get _users =>
      FirebaseFirestore.instance.collection('users');

  Future<void> submitApplication({
    required JobPost post,
    required AppUser applicant,
  }) async {
    final applicationId = '${post.id}_${applicant.id}';
    final docRef = _applications.doc(applicationId);
    final existingSnapshot = await docRef.get();
    final existingApplication = existingSnapshot.exists
        ? JobApplication.fromSnapshot(existingSnapshot)
        : null;

    final application = JobApplication(
      id: applicationId,
      offerId: post.id,
      offerTitle: post.title,
      employerId: post.employer.id,
      applicant: applicant,
      createdAtMs:
          existingApplication?.createdAtMs ??
          DateTime.now().millisecondsSinceEpoch,
      applicationStatus:
          existingApplication?.applicationStatus ?? ApplicationStatus.pending,
      employerRecommended: existingApplication?.employerRecommended,
    );

    await docRef.set(application.toMap(), SetOptions(merge: true));
    await NotificationService.instance.tryCreateNewApplicationNotification(
      employerId: post.employer.id,
      applicantName: applicant.name,
      offerTitle: post.title,
    );
  }

  Future<void> acceptApplication(JobApplication application) async {
    await _applications.doc(application.id).update({
      'applicationStatus': applicationStatusToString(
        ApplicationStatus.accepted,
      ),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    await NotificationService.instance.tryCreateApplicationStatusNotification(
      applicantId: application.applicant.id,
      employerName: '',
      offerTitle: application.offerTitle,
      status: 'accepted',
    );
  }

  Future<void> completeApplication({
    required JobApplication application,
    required bool recommended,
  }) async {
    await FirebaseFirestore.instance.runTransaction((transaction) async {
      final userRef = _users.doc(application.applicant.id);
      final userSnapshot = await transaction.get(userRef);
      final userData = userSnapshot.data() ?? <String, dynamic>{};
      final currentRatingCount =
          (userData['ratingCount'] as num?)?.toInt() ?? 0;
      final currentAverageRating =
          (userData['averageRating'] as num?)?.toDouble() ?? 0;
      final newRating = recommended ? 5.0 : 2.0;
      final nextRatingCount = currentRatingCount + 1;
      final nextAverageRating = nextRatingCount == 0
          ? currentAverageRating
          : ((currentAverageRating * currentRatingCount) + newRating) /
                nextRatingCount;
      final currentCompletedJobs =
          (userData['completedJobs'] as num?)?.toInt() ?? 0;
      final currentLikes = (userData['likes'] as num?)?.toInt() ?? 0;
      final currentDislikes = (userData['dislikes'] as num?)?.toInt() ?? 0;
      final nextCompletedJobs = currentCompletedJobs + 1;
      final nextLikes = currentLikes + (recommended ? 1 : 0);
      final nextDislikes = currentDislikes + (recommended ? 0 : 1);

      transaction.update(userRef, {
        'completedJobs': nextCompletedJobs,
        'likes': nextLikes,
        'dislikes': nextDislikes,
        'ratingCount': nextRatingCount,
        'averageRating': nextAverageRating,
      });

      transaction.update(_applications.doc(application.id), {
        'applicationStatus': applicationStatusToString(
          ApplicationStatus.completed,
        ),
        'employerRecommended': recommended,
        'applicantCompletedJobs': nextCompletedJobs,
        'applicantLikes': nextLikes,
        'applicantDislikes': nextDislikes,
        'applicantRatingCount': nextRatingCount,
        'applicantAverageRating': nextAverageRating,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });

    await NotificationService.instance.tryCreateApplicationStatusNotification(
      applicantId: application.applicant.id,
      employerName: '',
      offerTitle: application.offerTitle,
      status: 'completed',
    );
  }

  Future<List<JobApplication>> fetchEmployerApplications(
    String employerId,
  ) async {
    final offersSnapshot = await _offres
        .where('employerId', isEqualTo: employerId)
        .get();

    final offerTitlesById = <String, String>{};
    for (final doc in offersSnapshot.docs) {
      final data = doc.data();
      offerTitlesById[doc.id] = (data['title'] as String? ?? '').trim();
    }

    final applicationsById = <String, JobApplication>{};

    for (final offerIds in _chunks(offerTitlesById.keys.toList(), 10)) {
      if (offerIds.isEmpty) {
        continue;
      }

      final snapshot = await _applications
          .where('offerId', whereIn: offerIds)
          .get();

      for (final doc in snapshot.docs) {
        final application = JobApplication.fromSnapshot(doc);
        applicationsById[application.id] = application.copyWith(
          offerTitle:
              offerTitlesById[application.offerId]?.trim().isNotEmpty == true
              ? offerTitlesById[application.offerId]
              : application.offerTitle,
          employerId: employerId,
        );
      }
    }

    final legacySnapshot = await _applications
        .where('employerId', isEqualTo: employerId)
        .get();

    for (final doc in legacySnapshot.docs) {
      final application = JobApplication.fromSnapshot(doc);
      applicationsById.putIfAbsent(application.id, () => application);
    }

    final applications = applicationsById.values.toList(growable: false);

    applications.sort((a, b) => b.createdAtMs.compareTo(a.createdAtMs));
    return applications;
  }

  Future<List<JobApplication>> fetchApplicantApplications(
    String applicantId,
  ) async {
    final snapshot = await _applications
        .where('applicantId', isEqualTo: applicantId)
        .get();

    final applications = snapshot.docs
        .map(JobApplication.fromSnapshot)
        .toList(growable: false);

    applications.sort((a, b) => b.createdAtMs.compareTo(a.createdAtMs));
    return applications;
  }

  List<List<T>> _chunks<T>(List<T> values, int size) {
    final chunks = <List<T>>[];
    for (var index = 0; index < values.length; index += size) {
      final end = index + size > values.length ? values.length : index + size;
      chunks.add(values.sublist(index, end));
    }
    return chunks;
  }
}
