import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/failures.dart';
import '../entities/habit.dart';
import '../repositories/habit_repository.dart';

/// Returns all active habits for the authenticated user.
///
/// Used by the Home screen (feature 2.1) to populate the habit list, and
/// as a utility to verify the habit plan screen after acceptance.
@lazySingleton
class GetActiveHabits {
  final HabitRepository _repository;

  const GetActiveHabits(this._repository);

  Future<Either<FirestoreFailure, List<Habit>>> call(String uid) =>
      _repository.getActiveHabits(uid);
}
