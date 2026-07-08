import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import 'package:nabda/features/habit_plan/domain/entities/habit_plan_proposal.dart';
import 'package:nabda/features/habit_plan/presentation/bloc/habit_plan_bloc.dart';
import 'package:nabda/features/habit_plan/presentation/bloc/habit_plan_event.dart';
import 'package:nabda/features/habit_plan/presentation/bloc/habit_plan_state.dart';
import 'package:nabda/features/onboarding/domain/entities/onboarding_profile.dart';

import 'mocks.dart';

void main() {
  late MockGenerateHabitPlans mockGenerateHabitPlans;
  late MockAcceptHabitPlan mockAcceptHabitPlan;
  late MockGetOnboardingProfile mockGetOnboardingProfile;
  late HabitPlanBloc bloc;

  setUp(() {
    mockGenerateHabitPlans = MockGenerateHabitPlans();
    mockAcceptHabitPlan = MockAcceptHabitPlan();
    mockGetOnboardingProfile = MockGetOnboardingProfile();

    bloc = HabitPlanBloc(
      generateHabitPlans: mockGenerateHabitPlans,
      acceptHabitPlan: mockAcceptHabitPlan,
      getOnboardingProfile: mockGetOnboardingProfile,
    );
  });

  const tUid = 'user123';
  const tProfile = OnboardingProfile(
    primaryGoal: 'Goal',
    goalCategory: 'Cat',
    availableDays: [],
    difficultyPreference: 'easy',
    onboardingStatus: 'completed',
  );
  const tProposals = [
    HabitPlanProposal(
      tempId: 'temp1',
      name: 'Walk',
      rationale: 'Health',
      cadence: 'daily',
      difficulty: 'easy',
    ),
  ];

  test('initial state should be HabitPlanInitial', () {
    expect(bloc.state, isA<HabitPlanInitial>());
  });

  blocTest<HabitPlanBloc, HabitPlanState>(
    'should emit [Generating, Loaded] when generation is successful',
    build: () {
      when(() => mockGetOnboardingProfile(tUid))
          .thenAnswer((_) async => right(tProfile));
      when(() => mockGenerateHabitPlans(profile: tProfile))
          .thenAnswer((_) async => right(tProposals));
      return bloc;
    },
    act: (bloc) => bloc.add(HabitPlanGenerationStarted(tUid)),
    expect: () => [
      isA<HabitPlanGenerating>(),
      const HabitPlanLoaded(proposals: tProposals),
    ],
  );
}
