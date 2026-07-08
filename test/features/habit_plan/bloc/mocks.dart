import 'package:mocktail/mocktail.dart';
import 'package:nabda/features/habit_plan/domain/usecases/accept_habit_plan.dart';
import 'package:nabda/features/habit_plan/domain/usecases/generate_habit_plans.dart';
import 'package:nabda/features/onboarding/domain/usecases/get_onboarding_profile.dart';

class MockGenerateHabitPlans extends Mock implements GenerateHabitPlans {}

class MockAcceptHabitPlan extends Mock implements AcceptHabitPlan {}

class MockGetOnboardingProfile extends Mock implements GetOnboardingProfile {}
