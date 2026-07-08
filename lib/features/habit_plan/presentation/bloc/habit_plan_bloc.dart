import 'package:bloc/bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../onboarding/domain/entities/onboarding_profile.dart';
import '../../../onboarding/domain/usecases/get_onboarding_profile.dart';
import '../../domain/entities/habit_plan_proposal.dart';
import '../../domain/usecases/accept_habit_plan.dart';
import '../../domain/usecases/generate_habit_plans.dart';
import 'habit_plan_event.dart';
import 'habit_plan_state.dart';

/// Orchestrates the initial habit plan generation flow.
///
/// **Responsibilities:**
/// - Load the onboarding profile from Firestore.
/// - Ask the AI layer for 1–3 habit proposals.
/// - Handle Accept (Firestore write via [AcceptHabitPlan]), Adjust
///   (client-side field update or AI re-generation), Skip, and Continue.
///
/// **State machine:**
/// ```
/// Initial → Generating → Loaded ↔ Loaded (proposal mutations)
///                       ↘ Error (retry → Generating)
///                       ↘ NavigateToHome
/// ```
@injectable
class HabitPlanBloc extends Bloc<HabitPlanEvent, HabitPlanState> {
  HabitPlanBloc({
    required GenerateHabitPlans generateHabitPlans,
    required AcceptHabitPlan acceptHabitPlan,
    required GetOnboardingProfile getOnboardingProfile,
  })  : _generateHabitPlans = generateHabitPlans,
        _acceptHabitPlan = acceptHabitPlan,
        _getOnboardingProfile = getOnboardingProfile,
        super(HabitPlanInitial()) {
    on<HabitPlanGenerationStarted>(_onGenerationStarted);
    on<HabitPlanAccepted>(_onAccepted);
    on<HabitPlanAdjusted>(_onAdjusted);
    on<HabitPlanFreeTextAdjustRequested>(_onFreeTextAdjust);
    on<HabitPlanSkipped>(_onSkipped);
    on<HabitPlanContinueToHome>(_onContinueToHome);
  }

  final GenerateHabitPlans _generateHabitPlans;
  final AcceptHabitPlan _acceptHabitPlan;
  final GetOnboardingProfile _getOnboardingProfile;

  /// Stored when [HabitPlanGenerationStarted] is received; reused for all
  /// subsequent Firestore operations without re-reading from auth.
  late String _uid;

  // ---------------------------------------------------------------------------
  // Event handlers
  // ---------------------------------------------------------------------------

  Future<void> _onGenerationStarted(
    HabitPlanGenerationStarted event,
    Emitter<HabitPlanState> emit,
  ) async {
    _uid = event.uid;
    emit(HabitPlanGenerating());

    // Load onboarding profile; fall back to defaults if unavailable so the
    // AI can still propose a sensible starter habit.
    final profileResult = await _getOnboardingProfile(_uid);
    final profile = profileResult.fold(
      (_) => OnboardingProfile.defaults,
      (p) => p ?? OnboardingProfile.defaults,
    );

    final plansResult = await _generateHabitPlans(profile: profile);

    plansResult.fold(
      (failure) => emit(HabitPlanError(failure.message)),
      (proposals) => emit(HabitPlanLoaded(proposals: proposals)),
    );
  }

  Future<void> _onAccepted(
    HabitPlanAccepted event,
    Emitter<HabitPlanState> emit,
  ) async {
    final current = state;
    if (current is! HabitPlanLoaded) return;

    final index =
        current.proposals.indexWhere((p) => p.tempId == event.proposalTempId);
    if (index == -1) return;

    final proposal = current.proposals[index];
    final result = await _acceptHabitPlan(uid: _uid, proposal: proposal);

    result.fold(
      (_) {
        // Keep the current state intact — the page will show a SnackBar.
      },
      (habit) {
        // If the use case returned an existing habit (duplicate name guard),
        // createdAt will be well in the past. Mark as adjusting in that case.
        final isDuplicate = habit.createdAt
            .isBefore(DateTime.now().subtract(const Duration(seconds: 5)));

        final updated = List<HabitPlanProposal>.from(current.proposals);
        updated[index] = proposal.copyWith(
          status:
              isDuplicate ? ProposalStatus.adjusting : ProposalStatus.accepted,
        );

        emit(current.copyWith(
          proposals: updated,
          acceptedHabits: isDuplicate
              ? current.acceptedHabits
              : [...current.acceptedHabits, habit],
        ));
      },
    );
  }

  void _onAdjusted(
    HabitPlanAdjusted event,
    Emitter<HabitPlanState> emit,
  ) {
    final current = state;
    if (current is! HabitPlanLoaded) return;

    final index =
        current.proposals.indexWhere((p) => p.tempId == event.proposalTempId);
    if (index == -1) return;

    final updated = List<HabitPlanProposal>.from(current.proposals);
    updated[index] = current.proposals[index].copyWith(
      cadence: event.cadence,
      customDays: event.customDays,
      difficulty: event.difficulty,
      targetTime: event.targetTime,
    );

    emit(current.copyWith(proposals: updated));
  }

  Future<void> _onFreeTextAdjust(
    HabitPlanFreeTextAdjustRequested event,
    Emitter<HabitPlanState> emit,
  ) async {
    final current = state;
    if (current is! HabitPlanLoaded) return;

    final index =
        current.proposals.indexWhere((p) => p.tempId == event.proposalTempId);
    if (index == -1) return;

    final profileResult = await _getOnboardingProfile(_uid);
    final profile = profileResult.fold(
      (_) => OnboardingProfile.defaults,
      (p) => p ?? OnboardingProfile.defaults,
    );

    final result = await _generateHabitPlans(
      profile: profile,
      adjustmentText: event.freeText,
      proposalToAdjust: current.proposals[index],
    );

    result.fold(
      (_) {
        // Keep existing state — UI can show error SnackBar.
      },
      (newProposals) {
        if (newProposals.isEmpty) return;

        // Replace the adjusted card with the first returned proposal.
        // Keep the same tempId for stable widget keys.
        final updated = List<HabitPlanProposal>.from(current.proposals);
        updated[index] = newProposals.first.copyWith(
          tempId: event.proposalTempId,
        );

        emit(current.copyWith(proposals: updated));
      },
    );
  }

  void _onSkipped(
    HabitPlanSkipped event,
    Emitter<HabitPlanState> emit,
  ) {
    final current = state;
    if (current is! HabitPlanLoaded) return;

    final index =
        current.proposals.indexWhere((p) => p.tempId == event.proposalTempId);
    if (index == -1) return;

    final updated = List<HabitPlanProposal>.from(current.proposals);
    updated[index] =
        current.proposals[index].copyWith(status: ProposalStatus.skipped);

    emit(current.copyWith(proposals: updated));
  }

  void _onContinueToHome(
    HabitPlanContinueToHome event,
    Emitter<HabitPlanState> emit,
  ) {
    emit(HabitPlanNavigateToHome());
  }
}
