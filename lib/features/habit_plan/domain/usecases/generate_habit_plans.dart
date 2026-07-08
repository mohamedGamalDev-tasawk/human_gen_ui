import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/failures.dart';
import '../../../onboarding/domain/entities/onboarding_profile.dart';
import '../entities/habit_plan_proposal.dart';

/// Contract for the AI data source that generates habit plan proposals.
///
/// Declared in the domain layer so [GenerateHabitPlans] depends on an
/// abstraction, not a concrete class. The data layer provides
/// [HabitPlanAiDataSourceImpl].
abstract interface class HabitPlanAiDataSource {
  /// Generates 1–3 habit plan proposals from [profile].
  ///
  /// When [adjustmentText] and [proposalToAdjust] are provided, the AI
  /// regenerates only that single card incorporating the user's free-text
  /// change request.
  Future<Either<AiFailure, List<HabitPlanProposal>>> generatePlans({
    required OnboardingProfile profile,
    String? adjustmentText,
    HabitPlanProposal? proposalToAdjust,
  });
}

/// Asks the AI layer to generate 1–3 habit plan proposals from the user's
/// onboarding profile.
///
/// Does NOT write anything to Firestore — that happens only when the user
/// taps Accept, which is handled by [AcceptHabitPlan].
@lazySingleton
class GenerateHabitPlans {
  final HabitPlanAiDataSource _aiDataSource;

  const GenerateHabitPlans(this._aiDataSource);

  Future<Either<AiFailure, List<HabitPlanProposal>>> call({
    required OnboardingProfile profile,
    String? adjustmentText,
    HabitPlanProposal? proposalToAdjust,
  }) =>
      _aiDataSource.generatePlans(
        profile: profile,
        adjustmentText: adjustmentText,
        proposalToAdjust: proposalToAdjust,
      );
}
