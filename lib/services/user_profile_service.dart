import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:licence/models/app_flow.dart';
import 'package:licence/models/firebase_user_profile.dart';
import 'package:licence/services/places_service.dart';

class ProfileValidationException implements Exception {
  const ProfileValidationException(this.message);

  final String message;

  @override
  String toString() => message;
}

class UserProfileService {
  UserProfileService._();

  static final UserProfileService instance = UserProfileService._();
  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  CollectionReference<Map<String, dynamic>> get _users =>
      FirebaseFirestore.instance.collection('users');
  CollectionReference<Map<String, dynamic>> get _employers =>
      FirebaseFirestore.instance.collection('employers');

  Future<String> _normalizeRequiredLocation(String value) async {
    final normalizedValue = value.trim();
    if (normalizedValue.isEmpty) {
      return '';
    }

    if (!PlacesService.instance.looksLikeCoordinates(normalizedValue)) {
      return normalizedValue;
    }

    return PlacesService.instance.normalizeLocationForStorage(
      value: normalizedValue,
      languageCode: 'en',
    );
  }

  String _storagePathForUrl(String value) {
    final normalizedValue = value.trim();
    if (normalizedValue.isEmpty) {
      return '';
    }

    try {
      return FirebaseStorage.instance.refFromURL(normalizedValue).fullPath;
    } catch (_) {
      return '';
    }
  }

  Stream<FirebaseUserProfile?> watchProfile(String uid) {
    return _users.doc(uid).snapshots().map((snapshot) {
      final data = snapshot.data();
      if (data == null) {
        return null;
      }
      return FirebaseUserProfile.fromMap(snapshot.id, data);
    });
  }

  Future<FirebaseUserProfile?> fetchProfile(String uid) async {
    final snapshot = await _users.doc(uid).get();
    final data = snapshot.data();
    if (data == null) {
      return null;
    }
    return FirebaseUserProfile.fromMap(snapshot.id, data);
  }

  Future<List<FirebaseUserProfile>> fetchCandidateProfiles() async {
    final snapshot = await _users
        .where(
          'accountType',
          isEqualTo: accountTypeToStorage(AccountType.candidate),
        )
        .where('onboardingComplete', isEqualTo: true)
        .get();

    return snapshot.docs
        .map((doc) => FirebaseUserProfile.fromMap(doc.id, doc.data()))
        .toList(growable: false);
  }

  void _validateCandidateFields({
    required String name,
    required String ageValue,
    required String phone,
    required String email,
    required String location,
    required List<String> categories,
  }) {
    final normalizedName = name.trim();
    final normalizedAgeValue = ageValue.trim();
    final normalizedPhone = phone.trim();
    final normalizedEmail = email.trim();
    final normalizedLocation = location.trim();
    final normalizedCategories = categories
        .map((category) => category.trim())
        .where((category) => category.isNotEmpty)
        .toSet()
        .toList(growable: false);
    final age = int.tryParse(normalizedAgeValue);
    final phoneDigits = normalizedPhone.replaceAll(RegExp(r'\D'), '');

    if (normalizedCategories.isEmpty) {
      throw const ProfileValidationException(
        'Select at least one work category.',
      );
    }
    if (normalizedCategories.length > 5) {
      throw const ProfileValidationException(
        'You can select up to 5 categories only.',
      );
    }
    if (normalizedName.length < 2) {
      throw const ProfileValidationException(
        'Enter your full name.',
      );
    }
    if (age == null) {
      throw const ProfileValidationException(
        'Enter a valid age.',
      );
    }
    if (age < 16 || age > 100) {
      throw const ProfileValidationException(
        'Age must be between 16 and 100.',
      );
    }
    if (phoneDigits.length < 8) {
      throw const ProfileValidationException(
        'Enter a valid contact number.',
      );
    }
    if (!_emailPattern.hasMatch(normalizedEmail)) {
      throw const ProfileValidationException(
        'Enter a valid email address.',
      );
    }
    if (PlacesService.instance.looksLikeCoordinates(normalizedLocation)) {
      throw const ProfileValidationException(
        'Enter your location.',
      );
    }
    if (normalizedLocation.length < 2) {
      throw const ProfileValidationException(
        'Enter your location.',
      );
    }
  }

  void validateCandidateDraft(OnboardingFlowData flowData) {
    _validateCandidateFields(
      name: flowData.name,
      ageValue: flowData.age,
      phone: flowData.phone,
      email: flowData.email,
      location: flowData.location,
      categories: flowData.selectedCategories,
    );
  }

