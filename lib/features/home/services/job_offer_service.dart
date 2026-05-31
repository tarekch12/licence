import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:khadamati/core/models/firestore_job_offer.dart';
import 'package:khadamati/core/models/social_models.dart';
import 'package:khadamati/features/location/services/places_service.dart';

class JobOfferValidationException implements Exception {
  const JobOfferValidationException(this.message);

  final String message;

  @override
  String toString() => message;
}

class JobOfferService {
  JobOfferService._();

  static final JobOfferService instance = JobOfferService._();

  CollectionReference<Map<String, dynamic>> get _offres =>
      FirebaseFirestore.instance.collection('offres');

  Future<List<JobPost>> fetchOffers() async {
    final snapshot = await _offres
        .orderBy('createdAtMs', descending: true)
        .get();
    return snapshot.docs
        .map(FirestoreJobOffer.fromSnapshot)
        .map((offer) => offer.toJobPost())
        .toList(growable: false);
  }

  Future<List<JobPost>> fetchOffersByLocation(String location) async {
    if (location.trim().isEmpty) {
      return fetchOffers();
    }

    final normalizedLocation = _normalizeLocation(location);
    final snapshot = await _offres
        .orderBy('createdAtMs', descending: true)
        .get();
    return snapshot.docs
        .map(FirestoreJobOffer.fromSnapshot)
        .where(
          (offer) =>
              _normalizeLocation(offer.location).toLowerCase() ==
              normalizedLocation.toLowerCase(),
        )
        .map((offer) => offer.toJobPost())
        .toList(growable: false);
  }

  void validateDraft({
    required String title,
    required String description,
    required String category,
    required List<String> skills,
    required String location,
    required String salary,
    required String images,
  }) {
    final normalizedTitle = title.trim();
    final normalizedDescription = description.trim();
    final normalizedCategory = category.trim();
    final normalizedLocation = location.trim();
    final normalizedSkills = _normalizeSkills(skills);
    final normalizedImages = _splitCsv(images);
    final normalizedSalary = salary.trim();

    if (normalizedTitle.length < 3) {
      throw const JobOfferValidationException('Enter a valid job title.');
    }
    if (normalizedDescription.length < 10) {
      throw const JobOfferValidationException(
        'Enter a more detailed job description.',
      );
    }
    if (normalizedCategory.isEmpty) {
      throw const JobOfferValidationException('Select a category.');
    }
    if (normalizedSkills.isEmpty) {
      throw const JobOfferValidationException(
        'Add at least one required skill.',
      );
    }
    if (PlacesService.instance.looksLikeCoordinates(normalizedLocation)) {
      throw const JobOfferValidationException('Enter the job location.');
    }
    if (normalizedLocation.length < 2) {
      throw const JobOfferValidationException('Enter the job location.');
    }
    if (normalizedSalary.isNotEmpty &&
        !RegExp(r'^[0-9,\-\s.DAzdadZD]+$').hasMatch(normalizedSalary)) {
      throw const JobOfferValidationException('Enter a valid salary range.');
    }
    final invalidImage = normalizedImages.where((url) => !_isSupportedUrl(url));
    if (invalidImage.isNotEmpty) {
      throw const JobOfferValidationException(
        'Every image link must be a valid http or https URL.',
      );
    }
  }

  Future<JobPost> createOffer({
    required User user,
    required AppUser employer,
    required String title,
    required String description,
    required String category,
    required List<String> skills,
    required String location,
    required String salary,
    required String images,
  }) async {
    final normalizedLocation = await PlacesService.instance
        .normalizeLocationForStorage(value: location, languageCode: 'en');

    validateDraft(
      title: title,
      description: description,
      category: category,
      skills: skills,
      location: normalizedLocation,
      salary: salary,
      images: images,
    );

    final skillList = _buildSkillList(category: category, skills: skills);
    final imageUrls = _splitCsv(images);
    final createdAtMs = DateTime.now().millisecondsSinceEpoch;
    final doc = _offres.doc();
    final offer = FirestoreJobOffer(
      id: doc.id,
      employerId: user.uid,
      employerName: employer.name.trim(),
      employerAvatarUrl: employer.avatarUrl.trim(),
      employerLocation: employer.location.trim(),
      employerSkills: employer.skills,
      employerExperience: employer.experience.trim(),
      employerAge: employer.age,
      employerAverageRating: employer.averageRating,
      employerRatingCount: employer.ratingCount,
      employerCompletedJobs: employer.completedJobs,
      employerCategories: employer.categories,
      title: title.trim(),
      description: description.trim(),
      category: category.trim(),
      skills: skillList,
      location: normalizedLocation,
      createdAtMs: createdAtMs,
      salary: salary.trim().isEmpty ? null : salary.trim(),
      imageUrls: imageUrls,
    );

    await doc.set(offer.toMap());
    return offer.toJobPost();
  }

