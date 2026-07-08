import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import 'package:nabda/features/habit_plan/domain/entities/habit.dart';
import 'package:nabda/features/habit_plan/domain/usecases/get_active_habits.dart';

import 'mock_habit_repository.dart';

void main() {
  late MockHabitRepository mockRepository;
  late GetActiveHabits usecase;

  setUp(() {
    mockRepository = MockHabitRepository();
    usecase = GetActiveHabits(mockRepository);
  });

  const tUid = 'user123';
  final tHabits = [
    Habit(
      id: 'habit1',
      name: 'Walk',
      cadence: 'daily',
      difficulty: 'easy',
      rationale: 'Health',
      source: 'onboarding',
      active: true,
      createdAt: DateTime.now(),
    ),
  ];

  test('should return list of active habits from the repository', () async {
    // arrange
    when(() => mockRepository.getActiveHabits(tUid))
        .thenAnswer((_) async => right(tHabits));

    // act
    final result = await usecase(tUid);

    // assert
    expect(result.getRight().toNullable(), tHabits);
    verify(() => mockRepository.getActiveHabits(tUid)).called(1);
    verifyNoMoreInteractions(mockRepository);
  });
}