  void validateEmployerDraft({
    required String employerName,
    required String companyName,
    required String email,
    required String place,
    required String domain,
    String avatarUrl = '',
  }) {
    final normalizedEmployerName = employerName.trim();
    final normalizedCompanyName = companyName.trim();
    final normalizedEmail = email.trim();
    final normalizedPlace = place.trim();
    final normalizedDomain = domain.trim();
    final normalizedAvatarUrl = avatarUrl.trim();

    if (normalizedEmployerName.length < 2) {
      throw const ProfileValidationException(
        'Enter the employer name.',
      );
    }
    if (!_emailPattern.hasMatch(normalizedEmail)) {
      throw const ProfileValidationException(
        'Enter a valid contact email.',
      );
    }
    if (normalizedCompanyName.length < 2) {
      throw const ProfileValidationException(
        'Enter the company name.',
      );
    }
    if (normalizedDomain.isEmpty) {
      throw const ProfileValidationException(
        'Select a domain.',
      );
    }
    if (PlacesService.instance.looksLikeCoordinates(normalizedPlace)) {
      throw const ProfileValidationException(
        'Enter the company location.',
      );
    }
    if (normalizedPlace.length < 2) {
      throw const ProfileValidationException(
        'Enter the company location.',
      );
    }
    if (normalizedAvatarUrl.isNotEmpty && !_isSupportedImageUrl(normalizedAvatarUrl)) {
      throw const ProfileValidationException(
        'Enter a valid profile picture URL.',
      );
    }
  }

  Future<void> saveCandidateProfile({
    required User user,
    required OnboardingFlowData flowData,
    String? cvFile,
  }) async {
    final normalizedLocation = await _normalizeRequiredLocation(
      flowData.location,
    );
    _validateCandidateFields(
      name: flowData.name,
      ageValue: flowData.age,
      phone: flowData.phone,
      email: flowData.email,
      location: normalizedLocation,
      categories: flowData.selectedCategories,
    );

    final displayName = flowData.name.trim();
    final location = normalizedLocation;
    final phone = flowData.phone.trim();
    final avatarUrl = flowData.avatarUrl.trim().isEmpty
        ? (user.photoURL ?? '').trim()
        : flowData.avatarUrl.trim();
    final avatarStoragePath = _storagePathForUrl(avatarUrl);
    final categories = flowData.selectedCategories
        .map((category) => category.trim())
        .where((category) => category.isNotEmpty)
        .toSet()
        .toList(growable: false);
    final userDoc = _users.doc(user.uid);
    final existingUserDoc = await userDoc.get();
    final userData = <String, dynamic>{
      'uid': user.uid,
      'email': user.email ?? flowData.email.trim(),
      'accountType': accountTypeToStorage(AccountType.candidate),
      'onboardingComplete': true,
      'displayName': displayName,
      'phone': phone,
      'location': location,
      'avatarUrl': avatarUrl,
      'avatarStoragePath': avatarStoragePath,
      'age': int.tryParse(flowData.age.trim()),
      'categories': List<String>.unmodifiable(categories),
      'cvFile': cvFile ?? flowData.cvFile.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    };

    if (!existingUserDoc.exists) {
      userData['createdAt'] = FieldValue.serverTimestamp();
      userData['averageRating'] = 0.0;
      userData['ratingCount'] = 0;
      userData['completedJobs'] = 0;
      userData['likes'] = 0;
      userData['dislikes'] = 0;
    }

    await userDoc.set(userData, SetOptions(merge: true));

    if (displayName.isNotEmpty) {
      await user.updateDisplayName(displayName);
    }
  }

  Future<void> updateCandidateProfile({
    required User user,
    required String name,
    required String age,
    required String phone,
    required String email,
    required String location,
    required List<String> categories,
    required String experience,
    String? avatarUrl,
    String? cvFile,
  }) async {
    final normalizedLocation = await _normalizeRequiredLocation(location);
    _validateCandidateFields(
      name: name,
      ageValue: age,
      phone: phone,
      email: email,
      location: normalizedLocation,
      categories: categories,
    );

    final normalizedName = name.trim();
    final normalizedPhone = phone.trim();
    final normalizedEmail = email.trim();
    final normalizedExperience = experience.trim();
    final normalizedCategories = categories
        .map((category) => category.trim())
        .where((category) => category.isNotEmpty)
        .toSet()
        .toList(growable: false);
    final userData = <String, dynamic>{
      'uid': user.uid,
      'email': normalizedEmail,
      'displayName': normalizedName,
      'phone': normalizedPhone,
      'location': normalizedLocation,
      'experience': normalizedExperience,
      'age': int.tryParse(age.trim()),
      'categories': List<String>.unmodifiable(normalizedCategories),
      'updatedAt': FieldValue.serverTimestamp(),
    };

    if (avatarUrl != null && avatarUrl.trim().isNotEmpty) {
      final normalizedAvatarUrl = avatarUrl.trim();
      userData['avatarUrl'] = normalizedAvatarUrl;
      userData['avatarStoragePath'] = _storagePathForUrl(normalizedAvatarUrl);
    }
    if (cvFile != null) {
      userData['cvFile'] = cvFile.trim();
    }

    await _users.doc(user.uid).set(userData, SetOptions(merge: true));

    if (normalizedName.isNotEmpty) {
      await user.updateDisplayName(normalizedName);
    }
    if (avatarUrl != null && avatarUrl.trim().isNotEmpty) {
      await user.updatePhotoURL(avatarUrl.trim());
    }
  }

