import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import 'package:nabda/features/habit_plan/domain/entities/habit.dart';
import 'package:nabda/features/habit_plan/domain/entities/habit_plan_proposal.dart';
import 'package:nabda/features/habit_plan/domain/usecases/accept_habit_plan.dart';

import 'mock_habit_repository.dart';

class FakeHabit extends Fake implements Habit {}

void main() {
  late MockHabitRepository mockRepository;
  late AcceptHabitPlan usecase;

  setUpAll(() {
    registerFallbackValue(FakeHabit());
  });

  setUp(() {
    mockRepository = MockHabitRepository();
    usecase = AcceptHabitPlan(mockRepository);
  });

  const tUid = 'user123';
  const tProposal = HabitPlanProposal(
    tempId: 'temp123',
    name: 'Morning Walk',
    rationale: 'Good for health',
    cadence: 'daily',
    difficulty: 'easy',
  );
  
  final tHabit = Habit(
    id: 'habit123',
    name: 'Morning Walk',
    cadence: 'daily',
    difficulty: 'easy',
    rationale: 'Good for health',
    source: 'onboarding',
    active: true,
    createdAt: DateTime.now(),
  );

  test('should return existing habit if one with the same name already exists', () async {
    // arrange
    when(() => mockRepository.findHabitByName(uid: tUid, name: tProposal.name))
        .thenAnswer((_) async => right(tHabit));

    // act
    final result = await usecase(uid: tUid, proposal: tProposal);

    // assert
    expect(result.getRight().toNullable(), tHabit);
    verify(() => mockRepository.findHabitByName(uid: tUid, name: tProposal.name)).called(1);
    verifyNever(() => mockRepository.createHabit(uid: any(named: 'uid'), habit: any(named: 'habit')));
  });

  test('should create and return new habit if it does not exist', () async {
    // arrange
    when(() => mockRepository.findHabitByName(uid: tUid, name: tProposal.name))
        .thenAnswer((_) async => right(null));
    when(() => mockRepository.createHabit(uid: tUid, habit: any(named: 'habit')))
        .thenAnswer((invocation) async {
          final h = invocation.namedArguments[#habit] as Habit;
          return right(h);
        });

    // act
    final result = await usecase(uid: tUid, proposal: tProposal);

    // assert
    expect(result.isRight(), true);
    final savedHabit = result.getRight().toNullable()!;
    expect(savedHabit.name, tProposal.name);
    verify(() => mockRepository.findHabitByName(uid: tUid, name: tProposal.name)).called(1);
    verify(() => mockRepository.createHabit(uid: tUid, habit: any(named: 'habit'))).called(1);
  });
}
