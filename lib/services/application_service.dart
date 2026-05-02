import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:licence/models/job_application.dart';
import 'package:licence/models/social_models.dart';

class ApplicationService {
  ApplicationService._();

  static final ApplicationService instance = ApplicationService._();

  CollectionReference<Map<String, dynamic>> get _applications =>
      FirebaseFirestore.instance.collection('applications');

  Future<void> submitApplication({
    required JobPost post,
    required AppUser applicant,
  }) async {
    final application = JobApplication(
      id: '${post.id}_${applicant.id}',
      offerId: post.id,
      offerTitle: post.title,
      employerId: post.employer.id,
      applicant: applicant,
      createdAtMs: DateTime.now().millisecondsSinceEpoch,
    );

    await _applications.doc(application.id).set(
          application.toMap(),
          SetOptions(merge: true),
        );
  }

  Future<List<JobApplication>> fetchEmployerApplications(String employerId) async {
    final snapshot = await _applications
        .where('employerId', isEqualTo: employerId)
        .get();

    final applications = snapshot.docs
        .map(JobApplication.fromSnapshot)
        .toList(growable: false);

    applications.sort((a, b) => b.createdAtMs.compareTo(a.createdAtMs));
    return applications;
  }
}
