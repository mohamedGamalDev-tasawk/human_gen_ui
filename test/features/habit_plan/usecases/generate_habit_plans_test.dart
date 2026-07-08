import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import 'package:nabda/features/habit_plan/domain/entities/habit_plan_proposal.dart';
import 'package:nabda/features/habit_plan/domain/usecases/generate_habit_plans.dart';
import 'package:nabda/features/onboarding/domain/entities/onboarding_profile.dart';

import 'mock_habit_plan_ai.dart';

void main() {
  late MockHabitPlanAiDataSource mockAiDataSource;
  late GenerateHabitPlans usecase;

  setUp(() {
    mockAiDataSource = MockHabitPlanAiDataSource();
    usecase = GenerateHabitPlans(mockAiDataSource);
  });

  const tProfile = OnboardingProfile(
    primaryGoal: 'Get fit',
    goalCategory: 'health',
    availableDays: ['mon', 'wed', 'fri'],
    difficultyPreference: 'medium',
    onboardingStatus: 'completed',
  );

  const tProposals = [
    HabitPlanProposal(
      tempId: 'temp1',
      name: 'Test Habit',
      rationale: 'Test Rationale',
      cadence: 'daily',
      difficulty: 'easy',
    ),
  ];

  test('should return proposals from the AI data source', () async {
    // arrange
    when(() => mockAiDataSource.generatePlans(
          profile: tProfile,
          adjustmentText: any(named: 'adjustmentText'),
          proposalToAdjust: any(named: 'proposalToAdjust'),
        )).thenAnswer((_) async => right(tProposals));

    // act
    final result = await usecase(profile: tProfile);

    // assert
    expect(result.getRight().toNullable(), tProposals);
    verify(() => mockAiDataSource.generatePlans(profile: tProfile)).called(1);
    verifyNoMoreInteractions(mockAiDataSource);
  });
}
