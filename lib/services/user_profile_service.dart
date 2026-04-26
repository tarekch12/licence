import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:licence/models/app_flow.dart';
import 'package:licence/models/firebase_user_profile.dart';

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

  void validateCandidateDraft(OnboardingFlowData flowData) {
    final name = flowData.name.trim();
    final ageValue = flowData.age.trim();
    final phone = flowData.phone.trim();
    final email = flowData.email.trim();
    final location = flowData.location.trim();
    final categories = flowData.selectedCategories
        .map((category) => category.trim())
        .where((category) => category.isNotEmpty)
        .toSet()
        .toList(growable: false);
    final age = int.tryParse(ageValue);
    final phoneDigits = phone.replaceAll(RegExp(r'\D'), '');

    if (categories.isEmpty) {
      throw const ProfileValidationException(
        'Select at least one work category.',
      );
    }
    if (categories.length > 5) {
      throw const ProfileValidationException(
        'You can select up to 5 categories only.',
      );
    }
    if (name.length < 2) {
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
    if (!_emailPattern.hasMatch(email)) {
      throw const ProfileValidationException(
        'Enter a valid email address.',
      );
    }
    if (location.length < 2) {
      throw const ProfileValidationException(
        'Enter your location.',
      );
    }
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
    validateCandidateDraft(flowData);

    final displayName = flowData.name.trim();
    final location = flowData.location.trim();
    final phone = flowData.phone.trim();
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
      'age': int.tryParse(flowData.age.trim()),
      'categories': List<String>.unmodifiable(categories),
      'cvFile': cvFile ?? flowData.cvFile.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    };

    if (!existingUserDoc.exists) {
      userData['createdAt'] = FieldValue.serverTimestamp();
    }

    await userDoc.set(userData, SetOptions(merge: true));

    if (displayName.isNotEmpty) {
      await user.updateDisplayName(displayName);
    }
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
    validateEmployerDraft(
      employerName: employerName,
      companyName: companyName,
      email: email,
      place: place,
      domain: domain,
      avatarUrl: avatarUrl,
    );

    final normalizedEmployerName = employerName.trim();
    final normalizedCompanyName = companyName.trim();
    final normalizedEmail = email.trim();
    final normalizedLocation = place.trim();
    final normalizedDomain = domain.trim();
    final normalizedAvatarUrl = avatarUrl.trim();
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
      employerData['avatarUrl'] = normalizedAvatarUrl;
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
  }

  bool _isSupportedImageUrl(String value) {
    final uri = Uri.tryParse(value);
    if (uri == null || !uri.hasAbsolutePath) {
      return false;
    }
    return uri.scheme == 'http' || uri.scheme == 'https';
  }
}