  Future<void> updateCandidateCv({
    required String uid,
    required String cvFile,
  }) async {
    await _users.doc(uid).set(
      {
        'cvFile': cvFile.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  Future<void> saveEmployerProfile({
    required User user,
    required String employerName,
    required String companyName,
    required String email,
    required String place,
    required String domain,
    String avatarUrl = '',
  }) async {
    final normalizedLocation = await _normalizeRequiredLocation(place);
    validateEmployerDraft(
      employerName: employerName,
      companyName: companyName,
      email: email,
      place: normalizedLocation,
      domain: domain,
      avatarUrl: avatarUrl,
    );

    final normalizedEmployerName = employerName.trim();
    final normalizedCompanyName = companyName.trim();
    final normalizedEmail = email.trim();
    final normalizedDomain = domain.trim();
    final normalizedAvatarUrl = avatarUrl.trim().isEmpty
        ? (user.photoURL ?? '').trim()
        : avatarUrl.trim();
    final avatarStoragePath = _storagePathForUrl(normalizedAvatarUrl);
    final displayName = normalizedCompanyName.isEmpty
        ? normalizedEmployerName
        : normalizedCompanyName;
    final userDoc = _users.doc(user.uid);
    final employerDoc = _employers.doc(user.uid);
    final existingUserDoc = await userDoc.get();
    final existingEmployerDoc = await employerDoc.get();
    final batch = FirebaseFirestore.instance.batch();
    final userData = <String, dynamic>{
      'uid': user.uid,
      'email': user.email ?? normalizedEmail,
      'accountType': accountTypeToStorage(AccountType.poster),
      'onboardingComplete': true,
      'displayName': displayName,
      'contactName': normalizedEmployerName,
      'companyName': normalizedCompanyName,
      'location': normalizedLocation,
      'domain': normalizedDomain,
      'updatedAt': FieldValue.serverTimestamp(),
    };
    final employerData = <String, dynamic>{
      'userId': user.uid,
      'email': user.email ?? normalizedEmail,
      'contactName': normalizedEmployerName,
      'companyName': normalizedCompanyName,
      'displayName': displayName,
      'location': normalizedLocation,
      'domain': normalizedDomain,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    if (normalizedAvatarUrl.isNotEmpty) {
      userData['avatarUrl'] = normalizedAvatarUrl;
      userData['avatarStoragePath'] = avatarStoragePath;
      employerData['avatarUrl'] = normalizedAvatarUrl;
      employerData['avatarStoragePath'] = avatarStoragePath;
    }

    if (!existingUserDoc.exists) {
      userData['createdAt'] = FieldValue.serverTimestamp();
    }
    if (!existingEmployerDoc.exists) {
      employerData['createdAt'] = FieldValue.serverTimestamp();
    }

    batch.set(userDoc, userData, SetOptions(merge: true));
    batch.set(employerDoc, employerData, SetOptions(merge: true));
    await batch.commit();

    if (displayName.isNotEmpty) {
      await user.updateDisplayName(displayName);
    }
    if (normalizedAvatarUrl.isNotEmpty) {
      await user.updatePhotoURL(normalizedAvatarUrl);
    }
  }

  Future<void> updateAvatar({
    required User user,
    required AccountType accountType,
    required String avatarUrl,
  }) async {
    final normalizedAvatarUrl = avatarUrl.trim();
    final userDoc = _users.doc(user.uid);

    if (accountType == AccountType.poster) {
      final employerDoc = _employers.doc(user.uid);
      final batch = FirebaseFirestore.instance.batch();
      final avatarStoragePath = _storagePathForUrl(normalizedAvatarUrl);
      batch.set(
        userDoc,
        {
          'avatarUrl': normalizedAvatarUrl,
          'avatarStoragePath': avatarStoragePath,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
      batch.set(
        employerDoc,
        {
          'avatarUrl': normalizedAvatarUrl,
          'avatarStoragePath': avatarStoragePath,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
      await batch.commit();
    } else {
      await userDoc.set(
        {
          'avatarUrl': normalizedAvatarUrl,
          'avatarStoragePath': _storagePathForUrl(normalizedAvatarUrl),
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    }

    await user.updatePhotoURL(normalizedAvatarUrl);
  }

  bool _isSupportedImageUrl(String value) {
    final uri = Uri.tryParse(value);
    if (uri == null || !uri.hasAbsolutePath) {
      return false;
    }
    return uri.scheme == 'http' || uri.scheme == 'https';
  }
}
