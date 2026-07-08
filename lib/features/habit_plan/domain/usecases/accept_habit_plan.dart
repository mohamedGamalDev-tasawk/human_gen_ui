import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/error/failures.dart';
import '../entities/habit.dart';
import '../entities/habit_plan_proposal.dart';
import '../repositories/habit_repository.dart';

/// Converts an AI-proposed [HabitPlanProposal] into a persisted [Habit].
///
/// **Write boundary:** Only this use case performs the Firestore write when a
/// card is accepted. The AI layer never writes directly to the database.
///
/// **Duplicate guard:** If a habit with the same name already exists and is
/// active, the existing habit is returned without creating a duplicate. This
/// handles the re-onboarding edge case (e.g. reinstall + same account).
@lazySingleton
class AcceptHabitPlan {
  final HabitRepository _repository;

  const AcceptHabitPlan(this._repository);

  static const _uuid = Uuid();

  Future<Either<Failure, Habit>> call({
    required String uid,
    required HabitPlanProposal proposal,
  }) async {
    // Check for an existing active habit with the same name.
    final existing = await _repository.findHabitByName(
      uid: uid,
      name: proposal.name,
    );

    return existing.fold(
      (failure) => left(failure),
      (existingHabit) async {
        if (existingHabit != null) {
          // Already exists — treat as Adjust, not a new Accept.
          return right(existingHabit);
        }

        final habit = Habit(
          id: _uuid.v4(),
          name: proposal.name,
          cadence: proposal.cadence,
          customDays: proposal.customDays,
          targetTime: proposal.targetTime,
          difficulty: proposal.difficulty,
          rationale: proposal.rationale,
          source: 'onboarding',
          active: true,
          createdAt: DateTime.now(),
        );

        return _repository.createHabit(uid: uid, habit: habit);
      },
    );
  }
}
