import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/error/exceptions.dart';
import '../models/habit_model.dart';

/// Contract for the Firestore habit data source.
abstract interface class HabitRemoteDataSource {
  Future<HabitModel> createHabit({
    required String uid,
    required HabitModel habit,
  });

  Future<HabitModel?> findHabitByName({
    required String uid,
    required String name,
  });

  Future<List<HabitModel>> getActiveHabits(String uid);
}

/// Firestore implementation of [HabitRemoteDataSource].
///
/// Firestore path: `users/{uid}/habits/{habitId}`
class HabitRemoteDataSourceImpl implements HabitRemoteDataSource {
  HabitRemoteDataSourceImpl({required FirebaseFirestore firestore})
      : _firestore = firestore;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _collection(String uid) =>
      _firestore.collection('users').doc(uid).collection('habits');

  @override
  Future<HabitModel> createHabit({
    required String uid,
    required HabitModel habit,
  }) async {
    try {
      final docRef = _collection(uid).doc(habit.id);
      await docRef.set(habit.toFirestore());
      return habit;
    } on FirebaseException catch (e) {
      throw FirestoreException(e.message ?? 'Could not create habit.');
    }
  }

  @override
  Future<HabitModel?> findHabitByName({
    required String uid,
    required String name,
  }) async {
    try {
      final query = await _collection(uid)
          .where('name', isEqualTo: name)
          .where('active', isEqualTo: true)
          .limit(1)
          .get();

      if (query.docs.isEmpty) return null;
      final doc = query.docs.first;
      return HabitModel.fromFirestore(doc.data(), doc.id);
    } on FirebaseException catch (e) {
      throw FirestoreException(e.message ?? 'Could not search habits.');
    }
  }

  @override
  Future<List<HabitModel>> getActiveHabits(String uid) async {
    try {
      final query = await _collection(uid)
          .where('active', isEqualTo: true)
          .orderBy('created_at', descending: false)
          .get();

      return query.docs
          .map((doc) => HabitModel.fromFirestore(doc.data(), doc.id))
          .toList();
    } on FirebaseException catch (e) {
      throw FirestoreException(e.message ?? 'Could not load habits.');
    }
  }
}
