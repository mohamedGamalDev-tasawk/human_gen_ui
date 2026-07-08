import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/habit.dart';

/// Contract for the habit Firestore data store.
///
/// The domain layer depends on this abstraction; the data layer provides
/// [HabitRepositoryImpl] as the concrete implementation.
abstract interface class HabitRepository {
  /// Creates a new habit document in `users/{uid}/habits/{habitId}`.
  ///
  /// Returns the created [Habit] (the same object, now confirmed written).
  Future<Either<FirestoreFailure, Habit>> createHabit({
    required String uid,
    required Habit habit,
  });

  /// Returns the first active habit matching [name] for [uid], or `null`
  /// if no such habit exists. Used to prevent duplicate creation when the
  /// user re-runs onboarding on the same account.
  Future<Either<FirestoreFailure, Habit?>> findHabitByName({
    required String uid,
    required String name,
  });

  /// Returns all active habits for [uid], ordered by creation time ascending.
  Future<Either<FirestoreFailure, List<Habit>>> getActiveHabits(String uid);
}
