import 'package:equatable/equatable.dart';

import '../../domain/entities/habit.dart';
import '../../domain/entities/habit_plan_proposal.dart';

/// All states [HabitPlanBloc] can be in.
sealed class HabitPlanState extends Equatable {
  const HabitPlanState();

  @override
  List<Object?> get props => [];
}

/// Initial state before [HabitPlanGenerationStarted] is dispatched.
final class HabitPlanInitial extends HabitPlanState {
  const HabitPlanInitial();
}

/// AI is generating habit plan proposals. Show a loading skeleton.
final class HabitPlanGenerating extends HabitPlanState {
  const HabitPlanGenerating();
}

/// Proposals are loaded and the user can act on each card.
final class HabitPlanLoaded extends HabitPlanState {
  final List<HabitPlanProposal> proposals;
  final List<Habit> acceptedHabits;

  const HabitPlanLoaded({
    required this.proposals,
    this.acceptedHabits = const [],
  });

  /// `true` when at least one habit has been accepted.
  bool get hasAcceptedHabits => acceptedHabits.isNotEmpty;

  /// `true` when every proposal has been resolved (accepted or skipped).
  bool get allResolved => proposals.every(
        (p) =>
            p.status == ProposalStatus.accepted ||
            p.status == ProposalStatus.skipped,
      );

  /// `true` when every proposal has been skipped and none accepted.
  bool get allSkipped =>
      proposals.every((p) => p.status == ProposalStatus.skipped);

  HabitPlanLoaded copyWith({
    List<HabitPlanProposal>? proposals,
    List<Habit>? acceptedHabits,
  }) =>
      HabitPlanLoaded(
        proposals: proposals ?? this.proposals,
        acceptedHabits: acceptedHabits ?? this.acceptedHabits,
      );

  @override
  List<Object?> get props => [proposals, acceptedHabits];
}

/// AI generation failed. The page shows an [ErrorRetryView].
final class HabitPlanError extends HabitPlanState {
  final String message;

  const HabitPlanError(this.message);

  @override
  List<Object?> get props => [message];
}

/// The user has accepted ≥ 1 habit and tapped Continue.
///
/// The router listens to [HabitPlanBloc.stream] and redirects to [AppRoutes.home]
/// when this state is detected.
final class HabitPlanNavigateToHome extends HabitPlanState {
  const HabitPlanNavigateToHome();
}
