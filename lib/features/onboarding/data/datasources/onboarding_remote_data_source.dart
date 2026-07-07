import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/error/exceptions.dart';
import '../models/onboarding_profile_model.dart';

abstract interface class OnboardingRemoteDataSource {
  Future<OnboardingProfileModel?> getProfile(String uid);

  Future<void> saveProfile({
    required String uid,
    required OnboardingProfileModel profile,
  });

  Future<void> updateProfileFields({
    required String uid,
    required Map<String, dynamic> fields,
  });

  Future<void> completeOnboarding(String uid);
}

class OnboardingRemoteDataSourceImpl implements OnboardingRemoteDataSource {
  OnboardingRemoteDataSourceImpl({required FirebaseFirestore firestore})
      : _firestore = firestore;

  final FirebaseFirestore _firestore;

  /// Firestore path: users/{uid}/profile/onboarding
  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _firestore
          .collection('users')
          .doc(uid)
          .collection('profile')
          .doc('onboarding');

  @override
  Future<OnboardingProfileModel?> getProfile(String uid) async {
    try {
      final snap = await _doc(uid).get();
      if (!snap.exists || snap.data() == null) return null;
      return OnboardingProfileModel.fromFirestore(snap.data()!);
    } on FirebaseException catch (e) {
      throw FirestoreException(e.message ?? 'Firestore read failed.');
    }
  }

  @override
  Future<void> saveProfile({
    required String uid,
    required OnboardingProfileModel profile,
  }) async {
    try {
      await _doc(uid).set(profile.toFirestore());
    } on FirebaseException catch (e) {
      throw FirestoreException(e.message ?? 'Firestore write failed.');
    }
  }

  @override
  Future<void> updateProfileFields({
    required String uid,
    required Map<String, dynamic> fields,
  }) async {
    try {
      await _doc(uid).set(fields, SetOptions(merge: true));
    } on FirebaseException catch (e) {
      throw FirestoreException(e.message ?? 'Firestore update failed.');
    }
  }

  @override
  Future<void> completeOnboarding(String uid) async {
    try {
      await _doc(uid).set({
        'onboarding_status': 'completed',
        'completed_at': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } on FirebaseException catch (e) {
      throw FirestoreException(e.message ?? 'Firestore update failed.');
    }
  }
}