  Future<JobPost> updateOffer({
    required User user,
    required AppUser employer,
    required JobPost post,
    required String title,
    required String description,
    required String category,
    required List<String> skills,
    required String location,
    required String salary,
    required String images,
  }) async {
    final doc = _offres.doc(post.id);
    final snapshot = await doc.get();
    if (!snapshot.exists) {
      throw const JobOfferValidationException('Job post not found.');
    }

    final data = snapshot.data() ?? const <String, dynamic>{};
    final ownerId = (data['employerId'] as String? ?? '').trim();
    if (ownerId != user.uid) {
      throw const JobOfferValidationException(
        'You can only edit your own posts.',
      );
    }

    final normalizedLocation = await PlacesService.instance
        .normalizeLocationForStorage(value: location, languageCode: 'en');

    validateDraft(
      title: title,
      description: description,
      category: category,
      skills: skills,
      location: normalizedLocation,
      salary: salary,
      images: images,
    );

    final skillList = _buildSkillList(category: category, skills: skills);
    final imageUrls = _splitCsv(images);
    final normalizedSalary = salary.trim();

    await doc.update({
      'employerName': employer.name.trim(),
      'employerAvatarUrl': employer.avatarUrl.trim(),
      'employerLocation': employer.location.trim(),
      'employerSkills': employer.skills,
      'employerExperience': employer.experience.trim(),
      'employerAge': employer.age,
      'employerAverageRating': employer.averageRating,
      'employerRatingCount': employer.ratingCount,
      'employerCompletedJobs': employer.completedJobs,
      'employerCategories': employer.categories,
      'title': title.trim(),
      'description': description.trim(),
      'category': category.trim(),
      'skills': skillList,
      'location': normalizedLocation,
      'salary': normalizedSalary.isEmpty ? null : normalizedSalary,
      'imageUrls': imageUrls,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    return JobPost(
      id: post.id,
      employer: employer,
      title: title.trim(),
      description: description.trim(),
      skills: skillList,
      location: normalizedLocation,
      postedAtLabel: post.postedAtLabel,
      commentCount: post.commentCount,
      likeCount: post.likeCount,
      salary: normalizedSalary.isEmpty ? null : normalizedSalary,
      imageUrls: imageUrls,
      isLiked: post.isLiked,
      isSaved: post.isSaved,
    );
  }

  Future<void> deleteOffer({required User user, required JobPost post}) async {
    final doc = _offres.doc(post.id);
    final snapshot = await doc.get();
    if (!snapshot.exists) {
      return;
    }

    final data = snapshot.data() ?? const <String, dynamic>{};
    final ownerId = (data['employerId'] as String? ?? '').trim();
    if (ownerId != user.uid) {
      throw const JobOfferValidationException(
        'You can only delete your own posts.',
      );
    }

    await doc.delete();
  }

  List<String> _buildSkillList({
    required String category,
    required List<String> skills,
  }) {
    return <String>{category.trim(), ..._normalizeSkills(skills)}
        .where((item) => item.isNotEmpty)
        .toList(growable: false);
  }

  List<String> _splitCsv(String value) {
    return value
        .split(',')
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList(growable: false);
  }

  List<String> _normalizeSkills(List<String> values) {
    return values
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toSet()
        .toList(growable: false);
  }

  String _normalizeLocation(String location) {
    return location.trim().replaceAll(RegExp(r'\s+'), ' ');
  }

  bool _isSupportedUrl(String value) {
    final uri = Uri.tryParse(value);
    if (uri == null || !uri.hasAbsolutePath) {
      return false;
    }
    return uri.scheme == 'http' || uri.scheme == 'https';
  }
}
